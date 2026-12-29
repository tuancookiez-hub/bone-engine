# packed

Pictures that stay packed on the card and take a quarter of the memory: 4 MB in place of 16 for one of 2048 by 2048 dots.

    g.pack = .Surfaces            // what lies on things in 3D, from `surface`, `load_model` and `Loading`. Phones begin with this
    g.pack = .All                 // pictures of the page too
    g.pack = .Never

It counts for what is loaded afterwards. The packing happens while a file is loaded, with `Loading` beside the game, so the files stay as they are. The card reads such pictures directly:
BC7 on PCs and Macs, ASTC on phones. A card that knows neither gets the usual dots.

Photos, wood, stone and cloth look the same. Fine writing and thin coloured lines may show faint edges, so words of the engine, small pictures, hard dots for pixel art and the bumps of
models are never packed.


```blood
pub enum Packing { Never, Surfaces, All }
```

Squares of four by four dots, each in four words. All steps of it, from the largest on.

```blood
pub struct Squares {}
```

In [`games/packed.blood`](../../games/packed.blood).
