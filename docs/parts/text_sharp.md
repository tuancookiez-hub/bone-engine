# text_sharp

Letters that stay sharp in every size: for titles that grow, for words in the world while the camera comes nearer, for signs. Usual text with `g.write` is better when it is small and stands still.

    let sharp = games.SharpText.new()
    g.write_sharp(mut sharp, style, "Harbour", 640.0, 200.0, games.SharpLook { size: 40.0f32 + grow, side: .Middle, rim: 0.1 })

Each letter is worked out once, when it is first used. Coloured emoji have no edge and are left out. In the browser use `g.write`.


```blood
pub struct SharpText {}
```

```blood
pub struct SharpLook {
    pub size: f32 = 40.0
    pub tint: u32 = WHITE
    pub side: TextSide = .Left
    /// As a part of the letters' size, up to 0.12.
    pub rim: f32 = 0.0
    pub rim_colour: V3 = V3 {}
    pub turn: f32 = 0.0
}
```

```blood
pub fn SharpText.new() -> SharpText
```

```blood
pub fn Game.write_sharp(mut g: Game, mut s: SharpText, style: TextStyle, words: str, x: f32, y: f32, look: SharpLook = SharpLook {}) needs { Machine }
```

In [`games/text_sharp.blood`](../../games/text_sharp.blood).
