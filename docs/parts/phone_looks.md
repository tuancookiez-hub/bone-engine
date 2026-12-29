# phone_looks

How much a phone is asked to draw. `Game.open` chooses `.Phone` there and `.Full` everywhere else, before the game sets anything of its own, so whatever a game
writes into `g.space` afterwards counts:

    g.looks(.Full)                       // everything, for a game with little in it
    g.looks(.Least)                      // for old phones, or as a choice in the game's own menu
    g.space.finish.occlusion = 0.6       // or a single one of them

| | Full | Phone | Least |
|---|---|---|---|
| Shade in corners, which needs all distances drawn beforehand | yes | no | no |
| Steps of the sun's shadow, dots of each, how far | 4, 2048, 150 m | 2, 1024, 50 m | 1, 1024, 25 m |
| Dots of 3D for each dot of the screen, across and down | 1 | 0.8 | 0.6 |
| Glow | yes | yes | no |
| Clouds | as the game says | as the game says | none |


```blood
pub enum Looks { Full, Phone, Least }
```

```blood
pub fn Game.looks(mut g: Game, how: Looks)
```

In [`games/phone_looks.blood`](../../games/phone_looks.blood).
