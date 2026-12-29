# board

Words and pictures that stand in the 3D world and always face the camera: names over heads, signs, trees far away. What stands before them hides them.

    g.write3("Ada", hero.place.plus(games.v3(0.0, 2.2, 0.0)), 0.3)            // letters of 0.3 metres
    g.picture3(tree, games.v3(4.0, 1.5, 0.0), 3.0)                            // 3 metres high, its middle there
    g.bar3(foe.place.plus(games.v3(0.0, 2.0, 0.0)), 1.0, 0.1, foe.life)       // how much is left, from 0 to 1

    let trail = games.Trail3.new(0.6, 0.15)                                   // for 0.6 seconds, 0.15 metres wide
    trail.add(sword_tip, g.step)
    g.trail3(trail, games.tint(1.0, 0.8, 0.4))


A picture `high` metres high, its middle there. `bright`: above 1 it glows.

```blood
pub fn Game.picture3(mut g: Game, cut: Cut, place: V3, high: f32, tint: u32 = WHITE, bright: f32 = 1.0) needs { Card, std.Unsafe }
```

Words with their middle there, `size` as high as a line is, in metres.

```blood
pub fn Game.write3(mut g: Game, words: str, place: V3, size: f32, tint: u32 = WHITE, bright: f32 = 1.4) needs { Machine }
```

A bar that shows a share, for lives and progress.

```blood
pub fn Game.bar3(mut g: Game, place: V3, wide: f32, high: f32, share: f32, tint: u32 = 0xff4ad06a, behind: u32 = 0xc0181414) needs { Card, std.Unsafe }
```

What a moving thing leaves behind for a moment.

```blood
pub struct Trail3 { pub secs: f32, pub width: f32}
```

```blood
pub fn Trail3.new(secs: f32, width: f32) -> Trail3
```

```blood
pub fn Trail3.clear(mut t: Trail3)
```

Where the thing is now, once for each picture.

```blood
pub fn Trail3.add(mut t: Trail3, place: V3, step: f32)
```

Draws it, thinner and paler towards its end.

```blood
pub fn Game.trail3(mut g: Game, t: Trail3, tint: u32, bright: f32 = 1.5) needs { Card, std.Unsafe }
```

In [`games/board.blood`](../../games/board.blood).
