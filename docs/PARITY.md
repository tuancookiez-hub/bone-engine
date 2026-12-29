# Bone Engine: where we are behind

The whole comparison, also what we have, is in [COMPARE.md](COMPARE.md). It found 42 more gaps, marked `new` there.

Made on 28 December 2026 from three things: a search through our own code for each point, Godot's own list of features (4.7), and Bevy's list of examples (0.20.1).
"Has it" follows those two lists; Bevy may do more than its examples show, and add-ons are not counted. `own` = not from the comparison, but our own weak spot.

Size: S small, M medium, L large. **★ = first**: a game maker misses it soon, or much else needs it. Tick with `[x]` when it was seen working, `[~]` when partly done.

## A. Speed and memory

| | | What | Size | Has it |
|---|---|---|---|---|
| [ ] | **A1** | ★ The 2D horde measured slower after 3D went in (217, then about 183 pictures a second at 50,000, PC busy). Never cleared up: compare the old and the new program side by side | S | own |
| [~] | **A2** | ★ A performance panel: time of each step on the processor and on the card. Without it everything below is guesswork. **Now:** `speed`: time on the processor. Missing: time on the card | M | Godot, Bevy |
| [ ] | **A3** | ★ 3D physics: try bbox3d (Blood, MIT) in place of our own. Ours is too slow for 60 pictures a second at about 3,000 moving bodies | L | Godot |
| [ ] | **A4** | ★ Game rules over entities on all cores, with one short call. Today only physics, bones and what is seen do that | M | Bevy |
| [ ] | **A5** | ★ Simpler versions of models far away, made by the engine when a model is loaded | L | Godot, Bevy |
| [ ] | **A6** | Leave out what stands behind walls. Today only what is outside the view is left out | L | Godot, Bevy |
| [ ] | **A7** | ★ Things that never move are kept on the card. Today every visible thing is copied again for every picture | M | Bevy |
| [ ] | **A8** | The card decides by itself what to draw (compute and indirect drawing) | L | Bevy |
| [ ] | **A9** | Draw the nearest things first, and offer distances first also without shade in corners | S | Godot |
| [x] | **A10** | ★ Packed pictures on the card (BC for PC, ASTC for phones): much less memory. **Now:** `packed`: BC7 seen on the card; ASTC read back by another decoder, not yet by a phone. Packed while loading, from the usual files. Bumps stay unpacked | L | Godot, Bevy |
| [~] | **A11** | ★ Load models, pictures and scenes in the background, with a loading screen. **Now:** `loading`: pictures, surfaces, models, sounds, on up to three cores, with a page. Built, not run. Missing: scenes, programs | M | Godot, Bevy |
| [~] | **A12** | ★ Give models back when a level ends. Today a model stays until the game closes. **Now:** `keep`: `remember`, `give_back`. Built, not yet run | S | Godot, Bevy |
| [ ] | **A13** | Keep the card's prepared programs between starts (pipeline cache): quicker start, fewer hitches | S | Godot |
| [~] | **A14** | Draw 3D smaller and scale it up sharply; choose by itself when the card is too slow. **Now:** `g.space.sharp` seen at 0.6 on Windows. `g.steady` chooses by itself. Built, not run | M | Godot |
| [ ] | **A15** | Particles worked out on the card: hundreds of thousands | M | Godot |
| [ ] | **A16** | Write drawing orders on several cores | M | Bevy |
| [ ] | **A17** | Large tile maps in pieces that stay on the card | M | Bevy |
| [~] | **A18** | A limit for pictures a second and a battery saver for phones. **Now:** `g.limit`, `g.saves_power`. Built, not run | S | Godot |
| [ ] | **A19** | Smaller programs: the coin game grew from 0.5 to 1.3 MB. Leave out parts that a game does not use | M | own |
| [ ] | **A20** | 2D physics on all cores | M | own |
| [ ] | **A21** | Very large worlds: places stay exact far from the middle | M | Godot |

## B. 3D looks

| | | What | Size | Has it |
|---|---|---|---|---|
| [~] | **B1** | ★ Your own shaders for things, sky and the whole picture. **Now:** `effect`: surfaces and pictures, seen on Windows, compiled for phones. Missing: figures with bones, holes | L | Godot, Bevy |
| [ ] | **B2** | ★ Reflections of nearby things: in the picture first, then probes | L | Godot, Bevy |
| [ ] | **B3** | Bounced light: baked for still scenes first, then live | L | Godot, Bevy |
| [ ] | **B4** | ★ Decals: bullet holes, dirt, posters | M | Godot, Bevy |
| [ ] | **B5** | Shafts of light and fog with a shape | M | Godot, Bevy |
| [ ] | **B6** | Steadier edges: TAA or FXAA. Today four samples for each dot only | M | Godot, Bevy |
| [ ] | **B7** | Blur for near and far, and for quick movement | M | Godot, Bevy |
| [ ] | **B8** | Brightness that follows the scene, more film looks, colour tables (LUT) | S | Godot, Bevy |
| [ ] | **B9** | Softer shadows farther from their thing, small contact shadows, lamps with a size or a flat shape | M | Godot, Bevy |
| [ ] | **B10** | More surfaces: car paint, skin and wax, brushed metal, cartoon, deep bumps | M | Godot, Bevy |
| [x] | **B11** | ★ A camera without perspective, for strategy and building games. **Now:** `Eye.flat`, seen | S | Godot, Bevy |
| [ ] | **B12** | ★ Several cameras: split screen, a small map, mirrors, a picture of the game on a screen in the game | M | Godot, Bevy |
| [x] | **B13** | Words standing in the 3D world; ribbons and trails behind things. **Now:** `board`, seen | S | Godot |
| [ ] | **B14** | Particles that touch the world; glass sorted among particles | M | Godot |

## C. 2D

| | | What | Size | Has it |
|---|---|---|---|---|
| [ ] | **C1** | ★ Lights and shadows in 2D, with bumps on pictures | L | Godot |
| [~] | **C2** | Glow and own shaders in 2D. **Now:** `effect` for pictures. Missing: glow in 2D | M | Godot, Bevy |
| [~] | **C3** | Free polygons and lines with pictures on them. **Now:** `shape_free`, seen. Missing: lines with pictures on them | S | Godot, Bevy |
| [ ] | **C4** | Backgrounds that move at different speeds (parallax) as a ready thing | S | Godot |
| [~] | **C5** | Reading files of Tiled, LDtk and Aseprite; tiles that choose their own edges | M | own |
| [x] | **C6** | Curves to draw and follow, in 2D and 3D. **Now:** `curve`, seen | S | Godot, Bevy |

## D. Editor and making games

| | | What | Size | Has it |
|---|---|---|---|---|
| [ ] | **D1** | ★ Change the rules of a game and see it at once, without a new build | L | Godot, Bevy |
| [~] | **D2** | ★ Pictures, models, sounds and scenes that change on disk change in the running game. **Now:** `g.watch`: pictures, surfaces, own programs. Built, not run. Missing: models, sounds, scenes | S | Godot, Bevy |
| [~] | **D3** | ★ Animation editor: any value over time, with sounds and events. **Now:** `timeline`: values, curves, events, text files. Missing: the editor for it | L | Godot |
| [ ] | **D4** | ★ Editor for menus and what is shown in play | L | Godot |
| [ ] | **D5** | Particle editor with live view of every setting | M | Godot |
| [~] | **D6** | ★ One button that makes the finished game for each system, with icon and name. **Now:** `phone/store.sh`: from one game folder to an .aab or to TestFlight. Written, not run. Missing: PC installers, a button in the editor | M | Godot |
| [ ] | **D7** | Look at and change the running game from the editor; pause, step by step, slow | M | Godot, Bevy |
| [ ] | **D8** | Shader editor | L | Godot |
| [ ] | **D9** | Shapes of ground painted by hand; 3D blocks on a grid; cutting shapes out of shapes | L | Godot |
| [ ] | **D10** | Extensions for the editor | L | Godot |
| [ ] | **D11** | The editor on Mac and Linux, looked at | M | Godot |

## E. Menus and what is shown in play

| | | What | Size | Has it |
|---|---|---|---|---|
| [x] | **E1** | ★ Rows, columns, grids and corners that place themselves. Today every button is given its exact place. **Now:** `menu`, seen. Corners by `begin(x:, y:)` | M | Godot, Bevy |
| [~] | **E2** | ★ Menus by game pad and keyboard. **Now:** `menu`. Built, no key or pad tried | S | Godot, Bevy |
| [x] | **E3** | Styles: one place for colours, corners and fonts of all buttons. **Now:** `MenuStyle`, seen | S | Godot, Bevy |
| [ ] | **E4** | Help for screen readers | M | Godot, Bevy |
| [~] | **E5** | Moving words (shaking, waving, typed letter by letter) | S | Godot |
| [ ] | **E6** | Variable fonts, WOFF; the spelling rules of Khmer, Burmese and Tibetan | M | Godot |

## F. Input and window

| | | What | Size | Has it |
|---|---|---|---|---|
| [~] | **F1** | ★ Hold the mouse inside the window: needed for every first-person game. **Now:** `g.hold_mouse`. Built, nobody has held it yet | S | Godot, Bevy |
| [~] | **F2** | ★ Actions instead of keys (jump = space or A), which the player can change. **Now:** `actions`. Built, no key tried by hand | S | Godot |
| [~] | **F3** | ★ Full screen, window size, icon, several windows, own pointer. **Now:** Full screen, size, icon, pointer, title. Built, not run. Missing: several windows | M | Godot, Bevy |
| [~] | **F4** | Rumble, motion sensors. **Now:** `g.shake_pad` on Windows, `g.buzz` and `g.tilt` on phones. Compiled, not run | S | Godot, Bevy |
| [ ] | **F5** | Chinese, Japanese and Korean typing (IME) | M | Godot, Bevy |
| [ ] | **F6** | File dialogs, pens with pressure | S | Godot |

## G. Physics, animation, ways

| | | What | Size | Has it |
|---|---|---|---|---|
| [ ] | **G1** | Cloth and soft things | L | Godot |
| [ ] | **G2** | Going back to an earlier step of the physics, for network play | M | own |
| [ ] | **G3** | Collision shapes made from any model in the editor | M | Godot |
| [ ] | **G4** | Animations wired up as a picture of boxes instead of code | L | Godot, Bevy |
| [ ] | **G5** | Ways with jumps and ladders, and for walkers of different widths | M | Godot |
| [~] | **G6** | Models: lamps and cameras from the file, FBX and OBJ, Draco and meshopt, WebP and KTX2, more than four bones for a corner | M | Godot, Bevy |

## H. Sound

| | | What | Size | Has it |
|---|---|---|---|---|
| [~] | **H1** | Random pitch and choice so that steps never sound the same. **Now:** `g.play_any`. Built, not heard | S | Godot |
| [~] | **H2** | More effects: chorus, distortion, equaliser, compressor | M | Godot |
| [ ] | **H3** | Surround sound, microphone, Opus | M | Godot |

## I. Systems and network

| | | What | Size | Has it |
|---|---|---|---|---|
| [ ] | **I1** | ★ Web version (WebGPU). The largest single piece | L | Godot, Bevy |
| [ ] | **I2** | Direct3D 12 for PCs with poor Vulkan drivers, OpenGL for old phones | L | Godot, Bevy |
| [ ] | **I3** | Encrypted network, finding games, getting through routers, WebSocket | L | Godot |
| [ ] | **I4** | A server without a window or graphics card | S | Godot, Bevy |
| [ ] | **I5** | A game's files packed into one, and extra packs later | S | Godot |
| [ ] | **I6** | What happens after a crash: a report, and starting the card again | M | Bevy |
| [ ] | **I7** | Headsets (VR) | L | Godot |
| [ ] | **I8** | Video files in a game | M | Godot |
| [~] | **I9** | Buying in the app, for phones. **Now:** the kit `shop`, for both stores. Compiled, nothing bought yet. Missing: adverts | M | Godot |

## J. Proof

| | | What | Size | Has it |
|---|---|---|---|---|
| [ ] | **J1** | ★ Somebody plays and listens: keys, mouse, sound, editor | S | Godot, Bevy |
| [ ] | **J2** | ★ A game pad, a second PC over the network, an AMD or Intel card | S | Godot, Bevy |
| [ ] | **J3** | ★ A real iPhone and a real Android phone | M | Godot, Bevy |
| [ ] | **J4** | ★ One small game finished from start to end | L | Godot, Bevy |
| [ ] | **J5** | ★ A guide with lessons, and a page for every part | L | Godot, Bevy |
| [ ] | **J6** | ★ Public on GitHub, with ready programs to download | S | Godot, Bevy |

## The order I would build in

1. **Quick wins:** F1, F2, B11, D2, A12, E2, F3
2. **See, then speed up:** A2, A1, A3, A7, A4
3. **What game makers miss most:** E1, D4, D3, B1, D6, D1
4. **Looks:** B12, B2, B4, C1, then B3
5. **Large games and phones:** A11, A5, A10, J3
6. **Reach:** J5, J6, I1

J1 can happen at any time and may change this order.

## Not behind

Already there, so that nobody builds it twice: entities, sprites, sheets, tile maps, 2D camera, particles in 2D and 3D, glTF models with bones, blending, reaching and faces, sky with day and night, glow, shade in corners,
sun shadows in four steps, 1,024 lamps, glass, normal maps, physics in 2D and 3D with joints, cars, water and rag dolls, finding ways with crowds, network basics, sound in 3D with rooms, MP3 and Ogg, text in many scripts,
several languages, saving, the editor with undo, pieces and play, and steps of equal length with smooth pictures between them.
