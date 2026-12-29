# scene_read

Scene files, read. A mistake names its line: "line 12: there is no colour \"#12\"".

What this engine does not know is a mistake, unless the file says that a newer one wrote it. Then it is kept as it stands and written again.


```blood
pub struct SceneFault {
    pub line: u64
    pub why: str
}
```

`#rrggbb` or `#rrggbbaa`.

```blood
pub fn scene_colour_of(s: str) -> Option<u32>
```

```blood
pub fn Scene.read(text: str) -> Scene fails { SceneFault }
```

In [`games/scene_read.blood`](../../games/scene_read.blood).
