# gltf_jpeg

Images from JPEG files, the usual kind and the one that comes in steps (progressive), grey or in colours:

    let image = games.Image.jpeg(file.view_of()) catch { BadFile { why } => ... }

First all numbers of the squares are read, then each square of 8 by 8 becomes dots, then the colours come together.


Why a file cannot be used, in words.

```blood
pub struct BadFile { pub why: str }
```

```blood
pub fn Image.jpeg(b: [u8]) -> Image fails { BadFile }
```

In [`games/gltf_jpeg.blood`](../../games/gltf_jpeg.blood).
