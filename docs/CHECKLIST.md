# Bone Games: what is to be done

`[ ]` not started, `[~]` partly (what is missing), `[x]` seen working after its last edit, `[-]` dropped (why).

## Decided
- All in Blood, straight to the graphics card. Natively on the PC first, phones later, no simulators for now (owner).
- **The engine is the product: "dont make game .. make bevy lol bone native bevy edition" (owner, 28 December).** Games here are only examples and measurements.
- 2D only. An add-on on top of Bone Native, which never needs it.
- Rivals: Bevy and Godot. No Unity (owner).
- The measure for speed: a survivors game "with infinite scaling that doesnt lag when crazy things happen on screen" (owner).
  Target: 50,000 enemies that chase, push each other apart and are hit, at 60 pictures a second on the owner's PC (RTX 3070, 12 threads).
  Beyond the limit, sparks are left out before the speed drops.
- After each part the bead race (`bench/race.py`) runs again, so that a lost lead is seen at once.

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
- [~] App and plugins: every part is a file of its own that can be left out. Missing: one short way to start a game with text, sound and camera together
- [x] Parents and children, transforms (`family.blood`)
- [x] Sprites: PNG files, sheets, flipping, order in depth, several sheets at once
- [x] Camera: follow, zoom, turn, shake
- [~] Text with real fonts: works. Missing: closer pairs from GPOS, right to left, joined scripts, .otf
- [~] Sound: effects and music from WAV. Nobody has heard it yet. Missing: Ogg or MP3, a thread of its own (it stops while the window is dragged)
- [~] Input: keys, mouse, game pads. No pad and no key tried by hand
- [x] States: menu, play, pause
- [x] Animation from frames, easing, timers
- [x] Shapes and lines, tile maps. Missing: polygons, files of the Tiled editor
- [~] Collisions, simple physics. Missing: things that tip and roll, joints, more than one core
- [x] Particles with a limit that protects the speed
- [~] Buttons and panels in the game; saved progress. Not clicked by hand yet
- [~] The horde written with the engine's own entities (`survivors/parts.blood`), 28 December, whole engine joined, PC 71 % busy, three rounds, median pictures a second:
  10,000: arrays 966, entities 555. 50,000: 211 and 104. 100,000: 92 and 51. Bevy at 50,000: 15, one run. To do: make entities cheaper, a full race with Bevy on a quiet PC,
  and the foe count and level that lie behind the foes in this version
- [~] README and one example for each part: examples for text, sound, sprites, rules (`examples/`). README missing

## Wave 3
- [ ] Phones, inside a Bone Native screen
- [-] Upgrades, menus and sounds for the survivors game, match three as a finished game: the engine comes first (owner)
