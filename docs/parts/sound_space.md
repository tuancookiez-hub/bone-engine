# sound_space

Sounds that come from a place: quieter with distance, left and right, duller behind a wall, and with another pitch while they come nearer or go away.

    g.listen(eye)                                                     // 3D: once for each picture, or never when the game looks through `g.space.eye`
    let motor = g.play_at(engine, games.v3(4.0, 0.0, -2.0), again: true, near: 2.0, far: 60.0)
    g.move_sound(motor, car.place)                                    // as often as it moves
    g.wall_sound(motor, 0.8)                                          // 0: nothing between, 1: behind a thick wall

    g.listen_page(camera)                                             // 2D: the middle of what the camera shows, or of the page when this is never called
    let _ = g.play_there(hit, x, y)

`near` and `far` are metres in 3D and on a page: up to `near` a sound is as loud as it is, twice as far away half as loud, and beyond `far` it is not heard.
A page has 200 units to the metre; `Hearer.metre` changes that. The pitch of things that move is changed only after `ear.doppler = 1.0` (`g.ear`).


Who listens: a place, and which ways are right and ahead.

```blood
pub struct Hearer {
    pub place: V3 = V3 {}
    pub right: V3 = V3 { x: 1.0 }
    pub ahead: V3 = V3 { z: -1.0 }
    /// So many units of the game are one metre.
    pub metre: f32 = 1.0
    /// How much the pitch changes with speed. 1 is as in the world, 0 not at all.
    pub doppler: f32 = 0.0
    /// For headphones: `games/sound_ears.blood`.
    pub ears: bool = false
    /// Straight up, for that.
    pub up: V3 = V3 { y: 1.0 }
}
```

```blood
pub fn Hearer.eye(e: Eye) -> Hearer
```

Two metres in front of the page, so that what passes the middle does not jump from left to right.

```blood
pub fn Hearer.page(c: Camera) -> Hearer
```

In [`games/sound_space.blood`](../../games/sound_space.blood).
