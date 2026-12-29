# figure_person

A simple person, made in code, to try a game with before there is a real one: 1.75 metres tall, stands, walks, runs, waves, carries, nods, smiles and blinks.

    let man = g.add_model(games.person(games.Clothes { shirt: games.tint(0.8, 0.3, 0.2) }))
    let (stand, walk, run) = (g.motion(man, "Stand"), g.motion(man, "Walk"), g.motion(man, "Run"))
    m.play_mix(walk, run, (pace - 1.4f32) / 2.1f32)                    // walks at 1.4 metres a second, runs at 3.5

Bones: Hips, Chest, Head, and Arm, Fore, Hand, Leg, Shin, Foot, each with `.L` and `.R` behind it. Animations: Stand, Walk, Run, Wave (right arm), Carry (both arms), Nod (to be added),
Fall (arms and legs in the air). Other shapes: Smile, Open, Blink. The feet are at 0, and it looks along z as models from files do.


```blood
pub struct Clothes {
    pub skin: u32 = 0xff93bce6
    pub hair: u32 = 0xff24384a
    pub shirt: u32 = 0xffb4783c
    pub trousers: u32 = 0xff5a4038
    pub shoes: u32 = 0xff202428
}
```

```blood
pub fn person(c: Clothes = Clothes
```

In [`games/figure_person.blood`](../../games/figure_person.blood).
