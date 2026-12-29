#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
#include "cut.glsl"
#include "sky_read.glsl"
#include "lights.glsl"
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(set = 0, binding = 1) uniform sampler2D bumps;
layout(set = 0, binding = 2) uniform sampler2D parts;
layout(set = 0, binding = 3) uniform sampler2D glows;
layout(set = 1, binding = 5) uniform sampler2D corners;
layout(set = 1, binding = 6) uniform sampler2D fars;
layout(set = 1, binding = 9) uniform sampler2D before;
layout(push_constant) uniform Paint { layout(offset = 64) vec4 paint; vec4 more; };  // cut at, what there is, bumps, glow; how often the picture repeats, how deep water has to be for its colour
layout(location = 0) in vec3 world;
layout(location = 1) in vec3 normal;
layout(location = 2) in vec2 at;
layout(location = 3) in vec4 colour;
layout(location = 4) flat in vec4 made;
layout(location = 0) out vec4 dot_;

// How much light from all around reaches a corner between things. It was worked out with half as many dots, so the nearest ones at the same distance count.
float open_here(float far) {
    if (scene.extra.x <= 0.0) return 1.0;
    vec2 p = gl_FragCoord.xy * 0.5 - 0.5, f = fract(p);
    ivec2 low = ivec2(floor(p)), end = textureSize(corners, 0) - 1;
    float sum = 0.0, all = 0.0;
    for (int i = 0; i < 4; i++) {
        ivec2 c = ivec2(i & 1, i >> 1);
        vec2 s = texelFetch(corners, clamp(low + c, ivec2(0), end), 0).rg;
        float w = (c.x == 0 ? 1.0 - f.x : f.x) * (c.y == 0 ? 1.0 - f.y : f.y) / (0.02 + abs(s.g - far) / max(far - scene.below.w, 0.1)) + 0.0001;
        sum += s.r * w; all += w;
    }
    return sum / all;
}

// What a mirroring surface shows of things that are in the picture themselves: goes along the way of the light until it is behind something, and takes the colour that stood there in the picture before.
// The last number is how much of that is to be believed.
vec4 near_mirrored(vec3 from, vec3 n, vec3 r, float rough, float far) {
    float much = scene.last.x * clamp(1.5 - rough * 3.0, 0.0, 1.0);
    if (much <= 0.0) return vec4(0.0);
    float turn = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
    float long_ = max(far, 1.0) * 0.02, t = long_ * (0.5 + turn), was = 0.0;
    vec3 start = from + n * far * 0.004;
    for (int i = 0; i < 32; i++) {
        vec3 p = start + r * t;
        vec4 s = scene.see * vec4(p, 1.0);
        if (s.w <= 0.0 || abs(s.x) > s.w || abs(s.y) > s.w) return vec4(0.0);
        float deep = dot(scene.eye.xyz - p, scene.back.xyz), there = textureLod(fars, s.xy / s.w * 0.5 + 0.5, 0.0).r;
        if (deep > there) {
            // Between the last step and this one.
            float a = was, b = t;
            for (int k = 0; k < 5; k++) {
                float m = (a + b) * 0.5;
                p = start + r * m; s = scene.see * vec4(p, 1.0);
                deep = dot(scene.eye.xyz - p, scene.back.xyz); there = textureLod(fars, s.xy / s.w * 0.5 + 0.5, 0.0).r;
                if (deep > there) b = m; else a = m;
            }
            // Behind something thin, and not on it.
            if (abs(deep - there) > 0.05 * deep + 0.02) { was = t; t += long_; long_ *= 1.18; continue; }
            vec4 q = scene.before_see * vec4(p, 1.0);
            if (q.w <= 0.0) return vec4(0.0);
            vec2 uv = q.xy / q.w * 0.5 + 0.5, rim = smoothstep(vec2(0.0), vec2(0.12), uv) * smoothstep(vec2(0.0), vec2(0.12), 1.0 - uv);
            return vec4(min(textureLod(before, uv, 0.0).rgb, vec3(40.0)), much * rim.x * rim.y * (1.0 - float(i) / 32.0));
        }
        was = t; t += long_; long_ *= 1.18;
    }
    return vec4(0.0);
}

#ifdef OWN
struct Surface {
    vec3 colour;    // light without an upper end, usually 0 to 1
    float solid;    // 1 hides all behind it
    float rough;
    float metal;
    vec3 glow;      // light of its own
    vec3 normal;    // which way it looks, in the world
    vec2 at;        // its place on the picture
    vec3 place;     // its place in the world
    vec3 eye;       // where the camera is
};
#define seconds scene.haze.z
#define a more.z
#define b more.w
#include "own_surface.glsl"
#undef a
#undef b
#endif

void main() {
    vec2 uv = at * more.x;
    int has = int(paint.y);
    if ((has & 512) != 0) {
        // Deep bumps: the way of sight goes down into the surface until it is under it. `parts` has the height in red.
        vec3 n0 = normalize(normal), v0 = normalize(scene.eye.xyz - world), dx = dFdx(world), dy = dFdy(world);
        if (!gl_FrontFacing) n0 = -n0;
        vec2 ux = dFdx(uv), uy = dFdy(uv);
        vec3 a = cross(dy, n0), b = cross(n0, dx);
        float det = dot(a, dx);
        if (abs(det) > 0.0) {
            vec2 go = -vec2(dot(a * ux.x + b * uy.x, v0), dot(a * ux.y + b * uy.y, v0)) / det * more.z / max(dot(n0, v0), 0.15);
            float steps = mix(28.0, 10.0, clamp(dot(n0, v0), 0.0, 1.0)), deep = 0.0, was = 0.0;
            vec2 at0 = uv;
            for (int i = 0; i < 28; i++) {
                float there = 1.0 - textureGrad(parts, uv, ux, uy).r;
                if (deep >= there) { float k = (there - deep) / min((there - deep) - was, -0.0001); uv = mix(uv, uv - go / steps, clamp(k, 0.0, 1.0)); break; }
                was = there - deep; deep += 1.0 / steps; uv = at0 + go * deep;
            }
        }
    }
    vec4 cover = texture(sheet, uv) * colour;
#ifdef CUT
    gl_SampleMask[0] = cut_samples(cover.a, paint.x, fwidth(cover.a));
    cover.a = max(cover.a, 0.01);
#endif
    // The colour comes multiplied by how solid it is.
    vec3 base = pow(cover.rgb / max(cover.a, 0.004), vec3(2.2));
    float solid = (has & 16) != 0 ? cover.a : 1.0;
    vec4 air = haze_to(world);
    if ((has & 8) != 0) {
        // Its own colour is what the screen shows in the end, so the last step is taken back beforehand. It glows only when it was told to.
        vec3 own = base;
        if (made.z > 0.0) own *= 1.0 + made.z * 4.0;
        else if (scene.haze.w > 0.0) {
            vec3 a = 2.43 * base - 2.51, b = 0.59 * base - 0.03, c = 0.14 * base;
            own = (-b - sqrt(b * b - 4.0 * a * c)) / (2.0 * a);
        }
        own /= abs(scene.haze.w);
        dot_ = vec4((own * air.a + air.rgb * (1.0 - air.a)) * solid, (has & 16) == 0 && made.z == 0.0 ? 0.0 : solid);
        return;
    }

    vec3 n = normalize(normal), v = normalize(scene.eye.xyz - world);
    if (!gl_FrontFacing) n = -n;
    vec3 flat_ = n;
    if ((has & 1) != 0) {
        // Which way the picture runs over the surface, from its change between neighbouring dots.
        vec3 dx = dFdx(world), dy = dFdy(world);
        vec2 ux = dFdx(uv), uy = dFdy(uv);
        vec3 a = cross(dy, n), b = cross(n, dx);
        vec3 t = a * ux.x + b * uy.x, s = a * ux.y + b * uy.y;
        float k = max(dot(t, t), dot(s, s));
        if (k > 0.0) {
            vec3 m = texture(bumps, uv).xyz * 2.0 - 1.0;
            m.xy *= paint.z;
            // In the picture up is green, but its rows go down.
            n = normalize((t * m.x - s * m.y) * inversesqrt(k) * (dot(cross(dx, dy), n) < 0.0 ? -1.0 : 1.0) + n * max(m.z, 0.05));
        }
    }
    float rough = made.x, metal = made.y;
    vec3 along = vec3(0.0);
    if ((has & 256) != 0) {
        // The way in which it was brushed: across its picture.
        vec3 dx = dFdx(world), dy = dFdy(world);
        along = cross(dy, flat_) * dFdx(uv).x + cross(flat_, dx) * dFdy(uv).x;
        along = dot(along, along) > 0.0 ? normalize(along) : vec3(0.0);
    }
    if ((has & 2) != 0) { vec4 p = texture(parts, uv); rough *= p.g; metal *= p.b; }
    vec3 made_glow = vec3(0.0);
#ifdef OWN
    Surface s = Surface(base, solid, rough, metal, vec3(0.0), n, uv, world, scene.eye.xyz);
    surface(s);
    base = s.colour; solid = s.solid; rough = s.rough; metal = s.metal; n = normalize(s.normal); made_glow = s.glow;
#endif
    // Where a surface bends within one dot, its shine would flicker.
    vec3 bend_x = dFdx(n), bend_y = dFdy(n);
    rough = clamp(sqrt(sqrt(pow(max(rough, 0.05), 4.0) + min(dot(bend_x, bend_x) + dot(bend_y, bend_y), 0.18))), 0.05, 1.0);

    float far = dot(scene.eye.xyz - world, scene.back.xyz);
    vec3 shine;
    vec3 matt = lit(rough, mix(vec3(0.04), base, metal), n, v, scene.sun.xyz, shine);
    float arrives = sunlight(world, flat_, far);
    if (scene.dusty.z > 0.0 && scene.extra.y > 0.0 && arrives > 0.0 && far < scene.dusty.z * 60.0) {
        // Small shadows at the foot of things, for which those of the sun are too coarse.
        float turn = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
        for (int i = 0; i < 12; i++) {
            vec3 p = world + flat_ * far * 0.002 + scene.sun.xyz * scene.dusty.z * (float(i) + turn) / 12.0;
            vec4 s = scene.see * vec4(p, 1.0);
            float deep = dot(scene.eye.xyz - p, scene.back.xyz), over_ = deep - textureLod(fars, s.xy / s.w * 0.5 + 0.5, 0.0).r;
            if (over_ > deep * 0.003 && over_ < scene.dusty.z * 0.6) { arrives *= clamp(float(i) / 12.0, 0.0, 1.0); break; }
        }
    }
    vec3 bent = n;
    if ((has & 256) != 0 && along != vec3(0.0)) {
        // Brushed: light runs out along the grooves' sides.
        vec3 c = cross(along, v);
        bent = normalize(mix(n, normalize(cross(c, along)), 0.75));
        vec3 none = lit(rough, mix(vec3(0.04), base, metal), normalize(mix(n, normalize(scene.sun.xyz + v - along * dot(scene.sun.xyz + v, along)), 0.75)), v, scene.sun.xyz, shine);
        shine *= max(dot(n, scene.sun.xyz), 0.0);
    }
    if ((has & 128) != 0) {
        // Skin: light goes in and comes out a little farther on, red the farthest.
        float c = dot(n, scene.sun.xyz);
        vec3 soft = clamp((vec3(c) + vec3(0.45, 0.16, 0.09)) / (1.0 + vec3(0.45, 0.16, 0.09)), 0.0, 1.0);
        matt = soft * soft / 3.14159265 * 0.96;
        arrives = max(arrives, 0.0);
    }
    if ((has & 32) != 0) {
        // Cartoon: lit or not, one hard spot of shine, and a thin light rim.
        float side = smoothstep(0.02, 0.06, dot(n, scene.sun.xyz) * arrives), spot = smoothstep(0.0, 0.01, dot(n, normalize(v + scene.sun.xyz)) - 1.0 + rough * rough * 0.02) * step(rough, 0.6) * side;
        matt = vec3(mix(0.0, 0.24, side)); shine = vec3(spot * 0.25 + 0.06 * smoothstep(0.66, 0.7, 1.0 - max(dot(n, v), 0.0)) * side);
        arrives = 1.0;
    }
    vec3 sun = scene.sun_tint.rgb * arrives;
    vec3 under = matt * sun, over = shine * sun;
    lamps_at(world, n, flat_, v, far, rough, mix(vec3(0.04), base, metal), under, over);
    vec3 matt_base = base * (1.0 - metal);
    under *= matt_base;

    // From all around: matt, and mirrored.
    float open = open_here(far);
    vec3 r = reflect(-v, bent), around, mirrored;
    if (scene.above.w > 0.0) {
        around = sky_row(n, 5.0);
        mirrored = sky_mirrored(r, rough);
    } else {
        around = mix(scene.below.rgb, scene.above.rgb, n.y * 0.5 + 0.5);
        mirrored = mix(scene.below.rgb, scene.above.rgb, smoothstep(-rough - 0.1, rough + 0.1, r.y));
    }
    vec4 back_ = bounced(world, n);
    if (back_.w >= 0.0) {
        vec3 whole = around;
        around = around * back_.w + back_.rgb;
        // A closed room does not mirror the sky.
        float k = dot(around, vec3(0.3333)) / max(dot(whole, vec3(0.3333)), 0.0001);
        mirrored *= min(k, 1.0);
    }
    vec4 beside = near_mirrored(world, flat_, r, rough, far);
    mirrored = mix(mirrored, beside.rgb, beside.a);
    float nv = max(dot(n, v), 0.001);
    vec4 q = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04);
    float w = min(q.x * q.x, exp2(-9.28 * nv)) * q.x + q.y;
    vec2 ab = vec2(-1.04, 1.04) * w + q.zw;
    under += around * matt_base * open;
    // A surface cannot mirror what lies behind its own flat side.
    over += mirrored * (mix(vec3(0.04), base, metal) * ab.x + ab.y * clamp(1.2 - rough, 0.15, 1.0)) * clamp(pow(nv + open, exp2(-16.0 * rough - 1.0)) - 1.0 + open, 0.0, 1.0) * clamp(1.0 + dot(r, flat_), 0.0, 1.0);

    if ((has & 32) != 0) { under = matt * sun * matt_base + matt_base * (scene.above.w > 0.0 ? sky_row(vec3(0.0, 1.0, 0.0), 5.0) : scene.above.rgb) * 0.8; over = shine * sun; }
    if ((has & 64) != 0) {
        // Lacquer: a smooth clear coat over it, which mirrors more the lower one looks at it.
        float coat = 0.04 + 0.96 * pow(1.0 - max(dot(flat_, v), 0.0), 5.0);
        vec3 bright, r2 = reflect(-v, flat_);
        lit(0.08, vec3(0.04), flat_, v, scene.sun.xyz, bright);
        vec3 seen = scene.above.w > 0.0 ? sky_mirrored(r2, 0.08) : mix(scene.below.rgb, scene.above.rgb, smoothstep(-0.18, 0.18, r2.y));
        vec4 there = near_mirrored(world, flat_, r2, 0.08, far);
        seen = mix(seen, there.rgb, there.a);
        under *= 1.0 - coat; over = over * (1.0 - coat) + seen * coat * open + bright * sun;
    }
    vec3 own = base * made.z * 4.0 + made_glow;
    if ((has & 4) != 0) own += pow(texture(glows, uv).rgb, vec3(2.2)) * paint.w;
    if (more.y > 0.0 && scene.extra.y > 0.0) {
        float deep = max(texelFetch(fars, ivec2(gl_FragCoord.xy), 0).r - far, 0.0);
        solid *= 1.0 - exp(-3.0 * deep / more.y);
        over *= clamp(deep * 12.0, 0.0, 1.0);
    }
#ifdef BENDS
    // Glass that bends what is behind it, which was drawn before. Nothing hides it but what is nearer.
    if (texelFetch(fars, ivec2(gl_FragCoord.xy), 0).r < far - 0.0005 * far) discard;
    vec2 here = gl_FragCoord.xy / vec2(scene.right.w, scene.up.w);
    vec3 in_ = refract(-v, n, 1.0 / (1.0 + more.w));
    vec4 q2 = scene.see * vec4(world + in_ * more.z, 1.0);
    vec2 there2 = q2.w > 0.0 ? clamp(q2.xy / q2.w * 0.5 + 0.5, vec2(0.001), vec2(0.999)) : here;
    // Something before the glass must not be drawn into it.
    if (textureLod(fars, there2, 0.0).r < far) there2 = here;
    vec3 behind = vec3(0.0);
    float blur = rough * rough * 0.06;
    if (blur < 0.0006) behind = textureLod(before, there2, 0.0).rgb;
    else for (int i = 0; i < 16; i++) { float a = float(i) * 2.3999632; behind += textureLod(before, there2 + vec2(cos(a), sin(a)) * sqrt((float(i) + 0.5) / 16.0) * blur, 0.0).rgb / 16.0; }
    dot_ = vec4(behind * base * (1.0 - solid) + ((under + own) * solid + over) * air.a + air.rgb * (1.0 - air.a) * solid, 1.0);
    return;
#endif
    // What shines on glass is as bright as on anything else, however little there is of the glass.
    vec3 light = (under + own) * solid + over;
    dot_ = vec4(light * air.a + air.rgb * (1.0 - air.a) * solid, solid);
}
