# web

Fetching something from the web, beside the game: news, a list of the best, a level that somebody made. Windows for now; elsewhere every answer says so.

    let web = games.Web.new()
    let list = web.get("https://example.com/best.txt")               // only a number, to know the answer by
    let sent = web.post("https://example.com/score", "{\"points\": 120}", "application/json")
    while g.next() {
        while web.next() is .Some(a) {
            if a.n == list && a.code == 200u32 { show(a.text()) } else if a.code == 0u32 { say(a.why) }
        }
        ...
    }

`code` is what the server said, 200 for fine and 404 for not there; 0 when nobody answered, and `why` tells the reason. `https` is checked by Windows as in a browser. An answer may have up to `web.most` bytes.
Nothing is fetched unless the game asks for it. Do not put secrets into a game: whoever has the program can read them.


```blood
pub struct WebAnswer { pub n: u64, pub code: u32 = 0, pub bytes: Vec<u8> = [], pub why: str = "" }
```

```blood
pub fn WebAnswer.text(a: WebAnswer) -> str
```

```blood
pub struct Web { pub most: u64 = 20000000}
```

```blood
pub fn Web.new() -> Web
```

```blood
pub fn Web.waiting(w: Web) -> u64
```

```blood
pub fn Web.get(mut w: Web, url: str) -> u64 needs { Os, std.sys.Fs, std.sys.Env, std.sys.Stdio, std.Unsafe }
```

```blood
pub fn Web.post(mut w: Web, url: str, body: str, kind: str = "text/plain") -> u64 needs { Os, std.sys.Fs, std.sys.Env, std.sys.Stdio, std.Unsafe }
```

The next answer that came.

```blood
pub fn Web.next(mut w: Web) -> Option<WebAnswer> needs { Os }
```

In [`games/web.blood`](../../games/web.blood).
