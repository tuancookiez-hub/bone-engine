// The horde of ../../survivors in Phaser, rule for rule the same as ../../rival-bevy/src/bin/horde.rs. Rules on plain typed arrays, every picture an Image of a pool that is kept.
const q = new URLSearchParams(location.search), WANTED = +q.get("foes"), STEPS = +q.get("steps"), SHOT = q.get("shot");
const WIDE = 1280, HIGH = 720, REACH = 24, EDGE = 1150, COLS = 100, TAU = 6.28318, MOST_SPARKS = 12000, MOST_NUMBERS = 400, MOST_GEMS = 4000;
const COLOURS = [[0.45, 0.80, 0.38], [0.85, 0.33, 0.36], [0.55, 0.42, 0.92], [0.96, 0.62, 0.22]];
const F = (n) => new Float32Array(n), N = WANTED + 16;
const fx = F(N), fy = F(N), life = F(N), hurt = F(N), speed = F(N), kind = new Uint8Array(N), px = F(N), py = F(N), items = new Uint32Array(N), squares = new Uint32Array(N), starts = new Uint32Array(COLS * COLS + 1);
let foes = 0, left = 0, top_ = 0, bolts = [], gems = [], sparks = [], numbers = [], x = 0, y = 0, time = 0, level = 40, xp = 0, kills = 0, dice = 5, reload = 0;
const roll = () => { dice = (Math.imul(dice, 1664525) + 1013904223) >>> 0; return (dice >>> 8) / 16777216; };
const column = (v, s) => { const c = (v - s) / REACH; return c < 0 ? 0 : c > COLS - 1 ? COLS - 1 : c | 0; };
const blades = () => Math.min(1 + (level >> 1), 14);
const blade = (n) => { const ring = 90 + (n % 2) * 60, a = time * 3.2 + n * TAU / blades(); return [x + Math.cos(a) * ring, y + Math.sin(a) * ring]; };
function spawn() {
  while (foes < WANTED) {
    const a = roll() * TAU, far = 760 + roll() * (EDGE - 760), k = Math.min((roll() * (1 + time / 25)) | 0, 3), i = foes++;
    fx[i] = x + Math.cos(a) * far; fy[i] = y + Math.sin(a) * far; life[i] = 8 + k * 14 + time * 0.25; hurt[i] = 0; speed[i] = 46 + roll() * 40; kind[i] = k;
  }
}
function build() {
  left = x - COLS * REACH / 2; top_ = y - COLS * REACH / 2; starts.fill(0);
  for (let i = 0; i < foes; i++) { px[i] = fx[i]; py[i] = fy[i]; const s = column(py[i], top_) * COLS + column(px[i], left); squares[i] = s; starts[s]++; }
  let sum = 0;
  for (let s = 0; s < starts.length; s++) { sum += starts[s]; starts[s] = sum; }
  for (let i = foes - 1; i >= 0; i--) items[--starts[squares[i]]] = i;
}
function stepFoes(step) {
  for (let i = 0; i < foes; i++) {
    const X = fx[i], Y = fy[i], col = column(X, left), row0 = column(Y, top_);
    let ax = 0, ay = 0, seen = 0;
    for (let line = Math.max(row0, 1); line <= Math.min(row0 + 2, COLS); line++) {
      const first = (line - 1) * COLS, to = starts[first + Math.min(col + 2, COLS)];
      for (let k = starts[first + Math.max(col - 1, 0)]; k < to; k++) {
        const o = items[k];
        if (o === i) continue;
        const dx = X - px[o], dy = Y - py[o], d = dx * dx + dy * dy;
        if (d >= REACH * REACH) continue;
        if (d < 0.01) { ax += i > o ? 1 : -1; continue; }
        const far = Math.sqrt(d), push = (REACH - far) / far;
        ax += dx * push; ay += dy * push;
        if (++seen >= 24) break;
      }
    }
    const dx = x - X, dy = y - Y, far = Math.max(Math.sqrt(dx * dx + dy * dy), 1);
    let nx = X + dx / far * speed[i] * step + Math.max(-5, Math.min(5, ax * 0.22)), ny = Y + dy / far * speed[i] * step + Math.max(-5, Math.min(5, ay * 0.22));
    if (nx < x - EDGE) nx += EDGE * 2; if (nx > x + EDGE) nx -= EDGE * 2;
    if (ny < y - EDGE) ny += EDGE * 2; if (ny > y + EDGE) ny -= EDGE * 2;
    fx[i] = nx; fy[i] = ny; hurt[i] = Math.max(hurt[i] - step * 6, 0);
  }
}
function strike(X, Y, reach, power, most) {
  let hit = 0;
  const col = column(X, left), row0 = column(Y, top_);
  for (let line = Math.max(row0, 1); line <= Math.min(row0 + 2, COLS); line++) {
    const first = (line - 1) * COLS, to = starts[first + Math.min(col + 2, COLS)];
    for (let k = starts[first + Math.max(col - 1, 0)]; k < to; k++) {
      if (hit >= most) return hit;
      const i = items[k], dx = fx[i] - X, dy = fy[i] - Y;
      if (life[i] <= 0 || dx * dx + dy * dy > reach * reach) continue;
      life[i] -= power; hurt[i] = 1; hit++;
      if (numbers.length < MOST_NUMBERS) numbers.push({ x: fx[i], y: fy[i] - 14, life: 0.6, n: power | 0 });
    }
  }
  return hit;
}
function keep(all, f) { let n = 0; for (let i = 0; i < all.length; i++) if (f(all[i])) all[n++] = all[i]; all.length = n; }
function live(step, dx, dy) {
  time += step;
  const far = Math.max(Math.hypot(dx, dy), 1);
  x += dx / far * 170 * step; y += dy / far * 170 * step;
  spawn(); build(); stepFoes(step);
  reload -= step;
  if (reload <= 0) {
    reload = 0.5 / (1 + level * 0.12);
    const count = Math.min(3 + level, 72), turn = roll() * TAU;
    for (let n = 0; n < count; n++) { const a = turn + n * TAU / count; bolts.push({ x, y, dx: Math.cos(a) * 420, dy: Math.sin(a) * 420, life: 1.6, left: 2 + ((level / 5) | 0) }); }
  }
  const power = 10 + level * 2;
  keep(bolts, (b) => { b.x += b.dx * step; b.y += b.dy * step; b.life -= step; const hit = strike(b.x, b.y, 18, power, 1); if (hit >= b.left) return false; b.left -= hit; return b.life > 0; });
  for (let n = 0; n < blades(); n++) { const [X, Y] = blade(n); strike(X, Y, 24, power * 0.5, 12); }
  let kept = 0;
  for (let i = 0; i < foes; i++) {
    if (life[i] > 0) { if (kept !== i) { fx[kept] = fx[i]; fy[kept] = fy[i]; life[kept] = life[i]; hurt[kept] = hurt[i]; speed[kept] = speed[i]; kind[kept] = kind[i]; } kept++; continue; }
    kills++;
    const worth = 1 + kind[i];
    if (gems.length < MOST_GEMS) gems.push({ x: fx[i], y: fy[i], worth }); else gems[kills % MOST_GEMS].worth += worth;
    for (let k = 0; k < 6 && sparks.length < MOST_SPARKS; k++) { const a = roll() * TAU, v = 60 + roll() * 170; sparks.push({ x: fx[i], y: fy[i], dx: Math.cos(a) * v, dy: Math.sin(a) * v, life: 1, kind: kind[i] }); }
  }
  foes = kept;
  keep(gems, (g) => { const gx = x - g.x, gy = y - g.y, d = gx * gx + gy * gy; if (d < 324) { xp += g.worth; return false; } if (d < 16900) { const k = 420 * step / Math.sqrt(d); g.x += gx * k; g.y += gy * k; } return true; });
  while (xp >= 5 + level * level * 3) { xp -= 5 + level * level * 3; level++; }
  keep(sparks, (s) => { s.x += s.dx * step; s.y += s.dy * step; s.life -= step * 2.4; return s.life > 0; });
  keep(numbers, (n) => { n.y -= 40 * step; n.life -= step; return n.life > 0; });
}

const pool = [];
let scene, used = 0;
function put(what, X, Y, w, h, turn, r, g, b, a) {
  let s = pool[used];
  if (!s) { s = scene.add.image(0, 0, "sheet", what); pool.push(s); } else if (!s.visible) s.visible = true;
  used++;
  if (s.what !== what) { s.what = what; s.setFrame(what, false, false); }
  s.x = X; s.y = Y; s.scaleX = w / 64; s.scaleY = h / 64; s.rotation = turn; s.alpha = a;
  s.setTint(((r * 255) << 16) | ((g * 255) << 8) | (b * 255));
}
function digits(n, X, Y, size, r, g, b, a) { const s = String(n), l = X - (s.length - 1) * size * 0.36; for (let i = 0; i < s.length; i++) put(16 + s.charCodeAt(i) - 48, l + i * size * 0.72, Y, size, size, 0, r, g, b, a); }
function draw() {
  used = 0;
  const ox = WIDE / 2 - x, oy = HIGH / 2 - y, size = 80, fx0 = Math.floor(-ox / size), fy0 = Math.floor(-oy / size);
  for (let row = 0; row < 11; row++) for (let col = 0; col < 18; col++) { const gx = fx0 + col, gy = fy0 + row; if ((gx + gy) & 1) put(8, ox + (gx + 0.5) * size, oy + (gy + 0.5) * size, size, size, 0, 0.085, 0.10, 0.105, 1); }
  for (const g of gems) { const X = g.x + ox, Y = g.y + oy; if (X > -20 && Y > -20 && X < WIDE + 20 && Y < HIGH + 20) g.worth > 3 ? put(6, X, Y, 16, 16, 0, 1, 0.45, 0.6, 1) : put(6, X, Y, 16, 16, 0, 0.35, 0.85, 1, 1); }
  const beat = time * 9, count = starts[COLS * COLS];
  for (let k = 0; k < count; k++) {
    const i = items[k];
    if (i >= foes) continue;
    const X = fx[i] + ox, Y = fy[i] + oy;
    if (X < -30 || Y < -30 || X > WIDE + 30 || Y > HIGH + 30) continue;
    const hop = Math.sin(beat + i), big = 26 + kind[i] * 3, c = 1 - hurt[i] * 0.55;
    put(kind[i], X, Y, big * (1 + hop * 0.05), big * (1 - hop * 0.07), 0, 1, c, c, 1);
  }
  put(7, WIDE / 2, HIGH / 2, 130, 130, 0, 1, 0.85, 0.5, 0.35);
  for (let n = 0; n < blades(); n++) { const [X, Y] = blade(n); put(9, X + ox, Y + oy, 38, 38, time * 14, 0.85, 0.95, 1, 1); }
  for (const b of bolts) put(5, b.x + ox, b.y + oy, 20, 20, 0, 1, 0.86, 0.35, 1);
  put(4, WIDE / 2, HIGH / 2, 36, 36, 0, 1, 1, 1, 1);
  for (const s of sparks) { const c = COLOURS[s.kind], z = 5 + 11 * s.life; put(7, s.x + ox, s.y + oy, z, z, 0, c[0], c[1], c[2], s.life); }
  for (const n of numbers) digits(n.n, n.x + ox, n.y + oy, 15, 1, 1, 0.85, Math.min(n.life * 3, 1));
  digits(level, WIDE - 40, 36, 32, 0.35, 0.85, 1, 1); digits(kills, WIDE / 2, 40, 38, 1, 1, 1, 1); digits(foes, 70, 36, 26, 1, 0.55, 0.5, 1);
  for (let i = used; i < pool.length; i++) pool[i].visible = false;
}

let n = 0, warm = 0, last = 0, worst = 0, slow = 0, rules = 0, over = false;
new Phaser.Game({
  type: Phaser.WEBGL, width: WIDE, height: HIGH, backgroundColor: "#111415", banner: false, audio: { noAudio: true }, antialias: true, powerPreference: "high-performance",
  render: { preserveDrawingBuffer: !!SHOT },
  scene: {
    preload() { this.load.spritesheet("sheet", "sheet.png", { frameWidth: 64, frameHeight: 64 }); },
    create() { scene = this; },
    update() {
      if (over) return;
      const now = performance.now();
      if (n === STEPS) { warm = now; worst = slow = rules = 0; } else if (n > 0) { const took = now - last; worst = Math.max(worst, took); if (took > 16.666667) slow++; }
      last = now;
      if (n === STEPS * 2) {
        over = true;
        const spent = (now - warm) / STEPS, line = `phaser|${WANTED}|${(1000 / spent).toFixed(1)}|${(rules / STEPS).toFixed(2)} rules|${worst.toFixed(1)} worst|${slow} of ${STEPS} too slow|${kills} kills, ${used} drawn|${Phaser.VERSION}, ${(() => { const g = document.createElement("canvas").getContext("webgl"), e = g.getExtension("WEBGL_debug_renderer_info"); return g.getParameter(e ? e.UNMASKED_RENDERER_WEBGL : g.RENDERER); })()}`;
        fetch("/done", { method: "POST", body: line + "\n" + (SHOT ? this.game.canvas.toDataURL("image/png") : "") });
        return;
      }
      n++;
      live(1 / 60, Math.cos(time * 0.6), Math.sin(time * 0.6));
      rules += performance.now() - now;
      draw();
    },
  },
});
