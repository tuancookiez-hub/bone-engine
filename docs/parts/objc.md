# objc

Objective-C for kits on the iPhone, from the game's own thread: a shop, scores, adverts. Games do not need it. The other half of this is `games/java.blood`.

    if games.objc_open() is .Some(o) {
        let bundle = o.send(o.class("NSBundle"), c"mainBundle")
        say(o.read(o.send(bundle, c"bundleIdentifier")))
        o.close()                                                  // always: whatever was not held is gone afterwards
    }

An object is a number, 0 is none, and asking 0 for something gives 0. iOS stops the app when an object does not know what it is asked, so look the names up.

Apple answers through delegates, on any thread. `ear` makes one that hears the methods you name. What it hears waits in it until the kit asks:

    let ear = o.ear("MyKitEar", [c"request:didFailWithError:"])    // once, and kept. The name must be your kit's own
    let _ = o.send(request, c"setDelegate:", ear)
    while o.next(ear) is .Some(h) { say(h.name); o.done(h) }       // h.a, h.b, h.c are what came with it, held until `done`

Such a method may give nothing back, and may be handed objects only, three at most. Whatever opens a page or belongs to the screen goes through `on_main`.


```blood
pub struct Objc {}
```

```blood
pub struct ObjcHeard { pub name: str, pub a: u64 = 0, pub b: u64 = 0, pub c: u64 = 0 }
```

Nothing on other systems.

```blood
pub fn objc_open() -> Option<Objc> needs { Os }
```

```blood
pub fn Objc.close(o: Objc) needs { Os }
```

0 when the app was linked without its framework: see `frameworks` in kit.json.

```blood
pub fn Objc.class(o: Objc, name: str) -> u64 needs { Os, std.Unsafe }
```

```blood
pub fn Objc.words(o: Objc, words: str) -> u64 needs { Os }
```

```blood
pub fn Objc.read(o: Objc, words: u64) -> str needs { Os, std.Unsafe }
```

Asks an object. What it gives may be an object, a whole number, or a truth in the lowest byte: see `yes`.

```blood
pub fn Objc.send(o: Objc, to: u64, name: std.ffi.CStr, a: u64 = 0, b: u64 = 0, c: u64 = 0, d: u64 = 0, e: u64 = 0) -> u64 needs { Os }
```

Whether it understands this, for what only newer phones have.

```blood
pub fn Objc.knows(o: Objc, to: u64, name: std.ffi.CStr) -> bool needs { Os }
```

Hands over a number with a point.

```blood
pub fn Objc.give_real(o: Objc, to: u64, name: std.ffi.CStr, v: f64) needs { Os }
```

```blood
pub fn Objc.yes(o: Objc, to: u64, name: std.ffi.CStr, a: u64 = 0) -> bool needs { Os }
```

```blood
pub fn Objc.real(o: Objc, to: u64, name: std.ffi.CStr) -> f64 needs { Os }
```

`count` and `objectAtIndex:` of an `NSArray`.

```blood
pub fn Objc.count(o: Objc, list: u64) -> u64 needs { Os }
```

```blood
pub fn Objc.at(o: Objc, list: u64, i: u64) -> u64 needs { Os }
```

Keeps an object beyond `close`, until `drop`. What `new` and `init...` give is held already.

```blood
pub fn Objc.hold(o: Objc, x: u64) -> u64 needs { Os }
```

```blood
pub fn Objc.drop(o: Objc, x: u64) needs { Os }
```

Asks it on the main thread, a moment later. For methods with one object or none.

```blood
pub fn Objc.on_main(o: Objc, to: u64, name: std.ffi.CStr, with: u64 = 0) needs { Os }
```

The same for any method, with whole numbers, truths and up to all it wants. What it gives is lost. False: it does not know this method.

```blood
pub fn Objc.call_main(o: Objc, to: u64, name: std.ffi.CStr, with: [u64]) -> bool needs { Os, std.Unsafe }
```

The window of the game, and the page in it that other pages can be shown from. 0 while the game is not to be seen.

```blood
pub fn Objc.window(o: Objc, g: Game) -> u64 needs { Os }
```

```blood
pub fn Objc.page(o: Objc, g: Game) -> u64 needs { Os }
```

The bytes of an `NSData`.

```blood
pub fn Objc.bytes(o: Objc, data: u64) -> Vec<u8> needs { Os, std.Unsafe }
```

An object that hears these methods. It lives as long as the app.

```blood
pub fn Objc.ear(o: Objc, name: str, methods: [std.ffi.CStr]) -> u64 needs { Os, std.Unsafe }
```

A block, for methods that answer through one and not through a delegate. The ear hears it under this name. `objects` is how many objects it is handed, three at most, before anything else. It lives as long as the app and can be used again and again, so make each one once.

```blood
pub fn Objc.block(o: Objc, ear: u64, name: std.ffi.CStr, objects: u64) -> u64 needs { Os, std.Unsafe }
```

What was heard next, the oldest first.

```blood
pub fn Objc.next(o: Objc, ear: u64) -> Option<ObjcHeard> needs { Os }
```

```blood
pub fn Objc.done(o: Objc, h: ObjcHeard) needs { Os }
```

```blood
pub fn objc_on_ear(this: u64, word: u64, a: u64, b: u64, c: u64)
```

```blood
pub fn objc_on_block(block: u64, a: u64, b: u64, c: u64)
```

In [`games/objc.blood`](../../games/objc.blood).
