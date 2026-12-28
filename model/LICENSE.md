# Model data licence

The files in this folder (word lists, trigram tables, short-word frequencies) are derived from the
frequency lists of the [FrequencyWords](https://github.com/hermitdave/FrequencyWords) project by Hermit Dave,
which are built from the [OpenSubtitles 2018](http://opus.nlpl.eu/OpenSubtitles2018.php) corpus and published
under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), and from word counts of the featured and good
articles of [Ukrainian Wikipedia](https://uk.wikipedia.org/) by its contributors, also under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) (`tools/fetch-wiki.js`).

Changes made: Russian words were filtered out of the Ukrainian list, junk tokens were removed, lists of tech
words, first names and modern words were added (`tools/tech-words.txt`, `tools/names-*.txt`, `tools/extra-uk.txt`), and the result was turned into
dictionaries, telltale word beginnings, character trigram scores and per-million frequencies by `tools/build-model.js`.

These derived files are licensed under the same [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) licence.

`layout.tsv` (the key-to-character table of the US and Ukrainian layouts) and `params.tsv` (thresholds) are
not derived from the corpus and are covered by the MIT licence in the repository root.
