# phone_view

A game inside a page of an app, with the app's own menus around it. Whoever shows it asks for everything through one function of C with a number for what
it wants. Bone Native's `v.canvas` does so; its file bone/canvas.blood has the list. `phone/view.py` writes the lines that call this.

The app hears what the game says with `g.say`, and the game hears the app with `g.heard`. One game at a time.


```blood
pub fn phone_view(what: u32, box: u64, a: u64, b: u64, c: u64, play: u64) -> u64 needs { Os, std.Unsafe }
```

In [`games/phone_view.blood`](../../games/phone_view.blood).
