# net_seal

A line that nobody else can read or change, for players who share a word. And finding games in the same network.

    let key = games.net_key("the word of this group")                // takes a moment; do it once
    let net = games.Net.host(7777, games.NetHow { open: true, key })     // the others: Net.join(place, games.NetHow { key })

Without the same word nobody gets in. It hides what is said and notices any change on the way (ChaCha20-Poly1305, with keys of their own for each line). Whoever records a line can try out words at home,
so take long ones, or `games.net_word()` for a random one to show to friends. It does not hide that somebody plays, nor stop a player who cheats.

    let find = games.NetFind.new(1u32)                               // the number of the game, as in NetHow.game
    find.tell("Ann's game", 7777)                                    // the host, once; then `find.step(g.time)` in each picture
    find.look(g.time)                                                // whoever searches, in each picture
    for f in find.found { ... f.name, f.place }                      // f.place is for `Net.join`


```blood
pub fn net_key(word: str) -> [u8; 32]
```

A random word of 16 letters that are not taken for each other. Empty when the system gives no random numbers.

```blood
pub fn net_word() -> str needs { std.sys.Random }
```

```blood
pub struct NetFound { pub name: str, pub place: str}
```

```blood
pub struct NetFind { pub found: Vec<NetFound> = []}
```

```blood
pub fn NetFind.new(game: u32) -> NetFind
```

The host answers whoever asks from now on. False when the port for it is taken, such as by another host on the same computer.

```blood
pub fn NetFind.tell(mut f: NetFind, name: str, port: u32) -> bool needs { std.sys.Net }
```

```blood
pub fn NetFind.close(mut f: NetFind) needs { std.sys.Net }
```

```blood
pub fn NetFind.step(mut f: NetFind, now: f64) needs { std.sys.Net }
```

Asks once a second. Games that were silent for five seconds go again.

```blood
pub fn NetFind.look(mut f: NetFind, now: f64) needs { std.sys.Net }
```

In [`games/net_seal.blood`](../../games/net_seal.blood).
