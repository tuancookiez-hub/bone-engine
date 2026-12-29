# skin_travel

The way that lies in an animation itself, and animations of one figure on another.

    let hips = g.bone(man, "Hips")
    m.hold(hips)                                                     // he no longer runs away from his place by himself
    m.step(g.step)
    let way = g.travel(man, m, hips, spin, size)                     // so far the animation went in this step
    place = place.plus(way)                                          // or hand it to a walking character as his speed: way.times(1.0 / g.step)

    g.borrow_motions(knight, man)                                    // all animations of `man`, for the knight too
    let run = g.motion(knight, "Run")

Borrowing goes by the names of the bones: capitals, low lines and beginnings such as `mixamorig:` do not matter, and other names are given in pairs, `[("Hips", "pelvis")]`, first that of the one who lends.
The bones of both must have their own axes the same way, as with figures from the same tool. How far the hips move is fitted to the size of the other one.


From now on this bone, usually the hips, stays above its place, and only `travel` tells where it went. Up and down it still moves.

```blood
pub fn Mover.hold(mut m: Mover, hook: Hook)
```

How far the held bone went in the last `step`, turned and stretched as the figure stands.

```blood
pub fn Game.travel(g: Game, figure: Figure, m: Mover, hook: Hook, spin: Spin = Spin
```

Gives a figure all animations of another one. Gives back how many bones have a partner: 0 means that no name was the same.

```blood
pub fn Game.borrow_motions(mut g: Game, to: Figure, from: Figure, names: [(str, str)] = []) -> u64
```

In [`games/skin_travel.blood`](../../games/skin_travel.blood).
