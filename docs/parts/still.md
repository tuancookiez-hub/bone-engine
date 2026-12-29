# still

Things that never move: trees, rocks, houses, grass. They are handed to the card once, and after that cost hardly anything of the processor, however many there are.

    let trees: Vec<games.Solid> = []
    for ... { trees.push(games.Solid { place, spin }) }
    let forest = g.still(tree, trees)                                // once, while loading
    while g.next() {
        g.show_still(forest)
        ...
    }
    g.still_end(forest)                                              // gives its memory back

They lie in groups that belong together, and each group is seen or not as a whole. A model with simpler ones for far away (`g.model_far`) gets them here too, a group at a time. Not for glass and decals:
what can be seen through has to be sorted anew in each picture.


```blood
pub struct Still { n: u32 }
```

```blood
pub fn Game.still(mut g: Game, model: Model, things: [Solid]) -> Still needs { Card, std.Unsafe }
```

```blood
pub fn Game.show_still(mut g: Game, s: Still)
```

Waits for the card, so better between two levels.

```blood
pub fn Game.still_end(mut g: Game, s: Still) needs { Card, std.Unsafe }
```

In [`games/still.blood`](../../games/still.blood).
