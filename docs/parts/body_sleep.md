# body_sleep

Bodies in 2D that came to rest and sleep until something comes to them, which costs nearly nothing. Only those with `sleeps`, as `Body.loose` gives them.


Wakes a sleeping body and everything it fell asleep with. Needed only after moving it, or what it leans on, by hand.

```blood
pub fn Bodies.wake(mut w: Bodies, e: Entity)
```

A sudden push, in weight times dots a second, at a place on the page. Beside its middle it also turns the body, when that `tips`.

```blood
pub fn Bodies.push(mut w: Bodies, e: Entity, px: f32, py: f32, x: f32, y: f32)
```

In [`games/body_sleep.blood`](../../games/body_sleep.blood).
