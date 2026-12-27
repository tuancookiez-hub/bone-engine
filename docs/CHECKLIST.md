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
- [ ] The same horde in Bevy, and the race
- [ ] Single slow pictures: 7 to 146 ms at worst, while other programs used 60 % of the PC. Look again when it is quiet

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
