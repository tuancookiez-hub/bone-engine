# scene_write

Scene files, written. One thing after the other, only what differs from a new one, so that two versions are easy to compare:

    bone scene 2

    world
        back #8c9fb8
        sun 52 40

    box "Crate" in "Floor"
        at 0 0.5 -2
        turn 0 45 0
        colour #b3543a
        body moving
        value "health" 100

Angles are in degrees here, because people read them. A line that begins with `//` is a remark and stays.


```blood
pub fn Scene.text(s: Scene) -> str
```

At most four digits behind the point, and none that say nothing.

```blood
pub fn scene_number(v: f32) -> str
```

```blood
pub fn scene_colour_text(c: u32) -> str
```

In quotes, on one line.

```blood
pub fn scene_quoted(t: str) -> str
```

In [`games/scene_write.blood`](../../games/scene_write.blood).
