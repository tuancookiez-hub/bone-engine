# save_lock

Save files that are smaller, or that nobody can read or change without the key.

    s.write_locked(path, "a long text that only this game has")?
    let s = games.Save.read_locked(path, "a long text that only this game has") catch { ... }
    s.write_small(path)?                                             // only packed; `read_locked(path, "")` reads it

The key lies in the game, so somebody who takes the game apart can find it. It keeps players from changing their coins with a text editor, and no more than that. Never keep passwords here.
`read_locked` also reads files of `write`, so a game can change over later. A wrong key counts as `Broken`.


```blood
pub fn Save.pack_locked(s: Save, key: str) -> Vec<u8>
```

```blood
pub fn Save.unpack_locked(b: [u8], key: str) -> Save fails { SaveFault }
```

```blood
pub fn Save.write_locked(s: Save, path: str, key: str) needs { std.sys.Fs }
```

```blood
pub fn Save.write_small(s: Save, path: str) needs { std.sys.Fs }
```

```blood
pub fn Save.read_locked(path: str, key: str) -> Save needs { std.sys.Fs }
```

In [`games/save_lock.blood`](../../games/save_lock.blood).
