# scene_level

A scene that is shown: `Scene` with its models, pictures and maps on the card.

    let level = g.scene("level1.scene")
    while g.next() {
        if level.find("Door") is .Some(door) { level.things[door].turn.y += 90.0f32 * g.step }
        level.play(g.step)                      // its bodies fall and push each other: games/scene_play.blood
        g.show_scene(mut level)
        g.write("Hello", 40.0, 40.0)
        g.show()
    }

`level.load(mut g, "level2.scene")` goes on to another one and keeps what is on the card already. A broken file is written out with its line, stands in
`level.trouble`, and gives an empty level.

Things of a scene inside a scene have the names of both: `level.find("Tree 2/Leaves")`.


```blood
pub struct Level {
    pub things: Vec<SceneThing> = []
    pub world: SceneWorld = SceneWorld {}
    /// Why the file could not be used, or "".
    pub trouble: str = ""
    /// Where files lie. Empty: as for `g.image`.
    pub folder: str = ""
    /// Where each thing stands, as of the last `follow` or `show_scene`.
    pub places: Vec<ScenePlace> = []
    /// For each thing, which one of the scene's own it came from: for all things of an inner scene the thing that brought it in.
    pub from: Vec<u64> = []
    /// Asks for `show_scene` without a camera of the scene: the camera of the game stays.
    pub own_eye: bool = false
    /// The world of the scene is not given to `g.space`: the game has a sky and colours of its own.
    pub own_air: bool = false
    /// Its sounds are not heard.
    pub silent: bool = false
    /// For tools: what only stops things is shown as glass.
    pub sketch: bool = false
}
```

```blood
pub fn Level.new(folder: str = "") -> Level
```

Loads a scene file, from where `g.image` finds its files.

```blood
pub fn Game.scene(mut g: Game, name: str) -> Level needs { Machine }
```

Another scene in place of this one. False when the file is missing or broken.

```blood
pub fn Level.load(mut l: Level, mut g: Game, name: str) -> bool needs { Machine }
```

A scene from its file, or why not.

```blood
pub fn scene_file(folder: str, name: str) -> Result<Scene, str> needs { Machine }
```

Shows `s` from now on, from its beginning. Models and pictures that are there already are used again.

```blood
pub fn Level.take(mut l: Level, mut g: Game, s: Scene) needs { Machine }
```

The same after small changes: animations and particles go on where they are. For tools.

```blood
pub fn Level.again(mut l: Level, mut g: Game, s: Scene) needs { Machine }
```

Forgets a picture, a model or an inner scene, so that a file that was changed is read again. The card keeps the old one until the end.

```blood
pub fn Level.forget(mut l: Level, file: str)
```

Reads the scenes inside this one anew with the next `take`.

```blood
pub fn Level.forget_scenes(mut l: Level)
```

```blood
pub fn Level.find(l: Level, name: str) -> Option<u64>
```

Works out where everything stands. `show_scene` does it too.

```blood
pub fn Level.follow(mut l: Level)
```

Whether a thing is seen: neither it nor what it hangs on is hidden.

```blood
pub fn Level.seen(l: Level, i: u64) -> bool
```

How large a flat thing is before its zoom: that of its file when it has none of its own.

```blood
pub fn Level.flat_size(l: Level, i: u64) -> (f32, f32)
```

The mesh of a thing, for rays.

```blood
pub fn Level.mesh(l: Level, i: u64) -> Option<Mesh>
```

How far along `way` a line first meets a thing.

```blood
pub fn Level.hit(l: Level, i: u64, from: V3, way: V3) -> Option<f32>
```

How large a solid thing is in the world.

```blood
pub fn Level.solid_size(l: Level, i: u64) -> V3
```

The camera behind the walker that leads, otherwise the first camera that is seen, in 3D.

```blood
pub fn Level.eye(l: Level) -> Option<Eye>
```

```blood
pub fn Level.eye_of(l: Level, i: u64) -> Eye
```

The first camera in 2D, or one that shows the page of the scene.

```blood
pub fn Level.camera(l: Level, wide: f32, high: f32) -> Camera
```

Shows all of it, through its own cameras.

```blood
pub fn Game.show_scene(mut g: Game, mut l: Level) needs { Machine }
```

Light, air and all things in 3D, seen by `g.space.eye`.

```blood
pub fn Game.show_solids(mut g: Game, mut l: Level)
```

In [`games/scene_level.blood`](../../games/scene_level.blood).
