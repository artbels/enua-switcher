# EnUa Switcher

`ghbdsn` is what you get when you type «привіт» ("hi" in Ukrainian) with the English layout on. EnUa Switcher fixes that for you as you type. English ↔ Ukrainian, Windows, open source. The Ukrainian name is «АнУк перемикач».

```
ghbdsn zr cghfdb   →   привіт як справи
руддщ цщкдв        →   hello world
```

You type without looking at the language indicator. A few letters in, EnUa Switcher notices that the current layout produces gibberish while the other one produces a real word. It erases what you typed, retypes it correctly and switches the layout.

**[Try it in the browser](https://artbels.github.io/enua-switcher/)** without installing anything (the page is in Ukrainian). [Українська версія](README.md)

## Why another switcher

Punto Switcher did this well for years, but it is closed source, owned by Yandex and built for Russian. A program that sees every keystroke should be readable. EnUa Switcher is a single AutoHotkey script of about 1,500 lines with no network calls at all.

## Install

**[Download the installer](https://github.com/artbels/enua-switcher/releases/latest/download/EnUaSwitcher-Setup.exe)** (Windows 10 or 11, 64-bit)

Open the file and follow the steps. AutoHotkey, which runs the program, is already inside. No administrator rights needed. To update, install the new version over the old one; your settings are kept.

If Windows shows a blue "Windows protected your PC" screen, click "More info", then "Run anyway": that is how it greets new programs without a paid signature. The installer is built by GitHub from this repository; the build log and checksum are in every [release](https://github.com/artbels/enua-switcher/releases).

To remove it: Settings → Apps → Installed apps → EnUa Switcher.

### Other ways

With one PowerShell command:

```powershell
irm https://raw.githubusercontent.com/artbels/enua-switcher/main/install.ps1 | iex
```

It installs [AutoHotkey v2](https://www.autohotkey.com/) through winget if needed, puts EnUa Switcher into `%LOCALAPPDATA%\EnUaSwitcher`, adds it to startup and launches it. Run the same command to update; your settings are kept. Read [install.ps1](install.ps1) first, it is short.

Or clone the repository, install AutoHotkey v2 and run `install.cmd`, or just start `EnUaSwitcher.ahk` from any folder.

If you installed with the command, remove it with `%LOCALAPPDATA%\EnUaSwitcher\uninstall.cmd`.

Requires Windows 10 or 11 with an English and a Ukrainian layout. The tray menu and comments are in Ukrainian.

## Use

Just type. If it fixed something it should not have, press **Pause** or double-tap **Shift**: the fix is undone and the word is remembered as an exception. The same keys convert the last word or the selected text manually. **Ctrl+Alt+K** toggles auto-fixing.

## Features

- Fixes a word while you are still typing it, usually at the third or fourth letter. Short words (even one-letter ones) are fixed as soon as you press space.
- Handles short words of one to three letters and first names in both languages.
- Leaves alone words with digits, URLs, camelCase, ALL-CAPS abbreviations and almost 300 tech words (api, json, git).
- Stays out of password fields, password managers, terminals, code editors and remote-desktop windows. The app list is in `settings.ini`.
- Verifies that the corrected text actually appeared in the field.
- Text snippets: type `;thx` and get your saved text, in either layout (`snippets.ini`).
- Learns from your undos (`exceptions.txt`, plain text).

## How it decides

Every word is read twice, as English and as Ukrainian. Four signals are combined:

1. Telltale beginnings: three-letter starts that are common in one language and practically absent in the other («при», "the"). They decide at the third letter.
2. Dictionaries of 57k English and 114k Ukrainian words from subtitle and Wikipedia frequency lists.
3. Character trigram scores, so words missing from the dictionary still work and an ordinary typo is not mistaken for a wrong layout.
4. Frequency tables for one-to-three-letter words, with stricter thresholds right after a word that clearly belongs to the current layout.

All thresholds live in `model/params.tsv`. The model can be rebuilt with the scripts in `tools`.

## Numbers

Measured on subtitle and Wikipedia frequency lists; every tenth word was held out from training.

| Metric | Ukrainian | English |
|---|---|---|
| Known word typed in the wrong layout: fixed | 99.9% | 99.9% |
| Word not in the dictionary: fixed | 96.4% | 95.5% |
| Word typed in its own layout: wrongly changed | 0.02% | 0.07% |
| Average letter at which the fix happens | 3.3 | 3.5 |

The detector exists twice: a JavaScript reference (`tools/lib.js`) and the AutoHotkey code. `tools/parity.js` runs almost 70,000 cases through both and requires zero differences. Another 73 scenarios simulate typing whole phrases.

## Limitations

- A random run of letters (a login or a code without digits) sometimes looks like a word in the other language: about 7% of those get changed. A digit or a capital letter typed right after the fix undoes it.
- Windows only. macOS has no AutoHotkey; a port (for example on Hammerspoon) can reuse the model and the reference detector.
- English + Ukrainian only. No Russian, on principle. A third layout is ignored.
- A standalone English letter `s d e f g p z q` followed by a space becomes a Ukrainian one-letter word. Pause undoes it and remembers.
- Single-key shortcuts on web pages look like typing to the script.
- Does not work in windows running as administrator unless the script is elevated too.

## Privacy

Keystrokes are kept in memory only, for the last few words. The script writes to disk only the exception words you chose by undoing a fix, and a diagnostic file without any text when you ask for it from the tray menu. There is no network code.

## Make it yours

Treat EnUa Switcher as a base you can adapt. Everything it relies on is plain text: dictionaries, names, tech words, exceptions, thresholds. You do not have to be a programmer: open the repository folder in [Claude Code](https://claude.com/claude-code) or another AI assistant and say what you need, for example "add my project names so it leaves them alone" or "it breaks the word X, find out why and fix it". `tools/evaluate.js` shows whether quality dropped and `tools/parity.js` whether the script still matches the reference. Pull requests are welcome.

## License

Code: [MIT](LICENSE). The data in `model` is derived from [FrequencyWords](https://github.com/hermitdave/FrequencyWords) (OpenSubtitles 2018) and [Ukrainian Wikipedia](https://uk.wikipedia.org/) and is licensed under [CC BY-SA 4.0](model/LICENSE.md). The installer includes [AutoHotkey](https://www.autohotkey.com/) (GPL-2.0).

Author: Artem Bilodid, [artbels.com](https://artbels.com).
