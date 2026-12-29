# scene_png

Writes a picture as a PNG file, not made small: for tools that make pictures.

    std.sys.Fs.write("tiles.png", image.to_png())?


```blood
pub fn Image.to_png(i: Image) -> Vec<u8>
```

In [`games/scene_png.blood`](../../games/scene_png.blood).
