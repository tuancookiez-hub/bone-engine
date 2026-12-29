# scene_bin

Files into the bin of Windows, from where they can be taken back:

    if !games.to_bin("assets/old.png") { ... }                  // it is still there, or Windows was told not to


A file or a folder with all in it. Nothing is ever deleted for good: where there is no bin, Windows asks first. False when it is still there.

```blood
pub fn to_bin(path: str) -> bool needs { Os, std.sys.Fs, std.Unsafe }
```

In [`games/scene_bin.blood`](../../games/scene_bin.blood).
