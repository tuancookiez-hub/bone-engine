# image_pack

Many images onto few sheets, so that they are drawn in one go.

    let cuts = g.painter.add_images([hero, foe, tree])
    g.draw(cuts[0].at(100.0, 100.0))

Around each image its edge is repeated once, so that nothing of a neighbour shines in when it is drawn larger or turned.


Where an image lies: on which sheet, and its left upper corner there.

```blood
pub struct PackSpot { pub sheet: u64, pub x: u32, pub y: u32 }
```

Finished sheets, and for each image its spot on them.

```blood
pub struct Packed { pub sheets: Vec<Image>, pub spots: Vec<PackSpot> }
```

Packs in shelves, the highest images first. `most`: how wide and high a sheet may be. An image that is larger than that, edge included, is a mistake.

```blood
pub fn pack(images: [Image], most: u32 = 4096) -> Packed
```

One image as a sheet of its own. `soft` as in `add_sheet`.

```blood
pub fn Painter.add_image(mut p: Painter, image: Image, soft: bool = true) -> Sheet needs { Card, std.Unsafe }
```

Many images on as few sheets as possible, and where each of them is now, in the same order.

```blood
pub fn Painter.add_images(mut p: Painter, images: [Image], soft: bool = true) -> Vec<Cut> needs { Card, std.Unsafe }
```

In [`games/image_pack.blood`](../../games/image_pack.blood).
