# scene_more

The words of a scene file for surfaces, lamps, animations, particles, sounds, joints and walkers: read and written.


```blood
pub enum SceneCover { Solid, Cut, Through }
```

```blood
pub enum SceneStuff { Fire, Smoke, Rain, Sparks, Snow, Mist, Fountain, Magic }
```

```blood
pub enum SceneJoint { Hinge, Ball, Rope, Rod, Spring, Fixed }
```

```blood
pub const SCENE_COVERS: [(SceneCover, str); 3]
```

```blood
pub const SCENE_STUFFS: [(SceneStuff, str); 8]
```

```blood
pub const SCENE_JOINTS: [(SceneJoint, str); 6]
```

In [`games/scene_more.blood`](../../games/scene_more.blood).
