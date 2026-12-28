'use strict';
// Рахує частоти слів у вибраних і добрих статтях української Вікіпедії (CC BY-SA 4.0) і пише <outDir>/uk_wiki.txt
// у тому ж форматі, що й списки субтитрів: «слово кількість».
// Навіщо: у субтитрах немає слів з апострофом («об'єкт», «п'ять» там розірвані навпіл), а українські слова,
// спільні з російськими («по», «область», «момент»), не відрізнити від російської домішки. У Вікіпедії обидві біди відсутні.
// Запуск: node fetch-wiki.js <outDir>
// Бере по 50 статей одним запитом, запити йдуть по одному з паузою; на «забагато запитів» чекає стільки, скільки просить сервер.
// Статті зберігаються в <outDir>/wiki/, тому перерваний запуск можна просто повторити.
const fs = require('fs');
const path = require('path');

const outDir = process.argv[2];
if (!outDir) { console.error('usage: node fetch-wiki.js <outDir>'); process.exit(1); }
const cache = path.join(outDir, 'wiki');
fs.mkdirSync(cache, { recursive: true });

const API = 'https://uk.wikipedia.org/w/api.php';
const CATEGORIES = ['Категорія:Вікіпедія:Вибрані статті', 'Категорія:Вікіпедія:Добрі статті'];
const PAUSE_MS = 10000;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function api(params) {
  const url = `${API}?${new URLSearchParams({ format: 'json', formatversion: '2', maxlag: '5', ...params })}`;
  for (let attempt = 1; attempt <= 8; attempt++) {
    const res = await fetch(url, { headers: { 'User-Agent': 'word-frequency-builder/1.0', 'Accept-Encoding': 'gzip' } });
    if (res.ok) {
      const json = await res.json();
      if (!json.error) { await sleep(PAUSE_MS); return json; }
      if (json.error.code !== 'maxlag') throw new Error(`${json.error.code}: ${json.error.info}`);
    } else if (res.status !== 429 && res.status !== 503) throw new Error(`HTTP ${res.status}`);
    const wait = (Number(res.headers.get('retry-after')) || 30) + 5 * attempt;
    console.log(`сервер просить зачекати, пауза ${wait} с`);
    await sleep(wait * 1000);
  }
  throw new Error('сервер не приймає запити, спробуйте пізніше');
}

async function members(category) {
  const ids = [];
  let cont = {};
  do {
    const r = await api({ action: 'query', list: 'categorymembers', cmtitle: category, cmlimit: '500', cmnamespace: '0', ...cont });
    ids.push(...r.query.categorymembers.map((m) => m.pageid));
    cont = r.continue || null;
  } while (cont);
  return ids;
}

// Вікірозмітка -> звичайний текст. Примітки, шаблони й таблиці викидаємо цілком: там цитати й назви іншими мовами.
function plain(src) {
  let s = src.replace(/<!--[\s\S]*?-->/g, ' ').replace(/<ref[^>]*\/>/gi, ' ').replace(/<ref[\s\S]*?<\/ref>/gi, ' ')
    .replace(/<(math|gallery|timeline|syntaxhighlight|poem)[\s\S]*?<\/\1>/gi, ' ');
  for (let prev = ''; prev !== s;) { prev = s; s = s.replace(/\{\{[^{}]*\}\}/g, ' '); }
  for (let prev = ''; prev !== s;) { prev = s; s = s.replace(/\{\|(?:(?!\{\|)[\s\S])*?\|\}/g, ' '); }
  s = s.split(/\n==\s*(?:Примітки|Джерела|Література|Посилання|Див\. також|Виноски)\s*==/i)[0];
  for (let prev = ''; prev !== s;) { prev = s; s = s.replace(/\[\[(?:Файл|File|Зображення|Категорія|Category)[^[\]]*(?:\[\[[^[\]]*\]\][^[\]]*)*\]\]/gi, ' '); }
  return s.replace(/\[\[(?:[^[\]|]*\|)?([^[\]|]*)\]\]/g, '$1').replace(/\[https?:\S+\s*([^\]]*)\]/g, '$1').replace(/<[^>]+>/g, ' ').replace(/'{2,}/g, '');
}

(async () => {
  const listFile = path.join(outDir, 'wiki-pages.json');
  let ids;
  if (fs.existsSync(listFile)) ids = JSON.parse(fs.readFileSync(listFile, 'utf8'));
  else {
    ids = [];
    for (const c of CATEGORIES) ids.push(...await members(c));
    ids = [...new Set(ids)];
    fs.writeFileSync(listFile, JSON.stringify(ids));
  }
  let left = ids.filter((id) => !fs.existsSync(path.join(cache, `${id}.txt`)));
  console.log(`статей ${ids.length}, лишилося завантажити ${left.length}`);
  while (left.length) {
    const batch = left.slice(0, 50);
    const r = await api({ action: 'query', prop: 'revisions', rvprop: 'content', rvslots: 'main', pageids: batch.join('|') });
    let got = 0;
    for (const p of r.query.pages) {
      const text = p.missing ? '' : p.revisions?.[0]?.slots?.main?.content;
      if (text === undefined) continue; // не вмістилася у відповідь, візьмемо наступним запитом
      fs.writeFileSync(path.join(cache, `${p.pageid}.txt`), plain(text), 'utf8');
      got++;
    }
    if (!got) throw new Error('порожня відповідь');
    left = ids.filter((id) => !fs.existsSync(path.join(cache, `${id}.txt`)));
    console.log(`+${got}, лишилося ${left.length}`);
  }

  // Слово рахуємо, лише якщо воно трапилося щонайменше у двох статтях; з однієї статті беремо не більше 20 вживань,
  // щоб тема однієї довгої статті не переважила.
  const count = new Map(), docs = new Map();
  for (const id of ids) {
    const text = fs.readFileSync(path.join(cache, `${id}.txt`), 'utf8').replace(/[’ʼ`´]/g, "'").replace(/\u0301/g, '').toLowerCase();
    const seen = new Map();
    for (const m of text.matchAll(/(?<![\p{L}\d'-])[а-щьюяіїєґ]+(?:'[а-щьюяіїєґ]+)*(?![\p{L}\d'-])/gu)) seen.set(m[0], (seen.get(m[0]) || 0) + 1);
    for (const [w, c] of seen) { count.set(w, (count.get(w) || 0) + Math.min(c, 20)); docs.set(w, (docs.get(w) || 0) + 1); }
  }
  const list = [...count].filter(([w]) => docs.get(w) >= 2).sort((a, b) => b[1] - a[1]);
  fs.writeFileSync(path.join(outDir, 'uk_wiki.txt'), list.map(([w, c]) => `${w} ${c}`).join('\n') + '\n', 'utf8');
  console.log(`слів ${list.length}, вживань ${list.reduce((s, x) => s + x[1], 0)}`);
})().catch((e) => { console.error(e.message); process.exit(1); });
