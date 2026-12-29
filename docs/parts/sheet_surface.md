# sheet_surface

Surfaces: pictures for things in 3D. They repeat as often as wanted, have smaller steps for far away so that they do not flicker, and stay
sharp when looked at from the side. Sheets for 2D are not touched by this.

    let brick = g.surface("brick.jpg")
    let wall = g.model(games.Mesh.box(4.0, 2.0, 0.2).tiled(4.0, 2.0), .Some(brick))


What comes behind the edge of a picture: the picture again, its last dots, or the picture mirrored.

```blood
pub enum Edge { Again, Stay, Mirror }
```

How a surface goes on. Without `soft`, its dots stay hard when they are seen from near, for pixel art.

```blood
pub struct Wrap { pub across: Edge = .Again, pub down: Edge = .Again, pub soft: bool = true }
```

A PNG or JPEG file as a surface. What is missing is shown in pink.

```blood
pub fn Game.surface(mut g: Game, name: str, wrap: Wrap = Wrap {}) -> Sheet needs { Machine }
```

An image as a surface. One that is larger than the card can take is made smaller.

```blood
pub fn Painter.add_surface(mut p: Painter, image: Image, wrap: Wrap = Wrap {}) -> Sheet needs { Card, std.Unsafe }
```

In [`games/sheet_surface.blood`](../../games/sheet_surface.blood).
