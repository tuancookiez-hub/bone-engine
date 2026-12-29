# java

Android's Java for kits, from the game's own thread: a shop, scores, adverts. Games do not need it.

    if games.java_open() is .Some(j) {
        let words = j.object(j.page(), c"getPackageName", c"()Ljava/lang/String;", [0])
        say(j.read(words))
        j.close()                                                  // always: whatever was not held is gone afterwards
    }

Android answers through listeners, on any thread. With "ears" in the `classes` of a kit's kit.json, `ear` makes one for any interface. What it hears waits in a queue until the kit asks:

    let queue = j.queue()                                          // once, and kept
    j.none(client, c"start", c"(Lcom/example/Listener;)V", [j.ear("com.example.Listener", "started", queue)])
    while j.next(queue) is .Some(h) { if h.tag == "started" { let code = j.whole(j.item(h.args, 0), c"getCode", c"()I", [0]) } }

An object is a number, 0 is none, and asking 0 for something gives 0. `with` is never empty: `[0]` when there is nothing to hand over. A failure of Java is written nowhere and gives 0.


```blood
pub struct Java {}
```

What a listener was told: the tag that it was given, the method, and a list of what came with it.

```blood
pub struct JavaHeard { pub tag: str, pub name: str, pub args: u64 }
```

Nothing on other systems, or while the app has no page.

```blood
pub fn java_open() -> Option<Java> needs { Os, std.Unsafe }
```

```blood
pub fn Java.close(j: Java) needs { Os, std.Unsafe }
```

The page of the app, an `Activity`.

```blood
pub fn Java.page(j: Java) -> u64
```

```blood
pub fn Java.words(j: Java, words: str) -> u64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.read(j: Java, words: u64) -> str needs { Os, std.Unsafe }
```

A class by its name with points, also of the app and its libraries.

```blood
pub fn Java.class(j: Java, name: str) -> u64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.make(j: Java, class: str, types: std.ffi.CStr, with: [u64]) -> u64 needs { Os, std.Unsafe }
```

A function of a class that gives an object.

```blood
pub fn Java.of_class(j: Java, class: str, name: std.ffi.CStr, types: std.ffi.CStr, with: [u64]) -> u64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.object(j: Java, o: u64, name: std.ffi.CStr, types: std.ffi.CStr, with: [u64]) -> u64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.none(j: Java, o: u64, name: std.ffi.CStr, types: std.ffi.CStr, with: [u64]) needs { Os, std.Unsafe }
```

An `int`, with its sign.

```blood
pub fn Java.whole(j: Java, o: u64, name: std.ffi.CStr, types: std.ffi.CStr, with: [u64]) -> i64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.long(j: Java, o: u64, name: std.ffi.CStr, types: std.ffi.CStr, with: [u64]) -> i64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.yes(j: Java, o: u64, name: std.ffi.CStr, types: std.ffi.CStr, with: [u64]) -> bool needs { Os, std.Unsafe }
```

Keeps an object beyond `close`, until `drop`.

```blood
pub fn Java.hold(j: Java, o: u64) -> u64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.drop(j: Java, o: u64) needs { Os, std.Unsafe }
```

One of a Java array of objects.

```blood
pub fn Java.item(j: Java, list: u64, i: u64) -> u64 needs { Os, std.Unsafe }
```

How long a `java.util.List` is, and one of it.

```blood
pub fn Java.count(j: Java, list: u64) -> u64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.at(j: Java, list: u64, i: u64) -> u64 needs { Os, std.Unsafe }
```

Where listeners put what they hear. Held already.

```blood
pub fn Java.queue(j: Java) -> u64 needs { Os, std.Unsafe }
```

A listener for an interface.

```blood
pub fn Java.ear(j: Java, interface_: str, tag: str, queue: u64) -> u64 needs { Os, std.Unsafe }
```

```blood
pub fn Java.next(j: Java, queue: u64) -> Option<JavaHeard> needs { Os, std.Unsafe }
```

Calls a method on the thread of the page, which everything that opens a page or a view wants. What it gives comes into the queue with this tag and the name "run", in place of the list. `with` are objects only. False: there is no such method.

```blood
pub fn Java.on_page(j: Java, o: u64, name: std.ffi.CStr, types: std.ffi.CStr, with: [u64], tag: str, queue: u64) -> bool needs { Os, std.Unsafe }
```

In [`games/java.blood`](../../games/java.blood).
