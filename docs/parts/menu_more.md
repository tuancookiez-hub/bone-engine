# menu_more

More for menus and tools: trees, things to carry from one field to another, and windows divided by a line that can be pulled.

    if menu.branch("World", mut open) { menu.branch_leaf("Tree", 1); menu.branch_leaf("House", 1) }

    menu.grid(4)                                                     // a bag: carry things from place to place
    for i in 0..bag.len() {
        let _ = menu.button(bag[i].name)
        menu.carry(i)                                                // the thing said last can be taken along; `i` is yours
        if menu.dropped() is .Some(from) { swap(mut bag, from, i) }  // something was let go over it
    }
    menu.done()

    let parts = games.Split.new(0.3)                           // kept from picture to picture
    let (left, right) = parts.next(mut g, games.area(0.0, 0.0, g.wide, g.high))
    let (above, below) = more.next(mut g, right, down: true)         // panes in panes


A line of a tree that opens and shuts. Gives back whether it is open.

```blood
pub fn Menu.branch(mut m: Menu, words: str, mut open: bool, deep: u32 = 0) -> bool
```

One with nothing below it. True when it was pressed; `here` marks the one that is chosen.

```blood
pub fn Menu.branch_leaf(mut m: Menu, words: str, deep: u32 = 0, here: bool = false) -> bool
```

The thing said last can be pulled away with the mouse or a finger. `id` tells you later which one it was.

```blood
pub fn Menu.carry(mut m: Menu, id: u64)
```

What was let go over the thing said last, or none.

```blood
pub fn Menu.dropped(m: Menu) -> Option<u64>
```

What is on its way now.

```blood
pub fn Menu.carries(m: Menu) -> Option<u64>
```

Two parts of an area with a line between them that can be pulled.

```blood
pub struct Split { pub share: f32 = 0.5, pub least: f32 = 80.0, pub tint: u32 = 0xff50463f}
```

```blood
pub struct SplitHow { pub down: bool = false }
```

```blood
pub fn Split.new(share: f32) -> Split
```

```blood
pub fn Split.next(mut s: Split, mut g: Game, a: Area, how: SplitHow = SplitHow {}) -> (Area, Area) needs { Os, std.Unsafe }
```

In [`games/menu_more.blood`](../../games/menu_more.blood).
