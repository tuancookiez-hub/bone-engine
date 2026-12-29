# messages

News from one system to others, without either knowing the other:

    let hits: games.Messages<Hit> = games.Messages.new()
    let sound = hits.listen()               // once, one for each system that wants to hear

    hits.send(Hit { x, y, power })          // anywhere

    let (from, to) = hits.read(sound)       // what is new for this one
    for k in from..to { boom(hits.items[k]) }

    hits.sweep()                            // once at the end of each picture

A message stays until everybody who listens has read it, however rarely they do; a system that runs in fixed steps misses nothing when a picture has no step.
A listener that stopped reading must not fill the memory: beyond `most` waiting messages the oldest go, and `missed` counts them.
Sending and sweeping take no new memory once the list has grown to what one picture needs.


Who listens.

```blood
pub struct Ear { n: u32, life: u32 }
```

```blood
pub struct Messages<T: std.Copy> {
    pub items: Vec<T>
    pub most: u64
    /// How many went before everybody had read them.
    pub missed: u64
}
```

```blood
pub fn Messages.new<T: std.Copy>() -> Messages<T>
```

```blood
pub fn Messages.send<T: std.Copy>(mut m: Messages<T>, item: T)
```

A new listener. It hears what is sent from now on.

```blood
pub fn Messages.listen<T: std.Copy>(mut m: Messages<T>) -> Ear
```

From where to where in `items` the news for this listener lie. They count as read, and stay there until `sweep`.

```blood
pub fn Messages.read<T: std.Copy>(mut m: Messages<T>, e: Ear) -> (u64, u64)
```

How many messages wait for this listener, without reading them.

```blood
pub fn Messages.waiting<T: std.Copy>(m: Messages<T>, e: Ear) -> u64
```

Listens no more, so that nothing is kept for it.

```blood
pub fn Messages.leave<T: std.Copy>(mut m: Messages<T>, e: Ear)
```

Forgets what everybody has read. Not between a `read` and the use of its places.

```blood
pub fn Messages.sweep<T: std.Copy>(mut m: Messages<T>)
```

In [`games/messages.blood`](../../games/messages.blood).
