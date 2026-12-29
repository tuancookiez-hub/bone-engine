# actions

What the player wants to do, in place of keys: one action has any number of keys and pad buttons, and the player can choose others.

    g.actions.put("jump", [games.KEY_SPACE, games.on_pad(games.PAD_A)])
    g.actions.put("gas", [games.KEY_W, games.TRIGGER_RIGHT])
    while g.next() {
        if g.did("jump") { hero.jump() }                 // only in the picture in which it began
        car.gas = g.strength("gas")                      // 0 to 1: a trigger gives all between

        if chosen { g.actions.listen("jump") }           // the next key or button that is pressed becomes the new one. Escape: never mind
        g.write(g.actions.name_of("jump"), 40.0, 40.0)   // "Space, A"
    }
    save.text("keys", g.actions.text())                  // and later: g.actions.read(save.get_text("keys") ?? "")


```blood
pub const STICK_LEFT: u32
```

```blood
pub const STICK_RIGHT: u32
```

```blood
pub const STICK_UP: u32
```

```blood
pub const STICK_DOWN: u32
```

```blood
pub const LOOK_LEFT: u32
```

```blood
pub const LOOK_RIGHT: u32
```

```blood
pub const LOOK_UP: u32
```

```blood
pub const LOOK_DOWN: u32
```

```blood
pub const TRIGGER_LEFT: u32
```

```blood
pub const TRIGGER_RIGHT: u32
```

A button of a game pad, for `Actions.put`.

```blood
pub fn on_pad(button: u32) -> u32
```

```blood
pub struct Actions {
    pub changed: bool = false
}
```

An action and what does it. Given again, it takes the place of the one before.

```blood
pub fn Actions.put(mut a: Actions, name: str, inputs: [u32])
```

Waits for the next key or button and gives it to this action, in place of its keys or of its buttons, whichever was pressed.

```blood
pub fn Actions.listen(mut a: Actions, name: str)
```

The action that waits, or nothing.

```blood
pub fn Actions.listening(a: Actions) -> Option<str>
```

As they were given by the game.

```blood
pub fn Actions.reset(mut a: Actions)
```

It began since the last picture.

```blood
pub fn Game.did(g: Game, name: str) -> bool
```

It goes on.

```blood
pub fn Game.does(g: Game, name: str) -> bool
```

It ended since the last picture.

```blood
pub fn Game.did_end(g: Game, name: str) -> bool
```

How strongly, from 0 to 1.

```blood
pub fn Game.strength(g: Game, name: str) -> f32
```

Two opposite ones as one number from -1 to 1: `g.between("left", "right")`.

```blood
pub fn Game.between(g: Game, less: str, more: str) -> f32
```

What does an action, for showing it: "Space, A".

```blood
pub fn Actions.name_of(a: Actions, name: str) -> str
```

All of them as a text, for a save file.

```blood
pub fn Actions.text(a: Actions) -> str
```

Takes what `text` gave. Actions that the game does not have any more are left out, and those that the text does not know stay as they are.

```blood
pub fn Actions.read(mut a: Actions, text: str)
```

The name of a key, button or stick, as it is printed on most of them.

```blood
pub fn input_name(input: u32) -> str
```

In [`games/actions.blood`](../../games/actions.blood).
