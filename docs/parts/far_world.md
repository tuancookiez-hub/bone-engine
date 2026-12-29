# far_world

Worlds many kilometres wide. The numbers of 3D are exact to a millimetre only within a few kilometres of the middle; farther out, things begin to shake. So the middle moves along with the player.

    let world = games.FarWorld.new()
    let home = games.far(12000500.0, 80.0, -3400000.0)               // a place, exact however far away it is
    while g.next() {
        if world.follow(hero.place) is .Some(by) {                   // now and then, when he is a kilometre away from the middle
            hero.place = hero.place.plus(by)                         // everything that is kept as V3 moves by the same
            hulls.shift(by)
        }
        g.solid(house, games.Solid { place: world.near(home) })      // where that is now
        let exact = world.whole(hero.place)                          // for a save file, or for others in the network
    }

Things of `games/still.blood` lie on the card and do not move: make them anew after such a step, a part of the world at a time.


```blood
pub struct Far { pub x: f64 = 0.0, pub y: f64 = 0.0, pub z: f64 = 0.0 }
```

```blood
pub fn far(x: f64, y: f64, z: f64) -> Far
```

```blood
pub fn Far.plus(a: Far, v: V3) -> Far
```

From `b` to `a`.

```blood
pub fn Far.minus(a: Far, b: Far) -> V3
```

```blood
pub struct FarWorld { pub middle: Far = Far {}, pub reach: f32 = 1000.0 }
```

```blood
pub fn FarWorld.new() -> FarWorld
```

```blood
pub fn FarWorld.near(w: FarWorld, p: Far) -> V3
```

```blood
pub fn FarWorld.whole(w: FarWorld, p: V3) -> Far
```

By how much everything has to move, or none. Always whole metres, so that nothing is lost.

```blood
pub fn FarWorld.follow(mut w: FarWorld, player: V3) -> Option<V3>
```

Moves all bodies, waters and joints that hold on to the world. Speeds stay.

```blood
pub fn Hulls.shift(mut w: Hulls, by: V3)
```

In [`games/far_world.blood`](../../games/far_world.blood).
