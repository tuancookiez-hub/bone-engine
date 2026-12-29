# os

Everything that the engine asks the system for goes through the few functions of this file. Each system has a file of its own behind them:
`windows.blood`, `mac.blood`, `linux.blood`, `android.blood` and `iphone.blood`. The code of the others is left out when a game is built.
Which one it is says `system()` in `system.blood`; here `std.os.target()` is asked first, because only after that question does Blood leave code out.

| What | Function |
|---|---|
| A window, or the place on the phone's screen | `os_open`, `os_close` |
| What happened: keys, mouse, fingers, out of sight and back | `os_news` |
| Game pads | `os_pads` |
| A little rest | `os_pause` |
| A file of the game. Where saved progress belongs, a phone's door writes into the setting `BONE_HOME` | `os_file` |
| A font that is always there | `os_font` |
| The player's language | `os_language` |
| Sound; on Windows it is `sound_windows.blood` | `os_sound`, `os_sound_end` |

The graphics card is apart from this: `vulkan.blood` on Windows, Linux and Android, `metal.blood` on Apple's systems.


```blood
pub fn os_pause(ms: u32) needs { Os }
```

The language in which the player uses the system, as "de-DE". On phones the door writes it into the setting `BONE_LANGUAGE`, on Mac and Linux it is in `LANG`.

```blood
pub fn os_language() -> str needs { Os, std.sys.Env, std.Unsafe }
```

In [`games/os.blood`](../../games/os.blood).
