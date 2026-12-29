# scene_act

Made-up clicks and keys, so that a program with buttons can be tried without anybody's mouse:

    let (g, act) = games.Game.start_act("My game", 1280, 720)
    while g.next() {
        act.play(mut g, mut ui)          // before `ui.begin`
        ...
        g.show_act(mut act)              // in place of `g.show()`
    }

`mygame act FILE.txt [shot OUT.bmp]` then does what the file says, takes a picture at the end, and closes. Without `act` nothing changes. One order in a line:

    click "Save"                       // the button of that name, or a place: click 640 300. Also: click right, click double, click ctrl
    drag 400 300 to "Trash"            // also: drag right, drag middle, drag alt
    move 200 200
    key ctrl z                         // letters, digits, enter escape tab space delete backspace left right up down home end f1 to f12
    hold w 30                          // for so many pictures
    type "Hello"
    wheel -2
    wait 10                            // pictures, sixty in a second
    shot out/first.bmp


```blood
pub struct Act {
    /// Whether there is a script at all.
    pub on: bool = false
}
```

As `Game.start`, and also reads the script of `act FILE`.

```blood
pub fn Game.start_act(title: str, w: u32 = 1280, h: u32 = 720) -> (Game, Act) needs { Machine }
```

The words after a script: `mygame FILE` and `mygame act SCRIPT shot OUT FILE` both give `FILE`.

```blood
pub fn act_words() -> Vec<str> needs { std.sys.Env }
```

Does the next bit of the script.

```blood
pub fn Act.play(mut a: Act, mut g: Game, mut u: Ui) needs { std.sys.Stdio }
```

Whether the window ends because its script or its picture is done, and not because somebody closed it.

```blood
pub fn Game.act_over(g: Game) -> bool
```

```blood
pub fn Game.show_act(mut g: Game, mut a: Act) needs { Machine }
```

In [`games/scene_act.blood`](../../games/scene_act.blood).
