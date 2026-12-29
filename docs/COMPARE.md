# Bone Engine beside its competitors

Made on 29 December 2026. 205 points: **94 there, 99 partly, 12 missing.** The work list with sizes and order stays [PARITY.md](PARITY.md); its letters stand in the last column. `new` = found now and not in that list yet (42).

✅ there, 🟡 partly, ❌ missing. For the others: ✅ on their own list, 🟡 partly, `·` not on it (it may still exist, for example as an add-on). ★ = first.

Sources: Godot's list of features and manual (4.7), Bevy's list of examples (0.20), Fyrox's book (it says itself that its list may be out of date), our own code and boards. ✅ for us means built and seen in tests or pictures, not tried by hand.

The same as a page to look at: `python docs/compare_page.py` writes `out/compare.html` from this file.

## Drawing in 2D

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Pictures, sheets, layers, stretched panels | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Pictures that move frame by frame | ✅ | ✅ | ✅ | · |  |  |
|  | Shapes: boxes, round boxes, circles, lines | ✅ | ✅ | ✅ | · |  |  |
|  | Free polygons, arcs, lines with pictures on them | 🟡 | ✅ | ✅ | · | Lines with pictures on them missing | C3 |
|  | Camera that follows, zooms, turns, shakes | ✅ | ✅ | ✅ | · |  |  |
|  | Tile maps: draw, mirror, only what is seen | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Large tile maps kept on the card in pieces | 🟡 | · | ✅ | · | In pieces, on Windows, Linux and Android; not looked at | A17 |
|  | Tiles that choose their own edges; Tiled, LDtk and Aseprite files | 🟡 | · | · | · | Edges, Tiled and Aseprite seen working; LDtk written, not tried | C5 |
| ★ | Lights and shadows in 2D | ✅ | ✅ | · | · | No bumps on pictures yet | C1 |
|  | Glow and your own shaders in 2D | 🟡 | ✅ | ✅ | · | Own shaders yes, glow no | C2 |
|  | Backgrounds at different speeds (parallax) | 🟡 | ✅ | · | · | By hand with several cameras, no ready part | C4 |
|  | Curves to draw and follow | ✅ | ✅ | ✅ | · |  | C6 |
|  | Particles in 2D | ✅ | ✅ | · | · |  |  |
|  | Pixel art that stays on whole dots | 🟡 | ✅ | ✅ | · | Hard edges yes, drawing the game small and enlarging it no | new |
|  | Bones for 2D figures | ✅ | ✅ | · | · | Stiff pieces, in code; pictures do not bend | new |

## Drawing in 3D

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Shapes, own meshes, ground from heights | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Real materials: rough, metal, glowing, bumps | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Glass and things with holes | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Glass that bends what is behind it | 🟡 | ✅ | ✅ | · | Written, not looked at | new |
|  | Colours in the corners of a mesh | ✅ | · | ✅ | ✅ |  |  |
|  | Many copies of one thing in one go | ✅ | · | ✅ | ✅ |  |  |
|  | Sun with shadows in four steps | ✅ | ✅ | ✅ | · |  |  |
|  | Lamps to all sides and cones, with shadows | ✅ | ✅ | ✅ | ✅ | Up to 1,024; 16 cones can throw shadows |  |
|  | Lamps with a size or flat shape, softer far shadows, contact shadows | 🟡 | ✅ | ✅ | · | Tubes and balls, small shadows at the foot of things; no softer far shadows; not looked at | B9 |
|  | Lamps that throw a picture (window, torch) | 🟡 | ✅ | ✅ | · | Cones; not looked at | new |
|  | Sky by the hour with clouds, stars and moon | ✅ | 🟡 | 🟡 | · | The rivals list a sky that follows the sun |  |
|  | Sky from a picture | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Sky pictures with real brightness (HDR) | 🟡 | ✅ | · | · | .hdr files; not looked at; no .exr | new |
|  | Haze, thinner higher up | ✅ | ✅ | ✅ | · |  |  |
|  | Shafts of light, fog with a shape | 🟡 | ✅ | ✅ | ✅ | Shafts seen; clouds of fog written, not looked at | B5 |
|  | Glow around bright things | ✅ | ✅ | ✅ | · |  |  |
|  | Shade in corners | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Brightness, contrast, colour, warmth, dark rim | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Brightness that follows the scene, film looks, colour tables | 🟡 | ✅ | ✅ | ✅ | One film look only | B8 |
|  | Blur for near and far, and for movement | ✅ | ✅ | ✅ | · | Movement: of the camera only | B7 |
| ★ | Reflections of nearby things | ✅ | ✅ | ✅ | · | In the picture, and flat mirrors; no probes | B2 |
|  | Bounced light, baked or live | 🟡 | ✅ | ✅ | ✅ | Baked into a grid of places, in code; not looked at; not live | B3 |
|  | Ray tracing | ❌ | · | ✅ | · | Bevy: Solari | new |
| ★ | Decals: bullet holes, dirt, posters | ✅ | ✅ | ✅ | ✅ |  | B4 |
| ★ | Your own shaders | 🟡 | ✅ | ✅ | ✅ | Seen on Windows, compiled for phones; not for figures with bones | B1 |
|  | Smooth edges, four samples a dot | ✅ | ✅ | ✅ | · |  |  |
|  | Steadier edges: TAA or FXAA | ✅ | ✅ | ✅ | ✅ | FXAA | B6 |
|  | More surfaces: car paint, skin, brushed metal, cartoon, deep bumps | 🟡 | ✅ | ✅ | 🟡 | Lacquer and cartoon seen; skin, brushed metal and deep bumps written, not looked at | B10 |
| ★ | Camera without perspective | ✅ | ✅ | ✅ | · |  | B11 |
| ★ | Several cameras, split screen, mirrors, a screen inside the game | ✅ | ✅ | ✅ | ✅ | Up to six further ones; each costs about one more picture | B12 |
|  | Words, pictures and trails standing in the 3D world | ✅ | ✅ | ✅ | · |  | B13 |
|  | Particles in 3D: fire, smoke, rain, soft edges | ✅ | ✅ | · | ✅ |  |  |
|  | Particles that touch the world; glass sorted among particles | 🟡 | ✅ | · | · | Only a flat floor | B14 |
|  | Drawing only the wire of a mesh, to look for faults | ✅ | · | ✅ | · |  | new |
|  | Output for HDR screens | ❌ | ✅ | · | · | New in Godot 4.7 | new |

## Speed and memory

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Leave out what is outside the view | ✅ | ✅ | ✅ | · |  |  |
|  | Leave out what stands behind walls | 🟡 | ✅ | ✅ | · | Behind boxes that the game names; not tried; not found by itself | A6 |
| ★ | Simpler models far away, made by the engine | ✅ | ✅ | 🟡 | · | Not for figures with bones | A5 |
| ★ | Still things stay on the card | ✅ | · | ✅ | ✅ |  | A7 |
|  | The card decides itself what to draw | ❌ | · | ✅ | · |  | A8 |
|  | Nearest first, distances first everywhere | 🟡 | ✅ | · | · | Distances first only when shade in corners is on | A9 |
| ★ | Packed pictures on the card | ✅ | ✅ | ✅ | ✅ | BC7 seen on Windows; ASTC for phones not yet on a phone | A10 |
| ★ | Loading in the background, loading screen | 🟡 | ✅ | ✅ | ✅ | Built, not run; not for scenes yet | A11 |
| ★ | Giving models back after a level | 🟡 | ✅ | ✅ | · | Built, not run yet | A12 |
|  | Keep prepared card programs between starts | 🟡 | ✅ | · | · | Written, not tried | A13 |
|  | Draw 3D smaller and scale it up (FSR, DLSS) | 🟡 | ✅ | ✅ | · | Enlarged and sharpened, chooses by itself; no FSR or DLSS | A14 |
|  | Particles on the card, hundreds of thousands | 🟡 | ✅ | · | · | Up to a million, but they meet nothing; not looked at | A15 |
| ★ | Game rules on all cores with one short call | 🟡 | · | ✅ | · | Written, not tried | A4 |
|  | Drawing orders on several cores | ❌ | · | ✅ | · |  | A16 |
|  | 2D physics on all cores | 🟡 | · | · | · | Heaps shared out among cores; not measured; joints stay on one | A20 |
| ★ | Find why the 2D horde got slower | 🟡 | · | · | · | 11% slower side by side with the same rules, because the program around them grew; not won back | A1 |
| ★ | 3D physics fast enough for thousands of moving bodies | ✅ | ✅ | · | · | 6,000 awake bodies in about 10 ms on this PC; 10,000 are too many | A3 |
|  | Picture limit and battery saver | 🟡 | ✅ | ✅ | · | Built, not run on a phone | A18 |
|  | Smaller finished programs | 🟡 | ✅ | · | · | 1.6 MB for the coin game, up from 1.3. Kits are left out when not used, other unused parts are not | A19 |
|  | Very large worlds stay exact | 🟡 | ✅ | · | · | The middle moves along; written, not tried | A21 |
| ★ | Performance panel | 🟡 | ✅ | ✅ | · | Processor only, not the card | A2 |

## Models and animation

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | glTF models with materials and pictures | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Bones, several animations, soft change-over | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Legs and arms apart, two animations mixed | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Faces that change (morph targets) | ✅ | ✅ | ✅ | · | Godot from memory |  |
|  | Looking and reaching (inverse kinematics) | ✅ | ✅ | · | · |  |  |
|  | Things in a hand, footsteps on time | ✅ | ✅ | ✅ | · |  |  |
|  | Animations wired up as a picture of boxes | 🟡 | ✅ | · | ✅ | A board in the editor, and files that a game runs; not tried by hand | G4 |
|  | Movement taken from the animation (root motion) | 🟡 | ✅ | · | ✅ | Written, not tried | new |
|  | One animation used on other figures (retargeting) | 🟡 | ✅ | · | ✅ | Written, not tried; both need bones with the same axes | new |
|  | FBX, OBJ, Draco, WebP, KTX2, lamps in files, over four bones | 🟡 | 🟡 | 🟡 | 🟡 | OBJ works, the others are missing | G6 |
|  | Save a scene as a glTF file | 🟡 | ✅ | · | · | Written, not opened elsewhere yet; no pictures or bones | new |
| ★ | Move any value over time, with sounds and events | ✅ | ✅ | ✅ | · | Also in the editor | D3 |

## Physics

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | 2D bodies that fall, tip, roll and sleep | ✅ | ✅ | · | ✅ | Bevy uses add-ons for all physics |  |
|  | 2D joints: hinge, rod, rope, spring | ✅ | ✅ | · | ✅ |  |  |
|  | 2D shapes with free corners, pills | 🟡 | ✅ | · | · | Up to eight corners, and pills; not tried | new |
|  | 3D bodies: box, ball, pill, any convex shape, groups | ✅ | ✅ | · | ✅ |  |  |
|  | Ground from any mesh | ✅ | ✅ | · | · |  |  |
|  | Joints, motors, springs, breaking | ✅ | ✅ | · | ✅ |  |  |
|  | Walking figure: steps, slopes, lifts | ✅ | ✅ | · | · |  |  |
|  | Cars | ✅ | ✅ | · | · |  |  |
|  | Rag dolls | ✅ | ✅ | · | ✅ |  |  |
|  | Water that carries | ✅ | · | · | · |  |  |
|  | Rays, areas that notice who enters | ✅ | ✅ | · | ✅ |  |  |
|  | Smooth between physics steps | ✅ | ✅ | ✅ | · |  |  |
|  | Quick things do not pass through walls | 🟡 | · | · | · | Straight yes, very quick turning no | new |
|  | Cloth and soft things | 🟡 | ✅ | · | · | Cloth works, soft things are missing | G1 |
|  | Going back to an earlier step | 🟡 | · | · | · | Written, not tried | G2 |
|  | Collision shapes made from a model in the editor | 🟡 | ✅ | · | · | A tight skin or its true shape, chosen in the editor; not tried | G3 |
|  | See all collision shapes while playing | ✅ | · | · | · |  | new |

## Finding ways and behaviour

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Ways on tile maps and in 3D | ✅ | ✅ | · | ✅ |  |  |
|  | Crowds that keep apart, doors that shut | ✅ | ✅ | · | · |  |  |
|  | Jumps and ladders, walkers of several widths | 🟡 | ✅ | · | · | Written, not tried | G5 |
|  | Behaviour trees and moods | ✅ | · | · | ✅ |  |  |

## Sound

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | WAV, Ogg and MP3, long music streamed | ✅ | ✅ | 🟡 | ✅ | Nobody has listened yet |  |
|  | Sound at places in 2D and 3D, Doppler | ✅ | ✅ | 🟡 | ✅ | Bevy lists places, not Doppler |  |
|  | Groups with volume, echo, room, dull | ✅ | ✅ | · | ✅ |  |  |
|  | Sounds made in code | ✅ | ✅ | ✅ | 🟡 |  |  |
|  | Random pitch and choice | 🟡 | ✅ | · | · | Built, not heard | H1 |
|  | More effects: chorus, equaliser, compressor | 🟡 | ✅ | · | 🟡 | All three written, nobody has listened | H2 |
|  | Surround, microphone, Opus | 🟡 | 🟡 | · | · | Microphone on Windows, not tried; no surround, no Opus | H3 |
|  | Above and below can be heard (HRTF) | 🟡 | · | · | ✅ | For headphones; written, nobody has listened | new |
|  | MIDI keyboards; the system's voice reads text | 🟡 | ✅ | · | · | The voice on Windows, not tried; no MIDI | new |

## Text and languages

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Font files, borders, shadows, wrapping | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Arabic, Hindi, emoji, spare fonts | ✅ | ✅ | 🟡 | · |  |  |
|  | Several colours and sizes in one text | ✅ | ✅ | ✅ | · |  |  |
|  | Pictures in a line, underline, strike through | 🟡 | 🟡 | ✅ | · | Both lines work, pictures in a line are missing | new |
|  | Moving letters | ✅ | ✅ | · | · |  | E5 |
|  | Variable fonts, WOFF; Khmer, Burmese, Tibetan | 🟡 | ✅ | 🟡 | · | .woff read, not tried; no .woff2, no variable fonts, not these scripts | E6 |
|  | Letters sharp at any size (distance fields) | 🟡 | ✅ | · | · | Written, not looked at; not in the browser | new |
|  | Game in several languages with plurals | ✅ | ✅ | · | · |  |  |
|  | Translation files other tools know (CSV, gettext); menus mirrored for Arabic | 🟡 | ✅ | · | · | CSV works, gettext not tried; menus are not mirrored | new |

## Menus

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Buttons, sliders, ticks, lists, tabs, colours, menus | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Fields to type into, with copy and undo | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Lists that roll | ✅ | ✅ | ✅ | ✅ |  |  |
| ★ | Rows, columns, grids and corners that place themselves | ✅ | ✅ | ✅ | ✅ |  | E1 |
| ★ | Menus by game pad and keyboard | 🟡 | ✅ | ✅ | · | Built, not tried by hand | E2 |
|  | Styles in one place | ✅ | ✅ | ✅ | ✅ |  | E3 |
|  | Drag and drop between fields | 🟡 | ✅ | ✅ | · | Written, not tried by hand | new |
|  | Trees, split panes, panels that dock | 🟡 | ✅ | ✅ | ✅ | Trees and panes work; panels cannot be moved to other edges | new |
|  | Screen readers | 🟡 | ✅ | ✅ | · | On Windows, words that the game hands over; not tried with a reader | E4 |

## Input and window

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Keys, mouse, wheel | ✅ | ✅ | ✅ | · |  |  |
|  | Game pads | 🟡 | ✅ | ✅ | · | Built, never tried with a real one |  |
|  | Fingers, stick and buttons on the screen | ✅ | ✅ | 🟡 | · | Bevy lists touch only |  |
| ★ | Hold the mouse inside the window | 🟡 | ✅ | ✅ | · | Built, not tried by hand | F1 |
| ★ | Actions the player can change | 🟡 | ✅ | · | · | Built, not tried by hand | F2 |
| ★ | Full screen, window size, icon, several windows, own pointer | 🟡 | ✅ | ✅ | · | Built, not tried; one window only | F3 |
|  | Rumble | 🟡 | ✅ | ✅ | · | Pads on Windows, the phone itself; not tried | F4 |
|  | Motion sensors | 🟡 | ✅ | · | · | Tilt on phones; compiled, not run | F4 |
|  | Chinese, Japanese, Korean typing | 🟡 | ✅ | ✅ | · | The system's window beside the cursor, on Windows; not tried | F5 |
|  | File dialogs, pens with pressure | 🟡 | ✅ | · | · | File dialogs on Windows, not tried; no pens | F6 |
|  | See-through, borderless and always-on-top windows | 🟡 | ✅ | ✅ | · | Borderless and on top, built, not tried | new |
|  | Files dropped into the window | 🟡 | · | ✅ | · | Built for Windows, not tried | new |
|  | Which screens there are | 🟡 | · | ✅ | · | Windows; not tried | new |
|  | Clicking on things in 2D and 3D | 🟡 | · | ✅ | · | By the box around a thing; built, not tried by hand | new |

## Building a game in code

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Entities and lists of parts | ✅ | · | ✅ | 🟡 | Godot uses a tree of nodes instead |  |
|  | Parents and children | ✅ | ✅ | ✅ | ✅ |  |  |
|  | States: menu, play, pause | ✅ | · | ✅ | · |  |  |
|  | News between systems | ✅ | ✅ | ✅ | · |  |  |
|  | Equal steps, timers, soft curves | ✅ | ✅ | ✅ | · |  |  |
|  | Slow motion and pause for everything at once | ✅ | ✅ | ✅ | · |  | new |
|  | Notice when a part was changed, added or removed | 🟡 | · | ✅ | · | Written, not tried | new |
|  | Try all systems step by step | 🟡 | · | ✅ | · | Halts and goes on picture by picture, not system by system | new |
|  | Saved progress that survives a crash | ✅ | 🟡 | · | · | Godot reads and writes files, nothing crash-proof listed |  |
|  | Locked or packed save files | 🟡 | ✅ | · | · | Written, not tried | new |
|  | Random numbers, noise, shapes to sample | ✅ | · | ✅ | · |  | new |
|  | Record a run, go back, play it again | 🟡 | · | · | · | Written, not tried; no going back | new |
|  | Steer a running game from the command line | 🟡 | · | ✅ | · | Scripted clicks work. Pulse, another Blood engine, goes further | new |

## Editor

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Visual editor with scenes and Play | ✅ | ✅ | · | ✅ | Bevy has none of its own |  |
|  | Undo for everything, snapping, many at once | ✅ | ✅ | · | · | Undo and choosing many are not named on Godot's list |  |
|  | Scenes as readable text files | ✅ | ✅ | ✅ | · |  |  |
|  | Pieces that stand in many places | ✅ | ✅ | ✅ | · |  |  |
|  | Painting tile maps | ✅ | ✅ | · | ✅ |  |  |
|  | New project in 2D or 3D that builds | ✅ | ✅ | · | · |  |  |
| ★ | Change the rules and see it without a new build | 🟡 | ✅ | ✅ | ✅ | A new version takes over from the running one, with its state; not tried. Not swapped inside the running program | D1 |
| ★ | Changed pictures, models, sounds and scenes appear at once | 🟡 | ✅ | ✅ | · | Pictures and own shaders; built, not run yet | D2 |
| ★ | Editor for animations over time | 🟡 | ✅ | · | · | Works by script, not pressed by hand | D3 |
| ★ | Editor for menus | 🟡 | ✅ | · | · | Works by script, not pressed by hand | D4 |
|  | Particle editor with every setting live | 🟡 | ✅ | · | · | Main settings and live view are there | D5 |
| ★ | One button that makes the finished game, icon and name | 🟡 | ✅ | · | · | "Make the game" in the editor for Windows; no icon of its own. One command for each phone store, not run | D6 |
|  | Look into the running game, pause, step by step | 🟡 | ✅ | ✅ | · | Pause and single steps are written, not tried; no looking into it | D7 |
|  | Shader editor | 🟡 | ✅ | · | · | As text, made ready by a button; no boxes; not tried | D8 |
|  | Painted ground, 3D blocks on a grid, cutting shapes | 🟡 | 🟡 | · | 🟡 | Blocks seen; ground to raise and paint in code, not tried; no cutting | D9 |
|  | Extensions for the editor | 🟡 | ✅ | · | · | Scripts in the project's folder tools, started from the menu; they add no panels; not tried | D10 |
|  | Editor on Mac and Linux | 🟡 | ✅ | · | ✅ | Compiles up to the last step; never started there | D11 |
|  | Write code and find faults in it inside the editor | 🟡 | ✅ | · | · | A window for the code, and Check with a click to the line; no stopping inside a running game; not tried | new |
|  | Several copies of the game at once, for multiplayer | 🟡 | ✅ | · | · | Two, from the editor; not tried | new |
|  | Measuring, snapping to corners | 🟡 | ✅ | · | · | The way between two things; no snapping to corners | new |
|  | Record a film of the game | ✅ | ✅ | · | · | `mygame film out.avi 10`, without sound | new |
|  | Help pages inside the editor; editor in other languages | 🟡 | ✅ | · | · | Lessons and all parts, not looked at; English only | new |
|  | A shop or list of add-ons | 🟡 | ✅ | · | · | A list in kits/README.md, with two kits so far; no shop | new |

## Playing together

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Host, join, sure and quick messages | ✅ | ✅ | · | · | Tried with two programs on one PC only |  |
|  | Own moves shown before the host answers | ✅ | · | · | · |  |  |
|  | Values that keep themselves equal on all computers | 🟡 | ✅ | · | · | Written, not tried | new |
|  | Encrypted, finding games, through routers, WebSocket | 🟡 | ✅ | · | · | Sealed with a shared word, and finding games in the same network; not tried; no routers, no WebSocket | I3 |
|  | Fetching things from web pages (HTTP) | 🟡 | ✅ | 🟡 | · | Windows; tried with a server on the same PC | new |
|  | Server without a window | 🟡 | ✅ | ✅ | · | Written, not tried | I4 |

## Systems

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
|  | Windows | ✅ | ✅ | ✅ | ✅ |  |  |
|  | Mac and Linux | 🟡 | ✅ | ✅ | ✅ | Ran before the join. Not since |  |
|  | Android and iPhone | 🟡 | ✅ | ✅ | ✅ | Emulator and simulator only, before the join |  |
| ★ | Web browser | 🟡 | ✅ | ✅ | ✅ | 2D, words, menus and sound; builds, never run; no 3D and no saving yet | I1 |
|  | Windows on ARM | 🟡 | ✅ | · | · | Compiles; the last step needs Microsoft's libraries for ARM | new |
|  | Consoles | ❌ | 🟡 | · | · | Godot: through other companies | new |
|  | Direct3D 12, OpenGL for old devices | ❌ | ✅ | 🟡 | · |  | I2 |
|  | Headsets (VR) | ❌ | ✅ | · | · |  | I7 |
|  | Files packed into one, extra packs later | 🟡 | ✅ | · | · | Written, not tried | I5 |
|  | Crash report, starting the card again | 🟡 | · | ✅ | · | Report written, not tried; the card is not started again | I6 |
|  | Video files in a game | 🟡 | ✅ | · | · | .avi with JPEG pictures, its sound apart; not looked at | I8 |
|  | Buying inside the app, adverts | 🟡 | ✅ | · | · | Buying: a kit for both stores, nothing bought yet. No adverts | I9 |

## Proof and help

| | What | Bone | Godot | Bevy | Fyrox | Note | List |
|---|---|---|---|---|---|---|---|
| ★ | Played and listened to by hand | ❌ | ✅ | ✅ | ✅ |  | J1 |
| ★ | Game pad, second PC, AMD or Intel card tried | ❌ | ✅ | ✅ | ✅ |  | J2 |
| ★ | Run on real phones | ❌ | ✅ | ✅ | · |  | J3 |
| ★ | A finished game made with it | ❌ | ✅ | ✅ | ✅ | From general knowledge, not from the lists | J4 |
| ★ | Guide with lessons, a page for every part | ✅ | ✅ | ✅ | ✅ | Six lessons, and a page for each of 175 parts | J5 |
| ★ | Public, with ready programs to download | ❌ | ✅ | ✅ | ✅ | On GitHub with a licence, but private until the owner opens it; no programs to download | J6 |

## For phone games

Our own list, not counted in the 205 and not compared: the rivals were not looked at for these. All of it compiles for iPhone and Android, and none of it has run on a phone yet.

| What | Bone | Note |
|---|---|---|
| Tap, double tap, long press, swipe, two fingers | 🟡 | `gestures` |
| Vibration, sharing, opening links | 🟡 | `phone_feel` |
| Keyboard on the screen, clipboard | 🟡 | No Chinese, Japanese or Korean yet |
| Reminders when the game is closed | 🟡 | `phone_remind` |
| Buying in both stores | 🟡 | Kit `shop`, nothing bought yet |
| One command for each store | 🟡 | Never run |
| Scores and achievements (Game Center, Play Games) | 🟡 | Kit `scores`, nothing sent yet |
| Older Android phones without good Vulkan | ❌ | Next |
| Adverts | ❌ | Waits for the owner's decision |

## Other engines in Blood

From their own pages; none was run. Blood2D's page could not be opened, so that line comes from the Awesome Blood list.

| Engine | Has, and we do not | Its limits |
|---|---|---|
| Pulse | Runs in the browser, Direct3D 12, Metal and OpenGL too, and a game can be steered fully from the command line | No menus or words on the screen yet; physics is a Rust library |
| Rakt | Records a run, goes back and plays it again | Pre-alpha, drawing on Apple computers only |
| Clot | Runs in the browser without a graphics card, with a small editor | Only balls fall, scenes are not saved |
| Blood2D | 2D for Android, reads Aseprite files | Pre-alpha, Android only |

## Left out on purpose

Second languages for game code such as GDScript, C# or Lua, C++ modules, and Unity as a yardstick.
