# words_files

Translations in the two forms that other tools know.

    w.add_table(text)              // CSV: `keys,en,de` in the first line, then one line for each name. What Excel, Google Sheets and Godot write
    w.add_po("de", text)           // gettext, as Poedit, Weblate and Crowdin write it. The name of a text is its `msgid`

From the game's own files: `g.words_table("words/all.csv")`, and `w.add_po("de", ...)` with `g.file`. Plurals of gettext become `name.one`, `name.few` and so on, for `w.count(name, n)`.


The fields of a table, line by line. Fields in quotes may hold commas, lines and doubled quotes.

```blood
pub fn read_table(text: str) -> Vec<Vec<str>>
```

Adds all languages of a table. Empty fields count as not translated. Gives back how many languages there were.

```blood
pub fn Words.add_table(mut w: Words, text: str) -> u64
```

Adds a language from a `.po` file. Texts marked as uncertain (`fuzzy`) are left out, as gettext does.

```blood
pub fn Words.add_po(mut w: Words, name: str, text: str)
```

All languages of a table among the game's files.

```blood
pub fn Game.words_table(g: Game, name: str) -> Words needs { Os, std.sys.Fs, std.sys.Env, std.sys.Stdio, std.Unsafe }
```

In [`games/words_files.blood`](../../games/words_files.blood).
