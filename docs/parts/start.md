# start

The short way to begin. One `Game` has pictures, words and sound, and the loop is the game's own:

    pub fn main() -> u8 {
        provide { std.sys.Host, std.tasks.PoolTasks, std.Unsafe } { provide { games.Os, games.Card, games.Audio } {
            let g = games.Game.start("Hello")
            let hero = g.image("hero.png")
            let x: f32 = 640.0
            while g.next() {
                x += g.steer().0 * 300.0f32 * g.step
                g.draw(hero.at(x, 360.0))
                g.write("Walk with the arrows", 40.0, 40.0)
                g.show()
            }
        } }
        0u8
    }

Files are looked for as they are named, then in `assets` beside where the game was started, then in `assets` beside the program. One that is
missing does not end the game: a pink picture or silence takes its place, and the reason is written out.

Every game that begins with `start` can take a picture of itself: `mygame shot FILE.bmp [SECONDS]`. It then runs without sound and without taking the
keyboard, in steps of exactly a sixtieth of a second, so that the same picture comes each time.


Everything beyond the pictures, made when it is first asked for.

```blood
pub struct Kit {
}
```

Opens the window of a game, on a page of `w` by `h`.

```blood
pub fn Game.start(title: str, w: u32 = 1280, h: u32 = 720) -> Game needs { Machine }
```

Whether the game runs only to take a picture of itself. Nobody is there to press anything then.

```blood
pub fn Game.posing(g: Game) -> bool
```

A file of the game as it is, found in the same places as pictures and sounds. On a phone it comes out of the app.

```blood
pub fn Game.file(g: Game, name: str) -> Option<Vec<u8>> needs { Os, std.sys.Fs, std.sys.Env, std.Unsafe }
```

A PNG file as a sheet of its own. `soft: false` as the second word keeps the dots of pixel art hard. Cut it with `cell` or `cut`, or draw all of it: `g.draw(hero.at(x, y))`.

```blood
pub fn Game.image(mut g: Game, name: str, soft: bool = true) -> Cut needs { Machine }
```

A WAV, Ogg Vorbis or MP3 file, for `play` and `music` (`games/sound_game.blood`).

```blood
pub fn Game.sound(mut g: Game, name: str) -> u32 needs { Machine }
```

A sound that was worked out with `Sound.make`.

```blood
pub fn Game.add_sound(mut g: Game, move sound: Sound) -> u32 needs { Machine }
```

In [`games/start.blood`](../../games/start.blood).
