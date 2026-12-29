# hull_ask

Questions to the bodies in 3D: what does a ray hit first, how far can a shape go, who is inside one.

    if hulls.ray(gun, ahead.times(100.0)) is .Some(hit) { hulls.push(hit.who, ahead.times(50.0), hit.place) }
    if hulls.cast(games.Hull.ball(from, 0.3), way) is .Some(hit) { ... }                      // a thick ray: any form, also turned ones
    near.clear()
    hulls.inside(games.Hull.ball(place, 5.0), mut near)                                       // everybody near the explosion

They look where the bodies were sorted at the last `step`. Bodies that were added or carried far away since then are found after the next one.


```blood
pub struct HullSeen {
    pub who: Entity
    /// How much of the way is done, from 0 to 1.
    pub part: f32
    pub place: V3
    /// Where the surface looks there.
    pub way: V3
}
```

The first body on the way, among those whose `layer` has a bit of `meets`. `skip`: who shoots does not hit himself. Hollow ones stop no ray.

```blood
pub fn Hulls.ray(w: Hulls, from: V3, way: V3, meets: u32 = 0xffffffff, skip: Entity = NOBODY) -> Option<HullSeen>
```

How far a shape can go before it touches something. It does not turn on its way. What it lies in from the start does not hold it.

```blood
pub fn Hulls.cast(w: Hulls, what: Hull, way: V3, meets: u32 = 0xffffffff, skip: Entity = NOBODY) -> Option<HullSeen>
```

Everybody who touches a shape, added to `out`.

```blood
pub fn Hulls.inside(w: Hulls, what: Hull, mut out: Vec<Entity>, meets: u32 = 0xffffffff)
```

In [`games/hull_ask.blood`](../../games/hull_ask.blood).
