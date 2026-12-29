#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
#include "sky_read.glsl"
// Small pictures whose way the card works out by itself, from their number and the time. The dots are those of fleck.frag.
layout(push_constant) uniform Sea { vec4 place; vec4 box; vec4 way; float pull; uint sizes; uint first; uint last; };   // life and brightness; half its size, seconds; the way, how much they differ; both sizes; colours, the last byte: how much they are drawn out
layout(location = 0) out vec2 at;
layout(location = 1) flat out vec4 colour;
layout(location = 2) flat out vec4 kind;
layout(location = 3) flat out vec4 air;
layout(location = 4) flat out vec3 around;
layout(location = 5) out vec3 world;
uint mixed(uint x) { x ^= x >> 16; x *= 0x7feb352du; x ^= x >> 15; x *= 0x846ca68bu; x ^= x >> 16; return x; }
float dice(uint n, uint k) { return float(mixed(n * 7u + k) & 0xffffffu) / 16777216.0; }
void main() {
    vec2 more = unpackHalf2x16(floatBitsToUint(place.w)), size2 = unpackHalf2x16(sizes);
    uint n = uint(gl_InstanceIndex);
    float t = box.w / (more.x * (0.75 + 0.5 * dice(n, 0u))) + dice(n, 1u), age = fract(t);
    // A new one each time, from another place.
    uint m = mixed(n + uint(int(floor(t))) * 1000003u);
    vec3 r = vec3(dice(m, 1u), dice(m, 2u), dice(m, 3u)) * 2.0 - 1.0;
    float z = dice(m, 4u) * 2.0 - 1.0, a = dice(m, 5u) * 6.2831853, q = sqrt(1.0 - z * z), long_ = age * more.x;
    vec3 v = way.xyz + vec3(q * cos(a), z, q * sin(a)) * way.w * dice(m, 6u);
    vec3 p = place.xyz + r * box.xyz + v * long_ + vec3(0.0, -0.5 * pull * long_ * long_, 0.0);
    vec3 now = v - vec3(0.0, pull * long_, 0.0);
    float size = mix(size2.x, size2.y, age) * (0.7 + 0.6 * dice(m, 7u));
    vec2 c = vec2(gl_VertexIndex & 1, gl_VertexIndex >> 1), d = (c - 0.5) * size;
    world = p + normalize(scene.right.xyz) * d.x + normalize(scene.up.xyz) * d.y;
    float stretch = float(last >> 24) / 255.0 * 0.1, len = length(now) * stretch;
    if (len > size) {
        vec3 along = normalize(now), across = cross(along, scene.eye.xyz - p);
        world = p + (length(across) > 0.0001 ? normalize(across) : normalize(scene.right.xyz)) * d.x + along * (c.y - 0.5) * (len + size);
    }
    at = vec2(c.x, 1.0 - c.y);
    vec4 one = unpackUnorm4x8(first), two = unpackUnorm4x8(last);
    // It comes and goes softly.
    colour = vec4(pow(mix(one.rgb, two.rgb, age), vec3(2.2)) * more.y, one.a * smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.6, 1.0, age)));
    kind = vec4(more.y, 0.0, 0.2, 0.0);
    air = haze_to(p);
    around = vec3(0.0);
    gl_Position = scene.see * vec4(world, 1.0);
}
