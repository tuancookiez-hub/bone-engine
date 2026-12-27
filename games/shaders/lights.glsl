// The sun and the lamps, with their shadows. Comes after solid.glsl.
layout(set = 1, binding = 1) uniform sampler2DShadow shade;
layout(std430, set = 1, binding = 2) readonly buffer Lamps { mat4 see[16]; Lamp all[1024]; uint cells[3456]; uint near[32768]; } lamps;

// Light that comes back from a surface: what is given back is the matt part without its colour, and the shine (GGX).
vec3 lit(float rough, vec3 f0, vec3 n, vec3 v, vec3 l, out vec3 shine) {
    shine = vec3(0.0);
    float nl = dot(n, l);
    if (nl <= 0.0) return vec3(0.0);
    vec3 h = normalize(v + l);
    float nv = max(dot(n, v), 0.001), nh = max(dot(n, h), 0.0), vh = max(dot(v, h), 0.0);
    float a = rough * rough, a2 = a * a;
    float d = nh * nh * (a2 - 1.0) + 1.0;
    float hide = 0.5 / (nl * sqrt(nv * nv * (1.0 - a2) + a2) + nv * sqrt(nl * nl * (1.0 - a2) + a2));
    // Rough things such as grass do not mirror at a low angle as smooth ones do.
    vec3 f = f0 + (max(vec3(clamp(1.2 - rough, 0.15, 1.0)), f0) - f0) * pow(max(1.0 - vh, 0.0), 5.0);
    shine = a2 / (3.14159265 * d * d) * hide * f * nl;
    return (1.0 - f) / 3.14159265 * nl;
}

// How much of a light arrives, with soft edges: nine looks that together weigh five by five dots. `from` and `wide` say which part of the image it is, in dots.
float shade_look(vec2 uv, float far, vec2 from, float wide) {
    vec2 p = uv * wide + 0.5, base = floor(p), s = p - base;
    vec2 w0 = 4.0 - 3.0 * s, w2 = 1.0 + 3.0 * s;
    vec2 o0 = (3.0 - 2.0 * s) / w0 - 2.0, o1 = (3.0 + s) / 7.0, o2 = s / w2 + 2.0;
    base -= 0.5;
    float sum = 0.0;
    for (int y = 0; y < 3; y++) for (int x = 0; x < 3; x++) {
        vec2 o = vec2(x == 0 ? o0.x : x == 1 ? o1.x : o2.x, y == 0 ? o0.y : y == 1 ? o1.y : o2.y);
        float w = (x == 0 ? w0.x : x == 1 ? 7.0 : w2.x) * (y == 0 ? w0.y : y == 1 ? 7.0 : w2.y);
        sum += w * textureLod(shade, vec3((from + clamp(base + o, vec2(1.0), vec2(wide - 1.0))) / scene.shade.xy, far), 0.0);
    }
    return sum / 144.0;
}

float sun_step(int i, vec3 world, vec3 n, float slope, out float rim) {
    vec4 p = scene.sun_see[i] * vec4(world + n * scene.sun_dots[i] * (0.8 + 2.6 * slope), 1.0);
    rim = 1.0 - max(abs(p.x), abs(p.y));
    if (rim <= 0.0) return 1.0;
    return shade_look(p.xy * 0.5 + 0.5, clamp(p.z, 0.0, 1.0), vec2(i & 1, i >> 1) * scene.shade.z, scene.shade.z);
}

float sunlight(vec3 world, vec3 n, float far) {
    int steps = int(scene.sun_tint.w);
    if (steps == 0) return 1.0;
    float c = dot(n, scene.sun.xyz), slope = sqrt(max(1.0 - c * c, 0.0)), rim;
    for (int i = 0; i < steps; i++) {
        vec4 p = scene.sun_see[i] * vec4(world, 1.0);
        if (max(abs(p.x), abs(p.y)) > 0.97) continue;
        float here = sun_step(i, world, n, slope, rim);
        // From one step into the next, and at the end into the open, without a line.
        float mixed = clamp((rim - 0.03) * 8.0, 0.0, 1.0);
        if (mixed < 1.0) { float r; here = mix(i + 1 < steps ? sun_step(i + 1, world, n, slope, r) : 1.0, here, mixed); }
        return here;
    }
    return 1.0;
}

float lamp_shade(Lamp l, vec3 world, vec3 n, vec3 way, float far) {
    int tile = int(l.tint.w);
    vec3 at = world + n * far * l.cone.z * 2.5;
    if (l.cone.w > 1.5) {
        // Six looks around: the one this place lies in.
        vec3 d = at - l.place.xyz, a = abs(d);
        tile += a.x >= a.y && a.x >= a.z ? (d.x > 0.0 ? 0 : 1) : a.y >= a.z ? (d.y > 0.0 ? 2 : 3) : (d.z > 0.0 ? 4 : 5);
    }
    vec4 p = lamps.see[tile] * vec4(at, 1.0);
    if (p.w <= 0.0) return 1.0;
    float wide = scene.shade.w;
    return shade_look(p.xy / p.w * 0.5 + 0.5, clamp(p.z / p.w, 0.0, 1.0), vec2(tile & 7, tile >> 3) * wide + vec2(0.0, 2.0 * scene.shade.z), wide);
}

// Only the lamps whose light reaches this part of the picture.
uint lamp_cell(float far) {
    uvec2 xy = min(uvec2(gl_FragCoord.xy / vec2(scene.right.w, scene.up.w) * scene.cells.xy), uvec2(scene.cells.xy) - 1u);
    uint z = uint(clamp(log(max(far, 0.0001)) * scene.cells.z + scene.cells.w, 0.0, 23.0));
    return lamps.cells[(z * 9u + xy.y) * 16u + xy.x];
}
void lamps_at(vec3 world, vec3 n, vec3 flat_, vec3 v, float far, float rough, vec3 f0, inout vec3 under, inout vec3 over) {
    if (scene.eye.w == 0.0) return;
    uint cell = lamp_cell(far), first = cell & 0xffffu, count = cell >> 16;
    for (uint i = first; i < first + count; i++) {
        Lamp l = lamps.all[lamps.near[i]];
        vec3 way = l.place.xyz - world;
        float d2 = dot(way, way), d = sqrt(d2), left = clamp(1.0 - pow(d / l.place.w, 4.0), 0.0, 1.0);
        if (left <= 0.0) continue;
        way /= max(d, 0.0001);
        float power = left * left / max(d2, 0.01);
        if (l.way.w > 0.0) { float c = clamp(dot(-way, l.way.xyz) * l.cone.x + l.cone.y, 0.0, 1.0); power *= c * c; }
        if (power * max(l.tint.r, max(l.tint.g, l.tint.b)) < 0.0002) continue;
        vec3 shine, matt = lit(rough, f0, n, v, way, shine);
        if (matt == vec3(0.0) && shine == vec3(0.0)) continue;
        if (l.tint.w >= 0.0) power *= lamp_shade(l, world, flat_, way, d);
        under += matt * l.tint.rgb * power;
        over += shine * l.tint.rgb * power;
    }
}
