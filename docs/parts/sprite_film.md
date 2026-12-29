# sprite_film

Moving pictures: which of a row of frames is shown now. Only numbers, so it can be a part of an entity.

    const WALK: games.Film = games.Film { first: 8, count: 6, speed: 12.0 }

    hero.film.play(if moving { WALK } else { STAND })
    hero.film.live(g.step)
    g.draw(sheet.cell(hero.film.frame(), 16u32, 16u32).at(hero.x, hero.y))


```blood
pub struct Film {
    /// The number of the first frame, and how many follow each other.
    pub first: u32
    pub count: u32
    /// Frames a second.
    pub speed: f32
    /// Otherwise it stops at the last frame.
    pub loops: bool = true
    /// Seconds since it began.
    pub time: f32 = 0.0
}
```

```blood
pub fn Film.live(mut f: Film, step: f32)
```

The number of the frame to show now.

```blood
pub fn Film.frame(f: Film) -> u64
```

Whether a film that does not loop has shown all its frames.

```blood
pub fn Film.over(f: Film) -> bool
```

Begins another film. When it is this one already, it goes on.

```blood
pub fn Film.play(mut f: Film, other: Film)
```

In [`games/sprite_film.blood`](../../games/sprite_film.blood).
