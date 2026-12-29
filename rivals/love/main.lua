-- The horde of ../../survivors in LÖVE, rule for rule the same as ../../rival-bevy/src/bin/horde.rs: love . FOES STEPS SHEET.bin RESULT.txt [IMAGE.png]
-- Rules on C arrays through LuaJIT's ffi, everything drawn with one SpriteBatch, LÖVE's own way for many pictures.
local ffi = require("ffi")
local floor, sqrt, sin, cos, min, max = math.floor, math.sqrt, math.sin, math.cos, math.min, math.max
local WIDE, HIGH, REACH, EDGE, COLS, TAU = 1280, 720, 24, 1150, 100, 6.28318
local MOST_SPARKS, MOST_NUMBERS, MOST_GEMS = 12000, 400, 4000
local COLOURS = { [0] = { 0.45, 0.80, 0.38 }, { 0.85, 0.33, 0.36 }, { 0.55, 0.42, 0.92 }, { 0.96, 0.62, 0.22 } }
ffi.cdef [[
typedef struct { float x, y, life, hurt, speed; int kind; } Foe;
typedef struct { float x, y, dx, dy, life; int left; } Bolt;
typedef struct { float x, y; double worth; } Gem;
typedef struct { float x, y, dx, dy, life; int kind; } Spark;
typedef struct { float x, y, life; int n; } Number;
]]
local WANTED, STEPS, OUT, SHOT
local foes, px, py, items, squares
local starts = ffi.new("int[?]", COLS * COLS + 1)
local bolts, gems, sparks, numbers = ffi.new("Bolt[20000]"), ffi.new("Gem[?]", MOST_GEMS), ffi.new("Spark[?]", MOST_SPARKS), ffi.new("Number[?]", MOST_NUMBERS)
local nf, nb, ng, ns, nn = 0, 0, 0, 0, 0
local x, y, time, level, xp, kills, dice, reload, left, top = 0, 0, 0, 40, 0, 0, 5, 0, 0, 0

local function roll() dice = (dice * 1664525 + 1013904223) % 4294967296; return floor(dice / 256) / 16777216 end
local function column(v, s) local c = (v - s) / REACH; if c < 0 then return 0 elseif c > COLS - 1 then return COLS - 1 end; return floor(c) end
local function blades() return min(1 + floor(level / 2), 14) end
local function blade(n) local ring, a = 90 + (n % 2) * 60, time * 3.2 + n * TAU / blades(); return x + cos(a) * ring, y + sin(a) * ring end

local function spawn()
  while nf < WANTED do
    local a = roll() * TAU
    local far = 760 + roll() * (EDGE - 760)
    local kind = min(floor(roll() * (1 + time / 25)), 3)
    local f = foes[nf]
    f.x, f.y, f.life, f.hurt, f.speed, f.kind = x + cos(a) * far, y + sin(a) * far, 8 + kind * 14 + time * 0.25, 0, 46 + roll() * 40, kind
    nf = nf + 1
  end
end
local function build()
  left, top = x - COLS * REACH / 2, y - COLS * REACH / 2
  ffi.fill(starts, ffi.sizeof(starts))
  for i = 0, nf - 1 do
    px[i], py[i] = foes[i].x, foes[i].y
    local s = column(py[i], top) * COLS + column(px[i], left)
    squares[i] = s
    starts[s] = starts[s] + 1
  end
  local sum = 0
  for s = 0, COLS * COLS do sum = sum + starts[s]; starts[s] = sum end
  for i = nf - 1, 0, -1 do local s = squares[i]; starts[s] = starts[s] - 1; items[starts[s]] = i end
end
local function step_foe(i, step)
  local f = foes[i]
  local X, Y = f.x, f.y
  local col, row0 = column(X, left), column(Y, top)
  local ax, ay, seen = 0, 0, 0
  for line = max(row0, 1), min(row0 + 2, COLS) do
    local first = (line - 1) * COLS
    for k = starts[first + max(col - 1, 0)], starts[first + min(col + 2, COLS)] - 1 do
      local o = items[k]
      if o ~= i then
        local dx, dy = X - px[o], Y - py[o]
        local d = dx * dx + dy * dy
        if d < REACH * REACH then
          if d < 0.01 then ax = ax + (i > o and 1 or -1) else
            local far = sqrt(d)
            local push = (REACH - far) / far
            ax, ay, seen = ax + dx * push, ay + dy * push, seen + 1
            if seen >= 24 then break end
          end
        end
      end
    end
  end
  local dx, dy = x - X, y - Y
  local far = max(sqrt(dx * dx + dy * dy), 1)
  local nx = X + dx / far * f.speed * step + max(-5, min(5, ax * 0.22))
  local ny = Y + dy / far * f.speed * step + max(-5, min(5, ay * 0.22))
  if nx < x - EDGE then nx = nx + EDGE * 2 end
  if nx > x + EDGE then nx = nx - EDGE * 2 end
  if ny < y - EDGE then ny = ny + EDGE * 2 end
  if ny > y + EDGE then ny = ny - EDGE * 2 end
  f.x, f.y, f.hurt = nx, ny, max(f.hurt - step * 6, 0)
end
local function strike(X, Y, reach, power, most)
  local hit = 0
  local col, row0 = column(X, left), column(Y, top)
  for line = max(row0, 1), min(row0 + 2, COLS) do
    local first = (line - 1) * COLS
    for k = starts[first + max(col - 1, 0)], starts[first + min(col + 2, COLS)] - 1 do
      if hit >= most then return hit end
      local f = foes[items[k]]
      local dx, dy = f.x - X, f.y - Y
      if f.life > 0 and dx * dx + dy * dy <= reach * reach then
        f.life = f.life - power
        f.hurt = 1
        hit = hit + 1
        if nn < MOST_NUMBERS then local n = numbers[nn]; n.x, n.y, n.life, n.n = f.x, f.y - 14, 0.6, floor(power); nn = nn + 1 end
      end
    end
  end
  return hit
end
local function live(step, dx, dy)
  time = time + step
  local far = max(sqrt(dx * dx + dy * dy), 1)
  x, y = x + dx / far * 170 * step, y + dy / far * 170 * step
  spawn()
  build()
  for i = 0, nf - 1 do step_foe(i, step) end
  reload = reload - step
  if reload <= 0 then
    reload = 0.5 / (1 + level * 0.12)
    local count, turn = min(3 + level, 72), roll() * TAU
    for n = 0, count - 1 do
      local a, b = turn + n * TAU / count, bolts[nb]
      b.x, b.y, b.dx, b.dy, b.life, b.left = x, y, cos(a) * 420, sin(a) * 420, 1.6, 2 + floor(level / 5)
      nb = nb + 1
    end
  end
  local power, kept = 10 + level * 2, 0
  for i = 0, nb - 1 do
    local b = bolts[i]
    b.x, b.y, b.life = b.x + b.dx * step, b.y + b.dy * step, b.life - step
    local hit = strike(b.x, b.y, 18, power, 1)
    if hit < b.left then
      b.left = b.left - hit
      if b.life > 0 then if kept ~= i then bolts[kept] = b end; kept = kept + 1 end
    end
  end
  nb = kept
  for n = 0, blades() - 1 do local X, Y = blade(n); strike(X, Y, 24, power * 0.5, 12) end
  kept = 0
  for i = 0, nf - 1 do
    local f = foes[i]
    if f.life > 0 then if kept ~= i then foes[kept] = f end; kept = kept + 1 else
      kills = kills + 1
      local worth = 1 + f.kind
      if ng < MOST_GEMS then local g = gems[ng]; g.x, g.y, g.worth = f.x, f.y, worth; ng = ng + 1 else local g = gems[kills % MOST_GEMS]; g.worth = g.worth + worth end
      for _ = 1, 6 do
        if ns >= MOST_SPARKS then break end
        local a = roll() * TAU
        local v, s = 60 + roll() * 170, sparks[ns]
        s.x, s.y, s.dx, s.dy, s.life, s.kind = f.x, f.y, cos(a) * v, sin(a) * v, 1, f.kind
        ns = ns + 1
      end
    end
  end
  nf = kept
  kept = 0
  for i = 0, ng - 1 do
    local g = gems[i]
    local gx, gy = x - g.x, y - g.y
    local d = gx * gx + gy * gy
    if d < 324 then xp = xp + g.worth else
      if d < 16900 then local k = 420 * step / sqrt(d); g.x, g.y = g.x + gx * k, g.y + gy * k end
      if kept ~= i then gems[kept] = g end
      kept = kept + 1
    end
  end
  ng = kept
  while xp >= 5 + level * level * 3 do xp = xp - (5 + level * level * 3); level = level + 1 end
  kept = 0
  for i = 0, ns - 1 do
    local s = sparks[i]
    s.x, s.y, s.life = s.x + s.dx * step, s.y + s.dy * step, s.life - step * 2.4
    if s.life > 0 then if kept ~= i then sparks[kept] = s end; kept = kept + 1 end
  end
  ns = kept
  kept = 0
  for i = 0, nn - 1 do
    local n = numbers[i]
    n.y, n.life = n.y - 40 * step, n.life - step
    if n.life > 0 then if kept ~= i then numbers[kept] = n end; kept = kept + 1 end
  end
  nn = kept
end

local batch, quads, drawn = nil, {}, 0
local function put(what, X, Y, w, h, turn, r, g, b, a)
  batch:setColor(r * a, g * a, b * a, a)
  batch:add(quads[what], X, Y, turn, w / 64, h / 64, 32, 32)
  drawn = drawn + 1
end
local function digits(n, X, Y, size, r, g, b, a)
  local s = string.format("%d", n)
  local l = X - (#s - 1) * size * 0.36
  for i = 1, #s do put(16 + s:byte(i) - 48, l + (i - 1) * size * 0.72, Y, size, size, 0, r, g, b, a) end
end
local function fill()
  batch:clear()
  drawn = 0
  local ox, oy, size = WIDE / 2 - x, HIGH / 2 - y, 80
  local fx, fy = floor(-ox / size), floor(-oy / size)
  for row = 0, 10 do for col = 0, 17 do
    local gx, gy = fx + col, fy + row
    if (gx + gy) % 2 == 1 then put(8, ox + (gx + 0.5) * size, oy + (gy + 0.5) * size, size, size, 0, 0.085, 0.10, 0.105, 1) end
  end end
  for i = 0, ng - 1 do
    local X, Y = gems[i].x + ox, gems[i].y + oy
    if X > -20 and Y > -20 and X < WIDE + 20 and Y < HIGH + 20 then if gems[i].worth > 3 then put(6, X, Y, 16, 16, 0, 1, 0.45, 0.6, 1) else put(6, X, Y, 16, 16, 0, 0.35, 0.85, 1, 1) end end
  end
  local beat = time * 9
  for k = 0, starts[COLS * COLS] - 1 do
    local i = items[k]
    if i < nf then
      local f = foes[i]
      local X, Y = f.x + ox, f.y + oy
      if X >= -30 and Y >= -30 and X <= WIDE + 30 and Y <= HIGH + 30 then
        local hop, big, c = sin(beat + i), 26 + f.kind * 3, 1 - f.hurt * 0.55
        put(f.kind, X, Y, big * (1 + hop * 0.05), big * (1 - hop * 0.07), 0, 1, c, c, 1)
      end
    end
  end
  put(7, WIDE / 2, HIGH / 2, 130, 130, 0, 1, 0.85, 0.5, 0.35)
  for n = 0, blades() - 1 do local X, Y = blade(n); put(9, X + ox, Y + oy, 38, 38, time * 14, 0.85, 0.95, 1, 1) end
  for i = 0, nb - 1 do put(5, bolts[i].x + ox, bolts[i].y + oy, 20, 20, 0, 1, 0.86, 0.35, 1) end
  put(4, WIDE / 2, HIGH / 2, 36, 36, 0, 1, 1, 1, 1)
  for i = 0, ns - 1 do local s = sparks[i]; local c, z = COLOURS[s.kind], 5 + 11 * s.life; put(7, s.x + ox, s.y + oy, z, z, 0, c[1], c[2], c[3], s.life) end
  for i = 0, nn - 1 do local n = numbers[i]; digits(n.n, n.x + ox, n.y + oy, 15, 1, 1, 0.85, min(n.life * 3, 1)) end
  digits(level, WIDE - 40, 36, 32, 0.35, 0.85, 1, 1)
  digits(kills, WIDE / 2, 40, 38, 1, 1, 1, 1)
  digits(nf, 70, 36, 26, 1, 0.55, 0.5, 1)
end

local n, warm, last, worst, slow, rules, over = 0, 0, 0, 0, 0, 0, false
function love.load(a)
  WANTED, STEPS, OUT, SHOT = tonumber(a[1]), tonumber(a[2]), a[4], a[5]
  foes, px, py, items, squares = ffi.new("Foe[?]", WANTED + 1), ffi.new("float[?]", WANTED + 1), ffi.new("float[?]", WANTED + 1), ffi.new("int[?]", WANTED + 1), ffi.new("int[?]", WANTED + 1)
  love.window.setTitle("LOVE: the horde")
  love.window.setMode(WIDE, HIGH, { vsync = 0, highdpi = false })
  local file = assert(io.open(a[3], "rb"))
  local image = love.graphics.newImage(love.image.newImageData(1024, 128, "rgba8", file:read("*a")))
  file:close()
  for i = 0, 31 do quads[i] = love.graphics.newQuad((i % 16) * 64, floor(i / 16) * 64, 64, 64, 1024, 128) end
  batch = love.graphics.newSpriteBatch(image, 100000, "stream")
  love.graphics.setBackgroundColor(0.065, 0.08, 0.085)
end
function love.update()
  if over then return end
  local now = love.timer.getTime()
  if n == STEPS then warm, worst, slow, rules = now, 0, 0, 0 elseif n > 0 then local took = (now - last) * 1000; worst = max(worst, took); if took > 16.666667 then slow = slow + 1 end end
  last = now
  if n == STEPS * 2 then
    over = true
    local out = assert(io.open(OUT, "w"))
    local _, _, _, card = love.graphics.getRendererInfo()
    out:write(string.format("love|%d|%.1f|%.2f rules|%.1f worst|%d of %d too slow|%d kills, %d drawn|%d.%d, %s\n", WANTED, STEPS / (now - warm), rules / STEPS, worst, slow, STEPS, kills, drawn, love._version_major, love._version_minor, card))
    out:close()
    if SHOT then love.graphics.captureScreenshot(function(i) local f = assert(io.open(SHOT, "wb")); f:write(i:encode("png"):getString()); f:close(); love.event.quit() end) else love.event.quit() end
    return
  end
  n = n + 1
  live(1 / 60, cos(time * 0.6), sin(time * 0.6))
  rules = rules + (love.timer.getTime() - now) * 1000
  fill()
end
function love.draw() love.graphics.setBlendMode("alpha", "premultiplied"); love.graphics.setColor(1, 1, 1, 1); love.graphics.draw(batch) end
-- LÖVE's own loop without its pause of a millisecond in each picture.
function love.run()
  love.load(love.arg.parseGameArguments(arg))
  return function()
    love.event.pump()
    for name, a in love.event.poll() do if name == "quit" then return a or 0 end end
    love.timer.step()
    love.update()
    love.graphics.origin()
    love.graphics.clear(love.graphics.getBackgroundColor())
    love.draw()
    love.graphics.present()
  end
end
