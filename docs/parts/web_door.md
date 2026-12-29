# web_door

The browser. `web/app.py` makes a folder that any web server can give out: the page, the game as WebAssembly, and its files. A game does not use this file itself.

The game's loop stays as it is: when a picture is done, the browser lets the whole program rest until the next one. That takes a browser that knows "JavaScript Promise Integration".
There is 2D, words, menus, sound, keys, mouse, fingers and game pads. 3D and the shaders of a game's own are not there yet.


Before the game: called by what `web/app.py` writes.

```blood
pub fn web_begin() -> u64 needs { Os, std.Unsafe }
```

Words for the page: why something is not there.

```blood
pub fn web_say(words: str) needs { OsWeb }
```

In [`games/web_door.blood`](../../games/web_door.blood).
