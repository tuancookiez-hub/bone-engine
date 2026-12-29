# text_field_clip

The clipboard of Windows, the Mac, Linux and phones, for words: `games.clip_read()` and `games.clip_write("...")`.


The words on the clipboard, or nothing when there are none.

```blood
pub fn clip_read() -> str needs { Os, std.Unsafe }
```

```blood
pub fn clip_write(words: str) needs { Os, std.Unsafe }
```

In [`games/text_field_clip.blood`](../../games/text_field_clip.blood).
