# text_field

A field the player types into: a cursor, selecting with the mouse or Shift, copy and paste, taking back, accents and every language Windows can type.

    let name = games.TextField.new("Tuna")
    while g.next() {
        if name.show(mut g, 40.0, 40.0, 300.0) { hero = name.words.clone() }     // true in the picture in which the words changed
        if name.entered { ... }                                                  // Enter was pressed
        if !name.active { walk(g.steer()) }                                      // while it is typed into, letters are not steps
        g.show()
    }

It is typed into after a click on it, or after `name.take(g)`. Click elsewhere or press Escape to leave it. Several fields side by side need nothing more.
What it takes is in `rules`, how it looks in `look`:

    let age = games.TextField.new("7")
    age.rules.only = .Whole
    age.rules.most = 3
    let story = games.TextField.new("")
    story.rules.many = true                 // several lines
    story.look.high = 200.0
    story.look.hint = "Once upon a time"

The editing itself (`type`, `erase`, `go`, `undo`) needs no window, so a game can also do it by hand.


Which letters are taken.

```blood
pub enum FieldOnly { Any, Whole, Number }
```

```blood
pub struct FieldRules {
    /// Several lines, with Enter for the next one.
    pub many: bool = false
    /// So many letters at most. 0: as many as one likes.
    pub most: u64 = 0
    /// `Whole` takes digits and a minus, `Number` also a point.
    pub only: FieldOnly = .Any
    /// Shows dots in place of the letters, and does not give them to the clipboard.
    pub secret: bool = false
    /// Can be read and copied, but not changed.
    pub locked: bool = false
}
```

```blood
pub struct FieldLook {
    /// 0: as high as one line, or four when there may be several.
    pub high: f32 = 0.0
    /// 0: the size of the style.
    pub size: f32 = 0.0
    /// A style from `g.font`. None: the first one.
    pub style: Option<TextStyle> = .None
    pub tint: u32 = 0xffffffff
    pub back: u32 = 0xff30241e
    pub rim: u32 = 0xff6a5648
    pub rim_active: u32 = 0xffe0a860
    pub mark: u32 = 0xff8a5a30
    pub round: f32 = 6.0
    /// Room between the edge and the words.
    pub inside: f32 = 8.0
    /// Shown paler while the field is empty.
    pub hint: str = ""
}
```

```blood
pub struct TextField {
    pub words: str
    /// Places in `words`, counted in bytes: where the cursor stands, and where selecting began. The same when nothing is selected.
    pub at: u64 = 0
    pub from: u64 = 0
    pub rules: FieldRules = FieldRules {}
    pub look: FieldLook = FieldLook {}
    /// It is typed into now.
    pub active: bool = false
    /// In this picture: Enter was pressed, Tab was pressed (then `take` the next field), or the field was left.
    pub entered: bool = false
    pub tabbed: bool = false
    pub left: bool = false
}
```

```blood
pub fn TextField.new(words: str) -> TextField
```

Other words, as if they had always been there.

```blood
pub fn TextField.set(mut f: TextField, words: str)
```

Whether anything is selected, where it starts and ends, and what it is.

```blood
pub fn TextField.marked(f: TextField) -> bool
```

```blood
pub fn TextField.span(f: TextField) -> (u64, u64)
```

```blood
pub fn TextField.chosen(f: TextField) -> str
```

```blood
pub fn TextField.choose_all(mut f: TextField)
```

The words as a number, when they are one.

```blood
pub fn TextField.number(f: TextField) -> Option<f64>
```

Puts words in the place of what is selected, or at the cursor. What the rules refuse is left out.

```blood
pub fn TextField.type(mut f: TextField, words: str)
```

Takes away what is selected, or else the letter before the cursor (`back`) or the one behind it. `word` takes a whole word.

```blood
pub fn TextField.erase(mut f: TextField, back: bool, word: bool = false)
```

Moves the cursor to a place. `mark` selects from where it was, as Shift does.

```blood
pub fn TextField.go(mut f: TextField, to: u64, mark: bool = false)
```

Takes the last change back, and brings it back again.

```blood
pub fn TextField.undo(mut f: TextField)
```

```blood
pub fn TextField.redo(mut f: TextField)
```

In [`games/text_field.blood`](../../games/text_field.blood).
