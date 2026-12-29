# text_move

Words that move, and words with lines.

    g.write_moving("Boss!", .Wave, 640.0, 200.0, size: 60.0, side: .Middle)
    g.write_moving("I am so cold", .Shake, 640.0, 300.0)
    g.write_lined("Old price", 40.0, 40.0, .Through)


```blood
pub enum LetterMove {
    /// Up and down, one after the other.
    Wave
    /// Trembles.
    Shake
    /// Each swings to and fro around its middle.
    Swing
    /// Larger and smaller.
    Breathe
}
```

Writes words whose letters move, about a tenth of their size. For more or less of it, or another pace, call `move_letters` yourself.

```blood
pub fn Game.write_moving(mut g: Game, words: str, how: LetterMove, x: f32, y: f32, look: TextLook = TextLook {}) needs { Machine }
```

Moves all pictures that were drawn since `first` was `g.pictures.len()`: letters, or a row of coins. `much` in units of the page, `pace` 1 for the usual.

```blood
pub fn Game.move_letters(mut g: Game, first: u64, how: LetterMove, much: f32, pace: f32 = 1.0)
```

```blood
pub enum TextLine { Under, Through }
```

Writes words with a line under or through each of their rows. They are not turned.

```blood
pub fn Game.write_lined(mut g: Game, words: str, x: f32, y: f32, line: TextLine, look: TextLook = TextLook {}) needs { Machine }
```

In [`games/text_move.blood`](../../games/text_move.blood).
