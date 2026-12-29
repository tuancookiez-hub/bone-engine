# text_field_show

Shows a `TextField` and gives it what the player does. The editing itself is in `games/text_field.blood`, the clipboard in `games/text_field_clip.blood`.


Something typed since the last picture, in the order it came: a letter, or a key that was pressed or repeats itself because it is held.

```blood
pub struct Typed { pub letter: u32 = 0, pub key: u32 = 0, pub shift: bool = false, pub control: bool = false }
```

Begins typing into this field, with everything in it selected.

```blood
pub fn TextField.take(mut f: TextField, g: Game)
```

Draws the field, its left upper corner at `x`, `y` and `w` wide, and lets the player type. True when the words changed.

```blood
pub fn TextField.show(mut f: TextField, mut g: Game, x: f32, y: f32, w: f32) -> bool needs { Machine }
```

In [`games/text_field_show.blood`](../../games/text_field_show.blood).
