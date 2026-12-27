# Bone Engine: brief for every helper

**Goal.** What Bevy gives for 2D games, in Blood: "bone native bevy edition". The product is the ENGINE in `games/`; examples only show it. Natively on Windows now, phones later, so
keep everything that asks Windows for something apart from what only calculates.

**Rules**
- Only Blood: no C, no other language, no library beyond Windows' own (`user32`, `kernel32`, `winmm`, `vulkan-1`). GLSL only for shaders in `games/shaders`.
- Ordinary game code stays short. The game's loop is `while g.next() { ... g.show() }`; systems are plain functions called in order; the world of a game is a struct with
  `games.Parts<T>` (see `games/entities.blood`). Closures cannot be stored and trait methods cannot declare `needs`, so do not build a registry of callbacks.
- Speed is the point: no memory taken in every picture once warm, plain numbers next to each other. `survivors trial 50000 300` must not get slower.
- Style as in `games/entities.blood` and `games/grid.blood`: plain words in names and comments, `///` with a short sample on top of each file, small files, no file over 600 lines.
- Names are shared by the whole namespace `games`, also private ones and those in tests: begin private helpers with your part's word (`text_`, `sound_`, `sprite_`, `rule_`).
- Tests in `games/<part>_tests.blood`, one per behaviour. No long test matrices.

**Traps already paid for:** no `as`; number suffixes `1u32`; `mut` again at the call; `let` can change, parameters cannot (`let f = before`); generic parts need `T: std.Copy` and `.clone()`
to push; `Vec.pop` can fail; two fields of one struct can be lent to a function side by side but not inside a closure; `provide { games.Card }` needs an outer `provide { std.Unsafe }`; list
symbols of Windows in `games/package.blood`. `skill_view(name="blood-development")` has more.

**Tools**
- `powershell -NoProfile -ExecutionPolicy Bypass -File b.ps1 check --all-errors` | `test` | `build example_text.main --release -o out/text.exe` from the root of your worktree.
- `blood guide TOPIC`, `blood map --sig 'std.f32.*'` with `/e/blood-tools/blood-0.0.24/x/bin` on the PATH.
- Look at your work: `out/text.exe shot F:/.../out/text.bmp`, `ffmpeg` to PNG, `vision_analyze`. Never open a window that takes the keyboard from the user (only `shot`). No sound out loud.
- The PC is busy: one build at a time, no command over 4 minutes, no search over whole drives.

**Done means:** check and all tests pass, the example shows the part and was looked at, committed on your branch (never push or merge). The board, `F:/bone-games-swarm/board/<part>.md`, says in
plain words what you made, how it is used, what is missing or not tried, and what you need from others' files.
