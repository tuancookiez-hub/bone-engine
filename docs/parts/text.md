# text

Text with real fonts. Each letter is drawn once onto a sheet of dots of its own; from then on writing only pushes pictures.

    let t = games.Text.new(1024u32, 1024u32)
    let font = t.add(games.Font.read(std.sys.Fs.read("my-font.ttf")?)?)
    let plain = t.style(font, 28.0)
    let hits = t.style(font, 40.0, 3.0)                      // with a dark rim of 3
    t.prepare(plain, games.TEXT_LETTERS)?
    t.prepare(hits, "0123456789")?
    g.painter.sheet(t.dots.view_of(), t.w, t.h)              // once, after all letters were asked for
    t.handed_over()

    t.write(mut g.pictures, plain, "Hello", 40.0, 30.0, games.TextLook {})
    t.write(mut g.pictures, plain, long, 640.0, 200.0, games.TextLook { side: .Middle, wrap: 500.0, tint: games.tint(1.0, 0.9, 0.6) })
    t.number(mut g.pictures, hits, damage, x, y, games.TextLook { side: .Middle, stand: .Middle, still: false })

A letter nobody prepared is drawn when it is first written. `changed` is true then, and the sheet has to go to the card again.
Letters a font does not have come from the fonts given to `fallback`, in their order.
How text is laid out is in `games/text_lay.blood`, and how it is written in `games/text_write.blood`.


All letters, digits and signs of English.

```blood
pub const TEXT_LETTERS: str
```

A font in a size, from `Text.style`.

```blood
pub struct TextStyle {}
```

```blood
pub struct Text {
    /// The sheet: red in the lowest byte, colours multiplied by how solid they are, as the card wants it.
    pub dots: Vec<u32>
    pub w: u32
    pub h: u32
    /// New letters came since `handed_over`, all in the rows from `fresh_from` to before `fresh_to`.
    pub changed: bool = false
    pub fresh_from: u32 = 0
    pub fresh_to: u32 = 0
    /// How many letters could not be drawn, because the sheet is full or the font is broken there, and why the last one. They leave a gap.
    pub failed: u64 = 0
    pub trouble: Option<FontError> = .None
}
```

An empty sheet of `w` by `h` dots. 1024 by 1024 holds some ten styles of English. `dense` is how many dots of the screen one unit of the page has, such as 2.0 for a page of 640 by 360 in a window of 1280 by 720: letters are drawn that much larger, so that they stay sharp.

```blood
pub fn Text.new(w: u32, h: u32, dense: f32 = 1.0) -> Text
```

For a game with one sheet for everything: the letters will lie at `x`, `y` of a sheet of `w` by `h`. Before the first letter. Then `copy_into`.

```blood
pub fn Text.part_of(mut t: Text, x: u32, y: u32, w: u32, h: u32)
```

Copies the letters to their place on the larger sheet.

```blood
pub fn Text.copy_into(t: Text, mut sheet: Vec<u32>)
```

Call it after the sheet was given to the card.

```blood
pub fn Text.handed_over(mut t: Text)
```

Takes a font in and gives its number, for `style`.

```blood
pub fn Text.add(mut t: Text, move font: Font) -> u64
```

A font for letters that others do not have, after those named before. For all styles, also those that are there already.

```blood
pub fn Text.fallback(mut t: Text, font: u64)
```

A font in a size, from 4 to 512. With `rim` every letter gets a border that wide outside. `rim_tint` is multiplied by the tint of the text, so a dark rim stays dark in any colour. Text can also be written in another size than its style's, but is a little softer then.

```blood
pub fn Text.style(mut t: Text, font: u64, size: f32, rim: f32 = 0.0, rim_tint: u32 = 0xff000000u32) -> TextStyle
```

Throws all letters out, for a sheet that is full, and lets them be drawn again when they are needed. With another `dense`, in that size.

```blood
pub fn Text.forget(mut t: Text, dense: f32 = 0.0)
```

Lets the sheet become larger when it is full, up to `most` dots each way. `w`, `h` and `dots` are others then, and pictures written before have to be asked for again.

```blood
pub fn Text.grows(mut t: Text, most: u32 = 4096)
```

Draws letters before they are needed. Fails when one of them cannot be drawn. A letter that the font does not have is an empty box and no failure.

```blood
pub fn Text.prepare(mut t: Text, style: TextStyle, letters: str) fails { FontError }
```

Whether the font of a style has a letter.

```blood
pub fn Text.has(t: Text, style: TextStyle, code: u32) -> bool
```

In [`games/text.blood`](../../games/text.blood).
