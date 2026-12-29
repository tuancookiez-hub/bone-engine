# What is core and what is a kit

Decided on 29 December 2026 from what games really use, not from what engines offer.

**Looked at:** the scenes and code of 58 open-source games made with Godot (24 in 3D, 34 in 2D), the add-ons of 40 projects made with Bevy, and what the Steam pages of 180 games say
(70 of the most owned, 110 of the best liked with the tag Indie). A search by names in the code: it shows that a game uses a thing somewhere, not how much. Open-source games are smaller than sold ones,
so Steam counts more for what players expect.

## The rule

- **Core:** at least one game in four uses it, or two in five of the 2D games or of the 3D games, or other core parts cannot do without it.
- **Kit:** everything else that is worth having. An official kit is kept by us; anybody can make others.
- What a game does not use must cost it nothing, neither time nor size.

## Core

Share of the 58 games, in percent. `3D` and `2D` are the shares among those games only.

| Part | All | 3D | 2D | We have it |
|---|---|---|---|---|
| Buttons | 91 | 95 | 88 | yes |
| Random numbers | 91 | 91 | 91 | yes |
| Menus that place themselves | 87 | 91 | 85 | yes |
| Sound; groups with a volume | 84, 62 | 79, 62 | 88, 61 | yes |
| Actions, not keys | 84 | 79 | 88 | built, not tried |
| Styles for menus | 81 | 75 | 85 | yes |
| Any value moved over time, with an editor | 77 | 75 | 79 | yes, **no editor** |
| Areas that notice who enters | 75 | 75 | 76 | yes |
| Your own shaders | 74 | 83 | 67 | yes, not for figures with bones |
| Saving | 74 | 79 | 70 | yes |
| Tweens | 70 | 70 | 70 | yes |
| Lists that roll | 65 | 75 | 58 | yes |
| Game pad | 60 | 54 | 64 | yes |
| Menus by pad or keyboard | 56 | 50 | 61 | built, not tried |
| Text in several colours | 56 | 54 | 58 | yes |
| Rays | 56 | 66 | 50 | yes |
| Free polygons and lines in 2D | 56 | 45 | 64 | yes |
| Fields to type into | 53 | 41 | 61 | yes |
| Full screen | 51 | 58 | 47 | built, not tried |
| Random pitch | 48 | 45 | 50 | built, not heard |
| Pause everything; slow motion | 48, 31 | 45, 33 | 50, 29 | yes |
| Sound at places | 46 | 50 | 44 | yes |
| Hold or hide the mouse | 44 | 66 | 29 | built, not tried |
| **Several cameras, screens inside the game** | 44 | 54 | 38 | **no** |
| Particles in 2D; in 3D | 44, 25 | 16, 54 | 64, 5 | yes |
| Noise | 41 | 62 | 26 | yes |
| Tile maps | 37 | 4 | 61 | yes |
| Touch | 37 | 37 | 38 | yes |
| **2D collision shapes with free corners, pills** | 34 | 4 | 55 | **no** |
| Walking bodies in 2D; in 3D | 32, 25 | 8, 58 | 50, 2 | yes |
| Several languages | 32 | 37 | 29 | yes |
| Words and pictures standing in the 3D world | 32 | 62 | 11 | yes |
| Sky | 25 | 58 | 2 | yes |
| Controls the player can change | 24 | 20 | 26 | built, not tried |

Also core, though fewer use it, because games of any size need it from the engine itself: loading in the background, simpler models far away, packed pictures, giving models back, bones and animation,
glow, haze, the camera without perspective, falling bodies, and the performance panel.

## Kits

| Kit | All | Why not core | First version from |
|---|---|---|---|
| `kit-net` playing together | 15 | 84 % of the most owned Steam games and 58 % of the indie ones have it, so it is **the first official kit**. Few small games need it, and it opens the network | `net*` |
| `kit-ways` finding ways, crowds | 20 | A third of 3D games, one in ten 2D games | `path*` |
| `kit-minds` moods and plans | 3 | State machines are common (32) and stay in the core as `state` | `mood`, `plan` |
| `kit-wheels` cars | 1 | | `hull_car` |
| `kit-dolls` rag dolls | 0 | | `skin_doll` |
| `kit-water` water that carries | 3 | | `hull_water` |
| `kit-cloth` cloth and soft things | 0 | | new |
| `kit-talk` talking with figures, quests | 22 | Common, but every game wants its own | new |
| `kit-bag` inventory | 25 | On the line. Built on the core's menus, and every game wants its own | new |
| `kit-steam` achievements, cloud saves, workshop | 13 | Four of five Steam games have achievements, half to two thirds cloud saves. Needs Steam's own library | new |
| `kit-tiled` files of Tiled, LDtk, Aseprite | | Only for those who use these tools | new |
| `kit-web` fetching from web pages | 15 | Opens the network | new |
| `kits/shop` buying in the app: **built** | 3 | Needs Google's library, and rights that no other game wants | `shop` |
| `kits/scores` lists of the best, achievements on phones: **built** | 13 | Needs Google's library and a sign-in | `scores` |
| `kit-ads` adverts | 3 | Collects data about players | new |
| `kit-video` video files | 13 | Large | new |
| `kit-vr` headsets | 1 | Large | new |
| `kit-ground` large painted ground | 3 | 8 % of 3D games | new |
| `kit-blocks` 3D blocks on a grid, cutting shapes | 5, 10 | | new |

## What the Steam pages add

These were not on our lists, because we had only looked at engines and not at players:

- **Five languages or more:** 97 % of the most owned, 83 % of the indie games. So changing language, fonts and text direction have to be easy.
- **Help for players:** other colours for the colour-blind (30 % and 9 %), larger text (18 % and 12 %), calmer camera (35 % and 18 %). Goes into the core.
- **Game pad fully supported:** 55 % and 52 %.
- **Split screen:** 7 % and 10 %. Comes with several cameras.
- **Made by players:** workshop 21 % and 33 %. Needs packs of files that can be added later (I5).

## How a kit works

A kit is an ordinary Blood package that uses only what `games` makes public. A game adds it, keeps what it needs in its own world and calls it in its loop, as it does with every other part.
Blood cannot keep functions for later, so a kit never hooks itself in: `cars.step(...)` stands in the game's code where everybody can see it.
