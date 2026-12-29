# net_smooth

What moves smoothly although news of it comes only now and then, and one's own moves before the host has answered.

Others are shown a tenth of a second late, between two places that are known:

    // Host, twenty times a second:                 let p = games.NetPack.new(PLACES); p.moment(net.time()); p.place(h.place); p.spin(h.spin); net.quick_all(p)
    // Client, when it comes:                       track.put(r.moment(net.time()), r.place(), r.spin())
    // Client, in each picture:                     let (place, spin) = track.at(net.time() - 0.1)

One's own figure goes at once, and is put right without a jerk when the host says otherwise:

    let n = moves.put(move)                                       // client: remembered, `me = walk(me, move)` at once, and sent with all others that wait:
    moves.write(mut p) { mut p, m => p.small(m.x, -1.0, 1.0) }    // so a lost packet costs nothing

    inbox.read(mut r) { mut r => Move { x: r.small(-1.0, 1.0) } } // host: takes those that are new, each once
    while inbox.next() is .Some(m) { him = walk(him, m) }
    p.whole(inbox.done)                                           // and says with the place up to which move it has come

    moves.heard(done)                                             // client: that is the truth up to there, and what waits is done once more on top
    let new = place; for m in moves.waiting() { new = walk(new, m) }
    soft.jump(me, new); me = new                                  // shown is `me.plus(soft.off)`, and `soft.step(g.step)` lets that vanish


A moment of `Net.time`, in four bytes.

```blood
pub fn NetPack.moment(mut p: NetPack, time: f64)
```

`now`: about when it must have been. More than a minute from there is a lie.

```blood
pub fn NetRead.moment(mut r: NetRead, now: f64) -> f64
```

Where one thing was at the last moments. Copy, so it fits into `games.Parts`.

```blood
pub struct NetTrack { times: [f64; 12] = [0.0; 12], places: [V3; 12] = [V3 {}; 12], spins: [Spin; 12] = [Spin {}; 12], pub count: u64 = 0 }
```

News of a place. In any order: old ones are sorted in.

```blood
pub fn NetTrack.put(mut t: NetTrack, time: f64, place: V3, spin: Spin = Spin
```

Forgets everything: it was put somewhere else and shall not fly there.

```blood
pub fn NetTrack.clear(mut t: NetTrack)
```

Where it was at a time. When news is missing it goes on for a quarter of a second as it did, and then waits.

```blood
pub fn NetTrack.at(t: NetTrack, time: f64) -> (V3, Spin)
```

How quickly it goes then, for its legs.

```blood
pub fn NetTrack.speed(t: NetTrack, time: f64) -> V3
```

A client's own moves that the host has not confirmed.

```blood
pub struct NetMoves<M: std.Copy> {}
```

```blood
pub fn NetMoves.new<M: std.Copy>() -> NetMoves<M>
```

Remembers a move and gives back its number.

```blood
pub fn NetMoves.put<M: std.Copy>(mut m: NetMoves<M>, move_: M) -> u32
```

The host has done all moves up to this one.

```blood
pub fn NetMoves.heard<M: std.Copy>(mut m: NetMoves<M>, done: u32)
```

Those that the host has not done yet, oldest first.

```blood
pub fn NetMoves.waiting<M: std.Copy>(m: NetMoves<M>) -> Vec<M>
```

Puts the newest of them into a message, each with your own words.

```blood
pub fn NetMoves.write<M: std.Copy>(m: NetMoves<M>, mut p: NetPack, each: |mut NetPack, M| -> ())
```

The host's side of it: the moves of one client.

```blood
pub struct NetInbox<M: std.Copy> {, pub done: u32 }
```

```blood
pub fn NetInbox.new<M: std.Copy>() -> NetInbox<M>
```

Reads what `NetMoves.write` has written. Each move counts once, whatever is sent twice.

```blood
pub fn NetInbox.read<M: std.Copy>(mut b: NetInbox<M>, mut r: NetRead, each: |mut NetRead| -> M)
```

The next move to do. Take one in each step, and two when `waits` is more than 3.

```blood
pub fn NetInbox.next<M: std.Copy>(mut b: NetInbox<M>) -> Option<M>
```

```blood
pub fn NetInbox.waits<M: std.Copy>(b: NetInbox<M>) -> u64
```

Hides a small correction: what is shown goes over to what is true.

```blood
pub struct NetSoft { pub off: V3 = V3 {} }
```

```blood
pub fn NetSoft.jump(mut s: NetSoft, from: V3, to: V3)
```

```blood
pub fn NetSoft.step(mut s: NetSoft, seconds: f32)
```

In [`games/net_smooth.blood`](../../games/net_smooth.blood).
