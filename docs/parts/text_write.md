# text_write

Writes text: pushes a picture for each letter. See `games/text.blood` for how to begin, and `games/text_lay.blood` for how letters find their places.
No memory is taken here for a text that was written before, only by `out` while it still grows.

Several colours, sizes and fonts in one text, which breaks into lines as a whole:

    t.write_parts(mut g.pictures, plain, [games.words("You found "), games.words("12 coins", tint: .Some(gold), style: .Some(large)), games.words(".")], x, y, look)


Which part of a line stands at `x`.

```blood
pub enum TextSide { Left, Middle, Right }
```

Which part of the whole text stands at `y`. `Foot` is where the letters of the first line stand.

```blood
pub enum TextStand { Top, Middle, Bottom, Foot }
```

```blood
pub struct TextLook {
    /// From `games.tint`. A tint that is less solid fades the shadow too.
    pub tint: u32 = 0xffffffff
    /// 0 for the size of the style.
    pub size: f32 = 0.0
    pub side: TextSide = .Left
    pub stand: TextStand = .Top
    /// No line becomes wider than this. 0 for as wide as it is.
    pub wrap: f32 = 0.0
    /// Room from line to line, 1 for what the font asks for.
    pub lines: f32 = 1.0
    /// Turned around `x`, `y` to the right, in radians.
    pub turn: f32 = 0.0
    /// A shadow so far to the right and below. It takes a second picture for each letter.
    pub shadow: f32 = 0.0
    pub shadow_tint: u32 = 0x90000000
    /// Text that stays where it is stands exactly on the dots, which is sharpest. For text that floats say false, or it moves in small jumps.
    pub still: bool = true
}
```

How much room a text takes.

```blood
pub struct TextRoom { pub w: f32, pub h: f32, pub lines: u32 }
```

How a piece of a text looks. What is not named is as in the rest of the text.

```blood
pub struct WordsLook { pub tint: Option<u32> = .None, pub style: Option<TextStyle> = .None }
```

A piece of a text with a look of its own: `games.words("gold", tint: .Some(games.tint(1.0, 0.8, 0.2)))`.

```blood
pub struct TextPart { pub words: str, pub look: WordsLook = WordsLook {} }
```

```blood
pub fn words(words: str, look: WordsLook = WordsLook
```

How much room a text takes.

```blood
pub fn Text.measure(mut t: Text, style: TextStyle, s: str, look: TextLook) -> TextRoom
```

Writes a text at `x`, `y` of the page.

```blood
pub fn Text.write(mut t: Text, mut out: Vec<Picture>, style: TextStyle, s: str, x: f32, y: f32, look: TextLook)
```

Writes a text of several pieces. `style`: for those that name none; a `size` in the look makes all of them larger alike.

```blood
pub fn Text.write_parts(mut t: Text, mut out: Vec<Picture>, style: TextStyle, parts: [TextPart], x: f32, y: f32, look: TextLook)
```

```blood
pub fn Text.measure_parts(mut t: Text, style: TextStyle, parts: [TextPart], look: TextLook) -> TextRoom
```

Writes a whole number without making a text of it first: for damage and points, thousands at a time. `wrap` and `lines` do nothing here.

```blood
pub fn Text.number(mut t: Text, mut out: Vec<Picture>, style: TextStyle, n: u64, x: f32, y: f32, look: TextLook)
```

In [`games/text_write.blood`](../../games/text_write.blood).
