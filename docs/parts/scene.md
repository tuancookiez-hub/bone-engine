# scene

Scenes: a list of things with names, places, colours and all the rest, as the editor makes it and a file keeps it. No window and no card is needed here.

    let s = games.Scene.new()
    let floor = s.add(.Box, "Floor")
    s.things[floor].size = games.v3(20.0, 1.0, 20.0)
    let ball = s.add(.Ball, "Ball", .Some(floor))              // hangs on the floor
    let text = s.text()                                       // what stands in the file
    let again = games.Scene.read(text) catch { e => ... "$e" }  // "line 12: ..."

A game loads and shows one with `games/scene_level.blood`:

    let level = g.scene("level1.scene")
    if level.find("Door") is .Some(door) { level.things[door].turn.y += 90.0f32 * g.step }
    g.show_scene(mut level)

The things stand in the order of the tree: a parent first, then all that hangs on it. Names are given once in a scene.


The form of the file. Raise it when files get something that this engine would not understand.

```blood
pub const SCENE_FORM: u32
```

```blood
pub enum SceneKind {
    // In 3D.
    Group, Box, Ball, Floor, Cylinder, Cone, Capsule, Model, Lamp, Camera, Inner, Particles, Sound, Joint, Walker
    // In 2D.
    Group2, Square, Circle, Picture, Words, Tiles, Camera2, Inner2, Particles2, Sound2, Joint2, Walker2
    // From a newer engine: kept, not shown.
    Later
}
```

```blood
pub fn SceneKind.word(k: SceneKind) -> str
```

```blood
pub fn SceneKind.of(word: str) -> Option<SceneKind>
```

Whether it lies on the page and not in the world.

```blood
pub fn SceneKind.flat(k: SceneKind) -> bool
```

Shapes made of triangles. A walker is seen as a capsule until something hangs on it.

```blood
pub fn SceneKind.solid(k: SceneKind) -> bool
```

A colour as in the file, `#rrggbb` or `#rrggbbaa`: red in the lowest byte, then green, blue and how solid, not multiplied by it.

```blood
pub const SCENE_BONE: u32
```

```blood
pub enum SceneSkin { Box, Tight, True }
```

```blood
pub enum SceneBody { None, Still, Moving, Hollow }
```

A value of the game's own.

```blood
pub enum SceneFree { Number(f64), Text(str), Yes(bool) }
```

```blood
pub struct SceneValue { pub name: str, pub value: SceneFree }
```

```blood
pub struct SceneThing {
    pub name: str
    pub kind: SceneKind
    /// The word of a kind that only a newer engine knows.
    pub word: str = ""
    /// What it hangs on. Always stands before it in the list.
    pub parent: Option<u64> = .None
    /// Metres in 3D; dots to the right and down in 2D, where a larger `z` stands in front.
    pub at: V3 = V3 {}
    /// Degrees around x, y and z: first z, then x, then y. In 2D only `z` counts, to the right.
    pub turn: V3 = V3 {}
    /// How large the thing itself is, in metres or dots. For models and scenes how many times larger. What hangs on it does not grow with this, but with `zoom`.
    pub size: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 }
    pub zoom: f32 = 1.0
    pub hidden: bool = false
    /// The editor leaves it alone.
    pub locked: bool = false
    pub colour: u32 = 0xffffffff
    pub rough: f32 = 0.6
    pub metal: f32 = 0.0
    pub glow: f32 = 0.0
    /// A picture around a shape, a model, a scene, or the sheet of a tile map.
    pub file: str = ""
    /// Keep the hard edges of pixel art.
    pub crisp: bool = false
    pub flip_x: bool = false
    pub flip_y: bool = false
    /// Round corners of a square, in dots.
    pub round: f32 = 0.0
    pub words: str = ""
    pub side: TextSide = .Left
    /// Of a lamp.
    pub power: f32 = 20.0
    pub reach: f32 = 12.0
    /// How much a camera sees from top to bottom, in degrees.
    pub wide: f32 = 45.0
    pub body: SceneBody = .None
    /// What of a model others meet: the box around it, a tight skin without dents, or its true shape, which has to stand still.
    pub skin: SceneSkin = .Box
    pub weight: f32 = 1.0
    pub grip: f32 = 0.4
    pub bounce: f32 = 0.0
    /// In 2D: it tips over and rolls. In 3D everything does.
    pub loose: bool = false
    /// It stops things and is not seen in the game.
    pub only_body: bool = false
    // What a surface has besides its picture: `games/scene_paint.blood`.
    pub bumps: str = ""
    pub bump: f32 = 1.0
    /// How rough in green, how much of a metal in blue.
    pub parts: str = ""
    pub glows: str = ""
    pub cover: SceneCover = .Solid
    pub cut: f32 = 0.5
    pub both_sides: bool = false
    pub lit: bool = true
    pub throws: bool = true
    /// How often the pictures repeat.
    pub times: f32 = 1.0
    /// Of water: it is clear where it is less deep than this.
    pub deep: f32 = 0.0
    /// Of a lamp: from one edge of its cone to the other, in degrees. 0: to all sides. It shines down until it is turned.
    pub cone: f32 = 0.0
    pub soft: f32 = 0.3
    pub shadows: bool = false
    /// Which animation of a model plays, how fast, and from which second on. Also `again` below.
    pub motion: str = ""
    pub pace: f32 = 1.0
    pub start: f32 = 0.0
    /// An animation or a sound begins again at its end.
    pub again: bool = true
    /// Of particles, `games/scene_stuff.blood`: what they are, and how many, large, fast and long-lived, each 1 as usual. `size` is where they come out.
    pub stuff: SceneStuff = .Fire
    pub amount: f32 = 1.0
    pub grain: f32 = 1.0
    pub hurry: f32 = 1.0
    pub life: f32 = 1.0
    /// They come out, or a sound begins by itself.
    pub works: bool = true
    /// Of a sound, `games/scene_sound.blood`. `near` and `far` are metres; music is heard everywhere.
    pub volume: f32 = 1.0
    pub pitch: f32 = 1.0
    pub near: f32 = 2.0
    pub far: f32 = 30.0
    pub music: bool = false
    /// Of a joint, `games/scene_joint.blood`: what hangs, and on what. Nothing in `tie_b`: on the world.
    pub joint: SceneJoint = .Hinge
    pub tie_a: str = ""
    pub tie_b: str = ""
    /// How far a hinge turns, in degrees. Both 0: as far as it likes.
    pub low: f32 = 0.0
    pub high: f32 = 0.0
    /// How often a spring swings in a second.
    pub stiff: f32 = 2.0
    /// The motor of a hinge: degrees a second, and how strong.
    pub drive: f32 = 0.0
    pub force: f32 = 0.0
    /// A rope, a rod or a spring is drawn so thick, in metres or dots.
    pub thick: f32 = 0.0
    /// Of a walker, `games/scene_walk.blood`: metres or dots a second, and how far the camera stays behind it. 0: it looks through its own eyes.
    pub walk: f32 = 3.5
    pub run: f32 = 6.5
    pub jump: f32 = 5.5
    pub behind: f32 = 5.0
    /// The camera follows it.
    pub leads: bool = true
    /// Of a tile map: the size of a tile in its picture, columns and rows, one number for each, row by row, and which tiles stop things. `size` is that of a tile on the page.
    pub tile_w: u32 = 16
    pub tile_h: u32 = 16
    pub cols: u64 = 0
    pub rows: u64 = 0
    pub cells: Vec<u32> = []
    pub walls: Vec<u32> = []
    pub values: Vec<SceneValue> = []
    /// Lines of a newer engine and remarks, as they stood.
    pub later: Vec<str> = []
    pub above: Vec<str> = []
}
```

```blood
pub struct Scene {
    pub form: u32 = 1
    pub world: SceneWorld = SceneWorld {}
    pub things: Vec<SceneThing> = []
    pub later: Vec<str> = []
}
```

With a sky, an afternoon and soft haze. A file without these has the plain light it always had.

```blood
pub fn Scene.new() -> Scene
```

A thing as it is when it is new.

```blood
pub fn SceneThing.new(kind: SceneKind, name: str) -> SceneThing
```

```blood
pub fn Scene.find(s: Scene, name: str) -> Option<u64>
```

The name itself when nobody has it, otherwise with a number behind it.

```blood
pub fn Scene.free_name(s: Scene, name: str) -> str
```

The place behind the last thing that hangs on `i`.

```blood
pub fn Scene.end_of(s: Scene, i: u64) -> u64
```

How deep it hangs, 0 for what hangs on nothing.

```blood
pub fn Scene.depth(s: Scene, i: u64) -> u64
```

Whether `i` hangs on `above`, directly or through others.

```blood
pub fn Scene.under(s: Scene, i: u64, above: u64) -> bool
```

Whether it or something it hangs on is hidden.

```blood
pub fn Scene.unseen(s: Scene, i: u64) -> bool
```

A new thing, at the end or as the last one of its parent. Where it stands now.

```blood
pub fn Scene.add(mut s: Scene, kind: SceneKind, name: str, parent: Option<u64> = .None) -> u64
```

Takes `i` out with all that hangs on it. Their parents count from the first of them, which has none.

```blood
pub fn Scene.take(mut s: Scene, i: u64) -> Vec<SceneThing>
```

A copy of `i` with all that hangs on it, as `take` gives it.

```blood
pub fn Scene.twin(s: Scene, i: u64) -> Vec<SceneThing>
```

Puts in what `take` or `twin` gave: before the thing at `before`, otherwise as the last one of `parent`. Names that are taken get a number. Where the first one stands.

```blood
pub fn Scene.insert(mut s: Scene, move some: Vec<SceneThing>, parent: Option<u64> = .None, before: Option<u64> = .None) -> u64
```

Hangs `i` on something else, or on nothing, and before `before` when that is given. Where it stands afterwards. None when it would hang on itself.

```blood
pub fn Scene.move_to(mut s: Scene, i: u64, parent: Option<u64>, before: Option<u64> = .None) -> Option<u64>
```

Gives another name, with a number when somebody has it already.

```blood
pub fn Scene.rename(mut s: Scene, i: u64, name: str)
```

The game's own values, `level.things[i].number("health")`.

```blood
pub fn SceneThing.number(t: SceneThing, name: str) -> Option<f64>
```

```blood
pub fn SceneThing.text(t: SceneThing, name: str) -> Option<str>
```

```blood
pub fn SceneThing.yes(t: SceneThing, name: str) -> bool
```

```blood
pub fn SceneThing.set(mut t: SceneThing, name: str, move value: SceneFree)
```

A colour of a file as a tint for the card.

```blood
pub fn scene_tint(c: u32) -> u32
```

Red, green and blue from 0 to 1.

```blood
pub fn scene_rgb(c: u32) -> (f32, f32, f32)
```

```blood
pub fn scene_colour(r: f32, g: f32, b: f32, solid: f32 = 1.0) -> u32
```

In [`games/scene.blood`](../../games/scene.blood).
