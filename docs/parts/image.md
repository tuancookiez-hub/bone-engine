# image

Images in memory, and how to read them from PNG files. Reading the file itself is up to the game:

    let image = games.Image.png(std.sys.Fs.read("hero.png")?.view_of())?
    let hero = g.painter.add_image(image, false)

All kinds of PNG are read: grey, colours, palettes, 1 to 16 bits, see-through and interlaced. What a file says about gamma and colour profiles is not regarded.


Dots as in a sheet: red in the lowest byte, then green, blue and how solid, colours multiplied by how solid they are. Row by row from the top.

```blood
pub struct Image { pub w: u32, pub h: u32, pub dots: Vec<u32> }
```

```blood
pub enum ImageError {
    /// It does not begin like a PNG file.
    NotPng
    /// Cut off, damaged or against the rules.
    Broken
    /// Wider or higher than 16384.
    TooLarge
}
```

```blood
pub fn Image.empty(w: u32, h: u32) -> Image
```

```blood
pub fn Image.at(i: Image, x: u32, y: u32) -> u32
```

```blood
pub fn Image.set(mut i: Image, x: u32, y: u32, dot: u32)
```

A part of it as an image of its own.

```blood
pub fn Image.part(i: Image, x: u32, y: u32, w: u32, h: u32) -> Image
```

All pictures of a sheet of equal squares, row by row. `gap` between them and `margin` around them, in dots.

```blood
pub fn Image.cells(i: Image, w: u32, h: u32, gap: u32 = 0, margin: u32 = 0) -> Vec<Image>
```

With `multiplied` false, colours stay as they are in the file, for things where how solid they are means nothing.

```blood
pub fn Image.png(b: [u8], multiplied: bool = true) -> Image fails { ImageError }
```

A colour that is not yet multiplied by how solid it is.

```blood
pub fn solid_dot(r: u32, g: u32, b: u32, a: u32) -> u32
```

In [`games/image.blood`](../../games/image.blood).
