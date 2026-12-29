# scene_stuff

Particles that stand in a scene: fire, smoke, rain, sparks, snow, mist, a fountain, magic, in 3D and on the page.

    level.things[fire].works = false             // it goes out, and what is there already burns on
    level.things[rain].amount = 2.0              // from the next `take` on
    level.burst(sparks, 60)                      // all at once

`amount`, `grain`, `hurry` and `life` are 1 as usual; a colour other than white tints them. They come out of a box as large as the thing.


The usual box they come out of.

```blood
pub fn SceneStuff.room(s: SceneStuff, flat: bool) -> V3
```

Many at once out of a particle thing, whether it works or not.

```blood
pub fn Level.burst(mut l: Level, i: u64, count: u64)
```

In [`games/scene_stuff.blood`](../../games/scene_stuff.blood).
