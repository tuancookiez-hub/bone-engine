# grid

Who is near whom, for very many things that move. The page is cut into squares, and each thing only looks at its own square and the eight
around it. Made anew for every picture, which takes two walks over all things and no memory once it has grown.

    grid.build(places.view_of(), middle_x, middle_y)
    for row in 0u64..3 {
        let (from, to) = grid.near(x, y, row)
        for k in from..to { let other = grid.items[k] ... }
    }


```blood
pub struct Place { pub x: f32, pub y: f32 }
```

```blood
pub struct Grid {
    pub cell: f32
    pub cols: u64
    pub rows: u64
    /// The numbers of all things, those of one square next to each other.
    pub items: Vec<u32> = []
}
```

`cell`: at least as far as two things can reach each other. What lies outside of `cols` by `rows` squares counts to the ones at the edge.

```blood
pub fn Grid.new(cell: f32, cols: u64, rows: u64) -> Grid
```

Sorts all things into squares, around a middle that may move with the player.

```blood
pub fn Grid.build(mut g: Grid, all: [Place], x: f32, y: f32)
```

The part of `items` in one of the three rows of squares around a place: `row` is 0, 1 or 2.

```blood
pub fn Grid.near(g: Grid, x: f32, y: f32, row: u64) -> (u64, u64)
```

For a box of any size: how many rows of squares it touches, with half a square added on each side, so that things that only reach into it are found too.

```blood
pub fn Grid.lines(g: Grid, top: f32, bottom: f32) -> u64
```

The part of `items` in one of these rows, counted from 0.

```blood
pub fn Grid.line(g: Grid, left: f32, right: f32, top: f32, row: u64) -> (u64, u64)
```

In [`games/grid.blood`](../../games/grid.blood).
