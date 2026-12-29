# sprite_sheet

Sheets: images on the card that pictures are cut from. A game may have several. Each picture belongs to the one named last with `Game.on`.

    let gems = g.painter.add_sheet(dots, 512, 512)
    let font = g.painter.add_sheet(letters, 1024, 1024)
    while g.next() {
        g.on(gems)
        g.pictures.push(...)
        g.on(font)
        g.pictures.push(...)
        g.show()
    }

Pictures are drawn in the order given. The card is told to draw once for each change of sheet, so what often takes turns belongs on one sheet.


Dots are red in the lowest byte, then green, blue and how solid, colours multiplied by how solid they are.

```blood
pub struct Sheet { pub n: u32, pub w: u32, pub h: u32 }
```

The first sheet, for games with only one: every picture belongs to it as long as no other is named. Giving it again replaces it.

```blood
pub fn Painter.sheet(mut p: Painter, dots: [u32], w: u32, h: u32) needs { Card, std.Unsafe }
```

One more sheet, also while the game runs. Without `soft`, dots keep their hard edges when they are shown larger, for pixel art.

```blood
pub fn Painter.add_sheet(mut p: Painter, dots: [u32], w: u32, h: u32, soft: bool = true) -> Sheet needs { Card, std.Unsafe }
```

New dots for a part of a sheet: `w` by `h` of them, their left upper corner at `x`, `y`. Pictures shown from the next `Game.show` on have them.

```blood
pub fn Painter.change_sheet(mut p: Painter, sheet: Sheet, x: u32, y: u32, w: u32, h: u32, dots: [u32])
```

Gives the memory of a sheet back. Pictures that still name it are left out. Waits for the card, so better between two levels than in a fight.

```blood
pub fn Painter.drop_sheet(mut p: Painter, sheet: Sheet) needs { Card }
```

In [`games/sprite_sheet.blood`](../../games/sprite_sheet.blood).
