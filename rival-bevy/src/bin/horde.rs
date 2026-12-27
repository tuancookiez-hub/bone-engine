//! The horde of ../../../survivors in Bevy, line by line the same rules: horde FOES STEPS SHEET.bin [IMAGE.png]
//! The rules run on plain arrays and on all cores, the quickest way there is in Bevy. Every picture is a sprite of a pool that is kept.
//! TRY=all also hands over the foes outside of the window and lets Bevy leave them out, as most games would.
use bevy::{
    asset::RenderAssetUsages,
    prelude::*,
    render::{
        render_resource::{Extent3d, TextureDimension, TextureFormat},
        view::screenshot::{Screenshot, save_to_disk},
    },
    tasks::ComputeTaskPool,
    window::{PresentMode, WindowResolution},
    winit::WinitSettings,
};
use std::time::Instant;

const WIDE: f32 = 1280.0;
const HIGH: f32 = 720.0;
const REACH: f32 = 24.0;
const EDGE: f32 = 1150.0;
const MOST_SPARKS: usize = 12000;
const MOST_NUMBERS: usize = 400;
const MOST_GEMS: usize = 4000;
const TAU: f32 = 6.28318;
const COLOURS: [[f32; 3]; 4] = [[0.45, 0.80, 0.38], [0.85, 0.33, 0.36], [0.55, 0.42, 0.92], [0.96, 0.62, 0.22]];

#[derive(Clone, Copy)]
struct Foe { x: f32, y: f32, life: f32, hurt: f32, speed: f32, kind: u32 }
#[derive(Clone, Copy)]
struct Bolt { x: f32, y: f32, dx: f32, dy: f32, life: f32, left: u32 }
#[derive(Clone, Copy)]
struct Gem { x: f32, y: f32, worth: u64 }
#[derive(Clone, Copy)]
struct Spark { x: f32, y: f32, dx: f32, dy: f32, life: f32, kind: u32 }
#[derive(Clone, Copy)]
struct Number { x: f32, y: f32, life: f32, n: u64 }

#[derive(Default)]
struct Grid { items: Vec<u32>, starts: Vec<u32>, squares: Vec<u32>, left: f32, top: f32 }
const COLS: usize = 100;
fn column(v: f32, start: f32) -> usize { ((v - start) / REACH).clamp(0.0, COLS as f32 - 1.0) as usize }
impl Grid {
    fn build(&mut self, all: &[(f32, f32)], x: f32, y: f32) {
        self.left = x - COLS as f32 * REACH / 2.0;
        self.top = y - COLS as f32 * REACH / 2.0;
        self.starts.clear();
        self.starts.resize(COLS * COLS + 1, 0);
        self.squares.clear();
        for p in all {
            let s = column(p.1, self.top) * COLS + column(p.0, self.left);
            self.squares.push(s as u32);
            self.starts[s] += 1;
        }
        let mut sum = 0;
        for s in &mut self.starts { sum += *s; *s = sum; }
        self.items.resize(all.len(), 0);
        for i in (0..all.len()).rev() {
            let s = self.squares[i] as usize;
            self.starts[s] -= 1;
            self.items[self.starts[s] as usize] = i as u32;
        }
    }
    fn near(&self, x: f32, y: f32, row: usize) -> &[u32] {
        let (col, line) = (column(x, self.left), column(y, self.top) + row);
        if line < 1 || line > COLS { return &[]; }
        let first = (line - 1) * COLS;
        &self.items[self.starts[first + col.saturating_sub(1)] as usize..self.starts[first + (col + 2).min(COLS)] as usize]
    }
}

#[derive(Resource, Default)]
struct World_ {
    x: f32, y: f32, time: f32, level: u64, xp: u64, kills: u64, wanted: usize,
    foes: Vec<Foe>, bolts: Vec<Bolt>, gems: Vec<Gem>, sparks: Vec<Spark>, numbers: Vec<Number>,
    places: Vec<(f32, f32)>, grid: Grid, dice: u32, reload: f32,
}

fn step_foe(mut f: Foe, me: usize, places: &[(f32, f32)], grid: &Grid, x: f32, y: f32, step: f32) -> Foe {
    let (mut px, mut py, mut seen) = (0.0f32, 0.0f32, 0);
    for row in 0..3 {
        for &k in grid.near(f.x, f.y, row) {
            let other = k as usize;
            if other == me { continue; }
            let (dx, dy) = (f.x - places[other].0, f.y - places[other].1);
            let d = dx * dx + dy * dy;
            if d >= REACH * REACH { continue; }
            if d < 0.01 { px += if me > other { 1.0 } else { -1.0 }; continue; }
            let far = d.sqrt();
            let push = (REACH - far) / far;
            px += dx * push;
            py += dy * push;
            seen += 1;
            if seen >= 24 { break; }
        }
    }
    let (dx, dy) = (x - f.x, y - f.y);
    let far = (dx * dx + dy * dy).sqrt().max(1.0);
    f.x += dx / far * f.speed * step + (px * 0.22).clamp(-5.0, 5.0);
    f.y += dy / far * f.speed * step + (py * 0.22).clamp(-5.0, 5.0);
    if f.x < x - EDGE { f.x += EDGE * 2.0; }
    if f.x > x + EDGE { f.x -= EDGE * 2.0; }
    if f.y < y - EDGE { f.y += EDGE * 2.0; }
    if f.y > y + EDGE { f.y -= EDGE * 2.0; }
    f.hurt = (f.hurt - step * 6.0).max(0.0);
    f
}

impl World_ {
    fn roll(&mut self) -> f32 {
        self.dice = self.dice.wrapping_mul(1664525).wrapping_add(1013904223);
        (self.dice >> 8) as f32 / 16777216.0
    }
    fn next_level(&self) -> u64 { 5 + self.level * self.level * 3 }
    fn power(&self) -> f32 { 10.0 + self.level as f32 * 2.0 }
    fn blades(&self) -> u64 { (1 + self.level / 2).min(14) }
    fn blade(&self, n: u64) -> (f32, f32) {
        let ring = 90.0 + (n % 2) as f32 * 60.0;
        let (s, c) = (self.time * 3.2 + n as f32 * TAU / self.blades() as f32).sin_cos();
        (self.x + c * ring, self.y + s * ring)
    }
    fn spawn(&mut self) {
        while self.foes.len() < self.wanted {
            let (s, c) = (self.roll() * TAU).sin_cos();
            let far = 760.0 + self.roll() * (EDGE - 760.0);
            let kind = ((self.roll() * (1.0 + self.time / 25.0)) as u32).min(3);
            let speed = 46.0 + self.roll() * 40.0;
            self.foes.push(Foe { x: self.x + c * far, y: self.y + s * far, life: 8.0 + kind as f32 * 14.0 + self.time * 0.25, hurt: 0.0, speed, kind });
        }
    }
    fn strike(&mut self, x: f32, y: f32, reach: f32, power: f32, most: u32) -> u32 {
        let mut hit = 0;
        for row in 0..3 {
            for &k in self.grid.near(x, y, row) {
                if hit >= most { return hit; }
                let f = &mut self.foes[k as usize];
                let (dx, dy) = (f.x - x, f.y - y);
                if f.life <= 0.0 || dx * dx + dy * dy > reach * reach { continue; }
                f.life -= power;
                f.hurt = 1.0;
                hit += 1;
                if self.numbers.len() < MOST_NUMBERS { self.numbers.push(Number { x: f.x, y: f.y - 14.0, life: 0.6, n: power as u64 }); }
            }
        }
        hit
    }
    fn shoot(&mut self, step: f32) {
        self.reload -= step;
        if self.reload > 0.0 { return; }
        self.reload = 0.5 / (1.0 + self.level as f32 * 0.12);
        let count = (3 + self.level).min(72);
        let turn = self.roll() * TAU;
        for n in 0..count {
            let (s, c) = (turn + n as f32 * TAU / count as f32).sin_cos();
            self.bolts.push(Bolt { x: self.x, y: self.y, dx: c * 420.0, dy: s * 420.0, life: 1.6, left: 2 + (self.level / 5) as u32 });
        }
    }
    fn bury(&mut self) {
        let mut kept = 0;
        for i in 0..self.foes.len() {
            let f = self.foes[i];
            if f.life > 0.0 { self.foes[kept] = f; kept += 1; continue; }
            self.kills += 1;
            let worth = 1 + f.kind as u64;
            if self.gems.len() < MOST_GEMS { self.gems.push(Gem { x: f.x, y: f.y, worth }); } else {
                let to = self.kills as usize % MOST_GEMS;
                self.gems[to].worth += worth;
            }
            for _ in 0..6 {
                if self.sparks.len() >= MOST_SPARKS { break; }
                let (s, c) = (self.roll() * TAU).sin_cos();
                let speed = 60.0 + self.roll() * 170.0;
                self.sparks.push(Spark { x: f.x, y: f.y, dx: c * speed, dy: s * speed, life: 1.0, kind: f.kind });
            }
        }
        self.foes.truncate(kept);
    }
    fn live(&mut self, step: f32, dx: f32, dy: f32) {
        self.time += step;
        let far = (dx * dx + dy * dy).sqrt().max(1.0);
        self.x += dx / far * 170.0 * step;
        self.y += dy / far * 170.0 * step;
        self.spawn();
        self.places.clear();
        self.places.extend(self.foes.iter().map(|f| (f.x, f.y)));
        self.grid.build(&self.places, self.x, self.y);
        let (x, y, places, grid) = (self.x, self.y, &self.places, &self.grid);
        ComputeTaskPool::get().scope(|s| {
            for (part, some) in self.foes.chunks_mut(512).enumerate() {
                s.spawn(async move {
                    for (i, f) in some.iter_mut().enumerate() { *f = step_foe(*f, part * 512 + i, places, grid, x, y, step); }
                });
            }
        });
        self.shoot(step);
        let power = self.power();
        let mut kept = 0;
        for i in 0..self.bolts.len() {
            let mut b = self.bolts[i];
            b.x += b.dx * step;
            b.y += b.dy * step;
            b.life -= step;
            let hit = self.strike(b.x, b.y, 18.0, power, 1);
            if hit >= b.left { continue; }
            b.left -= hit;
            if b.life > 0.0 { self.bolts[kept] = b; kept += 1; }
        }
        self.bolts.truncate(kept);
        for n in 0..self.blades() {
            let (x, y) = self.blade(n);
            self.strike(x, y, 24.0, power * 0.5, 12);
        }
        self.bury();
        let (x, y) = (self.x, self.y);
        let mut xp = 0;
        self.gems.retain_mut(|g| {
            let (gx, gy) = (x - g.x, y - g.y);
            let d = gx * gx + gy * gy;
            if d < 18.0 * 18.0 { xp += g.worth; return false; }
            if d < 130.0 * 130.0 { let k = 420.0 * step / d.sqrt(); g.x += gx * k; g.y += gy * k; }
            true
        });
        self.xp += xp;
        while self.xp >= self.next_level() { self.xp -= self.next_level(); self.level += 1; }
        self.sparks.retain_mut(|s| { s.x += s.dx * step; s.y += s.dy * step; s.life -= step * 2.4; s.life > 0.0 });
        self.numbers.retain_mut(|n| { n.y -= 40.0 * step; n.life -= step; n.life > 0.0 });
    }
}

#[derive(Clone, Copy)]
struct Piece { what: u32, x: f32, y: f32, w: f32, h: f32, turn: f32, tint: [f32; 4] }

fn write_number(out: &mut Vec<Piece>, n: u64, x: f32, y: f32, size: f32, tint: [f32; 4]) {
    let s = n.to_string();
    let left = x - (s.len() as f32 - 1.0) * size * 0.36;
    for (i, c) in s.bytes().enumerate() { out.push(Piece { what: 16 + c as u32 - 48, x: left + i as f32 * size * 0.72, y, w: size, h: size, turn: 0.0, tint }); }
}

fn draw(w: &World_, out: &mut Vec<Piece>, all: bool) {
    let mut put = |what, x, y, w, h, turn, tint| out.push(Piece { what, x, y, w, h, turn, tint });
    let (ox, oy) = (WIDE / 2.0 - w.x, HIGH / 2.0 - w.y);
    let size = 80.0;
    let (first_x, first_y) = ((-ox / size).floor(), (-oy / size).floor());
    for row in 0..11 { for col in 0..18 {
        let (gx, gy) = (first_x + col as f32, first_y + row as f32);
        if (gx + gy) - 2.0 * ((gx + gy) / 2.0).floor() > 0.5 { put(8, ox + (gx + 0.5) * size, oy + (gy + 0.5) * size, size, size, 0.0, [0.085, 0.10, 0.105, 1.0]); }
    } }
    for g in &w.gems {
        let (x, y) = (g.x + ox, g.y + oy);
        if all || (x > -20.0 && y > -20.0 && x < WIDE + 20.0 && y < HIGH + 20.0) { put(6, x, y, 16.0, 16.0, 0.0, if g.worth > 3 { [1.0, 0.45, 0.6, 1.0] } else { [0.35, 0.85, 1.0, 1.0] }); }
    }
    let beat = w.time * 9.0;
    for &k in &w.grid.items {
        let i = k as usize;
        if i >= w.foes.len() { continue; }
        let f = w.foes[i];
        let (x, y) = (f.x + ox, f.y + oy);
        if !all && (x < -30.0 || y < -30.0 || x > WIDE + 30.0 || y > HIGH + 30.0) { continue; }
        let hop = (beat + i as f32).sin();
        let big = 26.0 + f.kind as f32 * 3.0;
        let k = 1.0 - f.hurt * 0.55;
        put(f.kind, x, y, big * (1.0 + hop * 0.05), big * (1.0 - hop * 0.07), 0.0, [1.0, k, k, 1.0]);
    }
    put(7, WIDE / 2.0, HIGH / 2.0, 130.0, 130.0, 0.0, [1.0, 0.85, 0.5, 0.35]);
    for n in 0..w.blades() { let (x, y) = w.blade(n); put(9, x + ox, y + oy, 38.0, 38.0, w.time * 14.0, [0.85, 0.95, 1.0, 1.0]); }
    for b in &w.bolts { put(5, b.x + ox, b.y + oy, 20.0, 20.0, 0.0, [1.0, 0.86, 0.35, 1.0]); }
    put(4, WIDE / 2.0, HIGH / 2.0, 36.0, 36.0, 0.0, [1.0; 4]);
    for s in &w.sparks {
        let [r, g, b] = COLOURS[s.kind as usize];
        let size = 5.0 + 11.0 * s.life;
        put(7, s.x + ox, s.y + oy, size, size, 0.0, [r, g, b, s.life]);
    }
    for n in &w.numbers { write_number(out, n.n, n.x + ox, n.y + oy, 15.0, [1.0, 1.0, 0.85, (n.life * 3.0).min(1.0)]); }
    write_number(out, w.level, WIDE - 40.0, 36.0, 32.0, [0.35, 0.85, 1.0, 1.0]);
    write_number(out, w.kills, WIDE / 2.0, 40.0, 38.0, [1.0; 4]);
    write_number(out, w.foes.len() as u64, 70.0, 36.0, 26.0, [1.0, 0.55, 0.5, 1.0]);
}

#[derive(Component)]
struct Part(usize);

#[derive(Resource)]
struct Run { steps: u64, image: Option<String>, sheet: Handle<Image>, all: bool, done: u32, n: u64, warm: Instant, last: Instant, worst: f64, slow: u64, rules: f64, pieces: Vec<Piece>, pool: usize }

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (foes, steps, sheet) = (a[0].parse().unwrap(), a[1].parse().unwrap(), a[2].clone());
    let image = a.get(3).cloned();
    App::new()
        .add_plugins(DefaultPlugins.set(WindowPlugin {
            primary_window: Some(Window {
                title: "Bevy: the horde".into(),
                resolution: WindowResolution::new(WIDE as u32, HIGH as u32).with_scale_factor_override(1.0),
                present_mode: PresentMode::AutoNoVsync,
                focused: false,
                ..default()
            }),
            ..default()
        }))
        .insert_resource(StaticTransformOptimizations::Disabled)
        .insert_resource(WinitSettings::continuous())
        .insert_resource(ClearColor(Color::srgb(0.065, 0.08, 0.085)))
        .insert_resource(World_ { wanted: foes, level: 40, dice: 5, ..default() })
        .add_systems(Startup, move |mut commands: Commands, mut images: ResMut<Assets<Image>>| {
            // Our sheet has its colours multiplied by how solid they are, Bevy wants them plain.
            let mut dots = std::fs::read(&sheet).unwrap();
            for d in dots.chunks_mut(4) { if d[3] > 0 { for i in 0..3 { d[i] = (d[i] as u32 * 255 / d[3] as u32).min(255) as u8; } } }
            let sheet = images.add(Image::new(Extent3d { width: 1024, height: 128, depth_or_array_layers: 1 }, TextureDimension::D2, dots, TextureFormat::Rgba8UnormSrgb, RenderAssetUsages::RENDER_WORLD));
            commands.spawn((Camera2d, Msaa::Off));
            commands.insert_resource(Run { steps, image: image.clone(), sheet, all: std::env::var("TRY").is_ok_and(|t| t == "all"), done: 0, n: 0, warm: Instant::now(), last: Instant::now(), worst: 0.0, slow: 0, rules: 0.0, pieces: Vec::new(), pool: 0 });
        })
        .add_systems(Update, (rules, show).chain())
        .run();
}

fn rules(mut w: ResMut<World_>, mut run: ResMut<Run>, mut commands: Commands, mut exit: MessageWriter<AppExit>) {
    let now = Instant::now();
    if run.done > 0 {
        run.done += 1;
        if run.done > 40 { exit.write(AppExit::Success); }
        return;
    }
    // As many steps to warm up as are measured, the same ones in both programs.
    if run.n == run.steps { run.warm = now; run.worst = 0.0; run.slow = 0; run.rules = 0.0; } else {
        let took = (now - run.last).as_secs_f64() * 1000.0;
        run.worst = run.worst.max(took);
        if took > 16.666667 { run.slow += 1; }
    }
    run.last = now;
    if run.n == run.steps * 2 {
        let spent = (now - run.warm).as_secs_f64() * 1000.0 / run.steps as f64;
        eprintln!("bevy|{}|{:.1}|{:.2} rules|{:.1} worst|{} of {} too slow|{} kills, {} drawn", w.wanted, 1000.0 / spent, run.rules / run.steps as f64, run.worst, run.slow, run.steps, w.kills, run.pieces.len());
        run.done = 1;
        match run.image.clone() { Some(i) => { commands.spawn(Screenshot::primary_window()).observe(save_to_disk(i)); } None => run.done = 40 }
        return;
    }
    run.n += 1;
    let (s, c) = (w.time * 0.6).sin_cos();
    w.live(1.0 / 60.0, c, s);
    run.rules += now.elapsed().as_secs_f64() * 1000.0;
    let run = &mut *run;
    run.pieces.clear();
    draw(&w, &mut run.pieces, run.all);
}

fn show(mut commands: Commands, mut run: ResMut<Run>, mut parts: Query<(&Part, &mut Sprite, &mut Transform, &mut Visibility)>) {
    let pieces = &run.pieces;
    let place = |i: usize, p: &Piece| Transform { translation: Vec3::new(p.x - WIDE / 2.0, HIGH / 2.0 - p.y, i as f32 * 0.002), rotation: Quat::from_rotation_z(-p.turn), scale: Vec3::ONE };
    let cell = |p: &Piece| { let c = Vec2::new((p.what % 16) as f32 * 64.0, (p.what / 16) as f32 * 64.0); Rect { min: c, max: c + 64.0 } };
    let tint = |p: &Piece| Color::srgba(p.tint[0], p.tint[1], p.tint[2], p.tint[3]);
    parts.par_iter_mut().for_each(|(n, mut sprite, mut at, mut seen)| {
        let Some(p) = pieces.get(n.0) else { seen.set_if_neq(Visibility::Hidden); return };
        seen.set_if_neq(Visibility::Inherited);
        *at = place(n.0, p);
        sprite.color = tint(p);
        sprite.rect = Some(cell(p));
        sprite.custom_size = Some(Vec2::new(p.w, p.h));
    });
    if pieces.len() > run.pool {
        let more: Vec<_> = (run.pool..pieces.len()).map(|i| {
            let p = &pieces[i];
            (Part(i), Sprite { image: run.sheet.clone(), color: tint(p), rect: Some(cell(p)), custom_size: Some(Vec2::new(p.w, p.h)), ..default() }, place(i, p), Visibility::Inherited)
        }).collect();
        commands.spawn_batch(more);
        run.pool = pieces.len();
    }
}
