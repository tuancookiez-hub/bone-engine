# dice

Chance and noise. The same seed always gives the same row, so a world can be made again from one number.

    let dice = games.Dice.new(7)
    let speed = dice.between(80.0, 120.0)
    if dice.chance(0.2) { drop_a_gem() }
    let card = dice.pick(deck.len())
    dice.mix(mut deck)

    let high = games.noise(x * 0.02, z * 0.02) * 6.0f32                 // soft hills, from about -1 to 1
    let rock = games.noise_rich(x * 0.02, 0.0, z * 0.02, 5)              // with ever finer parts on top


```blood
pub struct Dice {}
```

```blood
pub fn Dice.new(seed: u64) -> Dice
```

Another row in every run of the game.

```blood
pub fn Dice.any() -> Dice needs { Os }
```

A number from `low` up to, but not, `high`.

```blood
pub fn Dice.between(mut d: Dice, low: f32, high: f32) -> f32
```

A whole number, both ends included, as with real dice: `whole(1, 6)`.

```blood
pub fn Dice.whole(mut d: Dice, low: i64, high: i64) -> i64
```

True so often: 0.2 is one time in five.

```blood
pub fn Dice.chance(mut d: Dice, share: f32) -> bool
```

One of `count`, from 0 on. 0 when there is none.

```blood
pub fn Dice.pick(mut d: Dice, count: u64) -> u64
```

One of several that are not equally likely: `[70.0, 25.0, 5.0]` gives 0 most of the time.

```blood
pub fn Dice.weighed(mut d: Dice, weights: [f32]) -> u64
```

Around a middle, near it more often than far away.

```blood
pub fn Dice.around(mut d: Dice, middle: f32, wide: f32) -> f32
```

Brings a list into another order.

```blood
pub fn Dice.mix<T: ?Discard>(mut d: Dice, mut list: [T])
```

A direction on the page, of length 1.

```blood
pub fn Dice.way(mut d: Dice) -> (f32, f32)
```

A place in a circle, everywhere equally likely.

```blood
pub fn Dice.in_circle(mut d: Dice, radius: f32) -> (f32, f32)
```

A direction in 3D, of length 1, and a place in a ball or a box.

```blood
pub fn Dice.way3(mut d: Dice) -> V3
```

```blood
pub fn Dice.in_ball(mut d: Dice, radius: f32) -> V3
```

```blood
pub fn Dice.in_box(mut d: Dice, size: V3) -> V3
```

Soft noise at a place, from about -1 to 1: near places have nearly the same number. One unit is about one hill.

```blood
pub fn noise(x: f32, y: f32, z: f32 = 0.0, seed: u32 = 0) -> f32
```

Several layers, each twice as fine and `rough` as strong as the one before: clouds, mountains, rust.

```blood
pub fn noise_rich(x: f32, y: f32, z: f32 = 0.0, layers: u32 = 4, rough: f32 = 0.5, seed: u32 = 0) -> f32
```

Cells as of a honeycomb or cracked mud: how far it is to the nearest of many scattered points, 0 at one, and which one, as a number.

```blood
pub fn noise_cells(x: f32, y: f32, seed: u32 = 0) -> (f32, u32)
```

In [`games/dice.blood`](../../games/dice.blood).
