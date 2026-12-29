# font

A font file (.ttf, .otf, .ttc), read by hand: which letter has which shape, how wide it is, and the shape itself as points.
Most games only need `games/text.blood`. A game brings its own font file; Bone Engine has none.

    let font = games.Font.read(std.sys.Fs.read("my-font.ttf")?)?

A file can be broken or made to do harm, so every number in it is looked at before it is used. What is wrong comes back as a `FontError`.


```blood
pub enum FontError {
    /// Not a TrueType file at all.
    NotAFont
    /// It ends before it should, or points behind its own end.
    Cut
    /// One of the tables every letter needs is not there.
    Missing
    /// Its shapes are written in a newer way of PostScript (CFF2), which is not read.
    PostScript
    /// A number in it cannot be right.
    Broken
    /// One letter is larger than the sheet.
    TooLarge
    /// No room left on the sheet.
    Full
}
```

```blood
pub struct Font {
    /// How many shapes it has.
    pub count: u32
    /// All lengths are in these units: so many for the size of the font.
    pub units: f32
    /// From the line the letters stand on: up, down, and the room between two lines.
    pub up: f32
    pub down: f32
    pub gap: f32
}
```

Reads a font from the bytes of its file. From a collection (.ttc) it takes the one with number `nth`.

```blood
pub fn Font.read(move file: Vec<u8>, nth: u32 = 0) -> Font fails { FontError }
```

The number of the shape for a character. 0 when it has none: then it is an empty box.

```blood
pub fn Font.shape(f: Font, code: u32) -> u32
```

How far the next letter stands from the start of this one.

```blood
pub fn Font.wide(f: Font, shape: u32) -> f32
```

How much further apart, or closer when below 0, two shapes stand that follow each other.

```blood
pub fn Font.pair(f: Font, left: u32, right: u32) -> f32
```

In [`games/font.blood`](../../games/font.blood).
