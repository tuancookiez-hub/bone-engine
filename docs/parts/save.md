# save

What a game keeps between two evenings: a small file of numbers and texts, each with a name.

    let s = games.Save.new(2)                        // the version of what YOUR game keeps
    s.number("sound", 0.8)
    s.whole("coins", 1250)
    s.text("name", "Ada")
    s.write(path)?

    let s = games.Save.read(path) catch { games.SaveFault.Missing => games.Save.new(2), e => ... }
    let coins = s.get_whole("coins") ?? 0
    if s.version < 2 { ... }                         // an older game wrote it

`write` makes a new file beside the old one, hands it to the disk, and only then puts it in the old one's place. When the game or the PC dies in between, the old one is whole.
`read` refuses a file of which a single bit is wrong. Tell the player then, and do not write over it without asking.

`games.save_path("My game", "progress")` gives the usual place on Windows. The file is not secret: who wants to cheat can.


```blood
pub enum SaveFault {
    /// There is none yet.
    Missing
    /// Not a file of this kind, or one that was cut or changed.
    Broken
    /// Written by a newer engine than this one.
    Newer
    /// The disk refused.
    Refused
}
```

```blood
pub enum SaveValue { Number(f64), Whole(i64), Text(str) }
```

```blood
pub struct Save {
    /// Of what the game keeps, for the game's own use.
    pub version: u32
}
```

The most a file may hold, in bytes. A larger one is refused before it is read.

```blood
pub const SAVE_MOST: u64
```

```blood
pub fn Save.new(version: u32 = 1) -> Save
```

```blood
pub fn Save.len(s: Save) -> u64
```

Keeps a value under a name, in place of the one that was there.

```blood
pub fn Save.put(mut s: Save, name: str, move value: SaveValue)
```

```blood
pub fn Save.number(mut s: Save, name: str, value: f64)
```

```blood
pub fn Save.whole(mut s: Save, name: str, value: i64)
```

```blood
pub fn Save.text(mut s: Save, name: str, value: str)
```

A number, also when it was kept as a whole one. None when there is none of that name, or it is a text.

```blood
pub fn Save.get_number(s: Save, name: str) -> Option<f64>
```

```blood
pub fn Save.get_whole(s: Save, name: str) -> Option<i64>
```

```blood
pub fn Save.get_text(s: Save, name: str) -> Option<str>
```

```blood
pub fn Save.forget(mut s: Save, name: str)
```

"BONESAVE", the form of the file, the game's version, how many; then for each its kind, name and value; at the end a sum over all of it.

```blood
pub fn Save.pack(s: Save) -> Vec<u8>
```

```blood
pub fn Save.unpack(bytes: [u8]) -> Save fails { SaveFault }
```

Puts it in place of the file at `path`, wholly or not at all. The folder must exist.

```blood
pub fn Save.write(s: Save, path: str) needs { std.sys.Fs }
```

```blood
pub fn Save.read(path: str) -> Save needs { std.sys.Fs }
```

`%APPDATA%/GAME/NAME.save`, on phones the app's own folder, and makes the folder. `~/Library/Application Support` on a Mac, `~/.local/share` on Linux. None when the system names no such place.

```blood
pub fn save_path(game: str, name: str) -> Option<str> needs { std.sys.Fs, std.sys.Env }
```

In [`games/save.blood`](../../games/save.blood).
