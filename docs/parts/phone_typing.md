# phone_typing

The keyboard on the screen, and the clipboard of phones. A `TextField` and the fields of `Ui` bring the keyboard by themselves. For something of your own:

    g.keyboard()                                  // in each picture in which it should be there. It goes when nobody asks any more
    for t in g.keys.typed { ... }                 // letters and keys, as from any other keyboard

It covers the lower half of the screen, so a field to type into belongs into the upper one.
iPhone: every keyboard that gives finished letters. Android: letters, digits and signs of keyboards for Latin letters. Chinese, Japanese and Korean, which are put together
before they are finished, do not come through yet on either.


```blood
pub fn Game.keyboard(mut g: Game)
```

```blood
pub fn iphone_on_letters(this: u64, word: u64, words: u64)
```

```blood
pub fn iphone_on_erase(this: u64, word: u64)
```

In [`games/phone_typing.blood`](../../games/phone_typing.blood).
