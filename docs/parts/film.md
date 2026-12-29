# film

Every game that begins with `start` can make a film of itself: `mygame film OUT.avi [SECONDS] [PICTURES A SECOND] [1920x1080]`. Nobody plays in it, unless it runs a recording of `games/replay.blood`.
The film has no sound. Most players and video programs open it.

A single picture can also become a JPEG file: `if g.shot() is .Some(s) { std.sys.Fs.write("now.jpg", s.jpg()) }`.


```blood
pub fn Shot.jpg(s: Shot) -> Vec<u8>
```

In [`games/film.blood`](../../games/film.blood).
