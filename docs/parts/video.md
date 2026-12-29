# video

Films inside a game: `.avi` files whose pictures are JPEG, as `games/film.blood` writes them. Any film becomes one with ffmpeg:

    ffmpeg -i opening.mp4 -an -c:v mjpeg -q:v 4 -vf scale=1280:-2 -r 30 opening.avi
    ffmpeg -i opening.mp4 -vn opening.ogg

    let film = g.video("opening.avi")                                // from assets
    let _ = g.play(sound)                                            // its sound is a sound file of its own; begin both together
    while g.next() {
        g.video_step(mut film)
        if film.cut is .Some(c) { g.draw(games.Sprite { cut: c, x: 640.0, y: 360.0, w: 1280.0, h: 720.0 }) }
        if film.over { ... }
    }

`film.cut` is on a sheet like any other, so a film can also be on a screen in 3D. Such files are large: about 5 MB for a second in 1280 by 720 at the finest, a tenth of that at `-q:v 10`.


```blood
pub struct Video {
    pub cut: Option<Cut> = .None
    pub over: bool = false
    pub again: bool = false
    pub paused: bool = false
    pub at: f64 = 0.0
    /// Pictures a second.
    pub rate: f64 = 30.0
}
```

```blood
pub fn Video.seconds(v: Video) -> f64
```

```blood
pub fn Game.video(mut g: Game, name: str) -> Video needs { Machine }
```

```blood
pub fn Video.restart(mut v: Video)
```

Goes on by the time of this picture. When the PC is too slow, pictures are left out, so that it stays with its sound.

```blood
pub fn Game.video_step(mut g: Game, mut v: Video) needs { Card, std.Unsafe }
```

In [`games/video.blood`](../../games/video.blood).
