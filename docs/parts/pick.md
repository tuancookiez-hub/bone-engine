# pick

What lies under the mouse or finger, in 2D and 3D. Name things while you draw them, and ask afterwards:

    let pick = games.Pick.new()
    while g.next() {
        pick.begin(g)
        for i in 0..trees.len() { g.solid(tree, trees[i]); pick.solid(g, i, tree, trees[i]) }
        pick.figure(g, 900, fox, place, spin, size)
        pick.sprite(1000, card)                                  // what is named later lies on top; 2D lies before 3D
        if pick.over is .Some(n) { ... }                         // show that it can be clicked
        if pick.pressed(g) is .Some(n) { ... }                   // clicked: down and up on the same thing
        g.show()
    }

3D things are met by the box around them, turned with them.


```blood
pub struct Pick {
    /// The nearest thing under the mouse, and how far it is in metres.
    pub over: Option<u64> = .None
    pub far: f32 = 1.0e30
    /// The one that the finger went down on, until it is let go.
    pub held: Option<u64> = .None
}
```

```blood
pub fn Pick.new() -> Pick
```

Before the first thing of a picture. After `g.look`, places in 2D are those of the world.

```blood
pub fn Pick.begin(mut p: Pick, g: Game)
```

After another `g.look`, when things of both are asked for.

```blood
pub fn Pick.again(mut p: Pick, g: Game)
```

Something of your own: how far away it was met, or nothing.

```blood
pub fn Pick.met(mut p: Pick, name: u64, far: Option<f32>)
```

```blood
pub fn Pick.solid(mut p: Pick, g: Game, name: u64, model: Model, thing: Solid)
```

```blood
pub fn Pick.figure(mut p: Pick, g: Game, name: u64, figure: Figure, place: V3, spin: Spin = Spin
```

```blood
pub fn Pick.sprite(mut p: Pick, name: u64, s: Sprite)
```

A circle, a box, or any other `games.Shape`.

```blood
pub fn Pick.shape(mut p: Pick, name: u64, s: Shape)
```

The thing that was clicked, in the picture in which the mouse is let go. Once, after the last thing.

```blood
pub fn Pick.pressed(mut p: Pick, g: Game) -> Option<u64>
```

In [`games/pick.blood`](../../games/pick.blood).
