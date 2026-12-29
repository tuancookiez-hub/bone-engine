# entities

Things and what they have, in the manner of Bevy: an `Entity` is only a number, and everything it has lies in `Parts`, one for each kind.
The world of a game is a struct of its own, so that the compiler knows every kind:

    struct World { all: games.Entities = games.Entities.new(), places: games.Parts<Place> = games.Parts.new(), speeds: games.Parts<Speed> = games.Parts.new() }

    let e = w.all.spawn()
    w.places.put(e, Place { x: 0.0, y: 0.0 })

A system is a function. It goes through the rarest kind and asks the others:

    fn walk(mut places: games.Parts<Place>, speeds: games.Parts<Speed>, step: f32) {
        for i in 0..speeds.len() {
            if places.find(speeds.owners[i]) is .Some(k) { places.items[k].x += speeds.items[i].x * step }
        }
    }

Where thousands have the same kinds, line them up first. Then the same index is the same entity in each, as in plain lists:

    let n = games.line_up(mut w.places, mut w.speeds)
    for i in 0..n { w.places.items[i].x += w.speeds.items[i].x * step }


`n` is used again after its owner is gone; `life` tells the old one from the new one.

```blood
pub struct Entity { pub n: u32, pub life: u32 }
```

```blood
pub struct Entities {
    pub count: u64
}
```

```blood
pub fn Entities.new() -> Entities
```

```blood
pub fn Entities.spawn(mut a: Entities) -> Entity
```

```blood
pub fn Entities.alive(a: Entities, e: Entity) -> bool
```

Ends an entity. What it had goes with the next `Parts.sweep`. False when it was gone already.

```blood
pub fn Entities.remove(mut a: Entities, e: Entity) -> bool
```

Everything of one kind, without gaps, so that going through all of it is as quick as memory allows. `owners[i]` has `items[i]`.

```blood
pub struct Parts<T: std.Copy> {
    pub items: Vec<T>
    pub owners: Vec<Entity>
}
```

```blood
pub fn Parts.new<T: std.Copy>() -> Parts<T>
```

```blood
pub fn Parts.len<T: std.Copy>(p: Parts<T>) -> u64
```

Where in `items` the part of an entity lies.

```blood
pub fn Parts.find<T: std.Copy>(p: Parts<T>, e: Entity) -> Option<u64>
```

```blood
pub fn Parts.has<T: std.Copy>(p: Parts<T>, e: Entity) -> bool
```

```blood
pub fn Parts.get<T: std.Copy>(p: Parts<T>, e: Entity) -> Option<T>
```

Gives an entity a part, or another one in place of the one it has.

```blood
pub fn Parts.put<T: std.Copy>(mut p: Parts<T>, e: Entity, item: T)
```

Takes a part away. False when there was none.

```blood
pub fn Parts.take<T: std.Copy>(mut p: Parts<T>, e: Entity) -> bool
```

Forgets the parts of all entities that are gone. Once for each picture is enough. It costs as much as went, not as much as there is.

```blood
pub fn Parts.sweep<T: std.Copy>(mut p: Parts<T>, all: Entities)
```

Brings two kinds into the same order. In the first N of both, N being what it gives back, the same index is the same entity, and these are all that have both. It holds until something is swept, taken or lined up with another kind; new ones come behind. Nearly free when little changed.

```blood
pub fn line_up<A: std.Copy, B: std.Copy>(mut a: Parts<A>, mut b: Parts<B>) -> u64
```

The same for three kinds.

```blood
pub fn line_up3<A: std.Copy, B: std.Copy, C: std.Copy>(mut a: Parts<A>, mut b: Parts<B>, mut c: Parts<C>) -> u64
```

In [`games/entities.blood`](../../games/entities.blood).
