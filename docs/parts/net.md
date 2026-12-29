# net

Playing together over a network: one computer is the host, the others join it. Nothing is opened until a game asks for it, and a host is heard only on this very computer unless it is told otherwise.

    let net = games.Net.host(7777)                                          // or host(7777, games.NetHow { open: true }): others in the network can join, Windows asks the player once
    let net = games.Net.join("192.168.1.20:7777")

    while g.next() {
        net.step(g.time)
        while net.next() is .Some(news) {
            let r = news.read
            match news.kind {
                .Joined => ...                                              // `news.who` is there. A client hears this once, when the host has let it in
                .Left => ...
                .Said => if r.kind == CHAT { let text = r.text(); if r.fine() { ... } }
            }
        }
        net.say(who, pack)                                                  // safe: arrives, in order. `net.say_all(pack)`
        net.quick(who, pack)                                                // sent once, for what is old in a moment anyway: places, moves. `net.quick_all(pack)`
        net.send(g.time)                                                    // out with it now, and not only at the next `step`
    }
    net.close()

A client talks to `games.HOST` only. `net.state` tells how it stands, `net.why` why it is over. How messages are made: `games/net_pack.blood`. Things that move smoothly, and one's own moves
ahead of the answer: `games/net_smooth.blood`.

What it protects from: packets that make no sense, senders with a wrong address, strangers who do not know the talk, and more clients than wanted. What it does not: whoever sits on the way can
read everything, unless there is a key: `games/net_seal.blood`. The host must check whether what a client wants to do is allowed.


```blood
pub enum NetState { Off, Hosting, Joining, Joined, Lost }
```

Who: a number that is never used twice while the host runs.

```blood
pub struct NetWho { pub n: u32 }
```

```blood
pub const HOST: NetWho
```

```blood
pub enum NetKind { Joined, Left, Said }
```

```blood
pub struct NetNews { pub kind: NetKind, pub who: NetWho, pub safe: bool, pub read: NetRead }
```

```blood
pub struct NetHow {
    /// Others in the network can join, not only programs on this computer.
    pub open: bool = false
    /// How many clients at most.
    pub most: u64 = 16
    /// The game and its version: whoever has another number is not let in.
    pub game: u32 = 1
    /// After so many seconds of silence the other one is gone.
    pub patience: f64 = 8.0
    /// From `games.net_key`: nobody without it can join, read or change anything. `games/net_seal.blood`.
    pub key: [u8; 32] = [0u8; 32]
}
```

```blood
pub struct Net {
    pub state: NetState = .Off
    pub why: str = ""
    pub how: NetHow = NetHow {}
    /// The port that this one has.
    pub port: u32 = 0
    /// A client: its own number.
    pub me: NetWho = HOST
}
```

Opens a port and waits for others. 0 takes any free one, see `port`.

```blood
pub fn Net.host(port: u32, how: NetHow = NetHow {}) -> Net needs { std.sys.Net, std.sys.Random }
```

Asks a host to be let in. Whether it worked, `state` tells a few pictures later. `place`: "192.168.1.20:7777".

```blood
pub fn Net.join(place: str, how: NetHow = NetHow {}) -> Net needs { std.sys.Net, std.sys.Random }
```

Says goodbye and closes the port. The others hear of it at once.

```blood
pub fn Net.close(mut n: Net) needs { std.sys.Net }
```

Whoever has joined, for a host. A client sees only the host.

```blood
pub fn Net.others(n: Net) -> Vec<NetWho>
```

Seconds that a message needs there and back.

```blood
pub fn Net.ping(n: Net, who: NetWho) -> f32
```

The host's clock, in seconds. On a client a little late: as late as news is on its way.

```blood
pub fn Net.time(n: Net) -> f64
```

Sends for sure, and in order. False when it is longer than `NET_MOST`, when nobody is there, or when far too much is waiting.

```blood
pub fn Net.say(mut n: Net, who: NetWho, p: NetPack) -> bool
```

Sends once. At most `NET_QUICK_MOST` bytes.

```blood
pub fn Net.quick(mut n: Net, who: NetWho, p: NetPack) -> bool
```

```blood
pub fn Net.say_all(mut n: Net, p: NetPack)
```

```blood
pub fn Net.quick_all(mut n: Net, p: NetPack)
```

A host sends somebody away.

```blood
pub fn Net.kick(mut n: Net, who: NetWho) needs { std.sys.Net }
```

The next thing that happened, in the order it came.

```blood
pub fn Net.next(mut n: Net) -> Option<NetNews>
```

Takes in everything that has come. `now`: seconds, `g.time`.

```blood
pub fn Net.step(mut n: Net, now: f64) needs { std.sys.Net, std.sys.Random }
```

Sends what is waiting. `step` does this too.

```blood
pub fn Net.send(mut n: Net, now: f64) needs { std.sys.Net }
```

In [`games/net.blood`](../../games/net.blood).
