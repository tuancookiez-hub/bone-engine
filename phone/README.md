# A game as an app

The same game code runs on Windows, Android and the iPhone. Android draws with Vulkan, the iPhone with Metal. There is no Java, Swift or C to write.

**State:** everything here compiles for both phones. It has not run on a phone, an emulator or a simulator yet.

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

   The Android app is signed with a key for trying things out. For a store use your own.

## What a game should know

| | |
|---|---|
| `g.touch`, `g.fingers` | The first finger, and all of them. On the PC the pressed mouse is the only one |
| `g.thumbs` | The stick and buttons on the screen. They are `g.pads[0]`, so `g.steer()` works unchanged. `on_pc: true` shows them on the PC, for trying |
| `g.fit` | How the page lies on a screen of another shape: `.Whole` shows all of it and more of the world beside it, `.Fill` cuts two edges off, `.Wide` and `.High` keep one side |
| `g.screen`, `g.safe` | What of the page can be seen, and what of that is free of the camera's hole and round corners. Points and buttons belong into `g.safe` |
| `g.leaving` | True for one picture when the game goes out of sight: save now. `next` then waits. `g.came_back` is true in the first picture afterwards |
| `games.on_phone()` | Whether this is a phone |

## Inside an app made with Bone Native

The app has its own menus around the game, and both send each other words. `in_app` is an example.

1. `python phone/view.py examples/hello MY_APP` copies the engine and the game into `MY_APP/parts` and writes `MY_APP/game_door.blood`. Run it again after each change of the game.
2. In the app's `Info.plist`: `<key>BoneCanvas</key><true/>`.
3. In the app's `draw`: `v.canvas("game", !s.menu, bone.Style { flex: 1.0 }) { move news => .Game(move news) }`. While the second value is false the game rests. It rests by itself when the app goes out of sight or the view leaves the window.
4. Words: the game says `g.say("coins 3")`, and the app gets `.Says`. The app says `cmds.canvas_say("page/game", "again")`, and the game finds it in `g.heard()`.

Then build the app with Bone Native's `tools/android.sh` or `tools/iphone.sh`. This needs Blood 0.0.25 and the view `canvas`, which is in the branch `game-view` of Bone Native and not in a release yet. One game at a time.

## For work on the engine

- `games/os.blood` is the one place that asks the system. Its list says which function is for what.
- After a new line in `android.blood`, `iphone.blood` or the Metal lines of `Card`: `python phone/names.py`.
- After a change of a shader for pictures or shapes: `python games/shaders/build_metal.py`, besides `build.py`.
- Solid things on the iPhone have plainer shaders of their own, `games/shaders/phone_solid.*`.
