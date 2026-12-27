//! The same moving pictures as ../../bench, made with Bevy: rival-bevy COUNT SECONDS [IMAGE.png]
//! Set up like Bevy's own stress test `bevymark`, with its `StaticTransformOptimizations::Disabled`, because everything moves.
//! The movement runs on all cores through `par_iter_mut`, which is what Bevy offers for it.
use bevy::{
    asset::RenderAssetUsages,
    prelude::*,
    render::{
        render_resource::{Extent3d, TextureDimension, TextureFormat},
        renderer::RenderAdapterInfo,
        view::screenshot::{Screenshot, save_to_disk},
    },
    window::{PresentMode, WindowResolution},
    winit::WinitSettings,
};
use std::time::Instant;

const WIDE: f32 = 1280.0;
const HIGH: f32 = 720.0;
const SIZE: f32 = 24.0;

#[derive(Component)]
struct Speed(Vec2);

#[derive(Resource)]
struct Run {
    count: usize,
    seconds: f64,
    image: Option<String>,
    start: Instant,
    warm: Option<Instant>,
    frames: u64,
    done: u32,
}

/// The same row of numbers in both programs.
struct Dice(u32);
impl Dice {
    fn next(&mut self) -> f32 {
        self.0 = self.0.wrapping_mul(1664525).wrapping_add(1013904223);
        (self.0 >> 8) as f32 / 16777216.0
    }
}

/// Choices to try one by one: TRY=near,loop,focus,plain
fn tries(what: &str) -> bool {
    std::env::var("TRY").is_ok_and(|t| t.split(',').any(|w| w == what))
}

fn bead() -> Vec<u8> {
    let mut dots = Vec::new();
    for y in 0..64 {
        for x in 0..64 {
            let (dx, dy) = (x as f32 - 31.5, y as f32 - 31.5);
            let solid = (30.5 - (dx * dx + dy * dy).sqrt()).clamp(0.0, 1.0);
            let (lx, ly) = (dx + 9.0, dy + 10.0);
            let light = 0.72 + 0.28 * (1.0 - (lx * lx + ly * ly).sqrt() / 26.0).clamp(0.0, 1.0);
            let l = (light * 255.0 + 0.5) as u8;
            dots.extend([l, l, l, (solid * 255.0 + 0.5) as u8]);
        }
    }
    dots
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let number = |n: usize, or: f64| a.get(n).and_then(|t| t.parse().ok()).unwrap_or(or);
    let run = Run {
        count: number(0, 1000.0) as usize,
        seconds: number(1, 5.0),
        image: a.get(2).cloned(),
        start: Instant::now(),
        warm: None,
        frames: 0,
        done: 0,
    };
    App::new()
        .add_plugins(DefaultPlugins.set(WindowPlugin {
            primary_window: Some(Window {
                title: format!("Bevy: {} pictures", run.count),
                resolution: WindowResolution::new(WIDE as u32, HIGH as u32).with_scale_factor_override(1.0),
                present_mode: PresentMode::AutoNoVsync,
                focused: tries("focus"),
                ..default()
            }),
            ..default()
        }))
        .insert_resource(StaticTransformOptimizations::Disabled)
        .insert_resource(WinitSettings::continuous())
        .insert_resource(ClearColor(Color::srgb(0.05, 0.05, 0.06)))
        .insert_resource(run)
        .add_systems(Startup, setup)
        .add_systems(Update, (movement.run_if(|| !tries("loop")), movement_loop.run_if(|| tries("loop")), count))
        .run();
}

fn setup(mut commands: Commands, run: Res<Run>, mut images: ResMut<Assets<Image>>) {
    let picture = images.add(Image::new(
        Extent3d { width: 64, height: 64, depth_or_array_layers: 1 },
        TextureDimension::D2,
        bead(),
        TextureFormat::Rgba8UnormSrgb,
        if tries("both") { RenderAssetUsages::default() } else { RenderAssetUsages::RENDER_WORLD },
    ));
    if tries("msaa") {
        commands.spawn(Camera2d);
    } else {
        commands.spawn((Camera2d, Msaa::Off));
    }
    let (near, plain) = (tries("near"), tries("plain"));
    let mut dice = Dice(7);
    let mut all = Vec::with_capacity(run.count);
    for i in 0..run.count {
        let (x, y, dx, dy) = (dice.next(), dice.next(), dice.next(), dice.next());
        let (r, g, b) = (dice.next(), dice.next(), dice.next());
        all.push((
            Sprite {
                image: picture.clone(),
                color: if tries("white") { Color::WHITE } else { Color::srgb(0.35 + 0.65 * r, 0.35 + 0.65 * g, 0.35 + 0.65 * b) },
                custom_size: if plain { None } else { Some(Vec2::splat(SIZE)) },
                ..default()
            },
            // Bevy's page has its zero in the middle, and up is up.
            Transform::from_xyz(x * WIDE - WIDE / 2.0, HIGH / 2.0 - y * HIGH, i as f32 / run.count as f32 * if near { 1.0 } else { 900.0 }).with_scale(Vec3::splat(if plain { SIZE / 64.0 } else { 1.0 })),
            Speed(Vec2::new((dx - 0.5) * 400.0, -(dy - 0.5) * 400.0)),
        ));
    }
    commands.spawn_batch(all);
}

fn step(speed: &mut Speed, at: &mut Transform) {
    let d = speed.0;
    at.translation.x += d.x / 60.0;
    at.translation.y += d.y / 60.0;
    let p = at.translation;
    if (p.x < -WIDE / 2.0 && d.x < 0.0) || (p.x > WIDE / 2.0 && d.x > 0.0) {
        speed.0.x = -d.x;
    }
    if (p.y < -HIGH / 2.0 && d.y < 0.0) || (p.y > HIGH / 2.0 && d.y > 0.0) {
        speed.0.y = -d.y;
    }
}

fn movement(mut bodies: Query<(&mut Speed, &mut Transform)>) {
    bodies.par_iter_mut().for_each(|(mut speed, mut at)| step(&mut speed, &mut at));
}

fn movement_loop(mut bodies: Query<(&mut Speed, &mut Transform)>) {
    for (mut speed, mut at) in &mut bodies {
        step(&mut speed, &mut at);
    }
}

fn count(mut run: ResMut<Run>, mut commands: Commands, mut exit: MessageWriter<AppExit>, card: Res<RenderAdapterInfo>, seen: Query<&ViewVisibility, With<Speed>>) {
    let now = Instant::now();
    if run.done > 0 {
        // The image needs some pictures to come back from the card.
        run.done += 1;
        if run.done > 60 {
            exit.write(AppExit::Success);
        }
        return;
    }
    run.frames += 1;
    match run.warm {
        // The first second does not count, nor what comes before the window.
        None => {
            if (now - run.start).as_secs_f64() > 2.5 {
                run.warm = Some(now);
                run.frames = 0;
            }
        }
        Some(warm) => {
            let spent = (now - warm).as_secs_f64();
            if spent >= run.seconds {
                let rate = run.frames as f64 / spent;
                eprintln!("bevy|{}|{:.1}|{:.3}|{} seen|{} {:?}", run.count, rate, 1000.0 / rate, seen.iter().filter(|v| v.get()).count(), card.name, card.backend);
                run.done = 1;
                match run.image.clone() {
                    Some(image) => {
                        commands.spawn(Screenshot::primary_window()).observe(save_to_disk(image));
                    }
                    None => run.done = 60,
                }
            }
        }
    }
}
