# pack

All files of a game in one, and further packs that come later: more levels, better pictures.

    games.pack_folder("assets", "assets.pack")?                      // a small program of yours does this once, for the finished game

Put the pack beside the program, or beside the game's folder `assets`. Everything that loads a file finds it there by itself: `g.image("hero.png")`. What lies in the folder as a file of its own comes
first; of several packs the last by name, so `z-patch.pack` replaces what others have. Files are packed as in a zip, and only the one that is wanted is read. This is no lock.


```blood
pub struct PackFault { pub why: str }
```

```blood
pub fn pack_folder(folder: str, to: str) needs { std.sys.Fs }
```

One file out of a pack.

```blood
pub fn pack_read(path: str, name: str) -> Vec<u8> needs { std.sys.Fs }
```

In [`games/pack.blood`](../../games/pack.blood).
