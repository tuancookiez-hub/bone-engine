# screens

Several cameras: split screen, mirrors, and screens inside the game.

    // Two to four players, each with a view of his own. Before anything else is drawn on the page.
    let parts = g.split([games.Eye.at(...), games.Eye.at(...)])
    g.write("Player 2", parts[1].x + 20.0f32, parts[1].y + 20.0f32)

    // A picture of the world from elsewhere: a map in the corner, or what a security camera sees.
    let map = g.screen(320u32, 320u32)
    g.see(map, games.Eye.flat(games.v3(0.0, 50.0, 0.0), games.v3(0.0, 0.0, 0.0), 40.0))            // in each picture in which it should be fresh
    g.draw(map.cut().at(1100.0, 180.0))

    // The same on a thing in the world: `inside` keeps its colours right there.
    let tv = g.screen(512u32, 288u32, inside: true)
    let set = g.model_in(plate, games.Paint { sheet: .Some(tv.sheet), lit: false })

    let glass = g.mirror_make(2.0, 1.5)
    g.mirror(glass, games.v3(0.0, 1.5, -4.0), games.v3(0.0, 0.0, 1.0))                              // its middle, and the way it looks

Whatever is shown with `g.solid` and the like is seen by all cameras of this picture. Each further one costs about as much as the picture of the window, because the world is drawn once more, however
small the screen is. Up to six in one picture; what is not asked for costs nothing and keeps its last picture. In a mirror, other mirrors show what they had in the picture before.


How many further cameras one picture can have.

```blood
pub const SCREENS_MOST: u64
```

A picture that the card draws by itself. `sheet` can be used wherever a sheet can.

```blood
pub struct Screen { pub sheet: Sheet, n: u32 }
```

```blood
pub fn Screen.cut(s: Screen) -> Cut
```

```blood
pub struct ScreenHow { pub inside: bool = false }
```

Makes one, in dots.

```blood
pub fn Game.screen(mut g: Game, w: u32, h: u32, how: ScreenHow = ScreenHow {}) -> Screen needs { Card, std.Unsafe }
```

Gives its memory back. Better between two levels, because it waits for the card.

```blood
pub fn Game.screen_end(mut g: Game, s: Screen) needs { Card, std.Unsafe }
```

In this picture, the screen shows the world from there.

```blood
pub fn Game.see(mut g: Game, s: Screen, eye: Eye)
```

Divides the page among one to four cameras: two beside each other, or one above the other when the page is higher than wide; three and four in quarters. The camera `g.space.eye` rests in this picture. Gives back where each part lies on the page. `gap` is the line between them, in units of the page; there `g.back` is seen.

```blood
pub fn Game.split(mut g: Game, eyes: [Eye], gap: f32 = 4.0) -> Vec<Area> needs { Card, std.Unsafe }
```

A flat mirror, or still water.

```blood
pub struct Mirror { pub screen: Screen, pub w: f32, pub h: f32, glass: Model }
```

A mirror of so many metres. `dots`: how fine it is, along its longer side.

```blood
pub fn Game.mirror_make(mut g: Game, w: f32, h: f32, dots: u32 = 1024) -> Mirror needs { Card, std.Unsafe }
```

Shows it, with its middle at `place`, looking along `way`. It stands upright; one that looks straight up or down has its width along x. Say it after `g.space.eye`. A frame around it is up to the game. `tint`: what it makes darker, or colours.

```blood
pub fn Game.mirror(mut g: Game, m: Mirror, place: V3, way: V3, tint: u32 = WHITE)
```

In [`games/screens.blood`](../../games/screens.blood).
