# solid_hide

Leaves out what stands behind walls. Say where the large walls, hills and houses are, as boxes that lie wholly inside of them:

    g.space.walls.push(games.Wall { place, size: games.v3(5.0, 3.0, 0.2) })            // half its size; kept until you change it

Of up to 64 the 16 that hide most are used in each picture. It pays off where most of the world is behind something: towns, houses, caves. Shadows of hidden things are still thrown.


```blood
pub struct Wall { pub place: V3 = V3 {}, pub size: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 }, pub spin: Spin = Spin {} }
```

In [`games/solid_hide.blood`](../../games/solid_hide.blood).
