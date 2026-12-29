// The browser's side of games/web_door.blood: WebGL, sound, keys, fingers, pads and files.
const canvas = document.getElementById("game"), words = document.getElementById("words");
const stop = (why) => { words.textContent = why; words.hidden = false; };
const gl = canvas.getContext("webgl2", { alpha: false, antialias: false, powerPreference: "high-performance" });
const text = new TextDecoder(), PHONE = { down: 0, move: 1, up: 2, lost: 3, key: 4, pad: 5, stick: 6, typed: 7, wheel: 8, hover: 9 };
let memory, box = 0n, why = "", picked = null, news = [];
// Numbers of the program are signed here.
const at = (n) => Number(BigInt.asUintN(32, BigInt(n)));
const bytes = (n, long) => new Uint8Array(memory.buffer, at(n), long);

// Drawing.
const HEAD = `#version 300 es
precision highp float; precision highp int;
`;
const PAGE = HEAD + `uniform vec4 ways; uniform vec2 shift; uniform float dot_size;
layout(location=0) in vec4 box; layout(location=1) in float turn; layout(location=2) in vec4 tint; layout(location=3) in vec4 part;
void place(vec2 p) { vec2 q = ways.xy * p.x + ways.zw * p.y + shift; gl_Position = vec4(q.x, -q.y, 0.0, 1.0); }
`;
const PICTURE = [PAGE + `out vec2 at; out vec4 colour;
void main() {
  vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1), d = (corner - 0.5) * box.zw;
  float s = sin(turn), c = cos(turn);
  place(box.xy + vec2(d.x * c - d.y * s, d.x * s + d.y * c));
  at = mix(part.xy, part.zw, corner); colour = tint;
}`, HEAD + `uniform sampler2D sheet; in vec2 at; in vec4 colour; out vec4 dot_;
void main() { dot_ = texture(sheet, at) * colour; }`];
const SHAPE = [PAGE + `out vec2 at; flat out vec4 colour; flat out vec2 half_; flat out vec4 sizes;
float long_(vec2 v) { return (v.x + v.y / 65535.0) * 2.0 - 1.0; }
void main() {
  if (turn > 99999.0) {
    place(gl_VertexID == 0 ? box.xy : gl_VertexID == 1 ? box.zw : box.xy + vec2(long_(part.xy), long_(part.zw)) * (turn - 100000.0));
    at = vec2(0.0); half_ = vec2(4.0); sizes = vec4(0.0, 0.0, 1.0, 0.0); colour = tint; return;
  }
  half_ = abs(box.zw) * 0.5;
  float small = min(half_.x, half_.y), edge = max(dot_size, part.z * small * 2.0);
  sizes = vec4(part.x * small, part.y * small, edge, part.z > 0.0 ? 1.0 : 0.0);
  vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1);
  at = (corner * 2.0 - 1.0) * (half_ + edge * 0.5 + dot_size);
  float s = sin(turn), c = cos(turn);
  place(box.xy + vec2(at.x * c - at.y * s, at.x * s + at.y * c)); colour = tint;
}`, HEAD + `in vec2 at; flat in vec4 colour; flat in vec2 half_; flat in vec4 sizes; out vec4 dot_;
float cover(float d) { float s = clamp(0.5 - d / sizes.z, 0.0, 1.0); return sizes.w > 0.0 ? s * s * (3.0 - 2.0 * s) : s; }
void main() {
  vec2 q = abs(at) - half_ + sizes.x;
  float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - sizes.x, solid = cover(d);
  if (sizes.y > 0.0) solid = max(solid - cover(d + sizes.y), 0.0);
  dot_ = colour * solid;
}`];
function program([corners, dots]) {
  const p = gl.createProgram();
  for (const [kind, code] of [[gl.VERTEX_SHADER, corners], [gl.FRAGMENT_SHADER, dots]]) {
    const s = gl.createShader(kind);
    gl.shaderSource(s, code); gl.compileShader(s);
    if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(s));
    gl.attachShader(p, s);
  }
  gl.linkProgram(p);
  if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(p));
  return { p, ways: gl.getUniformLocation(p, "ways"), shift: gl.getUniformLocation(p, "shift"), dot: gl.getUniformLocation(p, "dot_size"), view: -1 };
}
const sheets = [];
let programs, rows, view = new Float32Array(7), views = 0;
function open() {
  programs = [program(PICTURE), program(SHAPE)];
  rows = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, rows);
  for (let i = 0; i < 4; i++) { gl.enableVertexAttribArray(i); gl.vertexAttribDivisor(i, 1); }
  gl.disable(gl.DEPTH_TEST); gl.enable(gl.BLEND);
}
function size() {
  const k = Math.min(devicePixelRatio || 1, 2), w = Math.max(1, Math.round(canvas.clientWidth * k)), h = Math.max(1, Math.round(canvas.clientHeight * k));
  if (canvas.width !== w || canvas.height !== h) { canvas.width = w; canvas.height = h; }
}
const dots = (e) => { const r = canvas.getBoundingClientRect(); return [(e.clientX - r.left) * canvas.width / r.width, (e.clientY - r.top) * canvas.height / r.height]; };

// Sound: pieces of 512 are put one behind the other.
let sound = null, next = 0;
function wake() {
  if (!sound) { try { sound = new AudioContext({ sampleRate: 48000, latencyHint: "interactive" }); } catch { return; } }
  if (sound.state === "suspended") sound.resume();
}

// What happens.
const tell = (what, id, x = 0, y = 0) => { if (news.length < 1024) news.push([what, id, x, y]); };
const KEYS = { ArrowLeft: 37, ArrowUp: 38, ArrowRight: 39, ArrowDown: 40, Space: 32, Enter: 13, NumpadEnter: 13, Escape: 27, Tab: 9, Backspace: 8, Delete: 46, Home: 36, End: 35, PageUp: 33, PageDown: 34,
  ShiftLeft: 16, ShiftRight: 16, ControlLeft: 17, ControlRight: 17, AltLeft: 18, AltRight: 18 };
const key = (c) => KEYS[c] ?? (/^Key[A-Z]$/.test(c) ? c.charCodeAt(3) : /^Digit\d$/.test(c) ? c.charCodeAt(5) : /^F([1-9]|1[0-2])$/.test(c) ? 111 + Number(c.slice(1)) : 0);
const held = new Set();
addEventListener("keydown", (e) => {
  wake();
  const k = key(e.code);
  // The browser keeps its own: reload, find, the tools for developers.
  if (e.metaKey || (e.ctrlKey && !e.altKey) || (k >= 112 && k !== 122)) { if (k) tell(PHONE.key, k, 1); return; }
  if (k) { e.preventDefault(); held.add(k); tell(PHONE.key, k, 1); }
  if ([...e.key].length === 1) { e.preventDefault(); tell(PHONE.typed, e.key.codePointAt(0)); }
});
addEventListener("keyup", (e) => { const k = key(e.code); if (k) { held.delete(k); tell(PHONE.key, k, 0); } });
addEventListener("blur", () => { for (const k of held) tell(PHONE.key, k, 0); held.clear(); });
const RIGHT = { 1: 4, 2: 2, 3: 5, 4: 6 };
canvas.addEventListener("pointerdown", (e) => {
  wake(); canvas.focus(); e.preventDefault();
  if (e.pointerType === "mouse" && e.button) { tell(PHONE.hover, 0, ...dots(e)); tell(PHONE.key, RIGHT[e.button] ?? 4, 1); return; }
  canvas.setPointerCapture(e.pointerId); tell(PHONE.down, e.pointerId, ...dots(e));
});
canvas.addEventListener("pointermove", (e) => { for (const p of [e]) tell(e.pointerType === "mouse" && !(e.buttons & 1) ? PHONE.hover : PHONE.move, e.pointerId, ...dots(p)); });
canvas.addEventListener("pointerup", (e) => { if (e.pointerType === "mouse" && e.button) tell(PHONE.key, RIGHT[e.button] ?? 4, 0); else tell(PHONE.up, e.pointerId, ...dots(e)); });
canvas.addEventListener("pointercancel", (e) => tell(PHONE.lost, e.pointerId, ...dots(e)));
canvas.addEventListener("contextmenu", (e) => e.preventDefault());
canvas.addEventListener("wheel", (e) => { e.preventDefault(); tell(PHONE.wheel, 0, -Math.sign(e.deltaY)); }, { passive: false });
const BUTTONS = [0x1000, 0x2000, 0x4000, 0x8000, 0x100, 0x200, 0, 0, 0x20, 0x10, 0x40, 0x80, 1, 2, 4, 8], pressed = BUTTONS.map(() => false);
function pad() {
  const p = [...(navigator.getGamepads?.() ?? [])].find((p) => p && p.mapping === "standard");
  if (!p) return;
  BUTTONS.forEach((b, i) => { const on = !!p.buttons[i]?.pressed; if (b && on !== pressed[i]) { pressed[i] = on; tell(PHONE.pad, b, on ? 1 : 0); } });
  const rest = (x, y) => (x * x + y * y < 0.05 ? [0, 0] : [x, y]);
  const all = [rest(p.axes[0], p.axes[1]), rest(p.axes[2], p.axes[3]), [p.buttons[6].value, p.buttons[7].value]];
  const now = all.flat().join();
  if (now !== pad.was) { pad.was = now; all.forEach(([x, y], i) => tell(PHONE.stick, i, x, y)); }
}

// Files are loaded before the game begins, so that it never has to wait for one.
const files = new Map();
async function load() {
  const names = await (await fetch("files.json")).json();
  let done = 0;
  await Promise.all(names.map(async (n) => {
    const r = await fetch("assets/" + n.split("/").map(encodeURIComponent).join("/"));
    if (!r.ok) throw new Error(n + " cannot be loaded");
    files.set(n, new Uint8Array(await r.arrayBuffer()));
    words.textContent = `Loading ${++done} of ${names.length}`;
  }));
}

const numbers = new DataView(new ArrayBuffer(4));
const real = (x) => { numbers.setFloat32(0, x); return numbers.getUint32(0); };
const seen = () => (document.visibilityState === "visible" ? 1 : 0);
const calls = {
  bone_frame: () => new Promise((go) => requestAnimationFrame(() => { size(); pad(); go(); })),
  bone_rest: (ms) => new Promise((go) => setTimeout(go, ms >>> 0)),
  bone_box: (n) => { if (n) box = n; return box; },
  bone_state: (to) => { size(); new Uint32Array(memory.buffer, at(to), 3).set([canvas.width, canvas.height, seen()]); },
  bone_event: (to) => { const n = news.shift(); if (!n) return 0; new Uint32Array(memory.buffer, at(to), 4).set([n[0], n[1], real(n[2]), real(n[3])]); return 1; },
  bone_file: (name, long) => { picked = files.get(text.decode(bytes(name, long >>> 0))) ?? null; return picked ? picked.length : 0xffffffff; },
  bone_file_read: (to) => { if (picked) bytes(to, picked.length).set(picked); picked = null; },
  bone_sound_waits: () => (!sound || sound.state !== "running" ? 1e6 : Math.max(0, Math.round((next - sound.currentTime) * 48000))),
  bone_sound: (from, count) => {
    const all = new Int16Array(memory.buffer, at(from), count * 2), b = sound.createBuffer(2, count, 48000);
    for (let s = 0; s < 2; s++) { const out = b.getChannelData(s); for (let i = 0; i < count; i++) out[i] = all[i * 2 + s] / 32768; }
    const one = sound.createBufferSource();
    one.buffer = b; one.connect(sound.destination);
    next = Math.max(next, sound.currentTime + 0.02);
    one.start(next); next += count / 48000;
  },
  bone_now: () => Math.round(performance.now() * 1000) * 1000,
  bone_say: (from, long) => console.log(text.decode(bytes(from, long >>> 0))),
  bone_why: (from) => { const all = new Uint8Array(memory.buffer, at(from)); why = text.decode(all.slice(0, all.indexOf(0))); },
  bone_sheet: (n, w, h, smooth, steps) => {
    const t = gl.createTexture();
    sheets[n] = { t, steps };
    gl.bindTexture(gl.TEXTURE_2D, t);
    gl.texStorage2D(gl.TEXTURE_2D, steps, gl.RGBA8, w, h);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, steps > 1 ? gl.LINEAR_MIPMAP_LINEAR : smooth ? gl.LINEAR : gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, smooth ? gl.LINEAR : gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
  },
  bone_sheet_dots: (n, x, y, w, h, from) => {
    if (!sheets[n]) return;
    gl.bindTexture(gl.TEXTURE_2D, sheets[n].t);
    gl.texSubImage2D(gl.TEXTURE_2D, 0, x, y, w, h, gl.RGBA, gl.UNSIGNED_BYTE, bytes(from, w * h * 4));
    if (sheets[n].steps > 1) gl.generateMipmap(gl.TEXTURE_2D);
  },
  bone_sheet_drop: (n) => { if (sheets[n]) { gl.deleteTexture(sheets[n].t); sheets[n] = undefined; } },
  bone_begin: (from, count, r, g, b) => {
    words.hidden = true;
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.clearColor(r, g, b, 1); gl.clear(gl.COLOR_BUFFER_BIT);
    if (count) gl.bufferData(gl.ARRAY_BUFFER, bytes(from, count * 32), gl.STREAM_DRAW);
  },
  bone_view: (from) => { view.set(new Float32Array(memory.buffer, at(from), 7)); views++; },
  bone_draw: (how, sheet, first, count) => {
    const p = programs[how === 1 ? 1 : 0], o = first * 32;
    gl.useProgram(p.p);
    if (p.view !== views) { p.view = views; gl.uniform4f(p.ways, view[0], view[1], view[2], view[3]); gl.uniform2f(p.shift, view[4], view[5]); gl.uniform1f(p.dot, view[6]); }
    if (how !== 1) gl.bindTexture(gl.TEXTURE_2D, sheets[sheet].t);
    // Colours are multiplied by how solid they are already. Light: twice what is there times what comes.
    if (how === 2) gl.blendFunc(gl.DST_COLOR, gl.SRC_COLOR); else gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
    gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 32, o);
    gl.vertexAttribPointer(1, 1, gl.FLOAT, false, 32, o + 16);
    gl.vertexAttribPointer(2, 4, gl.UNSIGNED_BYTE, true, 32, o + 20);
    gl.vertexAttribPointer(3, 4, gl.UNSIGNED_SHORT, true, 32, o + 24);
    gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, count);
  },
  // What Blood itself asks for, as far as the browser has it.
  calloc: (n, size) => { const all = Number(n) * Number(size), p = main.blood_alloc(BigInt(all), 16n); bytes(p, all).fill(0); return p; },
  memcpy: (to, from, n) => { new Uint8Array(memory.buffer).copyWithin(at(to), at(from), at(from) + Number(n)); return to; },
};
// There is no disk: every question about one is answered with "not there". Locks are open, as there is only one thread.
const NONE = { AcquireSRWLockExclusive() {}, ReleaseSRWLockExclusive() {}, WaitForSingleObject: () => 0, pread: () => -1n, pwrite: () => -1n };
for (const n of ["lstat", "stat", "fstat", "open", "openat", "close", "fcntl", "read", "write", "rmdir", "unlink", "mkdir", "rename", "access", "fsync"]) NONE[n] = () => -1;
let main;

async function begin() {
  if (!gl) return stop("This browser has no WebGL 2, which the game needs.");
  if (!WebAssembly.Suspending) return stop("This browser is too old for the game. A new Chrome or Edge can run it.");
  try {
    open(); size();
    await load();
    const module = await WebAssembly.compileStreaming(fetch("game.wasm"));
    const wanted = {};
    for (const i of WebAssembly.Module.imports(module)) {
      const rests = i.name === "bone_frame" || i.name === "bone_rest";
      (wanted[i.module] ??= {})[i.name] = rests ? new WebAssembly.Suspending(calls[i.name]) : calls[i.name] ?? NONE[i.name] ?? (() => { throw new Error(i.name + " is not there in the browser"); });
    }
    main = (await WebAssembly.instantiate(module, wanted)).exports;
    memory = main.memory;
    main.__wasm_call_ctors?.();
    await WebAssembly.promising(main.game_main)();
    stop(why || "The game is over.");
  } catch (e) { console.error(e); stop(why || "The game stopped: " + e.message); }
}
begin();
