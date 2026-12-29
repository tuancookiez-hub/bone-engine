# entities_wide

Rules of the game on all cores. The parts are handed out in pieces of 512:

    w.enemies.each_wide() { _, mut some => for i in 0..some.len() { some[i].x += some[i].speed * step } }

The work may change only its own piece, and read whatever else it likes: Blood refuses everything that could go wrong. The first word is the number of the piece, so `piece * 512 + i` is where the
part lies in `items` and `owners`. For less than about a thousand, a plain loop is quicker.


```blood
pub fn Parts.each_wide<T: std.Copy + std.Portable>(mut p: Parts<T>, work: (u64, mut [T]) -> () from {}) needs { std.tasks.Tasks }
```

In [`games/entities_wide.blood`](../../games/entities_wide.blood).
