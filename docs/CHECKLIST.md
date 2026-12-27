# Bone Games: what is to be done

`[ ]` not started, `[~]` partly (what is missing), `[x]` seen working after its last edit, `[-]` dropped (why).

## Decided
- All in Blood, straight to the graphics card. Natively on the PC first, phones later, no simulators for now (owner).
- 2D only. An add-on on top of Bone Native, which never needs it.
- Rivals: Bevy and Godot. No Unity (owner).
- The game that leads the work: a survivors game "with infinite scaling that doesnt lag when crazy things happen on screen" (owner).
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

## Wave 2: what every 2D game needs
- [ ] Text with real fonts
- [ ] Sound: effects and music
- [ ] Pictures from files, several on one sheet
- [ ] Animation from frames, easing
- [ ] Things, their properties and the rules that move them, in the manner of Bevy
- [ ] Scenes: start, play, pause, over
- [ ] Shapes that collide, simple physics
- [ ] Saved progress

## Wave 3
- [ ] Match three: sound, start screen; the same in Bevy, compared in size, memory and start time
- [ ] Phones, inside a Bone Native screen
