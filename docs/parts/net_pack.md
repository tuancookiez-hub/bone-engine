# net_pack

Messages between computers: values one after the other, and taken out again in the same order with a check at each step.

    let p = games.NetPack.new(SHOT)                                // the first byte says what it is
    p.place(from)
    p.small(power, 0.0, 10.0)                                      // two bytes for a number between two others
    host.say_all(p)

    let r = games.NetRead.of(bytes.view_of())
    if r.kind == SHOT {
        let (from, power) = (r.place(), r.small(0.0, 10.0))
        if r.fine() { shoot(from, power) }                         // nothing was missing, too much, or no number at all
    }

Whoever sends may lie: after a wrong step every value is 0 and `fine` says no, so nothing has to be asked before the end. What a place or a number means for the game, only the game can check.


```blood
pub struct NetPack { pub bytes: Vec<u8> }
```

```blood
pub fn NetPack.new(kind: u8) -> NetPack
```

```blood
pub fn NetPack.byte(mut p: NetPack, v: u8)
```

```blood
pub fn NetPack.yes(mut p: NetPack, v: bool)
```

```blood
pub fn NetPack.whole(mut p: NetPack, v: u32)
```

```blood
pub fn NetPack.long(mut p: NetPack, v: u64)
```

```blood
pub fn NetPack.number(mut p: NetPack, v: f32)
```

Up to 65535.

```blood
pub fn NetPack.short(mut p: NetPack, v: u32)
```

A number between two others, in 65536 steps.

```blood
pub fn NetPack.small(mut p: NetPack, v: f32, low: f32, high: f32)
```

```blood
pub fn NetPack.place(mut p: NetPack, v: V3)
```

How something is turned, in four bytes: the largest of the four numbers follows from the others.

```blood
pub fn NetPack.spin(mut p: NetPack, q: Spin)
```

Up to 1000 bytes of it.

```blood
pub fn NetPack.text(mut p: NetPack, v: str)
```

```blood
pub struct NetRead { pub kind: u8 = 0}
```

```blood
pub fn NetRead.of(bytes: [u8]) -> NetRead
```

Whether all that was asked for was there, made sense, and nothing is left.

```blood
pub fn NetRead.fine(r: NetRead) -> bool
```

The same when more may follow.

```blood
pub fn NetRead.good(r: NetRead) -> bool
```

```blood
pub fn NetRead.left(r: NetRead) -> u64
```

```blood
pub fn NetRead.byte(mut r: NetRead) -> u8
```

```blood
pub fn NetRead.yes(mut r: NetRead) -> bool
```

```blood
pub fn NetRead.short(mut r: NetRead) -> u32
```

```blood
pub fn NetRead.whole(mut r: NetRead) -> u32
```

```blood
pub fn NetRead.long(mut r: NetRead) -> u64
```

Neither endless nor something that is no number.

```blood
pub fn NetRead.number(mut r: NetRead) -> f32
```

```blood
pub fn NetRead.small(mut r: NetRead, low: f32, high: f32) -> f32
```

`most`: farther away than so many metres is a lie.

```blood
pub fn NetRead.place(mut r: NetRead, most: f32 = 1000000.0) -> V3
```

```blood
pub fn NetRead.spin(mut r: NetRead) -> Spin
```

```blood
pub fn NetRead.text(mut r: NetRead) -> str
```

In [`games/net_pack.blood`](../../games/net_pack.blood).
