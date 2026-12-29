# system

Which system the game runs on. Blood itself counts the iPhone as a Mac and Android as Linux, because much of what is underneath is the same; a game and
this engine often want to know better:

    if games.system() == .Mac { ... }
    if games.on_phone() { trees = trees / 3 }

It is known when the game is built: `PHONE_APP` in `phone_mark.blood`.


```blood
pub enum System { Windows, Mac, Linux, Android, Iphone, Web }
```

```blood
pub fn system() -> System
```

Whether this is a phone or a tablet.

```blood
pub fn on_phone() -> bool
```

In [`games/system.blood`](../../games/system.blood).
