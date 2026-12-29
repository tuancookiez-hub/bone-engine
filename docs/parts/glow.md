# glow

The last touch on a picture in 3D: a glow around what is very bright, brightness, colours, and the shade where things touch.

    g.space.finish.glow = 0.1
    g.space.finish.warmth = 0.2
    g.space.finish = games.Finish { occlusion: 0.0, glow: 0.0 }      // for slow cards

Pictures and words that are drawn over the world stay as they are.


```blood
pub struct Finish {
    pub brightness: f32 = 1.0
    /// How strongly bright things glow, and from which brightness on. White paper in the sun has about 1. 0: no glow, and nothing is spent on it.
    pub glow: f32 = 0.10
    pub glow_from: f32 = 1.2
    /// Bright light goes softly into white, as on film. Without, it is cut off.
    pub film: bool = true
    /// 1 leaves them as they are.
    pub contrast: f32 = 1.0
    pub colour: f32 = 1.0
    /// From -1, cold, to 1, warm.
    pub warmth: f32 = 0.0
    pub tint: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 }
    /// Darker towards the corners of the window, from 0 to 1.
    pub rim: f32 = 0.0
    /// How dark corners get and how far that reaches in metres. 0: off. Then distances are not drawn beforehand either, unless lines or soft particles need them.
    pub occlusion: f32 = 1.0
    pub occlusion_reach: f32 = 0.7
    /// How much smooth surfaces mirror things that are in the picture themselves, from 0 to 1. What lies outside of it, or behind something, cannot be mirrored that way: the sky is seen there. Not in further cameras.
    pub reflections: f32 = 0.0
    /// Which distance is sharp, in metres, and how blurred everything else is: 1 as with a usual lens. 0: all is sharp.
    pub focus: f32 = 5.0
    pub blur: f32 = 0.0
    /// How much a quick turn of the camera blurs, from 0 to 1. Things that move by themselves stay sharp.
    pub motion: f32 = 0.0
    /// Shafts of light, where the sun falls past things into dusty air: 0 for none, 1 for a dusty hall. How far they are looked for, in metres. They need `space.shadows`.
    pub shafts: f32 = 0.0
    pub shafts_reach: f32 = 60.0
    /// Small shadows of the sun at the foot of things, so many metres long, such as 0.3. 0: none.
    pub contact: f32 = 0.0
    /// Smooths edges once more, also those inside of pictures with holes and of bright shine.
    pub smooth: bool = false
}
```

In [`games/glow.blood`](../../games/glow.blood).
