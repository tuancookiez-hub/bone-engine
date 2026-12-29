# path_find

Ways over the ground of `games/path_ground.blood`, around everything that blocks them now.


The nearest place where somebody can stand.

```blood
pub fn PathGround.nearest(p: PathGround, at: V3, reach: f32 = 3.0) -> Option<V3>
```

The way from one place to another. When that cannot be reached, `whole` is false and the way ends as near to it as one gets.

```blood
pub fn PathGround.find(mut p: PathGround, from: V3, to: V3) -> PathWay
```

```blood
pub fn PathGround.sees(p: PathGround, from: V3, to: V3) -> bool
```

Whether what is left of a way is still free.

```blood
pub fn PathGround.clear_way(p: PathGround, way: PathWay, place: V3) -> bool
```

Where somebody ends who goes from one place straight to another: walls and edges stop him, and he slides along them. The height is that of the ground.

```blood
pub fn PathGround.slide(p: PathGround, from: V3, to: V3) -> V3
```

In [`games/path_find.blood`](../../games/path_find.blood).
