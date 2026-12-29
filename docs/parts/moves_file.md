# moves_file

Animations wired up as boxes and ways between them, in a small text file that ends in `.moves`. The editor draws them (File, "Animation boxes"), or write it by hand:

    box stand Idle
    box go Walk + Run by speed                       two mixed, by a number from 0 to 1
    box hit Punch once
    way stand go when speed > 0.05 in 0.2            goes over within 0.2 seconds
    way go stand when speed < 0.05 in 0.3
    way * hit on strike in 0.05                      from anywhere, when the game tells it "strike"
    way hit stand end                                when it is over

    let plan = g.moves_file("hero.moves")            // from assets; for as many figures as there are
    let runs = games.MovesRun.new()                  // one for each figure
    while g.next() {
        runs.set("speed", hero.speed / 5.0)
        if struck { runs.tell("strike") }
        g.moves_step(plan, mut runs, man, mut mover)       // before `mover.step(g.step)`
        if runs.now == "hit" { ... }
    }

It begins with the first box. Of several ways that are open the first in the file is taken.


```blood
pub struct MovesBox { pub name: str, pub motion: str = "", pub other: str = "", pub by: str = "", pub again: bool = true, pub pace: f32 = 1.0, pub x: f32 = 0.0, pub y: f32 = 0.0 }
```

```blood
pub enum MovesWhen { Always, End, Told, More, Less }
```

```blood
pub struct MovesWay { pub from: str, pub to: str, pub kind: MovesWhen = .End, pub word: str = "", pub than: f32 = 0.0, pub fade: f32 = 0.2 }
```

```blood
pub struct MovesFile { pub boxes: Vec<MovesBox> = [], pub ways: Vec<MovesWay> = [] }
```

```blood
pub struct MovesRun { pub now: str = "", f32)> = []}
```

```blood
pub fn MovesRun.new() -> MovesRun
```

```blood
pub fn MovesRun.set(mut r: MovesRun, word: str, v: f32)
```

```blood
pub fn MovesRun.get(r: MovesRun, word: str) -> f32
```

Holds for one picture.

```blood
pub fn MovesRun.tell(mut r: MovesRun, word: str)
```

Goes to a box at once, whatever the ways say.

```blood
pub fn MovesRun.go(mut r: MovesRun, name: str, fade: f32 = 0.2)
```

Names of animations may have spaces: they are written with ~ in their place.

```blood
pub fn MovesFile.read(text: str) -> MovesFile
```

```blood
pub fn MovesFile.text(f: MovesFile) -> str
```

```blood
pub fn Game.moves_file(g: Game, name: str) -> MovesFile needs { Machine }
```

```blood
pub fn Game.moves_step(g: Game, f: MovesFile, mut r: MovesRun, figure: Figure, mut m: Mover) needs { std.sys.Stdio }
```

In [`games/moves_file.blood`](../../games/moves_file.blood).
