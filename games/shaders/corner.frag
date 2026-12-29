#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
// Shade in corners and where things touch: how much around a place is filled, seen from the distances of its neighbours.
layout(set = 1, binding = 6) uniform sampler2D fars;
layout(push_constant) uniform How { layout(offset = 64) float reach; float power; };
layout(location = 0) in vec2 at;
layout(location = 0) out vec2 open;
vec2 half_() { return vec2(length(scene.right.xyz), length(scene.up.xyz)); }
vec3 place(ivec2 c) {
    ivec2 size = textureSize(fars, 0);
    c = clamp(c, ivec2(0), size - 1);
    float w = texelFetch(fars, c, 0).r;
    return vec3(((vec2(c) + 0.5) / vec2(size) * 2.0 - 1.0) * half_() * w, w);
}
void main() {
    ivec2 c = ivec2(gl_FragCoord.xy) * 2;
    vec3 p = place(c);
    float far = p.z - scene.below.w;
    if (far > 1000.0) { open = vec2(1.0, p.z); return; }
    vec3 l = p - place(c - ivec2(1, 0)), r = place(c + ivec2(1, 0)) - p, u = p - place(c - ivec2(0, 1)), d = place(c + ivec2(0, 1)) - p;
    vec3 n = normalize(cross(abs(l.z) < abs(r.z) ? l : r, abs(u.z) < abs(d.z) ? u : d));
    if (dot(n, p) > 0.0) n = -n;
    float dots = reach / p.z / half_().y * float(textureSize(fars, 0).y) * 0.5;
    if (dots < 1.5) { open = vec2(1.0, p.z); return; }
    dots = min(dots, 160.0);
    ivec2 q = ivec2(gl_FragCoord.xy) & 3;
    float turn = float((q.x * 5 + q.y * 7 + (q.x ^ q.y) * 3) & 15) / 16.0;
    float sum = 0.0, r2 = reach * reach;
    const int COUNT = 14;
    for (int i = 0; i < COUNT; i++) {
        float k = (float(i) + 0.5 + turn * 0.5) / float(COUNT), a = (float(i) * 0.381966 + turn) * 6.2831853;
        vec3 o = place(c + ivec2(vec2(cos(a), sin(a)) * k * dots)) - p;
        float vv = dot(o, o), f = max(r2 - vv, 0.0) / r2;
        sum += f * f * f * max(dot(o, n) - 0.002 * max(far, 0.0) - 0.01 * reach, 0.0) / (vv + 0.01 * r2);
    }
    // Dark, but never black: some light finds its way into every corner.
    open = vec2(0.25 + 0.75 * exp(-sum * 6.6667 * reach * power / float(COUNT)), p.z);
}
