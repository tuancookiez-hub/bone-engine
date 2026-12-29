// The horde of ../../survivors in MonoGame, rule for rule the same as ../../rival-bevy/src/bin/horde.rs: horde FOES STEPS SHEET.bin [IMAGE.png]
// Rules on plain arrays and on all cores, everything drawn with one SpriteBatch, MonoGame's own way.
using System.Diagnostics;
using Microsoft.Xna.Framework;
using Microsoft.Xna.Framework.Graphics;

using var game = new Horde(int.Parse(args[0]), int.Parse(args[1]), args[2], args.Length > 3 ? args[3] : null);
game.Run();

struct Foe { public float X, Y, Life, Hurt, Speed; public int Kind; }
struct Bolt { public float X, Y, Dx, Dy, Life; public int Left; }
struct Gem { public float X, Y; public long Worth; }
struct Spark { public float X, Y, Dx, Dy, Life; public int Kind; }
struct Number { public float X, Y, Life; public int N; }

class Horde : Game {
    const float WIDE = 1280, HIGH = 720, REACH = 24, EDGE = 1150, TAU = 6.28318f;
    const int COLS = 100, MOST_SPARKS = 12000, MOST_NUMBERS = 400, MOST_GEMS = 4000;
    static readonly Vector3[] COLOURS = [new(0.45f, 0.80f, 0.38f), new(0.85f, 0.33f, 0.36f), new(0.55f, 0.42f, 0.92f), new(0.96f, 0.62f, 0.22f)];
    readonly int wanted, steps; readonly string sheetFile, image;
    readonly Foe[] foes; readonly float[] px, py; readonly int[] items, squares; readonly int[] starts = new int[COLS * COLS + 1];
    readonly List<Bolt> bolts = []; readonly List<Gem> gems = []; readonly List<Spark> sparks = []; readonly List<Number> numbers = [];
    int nf, level = 40, kills; long xp; float x, y, time, reload, left, top; uint dice = 5;
    SpriteBatch batch; Texture2D sheet; int drawn, n, slow; long warm, last; double worst, rules; bool over;

    public Horde(int foes_, int steps_, string sheet_, string image_) {
        wanted = foes_; steps = steps_; sheetFile = sheet_; image = image_;
        foes = new Foe[wanted + 1]; px = new float[wanted + 1]; py = new float[wanted + 1]; items = new int[wanted + 1]; squares = new int[wanted + 1];
        _ = new GraphicsDeviceManager(this) { PreferredBackBufferWidth = 1280, PreferredBackBufferHeight = 720, SynchronizeWithVerticalRetrace = false, GraphicsProfile = GraphicsProfile.HiDef };
        IsFixedTimeStep = false; InactiveSleepTime = TimeSpan.Zero; Window.Title = "MonoGame: the horde";
    }
    protected override void LoadContent() { batch = new SpriteBatch(GraphicsDevice); sheet = new Texture2D(GraphicsDevice, 1024, 128); sheet.SetData(File.ReadAllBytes(sheetFile)); }

    float Roll() { dice = unchecked(dice * 1664525u + 1013904223u); return (dice >> 8) / 16777216f; }
    static int Column(float v, float s) { var c = (v - s) / REACH; return c < 0 ? 0 : c > COLS - 1 ? COLS - 1 : (int)c; }
    int Blades => Math.Min(1 + level / 2, 14);
    (float, float) Blade(int i) { var ring = 90 + i % 2 * 60; var (s, c) = MathF.SinCos(time * 3.2f + i * TAU / Blades); return (x + c * ring, y + s * ring); }
    void Spawn() {
        while (nf < wanted) {
            var (s, c) = MathF.SinCos(Roll() * TAU);
            var far = 760 + Roll() * (EDGE - 760);
            var kind = Math.Min((int)(Roll() * (1 + time / 25)), 3);
            foes[nf++] = new Foe { X = x + c * far, Y = y + s * far, Life = 8 + kind * 14 + time * 0.25f, Speed = 46 + Roll() * 40, Kind = kind };
        }
    }
    void Build() {
        left = x - COLS * REACH / 2; top = y - COLS * REACH / 2;
        Array.Clear(starts);
        for (var i = 0; i < nf; i++) { px[i] = foes[i].X; py[i] = foes[i].Y; var s = Column(py[i], top) * COLS + Column(px[i], left); squares[i] = s; starts[s]++; }
        var sum = 0;
        for (var s = 0; s < starts.Length; s++) { sum += starts[s]; starts[s] = sum; }
        for (var i = nf - 1; i >= 0; i--) items[--starts[squares[i]]] = i;
    }
    void StepFoe(int i, float step) {
        ref var f = ref foes[i];
        float ax = 0, ay = 0; var seen = 0;
        int col = Column(f.X, left), row0 = Column(f.Y, top);
        for (var line = Math.Max(row0, 1); line <= Math.Min(row0 + 2, COLS); line++) {
            var first = (line - 1) * COLS; var to = starts[first + Math.Min(col + 2, COLS)];
            for (var k = starts[first + Math.Max(col - 1, 0)]; k < to; k++) {
                var o = items[k];
                if (o == i) continue;
                float dx = f.X - px[o], dy = f.Y - py[o], d = dx * dx + dy * dy;
                if (d >= REACH * REACH) continue;
                if (d < 0.01f) { ax += i > o ? 1 : -1; continue; }
                float far = MathF.Sqrt(d), push = (REACH - far) / far;
                ax += dx * push; ay += dy * push;
                if (++seen >= 24) break;
            }
        }
        float gx = x - f.X, gy = y - f.Y, long_ = MathF.Max(MathF.Sqrt(gx * gx + gy * gy), 1);
        f.X += gx / long_ * f.Speed * step + Math.Clamp(ax * 0.22f, -5, 5);
        f.Y += gy / long_ * f.Speed * step + Math.Clamp(ay * 0.22f, -5, 5);
        if (f.X < x - EDGE) f.X += EDGE * 2; if (f.X > x + EDGE) f.X -= EDGE * 2;
        if (f.Y < y - EDGE) f.Y += EDGE * 2; if (f.Y > y + EDGE) f.Y -= EDGE * 2;
        f.Hurt = MathF.Max(f.Hurt - step * 6, 0);
    }
    int Strike(float X, float Y, float reach, float power, int most) {
        var hit = 0; int col = Column(X, left), row0 = Column(Y, top);
        for (var line = Math.Max(row0, 1); line <= Math.Min(row0 + 2, COLS); line++) {
            var first = (line - 1) * COLS; var to = starts[first + Math.Min(col + 2, COLS)];
            for (var k = starts[first + Math.Max(col - 1, 0)]; k < to; k++) {
                if (hit >= most) return hit;
                ref var f = ref foes[items[k]];
                float dx = f.X - X, dy = f.Y - Y;
                if (f.Life <= 0 || dx * dx + dy * dy > reach * reach) continue;
                f.Life -= power; f.Hurt = 1; hit++;
                if (numbers.Count < MOST_NUMBERS) numbers.Add(new Number { X = f.X, Y = f.Y - 14, Life = 0.6f, N = (int)power });
            }
        }
        return hit;
    }
    void Live(float step, float dx, float dy) {
        time += step;
        var far = MathF.Max(MathF.Sqrt(dx * dx + dy * dy), 1);
        x += dx / far * 170 * step; y += dy / far * 170 * step;
        Spawn(); Build();
        Parallel.For(0, (nf + 511) / 512, part => { for (var i = part * 512; i < Math.Min(part * 512 + 512, nf); i++) StepFoe(i, step); });
        reload -= step;
        if (reload <= 0) {
            reload = 0.5f / (1 + level * 0.12f);
            var count = Math.Min(3 + level, 72); var turn = Roll() * TAU;
            for (var i = 0; i < count; i++) { var (s, c) = MathF.SinCos(turn + i * TAU / count); bolts.Add(new Bolt { X = x, Y = y, Dx = c * 420, Dy = s * 420, Life = 1.6f, Left = 2 + level / 5 }); }
        }
        float power = 10 + level * 2; var kept = 0;
        for (var i = 0; i < bolts.Count; i++) {
            var b = bolts[i];
            b.X += b.Dx * step; b.Y += b.Dy * step; b.Life -= step;
            var hit = Strike(b.X, b.Y, 18, power, 1);
            if (hit >= b.Left) continue;
            b.Left -= hit;
            if (b.Life > 0) bolts[kept++] = b;
        }
        bolts.RemoveRange(kept, bolts.Count - kept);
        for (var i = 0; i < Blades; i++) { var (X, Y) = Blade(i); Strike(X, Y, 24, power * 0.5f, 12); }
        kept = 0;
        for (var i = 0; i < nf; i++) {
            var f = foes[i];
            if (f.Life > 0) { foes[kept++] = f; continue; }
            kills++;
            var worth = 1 + f.Kind;
            if (gems.Count < MOST_GEMS) gems.Add(new Gem { X = f.X, Y = f.Y, Worth = worth }); else { var g = gems[kills % MOST_GEMS]; g.Worth += worth; gems[kills % MOST_GEMS] = g; }
            for (var k = 0; k < 6 && sparks.Count < MOST_SPARKS; k++) { var (s, c) = MathF.SinCos(Roll() * TAU); var v = 60 + Roll() * 170; sparks.Add(new Spark { X = f.X, Y = f.Y, Dx = c * v, Dy = s * v, Life = 1, Kind = f.Kind }); }
        }
        nf = kept; kept = 0;
        for (var i = 0; i < gems.Count; i++) {
            var g = gems[i]; float gx = x - g.X, gy = y - g.Y, d = gx * gx + gy * gy;
            if (d < 324) { xp += g.Worth; continue; }
            if (d < 16900) { var k = 420 * step / MathF.Sqrt(d); g.X += gx * k; g.Y += gy * k; }
            gems[kept++] = g;
        }
        gems.RemoveRange(kept, gems.Count - kept);
        while (xp >= 5 + (long)level * level * 3) { xp -= 5 + (long)level * level * 3; level++; }
        kept = 0;
        for (var i = 0; i < sparks.Count; i++) { var s = sparks[i]; s.X += s.Dx * step; s.Y += s.Dy * step; s.Life -= step * 2.4f; if (s.Life > 0) sparks[kept++] = s; }
        sparks.RemoveRange(kept, sparks.Count - kept); kept = 0;
        for (var i = 0; i < numbers.Count; i++) { var m = numbers[i]; m.Y -= 40 * step; m.Life -= step; if (m.Life > 0) numbers[kept++] = m; }
        numbers.RemoveRange(kept, numbers.Count - kept);
    }

    // The sheet has its colours multiplied by how solid they are, so tints are too.
    void Put(int what, float X, float Y, float w, float h, float turn, float r, float g, float b, float a) {
        batch.Draw(sheet, new Vector2(X, Y), new Rectangle(what % 16 * 64, what / 16 * 64, 64, 64), new Color(r * a, g * a, b * a, a), turn, new Vector2(32, 32), new Vector2(w / 64, h / 64), SpriteEffects.None, 0);
        drawn++;
    }
    void Digits(long v, float X, float Y, float size, float r, float g, float b, float a) { var s = v.ToString(); var l = X - (s.Length - 1) * size * 0.36f; for (var i = 0; i < s.Length; i++) Put(16 + s[i] - '0', l + i * size * 0.72f, Y, size, size, 0, r, g, b, a); }
    protected override void Draw(GameTime _) {
        GraphicsDevice.Clear(new Color(0.065f, 0.08f, 0.085f));
        drawn = 0;
        batch.Begin(SpriteSortMode.Deferred, BlendState.AlphaBlend, SamplerState.LinearClamp);
        float ox = WIDE / 2 - x, oy = HIGH / 2 - y, size = 80; int fx = (int)MathF.Floor(-ox / size), fy = (int)MathF.Floor(-oy / size);
        for (var row = 0; row < 11; row++) for (var col = 0; col < 18; col++) { int gx = fx + col, gy = fy + row; if (((gx + gy) & 1) == 1) Put(8, ox + (gx + 0.5f) * size, oy + (gy + 0.5f) * size, size, size, 0, 0.085f, 0.10f, 0.105f, 1); }
        foreach (var g in gems) { float X = g.X + ox, Y = g.Y + oy; if (X > -20 && Y > -20 && X < WIDE + 20 && Y < HIGH + 20) { if (g.Worth > 3) Put(6, X, Y, 16, 16, 0, 1, 0.45f, 0.6f, 1); else Put(6, X, Y, 16, 16, 0, 0.35f, 0.85f, 1, 1); } }
        var beat = time * 9;
        for (var k = 0; k < starts[COLS * COLS]; k++) {
            var i = items[k];
            if (i >= nf) continue;
            ref var f = ref foes[i]; float X = f.X + ox, Y = f.Y + oy;
            if (X < -30 || Y < -30 || X > WIDE + 30 || Y > HIGH + 30) continue;
            float hop = MathF.Sin(beat + i), big = 26 + f.Kind * 3, c = 1 - f.Hurt * 0.55f;
            Put(f.Kind, X, Y, big * (1 + hop * 0.05f), big * (1 - hop * 0.07f), 0, 1, c, c, 1);
        }
        Put(7, WIDE / 2, HIGH / 2, 130, 130, 0, 1, 0.85f, 0.5f, 0.35f);
        for (var i = 0; i < Blades; i++) { var (X, Y) = Blade(i); Put(9, X + ox, Y + oy, 38, 38, time * 14, 0.85f, 0.95f, 1, 1); }
        foreach (var b in bolts) Put(5, b.X + ox, b.Y + oy, 20, 20, 0, 1, 0.86f, 0.35f, 1);
        Put(4, WIDE / 2, HIGH / 2, 36, 36, 0, 1, 1, 1, 1);
        foreach (var s in sparks) { var c = COLOURS[s.Kind]; var z = 5 + 11 * s.Life; Put(7, s.X + ox, s.Y + oy, z, z, 0, c.X, c.Y, c.Z, s.Life); }
        foreach (var m in numbers) Digits(m.N, m.X + ox, m.Y + oy, 15, 1, 1, 0.85f, MathF.Min(m.Life * 3, 1));
        Digits(level, WIDE - 40, 36, 32, 0.35f, 0.85f, 1, 1); Digits(kills, WIDE / 2, 40, 38, 1, 1, 1, 1); Digits(nf, 70, 36, 26, 1, 0.55f, 0.5f, 1);
        batch.End();
        if (over) {
            if (image != null) { var dots = new Color[1280 * 720]; GraphicsDevice.GetBackBufferData(dots); using var t = new Texture2D(GraphicsDevice, 1280, 720); t.SetData(dots); using var to = File.Create(image); t.SaveAsPng(to, 1280, 720); }
            Exit();
        }
    }
    protected override void Update(GameTime _) {
        if (over) return;
        var now = Stopwatch.GetTimestamp(); double ms = 1000.0 / Stopwatch.Frequency;
        if (n == steps) { warm = now; worst = 0; slow = 0; rules = 0; } else if (n > 0) { var took = (now - last) * ms; worst = Math.Max(worst, took); if (took > 16.666667) slow++; }
        last = now;
        if (n == steps * 2) { over = true; Console.Error.WriteLine($"monogame|{wanted}|{1000 / ((now - warm) * ms / steps):F1}|{rules / steps:F2} rules|{worst:F1} worst|{slow} of {steps} too slow|{kills} kills, {drawn} drawn|3.8.6.1, {GraphicsAdapter.DefaultAdapter.Description}"); return; }
        n++;
        var (s, c) = MathF.SinCos(time * 0.6f);
        Live(1f / 60, c, s);
        rules += (Stopwatch.GetTimestamp() - now) * ms;
    }
}
