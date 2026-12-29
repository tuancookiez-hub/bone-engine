# text_place

Where in a written text its letters stand: for cursors, selecting and links. All places are from where the text was written.

    let c = t.caret(style, words, look, at)             // the cursor before byte `at`
    let at = t.hit(style, words, look, mouse_x - x, mouse_y - y)


A cursor: its middle across, the top of its line, and how high the line is.

```blood
pub struct TextCaret { pub x: f32, pub y: f32, pub h: f32 }
```

A piece of a line, for the ground behind selected words.

```blood
pub struct TextBox { pub x: f32, pub y: f32, pub w: f32, pub h: f32 }
```

```blood
pub fn Text.caret(mut t: Text, style: TextStyle, s: str, look: TextLook, at: u64) -> TextCaret
```

The place in the text that is nearest to a point.

```blood
pub fn Text.hit(mut t: Text, style: TextStyle, s: str, look: TextLook, x: f32, y: f32) -> u64
```

The boxes behind the letters from `from` to before `to`: one for each line, or several where text runs both ways.

```blood
pub fn Text.boxes(mut t: Text, style: TextStyle, s: str, look: TextLook, from: u64, to: u64, mut out: Vec<TextBox>)
```

One shape of a text, for games that draw letters in a way of their own: its number in the font `font`, and where it stands from the start of the text, `y` downwards.

```blood
pub struct TextShape { pub font: u64, pub shape: u32, pub x: f32, pub y: f32, pub at: u64 }
```

```blood
pub fn Text.shapes(mut t: Text, style: TextStyle, s: str, look: TextLook, mut out: Vec<TextShape>)
```

Cuts pictures that are not turned to a rectangle, from number `first` on: for text that scrolls inside of a box.

```blood
pub fn clip_pictures(mut list: Vec<Picture>, first: u64, left: f32, top: f32, right: f32, bottom: f32)
```

In [`games/text_place.blood`](../../games/text_place.blood).
