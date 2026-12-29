# phone_feel

What only a phone has: it can be felt, tilted and shared from, and its battery is small.

    g.buzz(.Firm)                                // a short knock in the hand. `.Good` and `.Bad` are patterns for won and lost
    let (x, y) = g.tilt()                        // -1 to 1: to the right and down the screen. 0, 0 on a PC, and lying flat
    g.limit = 60                                 // no more pictures a second than this. 30 for a quiet puzzle: the battery lasts longer
    if g.saves_power() { g.limit = 30; g.looks(.Least) }     // the player switched the phone to saving
    g.steady(60)                                 // draws 3D with fewer dots when the phone cannot keep up, and with more again later
    g.share("I reached level 12!")
    g.open_link("https://example.com")

On a PC, and where a phone has no such thing, nothing happens. A game in a view of an Android app has no page of its own: only `tilt`, `limit` and `steady` work there.


```blood
pub enum Buzz { Tick, Soft, Firm, Hard, Good, Bad }
```

```blood
pub fn Game.buzz(mut g: Game, how: Buzz = .Soft) needs { Os, std.Unsafe }
```

Opens a page in the phone's browser, or the store's page of an app. The game goes to the background.

```blood
pub fn Game.open_link(mut g: Game, link: str) needs { Os, std.Unsafe }
```

The phone's own page for sending words to somebody.

```blood
pub fn Game.share(mut g: Game, words: str) needs { Os, std.Unsafe }
```

Whether the player told the phone to save its battery. It is asked every few seconds.

```blood
pub fn Game.saves_power(mut g: Game) -> bool needs { Os, std.Unsafe }
```

How the phone is held, as the way a ball would roll over the screen: 1 is straight to that side. The first call switches the sensor on.

```blood
pub fn Game.tilt(mut g: Game) -> (f32, f32) needs { Os, std.Unsafe }
```

Keeps so many pictures a second by drawing 3D with fewer dots. Words and menus stay sharp. `g.space.sharp` before this call is the best it will try. 0 ends it.

```blood
pub fn Game.steady(mut g: Game, pictures: u32)
```

In [`games/phone_feel.blood`](../../games/phone_feel.blood).
