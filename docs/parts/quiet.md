# quiet

A program without a window: a server for playing together, or a long calculation. The rest of the engine works in it, except what draws, sounds or hears keys.

    provide { std.sys.Host, std.tasks.PoolTasks, std.Unsafe } { provide { games.Os } {
        let net = games.Net.host(7777u32)
        let quiet = games.Quiet.new(60)                              // steps a second
        while quiet.next() {
            net.step(quiet.time)
            while net.next() is .Some(news) { ... }
            world.step(quiet.step)
            net.send(quiet.time)
        }
    } }

`quiet.done = true` ends it. When a step takes too long, it does not try to catch up.


```blood
pub struct Quiet { pub step: f32, pub time: f64 = 0.0, pub done: bool = false}
```

```blood
pub fn Quiet.new(each_second: u64) -> Quiet needs { Os }
```

```blood
pub fn Quiet.next(mut q: Quiet) -> bool needs { Os }
```

In [`games/quiet.blood`](../../games/quiet.blood).
