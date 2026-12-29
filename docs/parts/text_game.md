# text_game

Text in a game that begins with `Game.start`.

    g.write("Score", 40.0, 40.0)                                      // with the first font named, or one of Windows
    let title = g.font("title.otf", 60.0, 3.0)                        // .ttf, .otf and .ttc; a rim of 3
    g.fallback("NotoSansSC.ttf")                                      // for letters the others do not have
    g.write_parts([games.words("You found "), games.words("12 coins", tint: .Some(gold)), games.words("!")], 40.0, 80.0)

Arabic and Hebrew run from the right, Chinese, Japanese and Thai break into lines without spaces, and emoji have their colours, all by themselves. For letters that
no font of the game has, one of Windows is taken from the next picture on; a game that has to look the same everywhere names its own with `fallback`.


A font file in a size, for `write_in`. The first one is also what `write` uses from then on. With `rim`, every letter has a dark border that wide.

```blood
pub fn Game.font(mut g: Game, name: str, size: f32, rim: f32 = 0.0) -> Option<TextStyle> needs { Machine }
```

The same font in another size, or another look, without reading its file again.

```blood
pub fn Game.font_again(mut g: Game, style: TextStyle, size: f32, rim: f32 = 0.0) -> TextStyle
```

A font for letters that the others do not have, after those named before. False when it cannot be used.

```blood
pub fn Game.fallback(mut g: Game, name: str) -> bool needs { Machine }
```

Writes words with the first font, or with one of Windows when the game brought none. `g.write("Score", 40.0, 40.0)`, `g.write("Over", 640.0, 300.0, size: 60.0, side: .Middle, tint: games.tint(1.0, 0.4, 0.4))`.

```blood
pub fn Game.write(mut g: Game, words: str, x: f32, y: f32, look: TextLook = TextLook {}) needs { Machine }
```

Words in several colours, sizes or fonts: pieces from `games.words`.

```blood
pub fn Game.write_parts(mut g: Game, parts: [TextPart], x: f32, y: f32, look: TextLook = TextLook {}) needs { Machine }
```

The same as `write` in a style from `font`.

```blood
pub fn Game.write_in(mut g: Game, style: TextStyle, words: str, x: f32, y: f32, look: TextLook = TextLook
```

How much room words take.

```blood
pub fn Game.measure(mut g: Game, words: str, look: TextLook = TextLook {}) -> TextRoom needs { Machine }
```

In [`games/text_game.blood`](../../games/text_game.blood).
