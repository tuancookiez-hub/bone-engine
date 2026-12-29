# scene_sound

Sounds that stand in a scene. Those that `works` begin with the first picture; `music` is heard everywhere, all others from where they stand.

    level.things[engine].works = true                // begins, and ends when it is false again
    g.sound_of(mut level, ding)                      // once more, from its beginning
    g.hush(mut level)                                // all of them end


Plays a sound of the scene from its beginning.

```blood
pub fn Game.sound_of(mut g: Game, mut l: Level, i: u64) needs { Machine }
```

All sounds of the scene end.

```blood
pub fn Game.hush(mut g: Game, mut l: Level)
```

In [`games/scene_sound.blood`](../../games/scene_sound.blood).
