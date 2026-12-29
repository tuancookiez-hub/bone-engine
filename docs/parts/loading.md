# loading

Loads pictures, surfaces, models and sounds beside the game, so that nothing stands still meanwhile.

    let load = games.Loading.new()
    let tree = load.model("tree.glb")                        // only numbers, to ask with later
    let hero = load.image("hero.png")
    let song = load.sound("song.ogg")
    while g.next() {
        if !load.next(mut g) { g.show_loading(load); g.show(); continue }
        g.show_model(load.figure(tree), games.v3(0.0, 0.0, 0.0))
        g.draw(load.cut(hero).at(100.0, 100.0))
        g.show()
    }

Reading and unpacking happen on up to three cores of their own. Only bringing it to the card happens in `next`, which spends about four milliseconds on that and leaves the rest for the
next picture. One very large picture or model may still take longer than that at once.

More can be asked for at any time, so a large world loads what lies ahead: `if load.there(rock) { g.show_model(load.figure(rock), place) }`. What is missing or broken becomes pink or silent, as
with `g.image`, and the reason is written out.


```blood
pub struct Loading {
}
```

```blood
pub fn Loading.new() -> Loading
```

```blood
pub fn Loading.image(mut l: Loading, name: str, soft: bool = true) -> u64
```

```blood
pub fn Loading.surface(mut l: Loading, name: str, wrap: Wrap = Wrap
```

```blood
pub fn Loading.model(mut l: Loading, name: str) -> u64
```

```blood
pub fn Loading.sound(mut l: Loading, name: str) -> u64
```

How much is there, from 0 to 1.

```blood
pub fn Loading.share(l: Loading) -> f32
```

```blood
pub fn Loading.all(l: Loading) -> bool
```

```blood
pub fn Loading.there(l: Loading, n: u64) -> bool
```

What was loaded. Asking before it is there, or for another kind, is a mistake in the game.

```blood
pub fn Loading.cut(l: Loading, n: u64) -> Cut
```

```blood
pub fn Loading.sheet(l: Loading, n: u64) -> Sheet
```

```blood
pub fn Loading.figure(l: Loading, n: u64) -> Figure
```

```blood
pub fn Loading.heard(l: Loading, n: u64) -> u32
```

Once for each picture. True when everything is there.

```blood
pub fn Loading.next(mut l: Loading, mut g: Game) -> bool needs { Machine }
```

```blood
pub fn load_on_windows(box: u64) -> u32
```

```blood
pub fn load_on_linux(box: u64) -> u64
```

```blood
pub fn load_on_apple(box: u64) -> u64
```

A plain page while it loads: some words and a bar. Draw your own with `load.share()` when you like.

```blood
pub fn Game.show_loading(mut g: Game, l: Loading, words: str = "Loading") needs { Machine }
```

In [`games/loading.blood`](../../games/loading.blood).
