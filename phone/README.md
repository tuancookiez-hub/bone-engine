# A game as an app

The same game code runs on Windows, Mac, Linux, Android and the iPhone. Android draws with Vulkan, the iPhone with Metal, and both show the same looks as a PC. There is no Java, Swift or C to write.

**State:** the examples hello, solid, looks and models ran in the Android emulator and the iPhone simulator, and hello inside a Bone Native app. A real phone has not been tried, and nobody has listened to the sound yet.

## In four steps

1. Put the game into `play`, and let `main` call it. Phones begin in `play`.

   ```blood
   pub fn main() -> u8 {
       provide { std.sys.Host, std.tasks.PoolTasks, std.Unsafe } { provide { games.Os, games.Card, games.Audio } { play() } }
       0u8
   }

   pub fn play() needs { games.Machine } {
       let g = games.Game.start("Coins")
       g.thumbs = games.Thumbs { buttons: [games.PAD_A] }   // a stick and a button on the screen
       while g.next() { ... g.show() }
   }
   ```

2. Put pictures and sounds into the folder `assets` of the game. `g.image("hero.png")` finds them on phones too, and `g.file("level.txt")` gives any other file.

3. Say what the app is, in `app.json` beside `package.blood`. Every entry may be left out. `turn` is `landscape`, `portrait` or `any`. An `icon.png` of 1024 by 1024 becomes the icon.

   ```json
   { "name": "Coins", "id": "com.example.coins", "version": "1.0", "build": 1, "turn": "landscape" }
   ```

4. Build it.

   ```sh
   phone/android.sh examples/hello         # out/phone/hello-android/hello.apk, needs the Android SDK and NDK
   phone/iphone.sh sim examples/hello      # on a Mac: out/phone/hello-iphone/sim/Hello.app
   phone/iphone.sh phone examples/hello    # for a real iPhone; sign it with your own certificate
   ```

   The Android app is signed with a key for trying things out.

5. For the stores, with an `icon.png` and your own keys: `phone/store.sh android examples/hello` makes the `.aab` for Google Play, `phone/store.sh iphone examples/hello` the archive for the App Store, and
   sends it to TestFlight when you give it your team. What they need stands at the top of the file. Not run yet.

## What a game should know

| | |
|---|---|
| `g.touch`, `g.fingers` | The first finger, and all of them. On the PC the pressed mouse is the only one |
| `g.thumbs` | The stick and buttons on the screen. They are `g.pads[0]`, so `g.steer()` works unchanged. `on_pc: true` shows them on the PC, for trying |
| `g.fit` | How the page lies on a screen of another shape: `.Whole` shows all of it and more of the world beside it, `.Fill` cuts two edges off, `.Wide` and `.High` keep one side |
| `g.screen`, `g.safe` | What of the page can be seen, and what of that is free of the camera's hole and round corners. Points and buttons belong into `g.safe` |
| `g.leaving` | True for one picture when the game goes out of sight: save now. `next` then waits. `g.came_back` is true in the first picture afterwards |
| `games.Gestures` | Tap, double tap, long press, wipe, and two fingers that pull, turn or enlarge: `games/gestures.blood` |
| `g.buzz(.Firm)`, `g.tilt()` | A knock in the hand, and how the phone is held |
| `g.limit = 60`, `g.steady(60)`, `g.saves_power()` | No more pictures than that; 3D with fewer dots when the phone is too slow; whether the player saves the battery |
| `games.Loading` | Pictures, models and sounds loaded beside the game, with a page that shows how far it is: `games/loading.blood` |
| `games.TextField`, `games.clip_read()` | The keyboard on the screen comes by itself while a field is typed into, and the clipboard is the phone's. The keyboard covers the lower half |
| `g.remind("id", "title", "text", secs)`, `g.remind_daily`, `g.reminded()` | Reminders when the game is closed: `games/phone_remind.blood`. Android needs `"reminders": true` in app.json |
| Kit `scores` | Lists of the best and achievements, with Game Center and Google Play Games: [kits](../kits/README.md) |
| Kit `shop` | Buying in the App Store and in Google Play: [kits](../kits/README.md) |
| `g.share("...")`, `g.open_link("...")` | The phone's own page for sending words, and its browser |
| `games.on_phone()`, `games.system()` | Whether this is a phone, and which system: `.Windows`, `.Mac`, `.Linux`, `.Android`, `.Iphone` |
| `g.looks(.Full)` | Everything that a PC shows. A phone begins with `.Phone`: no shade in corners, two steps of the sun's shadow instead of four. `.Least` is for old ones. See `games/phone_looks.blood` |

## Inside an app made with Bone Native

The app has its own menus around the game, and both send each other words. `in_app` is an example.

1. `python phone/view.py examples/hello MY_APP` copies the engine and the game into `MY_APP/parts` and writes `MY_APP/game_door.blood`. Run it again after each change of the game.
2. In the app's `Info.plist`: `<key>BoneCanvas</key><true/>`.
3. In the app's `draw`: `v.canvas("game", !s.menu, bone.Style { flex: 1.0 }) { move news => .Game(move news) }`. While the second value is false the game rests. It rests by itself when the app goes out of sight or the view leaves the window.
4. Words: the game says `g.say("coins 3")`, and the app gets `.Says`. The app says `cmds.canvas_say("page/game", "again")`, and the game finds it in `g.heard()`.

Then build the app with Bone Native's `tools/android.sh` or `tools/iphone.sh`. This needs Blood 0.0.26 and the view `canvas`, which is in the branch `game-view` of Bone Native and not in a release yet. One game at a time.

## For work on the engine

- `games/os.blood` is the one place that asks the system. Its list says which function is for what.
- After a new line in `android.blood`, `iphone.blood`, `mac.blood`, `linux.blood` or the Metal lines of `Card`: `python phone/names.py`.
- After a change of any shader: `python games/shaders/build_metal.py`, besides `build.py`. Both read the same list and the same GLSL.
- 3D gives its orders through `card_orders.blood` and `solid_make.blood`, which speak Vulkan or Metal. Add new looks through these and they work on both.
- Ask `std.os.target()` first when a function belongs to one system: only then does Blood leave the others out. It counts the iPhone as a Mac and Android as Linux; `PHONE_APP` tells them apart, and the scripts here set it in their copy.
- A game that stops on a fault says why: `adb logcat -s game`, or the console of `simctl launch --console`.

## Mac and Linux

`blood build example_hello.main --release` on that system makes the game, with `assets` beside it as on Windows.

- Mac: a window through AppKit, Metal, sound, keys, mouse, typing, clipboard, game pads. Command with Q or W ends the game. Inside an `.app`, files are found in its resources.
- Linux: a window through X11, which desktops with Wayland offer as well, Vulkan, sound through ALSA, which PipeWire and PulseAudio answer. Pads are read as `/dev/input/js0` to `js3`, with the buttons of an Xbox pad.
- Keys are told by their place, so W, A, S and D lie together on every keyboard. Typed letters follow the keyboard's own writing.
