# sprite_run

Which sheet the next pictures belong to, and how they are seen.


Everything pushed into `pictures` from now on belongs to this sheet, until another is named or the next picture of the window begins. Costs nothing when it is the same one.

```blood
pub fn Game.on(mut g: Game, sheet: Sheet)
```

Back to the sheet given with `Painter.sheet`.

```blood
pub fn Game.on_first(mut g: Game)
```

From now on places are places in the world, seen through this camera. Later changes of the camera need another `look`.

```blood
pub fn Game.look(mut g: Game, c: Camera)
```

From now on places are places on the page again.

```blood
pub fn Game.look_page(mut g: Game)
```

Nothing drawn yet, the first sheet, and the page itself. `Game.next` does this.

```blood
pub fn Game.clear(mut g: Game)
```

The sheet that pictures belong to now, to go back to it later with `on`.

```blood
pub fn Game.sheet_now(g: Game) -> Sheet
```

In [`games/sprite_run.blood`](../../games/sprite_run.blood).
