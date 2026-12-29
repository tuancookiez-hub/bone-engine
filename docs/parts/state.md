# state

Where the game is: in the menu, playing, paused. Made for `@derive(Copy, Eq)` enums of your own:

    @derive(Copy, Eq) enum Scene { Menu, Play, Pause }

    let scene: games.State<Scene> = games.State.new(.Menu)
    while g.next() {
        scene.turn(g.step)
        if scene.entered(.Play) { w = World.new() }
        if scene.left(.Menu) { menu.clear() }
        if scene.on(.Play) { w.live(g.step); if g.key == ESCAPE { scene.go(.Pause) } }
    }

`go` only asks. The change happens at the next `turn`, so that every system sees the same scene during one picture, and `entered` and `left` hold for
exactly one picture.


```blood
pub struct State<T: std.Copy + std.Eq> {
    pub now: T
    /// The one before. The same as `now` at the start.
    pub before: T
    /// Seconds since it was entered.
    pub time: f32
}
```

```blood
pub fn State.new<T: std.Copy + std.Eq>(first: T) -> State<T>
```

Asks for another scene. Of several wishes during one picture the last one counts. The scene it is in already starts anew.

```blood
pub fn State.go<T: std.Copy + std.Eq>(mut s: State<T>, to: T)
```

Back to the one before, for a pause that can be opened from anywhere. It remembers one step, not a whole path.

```blood
pub fn State.back<T: std.Copy + std.Eq>(mut s: State<T>)
```

Once at the start of each picture. The very first time, the first scene counts as just entered.

```blood
pub fn State.turn<T: std.Copy + std.Eq>(mut s: State<T>, step: f32 = 0.0)
```

```blood
pub fn State.on<T: std.Copy + std.Eq>(s: State<T>, which: T) -> bool
```

```blood
pub fn State.entered<T: std.Copy + std.Eq>(s: State<T>, which: T) -> bool
```

```blood
pub fn State.left<T: std.Copy + std.Eq>(s: State<T>, which: T) -> bool
```

In [`games/state.blood`](../../games/state.blood).
