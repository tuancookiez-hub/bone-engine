# effect

Your own programs for the graphics card, written in GLSL. Everything else in the engine stays as it is: a surface of your own still has the lamps, shadows, haze and glow.

1. Write `water.surf` for things in 3D, or `wave.pict` for pictures in 2D. How they look inside is told in `games/shaders/own.py`.
2. `python games/shaders/own.py water.surf assets/water.spv` makes it ready. It needs `glslc` of the Vulkan SDK; players do not.
3. Use it:

    let water = g.effect("water.spv")
    let lake = g.model_in(plane, games.Paint { own: water, own_a: 0.4, own_b: 2.0 })          // `a` and `b` in the program

    let wave = g.effect("wave.spv")
    g.with(wave, [0.1, 6.0, 0.0, 0.0])                                                        // `mine` in the program
    g.draw(flag.at(400.0, 300.0))
    g.without()

With `g.watch(true)`, a file that is made anew is taken into the running game at once. One that is missing or broken is left out, and things look as usual.
On Mac and iPhone the file `water.metal` is taken, which the same tool writes beside it. Figures with bones, and surfaces with holes (`.Cut`), do not have it yet.


A program that was loaded. The usual one has the number 0.

```blood
pub struct Effect {}
```

```blood
pub const NO_EFFECT: Effect
```

```blood
pub fn Game.effect(mut g: Game, name: str) -> Effect needs { Machine }
```

Pictures are drawn with this program from now on, until `without`, or another `look`. Shapes stay as they are.

```blood
pub fn Game.with(mut g: Game, e: Effect, mine: [f32; 4] = [0.0, 0.0, 0.0, 0.0])
```

```blood
pub fn Game.without(mut g: Game)
```

In [`games/effect.blood`](../../games/effect.blood).
