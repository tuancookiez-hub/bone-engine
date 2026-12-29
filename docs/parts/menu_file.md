# menu_file

Menus as small text files that end in `.menu`, made in the editor or by hand. The game says what happens, the file how it looks:

    title Paused
    button go Go on
    slider music Music
    tick full Full screen
    choice language Language | English | Deutsch
    row
    button save Save
    button quit Quit
    done

    let paused = g.menu_file("paused.menu")
    let set = games.MenuValues {}
    set.put("music", 0.7)
    ...
    if menu.show(paused, mut g, mut set) is .Some(id) { match id { "go" => ..., "quit" => ..., _ => {} } }        // what was pressed or changed, by its name
    g.music_loud(set.get("music"))

The second word is the name for the game; the rest is what the player reads. `title`, `words`, `gap`, `row`, `column`, `grid 3` and `done` have no name. With `g.words`, the words may be names of texts.


```blood
pub struct MenuLine { pub kind: str, pub id: str = "", pub words: str = "" }
```

```blood
pub struct MenuFile { pub lines: Vec<MenuLine> = [] }
```

```blood
pub const MENU_KINDS: [str; 11]
```

Sliders from 0 to 1, ticks 0 or 1, choices the number of the line.

```blood
pub struct MenuValues {, f32)> = [] }
```

```blood
pub fn MenuValues.new() -> MenuValues
```

```blood
pub fn MenuValues.get(v: MenuValues, id: str) -> f32
```

```blood
pub fn MenuValues.put(mut v: MenuValues, id: str, to: f32)
```

```blood
pub fn MenuFile.read(text: str) -> MenuFile
```

```blood
pub fn MenuFile.text(f: MenuFile) -> str
```

```blood
pub fn Game.menu_file(g: Game, name: str) -> MenuFile needs { Machine }
```

```blood
pub fn Menu.show(mut m: Menu, f: MenuFile, mut g: Game, mut v: MenuValues, place: MenuPlace = MenuPlace {}) -> Option<str> needs { Machine }
```

In [`games/menu_file.blood`](../../games/menu_file.blood).
