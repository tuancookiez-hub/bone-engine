# step_back

Going back to an earlier moment of the physics: for games that turn back time, and for playing together, where the others' news come late.

    let then = hulls.keep()                                          // all bodies, joints, cars and walkers, and how they press on each other
    hulls.step(clock.size)
    hulls.put_back(then)                                             // exactly as it was; the same steps give the same result again

`bodies.keep()` does the same in 2D. Shapes that were added in between stay. One moment of a thousand bodies takes about half a megabyte.


```blood
pub struct HullsThen {}
```

```blood
pub struct BodiesThen {}
```

```blood
pub fn Hulls.keep(w: Hulls) -> HullsThen
```

```blood
pub fn Hulls.put_back(mut w: Hulls, t: HullsThen)
```

```blood
pub fn Bodies.keep(w: Bodies) -> BodiesThen
```

```blood
pub fn Bodies.put_back(mut w: Bodies, t: BodiesThen)
```

In [`games/step_back.blood`](../../games/step_back.blood).
