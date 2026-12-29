# net_shared

Values that are the same on all computers: points, whose turn it is, the time left, the name of the level. The host sets them, everybody reads them.

    const SHARED: u8 = 200                                           // a kind of message that the game uses for nothing else
    let table = games.Shared.new(SHARED)
    while g.next() {
        net.step(g.time)
        while net.next() is .Some(news) {
            if table.heard(mut net, news) { continue }               // it was about these values
            ...
        }
        if i_am_the_host { table.set("points", points); table.set_text("level", "Harbour") }
        table.send(mut net)                                          // only what changed goes out
        g.write("${table.get("points")}", 40.0, 40.0)
        net.send(g.time)
    }

Whoever joins later gets all of them at once. What a client sets itself lasts only until the host says otherwise, and is told to nobody. For places of things that move, `games/net_smooth.blood` is better.


```blood
pub struct Shared {}
```

```blood
pub fn Shared.new(kind: u8) -> Shared
```

```blood
pub fn Shared.get(s: Shared, name: str) -> f32
```

```blood
pub fn Shared.get_text(s: Shared, name: str) -> str
```

```blood
pub fn Shared.set(mut s: Shared, name: str, v: f32)
```

```blood
pub fn Shared.set_text(mut s: Shared, name: str, v: str)
```

The names of what the host changed since this was asked last.

```blood
pub fn Shared.news(mut s: Shared) -> Vec<str>
```

Give it every news. True when it was for this.

```blood
pub fn Shared.heard(mut s: Shared, mut n: Net, news: NetNews) -> bool
```

```blood
pub fn Shared.send(mut s: Shared, mut n: Net)
```

In [`games/net_shared.blood`](../../games/net_shared.blood).
