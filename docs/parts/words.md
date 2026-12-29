# words

The words of a game in several languages. Each language is a text file named after it, in the folder `assets/words`: `en.txt`, `de.txt`, `ja.txt`, `pt-br.txt`.

    # What stands before the first = is the name, what stands behind it is shown.
    title = The Yard
    hello = Hello, {name}!\nHow are you?
    coins.one = {n} coin in the bag
    coins.other = {n} coins in the bag

    let w = g.words("words", ["en", "de", "ja"])                       // begins in the player's own language when there is one, else in the first of the list
    w.say("title")
    w.say_with("hello", [("name", "Ada")])
    w.count("coins", 3)                                                // the right plural for each language, {n} written as people there write numbers
    w.number(1234.5, 1u32)                                             // 1,234.5 or 1.234,5 or 1 234,5
    w.choose("de")                                                     // `w.now` is the language, `w.list()` all of them, `w.other()` goes to the next

A name that a language does not have is taken from the first one, and one that nobody has is shown as it is, so that it is seen. `w.missing()` lists what is still to be translated.

Plurals: `one` and `other` are enough for most. Languages that need them also have `zero`, `two`, `few` and `many`; `other` is taken for those that are not there.
Letters come from the font of the game: for Japanese or Arabic it has to have them. Lines from right to left are not turned round.


```blood
pub struct Words {
    /// The language that is spoken now.
    pub now: str = ""
}
```

Reads all languages of a list. `folder` lies where pictures do, in `assets`. A file that is not there is written out and left away.

```blood
pub fn Game.words(g: Game, folder: str, names: [str]) -> Words needs { Os, std.sys.Fs, std.sys.Env, std.sys.Stdio, std.Unsafe }
```

Adds a language from a text. Gives back the numbers of the lines that make no sense.

```blood
pub fn Words.add(mut w: Words, name: str, text: str) -> Vec<u64>
```

Takes the language that comes nearest: for `de-AT` that is `de-at`, else `de`, else any other German one. False when there is none; then it stays as it was.

```blood
pub fn Words.choose(mut w: Words, name: str) -> bool
```

The next language of the list, for a button.

```blood
pub fn Words.other(mut w: Words)
```

```blood
pub fn Words.list(w: Words) -> Vec<str>
```

What the first language has and this one has not, plurals (`coins.one`) left out.

```blood
pub fn Words.missing(w: Words) -> Vec<str>
```

```blood
pub fn Words.say(w: Words, name: str) -> str
```

With names in braces filled in. What is filled in is not looked through again.

```blood
pub fn Words.say_with(w: Words, name: str, fill: [(str, str)]) -> str
```

So many of something, with the right plural. More can be filled in besides {n}.

```blood
pub fn Words.count(w: Words, name: str, n: i64, fill: [(str, str)] = []) -> str
```

A number as it is written there, with so many places behind the point.

```blood
pub fn Words.number(w: Words, v: f64, places: u32 = 0) -> str
```

In [`games/words.blood`](../../games/words.blood).
