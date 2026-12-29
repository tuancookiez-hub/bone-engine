# puppet

Figures with bones in 2D, made of pieces: an arm, a head, a sword. The pieces turn with their bones, and movements are made of a few poses.

    let man = games.Puppet.new()
    let body = man.bone("body", 0.0, -60.0)
    let arm = man.bone("arm", 0.0, -50.0, under: "body")                 // hangs on the body, told from where that begins
    man.piece("body", body_cut, 0.0, -25.0)                              // a picture on a bone, and where its middle lies
    man.piece("arm", arm_cut, 0.0, 20.0, depth: 1.0)                     // more depth lies in front
    man.pose("walk", 0.0, [("arm", 0.5f32), ("leg left", -0.4f32)])      // at this second these bones are turned so far
    man.pose("walk", 0.4, [("arm", -0.5f32), ("leg left", 0.4f32)])
    man.long("walk", 0.8)                                                // then it begins again; the first pose is also the last

    let mover = games.PuppetMover.new()                                   // one for each man; the figure itself is there only once
    while g.next() {
        mover.play("walk", 0.2)                                          // goes over within 0.2 seconds
        mover.step(g.step)
        g.show_puppet(man, mover, games.Spot { x, y, size: 1.5 }, flip: goes_left)
    }

`mover.reach("arm", "hand", x, y)` bends two bones so that the end of the second one is there: a hand on a door, feet on stairs. `man.at(mover, "hand", spot)` tells where a bone is now.


```blood
pub struct Puppet {}
```

```blood
pub struct PuppetMover { pub pace: f32 = 1.0, str, f32, f32, f32)> = [] }
```

```blood
pub struct PuppetHang { pub under: str = "", pub turn: f32 = 0.0 }
```

```blood
pub struct PuppetShown { pub flip: bool = false, pub tint: u32 = WHITE }
```

```blood
pub struct PuppetPlace { pub turn: f32 = 0.0, pub size: f32 = 1.0, pub depth: f32 = 0.0 }
```

```blood
pub fn Puppet.new() -> Puppet
```

```blood
pub fn PuppetMover.new() -> PuppetMover
```

`turn`: how it hangs at rest, in radians. One under it has to come later.

```blood
pub fn Puppet.bone(mut p: Puppet, name: str, x: f32, y: f32, how: PuppetHang = PuppetHang
```

```blood
pub fn Puppet.piece(mut p: Puppet, bone: str, cut: Cut, x: f32, y: f32, how: PuppetPlace = PuppetPlace
```

```blood
pub fn Puppet.pose(mut p: Puppet, motion: str, at: f32, turns: [(str, f32)])
```

How long it is. With `again` false it ends with its last pose and stays there.

```blood
pub fn Puppet.long(mut p: Puppet, motion: str, seconds: f32, again: bool = true)
```

```blood
pub fn PuppetMover.play(mut m: PuppetMover, motion: str, fade: f32 = 0.15)
```

```blood
pub fn PuppetMover.step(mut m: PuppetMover, step: f32)
```

For this picture, after `step`: a place told from the figure's own beginning. `bend` -1 bends the other way.

```blood
pub fn PuppetMover.reach(mut m: PuppetMover, first: str, second: str, x: f32, y: f32, bend: f32 = 1.0)
```

Where a bone is now on the page.

```blood
pub fn Puppet.at(p: Puppet, m: PuppetMover, bone: str, spot: Spot, flip: bool = false) -> Spot
```

```blood
pub fn Game.show_puppet(mut g: Game, p: Puppet, m: PuppetMover, spot: Spot, how: PuppetShown = PuppetShown
```

In [`games/puppet.blood`](../../games/puppet.blood).
