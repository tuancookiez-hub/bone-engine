#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
#include "sky.glsl"
// The sky behind everything, or with GLOBE the same unrolled, for what is lit by it.
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(location = 0) in vec2 at;
layout(location = 0) out vec4 dot_;
#ifndef GLOBE
#include "sky_read.glsl"
#endif
vec3 picture(vec3 d) {
    vec2 uv = vec2(fract(atan(d.z, abs(d.x) + abs(d.z) < 0.00001 ? 0.00001 : d.x) / 6.2831853 + 0.5 + scene.extra.z / 6.2831853), acos(clamp(d.y, -1.0, 1.0)) / 3.14159265);
    vec4 c = textureLod(sheet, uv, 0.0);
    // One with real brightness has in its last number how bright its dot is.
    return pow(c.rgb, vec3(2.2)) * (scene.dusty.w > 0.0 ? c.a * c.a * scene.dusty.w : 1.0) * scene.air.rgb;
}
void main() {
#ifdef GLOBE
    float a = (at.x - 0.5) * 6.2831853, b = at.y * 3.14159265;
    vec3 d = vec3(cos(a) * sin(b), cos(b), sin(a) * sin(b));
    dot_ = vec4(scene.day_tint.w > 0.0 ? picture(d) : sky_light(d), 1.0);
#else
    // A camera may look out aslant, as that of a mirror does: straight ahead lies elsewhere then.
    vec2 mid = (scene.see * vec4(-scene.back.xyz, 0.0)).xy;
    vec3 d = normalize(scene.right.xyz * (at.x * 2.0 - 1.0 - mid.x) - scene.up.xyz * (at.y * 2.0 - 1.0 - mid.y) - scene.back.xyz);
    if (scene.day_tint.w > 0.0) { dot_ = vec4(picture(d), 1.0); return; }
    vec3 c = sky_light(d);
    float clear = 1.0;
    if (scene.cloud.x > 0.0 && d.y > 0.0) {
        vec2 p = d.xz / (d.y + 0.12) * 1.7 + scene.cloud.zw;
        clear = 1.0 - smoothstep(0.0, 0.22, cloud_at(p) - (1.0 - scene.cloud.x) * 0.62 - 0.12) * smoothstep(0.02, 0.22, d.y);
    }
    if (d.y > -0.01) {
        // The sun, twice as wide as it is, and the moon.
        float k = length(cross(d, scene.day.xyz)), up = smoothstep(-0.008, 0.004, d.y);
        if (dot(d, scene.day.xyz) > 0.0) c += scene.day_tint.rgb * 25.0 * smoothstep(0.0105, 0.0085, k) * clear * up;
        vec3 m = scene.night.xyz;
        float r = length(cross(d, m));
        if (dot(d, m) > 0.0 && scene.night.w > 0.0 && r < 0.024) {
            vec3 side = normalize(cross(m, vec3(0.0, 1.0, 0.01))), top = cross(side, m);
            vec2 q = vec2(dot(d, side), dot(d, top)) / 0.022;
            float spots = 0.62 + 0.5 * smoothstep(0.3, 0.65, smooth_noise(q * 1.8 + 3.0) * 0.7 + smooth_noise(q * 5.0) * 0.3);
            c = mix(c, vec3(1.0, 0.97, 0.9) * 1.5 * spots, smoothstep(0.0225, 0.0212, r) * scene.night.w * clear);
        } else if (scene.cloud.y > 0.0 && scene.night.w > 0.0) {
            float grid = 90.0;
            vec3 p = d * grid, cell = floor(p), h = hash3(cell);
            vec3 there = normalize(cell + 0.25 + h * 0.5);
            float size = 1.3 * 2.0 * length(scene.up.xyz) / scene.up.w, near = length(d - there);
            float shines = pow(fract(h.x * 71.7 + h.z * 13.1), 9.0) * 3.0 + 0.06;
            float is = step(0.86, fract(h.y * 37.3 + h.x));
            vec3 tone = mix(vec3(1.0, 0.8, 0.62), vec3(0.7, 0.82, 1.0), fract(h.z * 91.0));
            c += tone * shines * is * smoothstep(size, size * 0.25, near) * scene.night.w * scene.night.w * scene.cloud.y * clear * smoothstep(0.0, 0.25, d.y);
        }
    }
    dot_ = vec4(c, 1.0);
#endif
}
