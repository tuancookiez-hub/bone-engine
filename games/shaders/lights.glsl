// The sun and the lamps, with their shadows. Comes after solid.glsl.
layout(set = 1, binding = 1) uniform sampler2DShadow shade;
layout(std430, set = 1, binding = 2) readonly buffer Lamps { mat4 see[16]; Lamp all[1024]; uint cells[3456]; uint near[32768]; vec4 grid[3]; vec4 mists[24]; vec4 probes[12288]; } lamps;
layout(set = 1, binding = 10) uniform sampler2D faces;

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
        vec3 to = way;
        way /= max(d, 0.0001);
        float power = left * left / max(d2, 0.01);
        vec3 tone = l.tint.rgb;
        if (l.body.w > 0.0 || l.body.xyz != vec3(0.0)) {
            // A long or thick lamp. Its nearest part lights what is matt, and what mirrors sees the part that lies nearest to its line of sight.
            vec3 h = l.body.xyz;
            float hh = dot(h, h);
            if (hh > 0.0) {
                vec3 c = to - h * clamp(dot(to, h) / hh, -1.0, 1.0);
                float near = max(length(c), 0.0001), long_ = sqrt(hh);
                power *= near / (near + long_) * max(d2, 0.01) / max(near * near, 0.01);
                way = c / near;
                vec3 r = reflect(-v, n);
                float rh = dot(r, h), under_ = hh - rh * rh;
                if (under_ > 0.0001) to -= h * clamp((dot(to, h) - dot(r, to) * rh) / under_, -1.0, 1.0);
            }
            vec3 r = reflect(-v, n), side = r * dot(r, to) - to;
            to += side * clamp(l.body.w / max(length(side), 0.0001), 0.0, 1.0);
        }
        if (l.way.w > 0.0) { float c = clamp(dot(-way, l.way.xyz) * l.cone.x + l.cone.y, 0.0, 1.0); power *= c * c; }
        if (power * max(l.tint.r, max(l.tint.g, l.tint.b)) < 0.0002) continue;
        if (l.face.x > 0.0) {
            // The picture that it throws, as a slide does.
            vec3 b = -l.way.xyz, x = normalize(cross(abs(b.y) > 0.9999 ? vec3(0.0, 0.0, -1.0) : vec3(0.0, 1.0, 0.0), b)), y = cross(b, x);
            float ahead = dot(-way, l.way.xyz);
            if (ahead <= 0.0) continue;
            vec2 uv = vec2(dot(-way, x), dot(-way, y)) / (ahead * l.face.y) * vec2(0.5, -0.5) + 0.5;
            if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) continue;
            vec2 size = vec2(textureSize(faces, 0));
            float count = max(floor(size.x / size.y + 0.5), 1.0);
            uv.x = (l.face.x - 1.0 + clamp(uv.x, 0.004, 0.996)) / count;
            vec4 f = textureLod(faces, uv, 0.0);
            tone *= f.rgb * f.rgb;
        }
        vec3 shine, matt = lit(rough, f0, n, v, way, shine);
        if (l.body.w > 0.0 || l.body.xyz != vec3(0.0)) {
            // A mirror sees a large lamp large, but no brighter for that.
            float wide = clamp(rough * rough + (l.body.w + length(l.body.xyz) * 0.2) / (2.0 * max(d, 0.01)), 0.0, 1.0);
            lit(rough, f0, n, v, normalize(to), shine);
            float k = rough * rough / max(wide, 0.0001);
            shine *= k * k;
        }
        if (matt == vec3(0.0) && shine == vec3(0.0)) continue;
        if (l.tint.w >= 0.0) power *= lamp_shade(l, world, flat_, way, d);
        under += matt * tone * power;
        over += shine * tone * power;
    }
}
// Light that was thrown back by walls and floors, worked out beforehand for a grid of places. In the last number, how much of the sky is seen in this direction. Less than 0: nothing is known here.
vec4 bounced(vec3 world, vec3 n) {
    if (lamps.grid[0].w <= 0.0) return vec4(0.0, 0.0, 0.0, -1.0);
    vec3 size = lamps.grid[2].xyz, p = (world + n * lamps.grid[1].xyz * 0.35 - lamps.grid[0].xyz) / lamps.grid[1].xyz;
    if (any(lessThan(p, vec3(-0.5))) || any(greaterThan(p, size - 0.5))) return vec4(0.0, 0.0, 0.0, -1.0);
    vec3 base = clamp(floor(p), vec3(0.0), max(size - 2.0, vec3(0.0))), f = clamp(p - base, 0.0, 1.0), much = n * n;
    vec4 sum = vec4(0.0);
    float all = 0.0;
    for (int i = 0; i < 8; i++) {
        vec3 c = vec3(i & 1, (i >> 1) & 1, i >> 2), at = min(base + c, size - 1.0);
        int k = int((at.y * size.z + at.z) * size.x + at.x) * 6;
        vec4 x = lamps.probes[k + (n.x > 0.0 ? 0 : 1)], y = lamps.probes[k + (n.y > 0.0 ? 2 : 3)], z = lamps.probes[k + (n.z > 0.0 ? 4 : 5)];
        // One that stands inside of a wall says nothing.
        if (x.w < 0.0) continue;
        vec3 w3 = mix(1.0 - f, f, c);
        float w = w3.x * w3.y * w3.z + 0.0001;
        sum += (x * much.x + y * much.y + z * much.z) * w; all += w;
    }
    return all > 0.0 ? sum / all * vec4(vec3(lamps.grid[0].w), 1.0) : vec4(0.0, 0.0, 0.0, -1.0);
}
