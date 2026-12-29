# Bone Engine: what is to be done

What Godot and Bevy have and we do not, with an order to build it in: [PARITY.md](PARITY.md).

`[ ]` not started, `[~]` partly (what is missing), `[x]` seen working after its last edit, `[-]` dropped (why).

What belongs in the core and what becomes a kit: [CORE-AND-KITS.md](CORE-AND-KITS.md).

## Decided
- Close the whole gap; core and kits by what real games use (owner, 29 December). Build first, test when the owner says so.
- **For now the main aim is mobile games (owner, 29 December).** What a phone game needs comes before the rest of the list.
- All in Blood, straight to the graphics card. Natively on the PC first, phones later, no simulators for now (owner).
- **The engine is the product (owner, 28 December).** Games here are only examples and measurements.
- 2D and 3D (owner, 28 December). On top of Bone Native, which never needs it. No more races and no test rounds: build features (owner, 28 December).
- Rivals: Bevy and Godot. No Unity (owner).
- The measure for speed: a survivors game "with infinite scaling that doesnt lag when crazy things happen on screen" (owner).
  Target: 50,000 enemies that chase, push each other apart and are hit, at 60 pictures a second on the owner's PC (RTX 3070, 12 threads).
  Beyond the limit, sparks are left out before the speed drops.
- The name is Bone Engine (owner).

## Wave 1: the horde
- [x] Window, touch and mouse, pictures in one go (`games/`)
- [x] Fair race against Bevy and Godot (`bench/race.py`, `out/race2.txt`)
- [x] Grid of neighbours (`games/grid.blood`)
- [x] Camera that follows, on a page without an end
- [~] Keys held down, for walking: built, nobody has walked with them yet
- [~] Survivors: player, enemies that chase and push apart, bullets, hits, gems, levels. Missing: a choice at each level, more weapons, start and end screens
- [~] Work spread over all cores: the foes' walking; bolts, grid and drawing still run on one
- [~] Sparks and damage numbers with a limit that protects the speed: built, the lowering itself not yet watched
- [~] The same horde in Bevy, and the race (`rival-bevy/src/bin/horde.rs`, `bench/horde.py`): two rounds, both before other programs, PC about half busy, pictures a second.
  1,000: Blood 1941 and 2964, Bevy 354 and 361. 10,000: 1255 and 1265, 80 and 88. 50,000: 256 and 277, 18 and 19. 100,000: 116 (one round), 10 and 13.
  Kills differ by less than 0.4 %. Bevy with every foe handed over, also those outside: 50,000 at 4 and 5. Not tried: drawing in Bevy with a shader of one's own
- [~] Single slow pictures: they came from waiting for a core another program held. The game goes before other programs while it is played (`bench/hitches.py`:
  worst picture 8 instead of 56 ms at 94 % load, none too slow). Not yet felt by a player. In races every rival gets the same priority

First trial, 28 December, three rounds, PC 60 % busy with other programs, pictures a second: 10,000 foes 639 to 835, 50,000 39 to 166 (214 in a run just before),
100,000 32 to 90, 200,000 14 to 29. The last round was much slower in all sizes, so something else took the processor.

## Wave 2: what Bevy gives, in Blood (2D)
Each part: written, tested, one small example of its own, and the horde race again.
- [x] Entities and components (`games/entities.blood`): 100,000 walked in 0.20 ms, plain arrays 0.03
- [~] Systems and their order: plain functions called in order, fixed steps (`clock.blood`). Missing: help for going through parts on all cores
- [x] Resources (fields of the world), messages between systems (`messages.blood`)
- [x] A short start: `Game.start`, `image`, `sound`, `font`, `write`, `play` on one object (`games/start.blood`), a whole game in 31 lines (`examples/hello`). Every part is still a file that can be left out.
  Seen: the pictures it takes of itself. Not tried: walking and the coin's sound by hand, `sound` and `font` with files of one's own
- [x] Parents and children, transforms (`family.blood`)
- [x] Sprites: PNG files, sheets, flipping, order in depth, several sheets at once
- [x] Camera: follow, zoom, turn, shake
- [x] Text: .ttf, .otf, .ttc, pairs and ligatures, right to left, joined scripts, emoji, fallback fonts, fields to type into. IME not tried
- [~] Sound: WAV, Ogg, MP3, its own thread, places, rooms and echo. Nobody has heard it yet
- [~] Input: keys, mouse, game pads. No pad and no key tried by hand
- [x] States: menu, play, pause
- [x] Animation from frames, easing, timers
- [x] Shapes and lines, tile maps. Missing: polygons, files of the Tiled editor
- [x] Physics in 2D: also tips, rolls, sleeps, hinges, ropes and springs. One core
- [x] Particles with a limit that protects the speed
- [~] Buttons and panels in the game; saved progress. Not clicked by hand yet
- [x] The horde written with the engine's own entities (`survivors/parts.blood`), raced against Bevy (`out/horde-28dec.txt`), 28 December, 3 rounds in turns, median pictures a second:
  10,000: entities 922, plain lists 1231, Bevy 94. 50,000: 217, 271 and 23. What helped: `sweep` looks only at who went, `line_up` puts kinds in one order. What is left at 50,000: about 0.4 ms of
  bookkeeping and 0.35 ms of drawing; moving the foes on all cores is 2.5 ms in both.
  Still open there: the foe count and level lie behind the foes
- [x] README and one example for each part (`README.md`, `examples/`). The entity sample is also a test

## Wave 3: 3D (the owner needs it, before phones)
- [x] Camera, turns, shapes (box, ball, floor), many things for each model, depth, 4 samples for each dot, sun with soft shadows, 16 lamps, metal and paint, haze, 2D over it
  (`space`, `mesh`, `solid`, `solid_card`, `examples/solid`)
- [-] Race: Bevy's `many_cubes` against the same scene here: no more numbers (owner)
- [x] Models from glTF files, with their pictures; pictures that repeat and get smaller far away. Also faces that change (morph targets) and colours of corners. Missing: packed shapes
- [x] Figures with bones that move, on all cores, one animation going over into the next, legs and arms apart, looking, reaching
- [x] Leaving out what the camera, the sun and lamps do not see (`solid_see`)
- [x] Physics, rays, joints and a character that walks, in 3D. Also bodies of several shapes, all cores, water, cars, rag dolls. Not played by hand
- [x] Sky for every hour or from a picture, light and mirroring from it, glow, grading, see-through and cut-out things, bumps, 1024 lamps with cones and shadows, sun shadows in four steps,
  shade in corners, haze near the ground, particles in 3D, lines and rays (`sky`, `glow`, `solid*`, `particles3`, `examples/looks`). Seen in pictures it took of itself.
  Missing: mirrors of nearby things, light that bounces off things, decals, shafts of light, shadows of glass, sorting glass against particles

## Editor and scenes
- [x] Scene files, loading, showing, changing, inner scenes; sky and light, surfaces, animations, particles, sounds, joints, walkers
- [~] The editor: 3D, 2D, tile maps, playing, new projects, pieces, all of the scene file, files renamed, moved and into the bin. Pressed by script, not by hand yet
- [x] Panels and fields for tools and games (`scene_ui`), with letters of every keyboard and the clipboard of Windows
- [x] Trying programs with made-up clicks (`scene_act`)

## Wave 4
- [~] Phones, also inside a Bone Native screen: seen in Android's emulator and the iPhone's simulator with all looks. Missing: a real phone. After coming back, `models` was black once in the emulator
- [~] Mac and Linux: seen on cloud machines. Missing: game pads, sound heard
- [x] Finding ways, crowds, moods and plans, several languages (`path*`, `mood`, `plan`, `words`)
- [~] Network (`net*`): two programs on one computer. Missing: two computers, encryption
- [~] After joining on 28 December only Windows was run again; the phones were compiled
- [-] Upgrades, menus and sounds for the survivors game, match three as a finished game: the engine comes first (owner)

## Closing the gap (from 29 December)
- [x] Research: 58 Godot games, 40 Bevy projects, 180 Steam pages (`CORE-AND-KITS.md`; raw counts in `out/research`)
- [x] Seen in pictures of `examples/basics`: flat camera, words, bars and trails in 3D, free shapes, curves, noise, menus that place themselves, a 2D runner on tiles, collision shapes, own shaders
- [~] Built, only compiled: holding the mouse, full screen, changing keys, menus by keys and pad, rumble, dropped files, giving models back, watching files, sound variety, icon, pointer
- [x] Found on the way: on Mac and iPhone every model lost its paint (`solid_repaint`). Put right, not run there

### First: mobile games
- [~] `g.buzz`, `g.tilt`, `g.share`, `g.open_link`, `g.saves_power` (`phone_feel`, `android_feel`, `iphone_feel`): compiled for both phones, not run
- [~] Gestures: tap, double tap, long press, wipe, two fingers (`gestures`): compiled, not tried
- [~] Fewer dots for 3D (`g.space.sharp`): seen on Windows at 0.6. Phones begin with 0.8. `g.steady` and `g.limit`: compiled, not run
- [~] Own shaders on iPhone and Mac (`own.py` writes a `.metal` beside the `.spv`): the text was not yet read by Apple's compiler
- [~] Loading in the background with a loading screen (`loading`): built, not run
- [x] Packed pictures (`packed`): a quarter of the memory, made while loading. BC7 seen on Windows, ASTC decoded by another program, not on a phone
- [~] Keyboard on the screen and the clipboard (`phone_typing`): built, not run. Missing: Chinese, Japanese, Korean; moving a field away from under the keyboard
- [~] One command for a finished app for both stores (`phone/store.sh`): the iPhone part follows Bone Native's TestFlight script; not run
- [~] Reminders when the game is closed (`phone_remind`), and the Java classes Android needs for them, written by Blood (`phone/classes.blood`, from Bone Native): compiled for both phones, not run
- [~] The first kit, `kits/shop`: buying in both stores. Compiled for both phones, nothing bought yet. `kits/README.md` tells how others make one; `java.blood` and `objc.blood` are what kits stand on
- [~] The second kit, `kits/scores`: lists of the best and achievements of Game Center and Google Play Games. Compiled for both phones, nothing sent yet
- [ ] Kit for adverts: the owner has to say which company
- [ ] With the first build for a real iPhone: Bone Native went back to Blood 0.0.25, because 0.0.26 could not link its app for a real iPhone with `--lto=full`. We use 0.0.26 without `--lto` and without `--symbols`, so it may not concern us, but nobody has tried
- [ ] Older Android phones without good Vulkan (I2)
- [ ] When the owner says test: a real iPhone and a real Android phone (J3)

### After that
- [x] Files of other tools: maps of Tiled (`tiles_file`), drawings of Aseprite (`image_ase`), `.obj` models (`obj`), translations as CSV (`words_files`); ground that chooses its own edges (`tiles_edge`), words that move or have a line (`text_move`). Seen in `examples/files`
- [~] Written, compiled, never tried: LDtk maps, gettext, locked and packed saves (`save_lock`), who got, lost or changed a part (`entities_news`), equaliser, chorus and squeeze (`sound_shape`), movement taken from the animation and animations borrowed from another figure (`skin_travel`)
- [x] Several cameras (`screens`): split screen for up to four, mirrors, still water, screens in the world and maps in the corner. Seen in `examples/cameras`; for Mac and phones only compiled. Missing: small screens still cost as much as large ones
- [x] Shade in corners no longer goes to black close to the camera
- [x] 2D lamps with soft shadows (`lights2`, `examples/night`); decals (`decal`), simpler models far away (`mesh_simpler`), wire view (`examples/range`); nearby things mirrored, focus, blur of quick turns, smoother edges (`glow`, `examples/lens`). Seen on Windows
- [~] Written, never tried: `each_wide` for rules on all cores, `replay` to record and play again, halting and single steps
- [x] Cloth (`cloth`), models that change (`model_change`), trees and divided panes in menus (`menu_more`). Seen in `examples/room`
- [~] Written, never tried: carrying things between fields, screens and file dialogs on Windows (`window_ask`), crash report and kept card programs (`crash`), packs (`pack`), glTF writing (`gltf_write`), going back in the physics (`step_back`), jumps in ways (`path_jump`), a program without a window (`quiet`)
- [x] The editor makes animations over time (`.time`, `scene_time`) and menus (`.menu`, `menu_file`). Seen by script, not pressed by hand
- [x] `mygame film OUT.avi 10` (`film`), lessons (`docs/GUIDE.md`, `examples/lesson`), a page for every part (`docs/parts`, made by `docs/parts.py`), "Make the game" in the editor. Tried on Windows
- [x] Things that never move stay on the card (`still`), shafts of light (`glow`), cartoon and lacquer (`Paint.kind`), blocks on a grid (`blocks`), 2D figures with bones (`puppet`). Seen in `examples/grove`. HTTP on Windows (`web`), tried with a server on the same PC
- [x] 3D physics: neighbours are also told apart by height. Dividing one large pile among cores was tried and taken out: no quicker, and piles toppled
- [x] Mac: one picture slot too few was handed over for mirrored things and blur. Only compiled
- [~] Written, never tried: values that are the same for all players (`net_shared`)
- [~] The browser: `web/build.ps1 GAME` makes a page (`web_door`, `web/page.js`). 2D, words, menus, sound, keys, fingers, pads. Compiled for four examples, never opened. Needs a browser with JSPI. Missing: 3D, saving, a game's own shaders
- [~] Written, only compiled: sound for headphones (`sound_ears`), the system's voice (`speak`), very large worlds (`far_world`), changing the code while the game runs (`live`, `tools/live.ps1`), in the editor help pages, starting the game twice and measuring
- [~] Written, only compiled: long and thick lamps, lamps that throw a picture, clouds of fog, baked bounced light, glass that bends, .hdr skies (`lamps_more`), skin, brushed metal, deep bumps, small sun shadows, 2D shapes with free corners (`body_free`), 2D physics on all cores (`body_flock`)
- [~] Written, only compiled: tile maps kept on the card (`tiles_kept`), leaving out what stands behind walls (`solid_hide`), sealed network lines and finding games (`net_seal`), typing Chinese, Japanese and Korean (`text_typing_place`), microphone (`microphone`), films in a game (`video`)
- [~] Written, only compiled: animations as boxes and ways (`moves_file`, the editor's Animation boxes), code and shaders inside the editor with a check, scripts as tools of the editor
- [~] Written, only compiled: collision shapes from models in the editor, `.woff` fonts, letters sharp in every size (`text_sharp`), a million particles on the card (`sea`), words for screen readers (`screen_reader`), ground to shape and paint (`ground_made`), the editor's scripts and signs for Mac and Linux
- [ ] Next in the core: 2D shapes with free corners, simpler models far away, reflections, decals, 2D lights
- [ ] Then the kits, playing together first; then the editor (animations, menus, one button for the finished game), web
