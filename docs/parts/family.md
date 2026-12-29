# family

Things that hang on other things: a sword in a hand, wheels on a car. A child's place is told from its parent and follows when the parent moves, turns or grows.

    let family = games.Family.new()
    family.put(tank, games.Spot { x: 300.0, y: 200.0 })
    family.put(tower, games.Spot { y: -10.0 })
    let ok = family.tie(tower, tank)                // false when that would make a circle

    if family.spot(tank) is .Some(at) { family.put(tank, games.Spot { turn: at.turn + 0.02, ..at }) }
    family.follow(all)                              // once for each picture, when everything has moved
    if family.seen(tower) is .Some(s) { draw(s.x, s.y, s.turn, s.size) }

`family.remove(mut all, tank)` ends a thing with everything that hangs on it. When only the parent was ended with `all.remove`, its children stay where they were
last seen and are free.


Where a thing is, how far it is turned to the right in radians, and how large it is. `y` goes down.

```blood
pub struct Spot { pub x: f32 = 0.0, pub y: f32 = 0.0, pub turn: f32 = 0.0, pub size: f32 = 1.0 }
```

Where a place told from `parent` lies on the page.

```blood
pub fn Spot.on(s: Spot, parent: Spot) -> Spot
```

The other way: a place on the page as told from `parent`. A parent of no size keeps the distance as it is.

```blood
pub fn Spot.told_from(s: Spot, parent: Spot) -> Spot
```

```blood
pub struct Family {
}
```

```blood
pub fn Family.new() -> Family
```

```blood
pub fn Family.len(f: Family) -> u64
```

Places a thing: on the page, or from its parent when it has one.

```blood
pub fn Family.put(mut f: Family, e: Entity, spot: Spot)
```

The place it was given, from its parent when it has one.

```blood
pub fn Family.spot(f: Family, e: Entity) -> Option<Spot>
```

Where it is on the page, as of the last `follow`.

```blood
pub fn Family.seen(f: Family, e: Entity) -> Option<Spot>
```

```blood
pub fn Family.parent(f: Family, e: Entity) -> Option<Entity>
```

Where it is on the page right now, going up through all its parents.

```blood
pub fn Family.find(f: Family, e: Entity) -> Option<Spot>
```

Whether `e` hangs on `above`, directly or through others.

```blood
pub fn Family.under(f: Family, e: Entity, above: Entity) -> bool
```

Hangs `child` on `parent`; from now on the child's place counts from there. With `stay` it is worked out so that the child does not move on the page. False, and nothing changes, when one of them has no place yet or the parent already hangs on the child.

```blood
pub fn Family.tie(mut f: Family, child: Entity, parent: Entity, stay: bool = false) -> bool
```

Frees a child. It stays where it is on the page.

```blood
pub fn Family.untie(mut f: Family, child: Entity)
```

Works out where everything is, and forgets what is gone. Children come after their parents, however they were made.

```blood
pub fn Family.follow(mut f: Family, all: Entities)
```

Ends an entity and everything that hangs on it. How many. It looks at all of them once, so end many at once by tying them to one.

```blood
pub fn Family.remove(mut f: Family, mut all: Entities, e: Entity) -> u64
```

In [`games/family.blood`](../../games/family.blood).
