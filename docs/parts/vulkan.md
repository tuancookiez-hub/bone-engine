# vulkan

The graphics card, spoken to directly through Vulkan. No library in between: `vulkan-1.dll` comes with the driver.
Vulkan wants its orders as blocks of memory with fixed places. `Block` writes them.


The card and everything on it.

```blood
pub struct Painter {
    pub name: str
    /// The widest and highest a sheet can be.
    pub most: u32
    /// How many times the card was told to draw for the last picture of the window.
    pub draws: u64 = 0
}
```

Opens the card for a window. `waits`: whether a picture waits for the screen, as games do. Without, it goes as fast as it can, for measuring.

```blood
pub fn Painter.open(window: u64, module: u64, waits: bool) -> Painter needs { Card, std.Unsafe }
```

Waits until the card has nothing left to do.

```blood
pub fn Painter.rest(p: Painter) needs { Card }
```

In [`games/vulkan.blood`](../../games/vulkan.blood).
