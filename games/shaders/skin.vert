#version 450
#extension GL_GOOGLE_include_directive : require
#include "skin.glsl"
// A corner of a figure with bones. What it hands on is the same as in `solid.vert`.
layout(location = 1) in vec3 looks;
layout(location = 2) in vec2 on_sheet;
layout(location = 4) in vec4 tint;
layout(location = 7) in vec4 kind;     // rough, metal, glow
layout(location = 11) in vec4 corner_tint;
layout(location = 0) out vec3 world;
layout(location = 1) out vec3 normal;
layout(location = 2) out vec2 at;
layout(location = 3) out vec4 colour;
layout(location = 4) flat out vec4 made;
void main() {
    vec4 a, b, c;
    pulled(a, b, c);
    world = stands(a, b, c);
    // What stands upright on a surface stays so, also when bones stretch it unevenly or mirror it.
    vec3 x = vec3(a.x, b.x, c.x), y = vec3(a.y, b.y, c.y), z = vec3(a.z, b.z, c.z);
    vec3 look = melted_look(looks);
    vec3 up = cross(y, z) * look.x + cross(z, x) * look.y + cross(x, y) * look.z;
    normal = turned(normalize(up * (dot(cross(x, y), z) < 0.0 ? -1.0 : 1.0)) / size);
    at = on_sheet;
    colour = tint * corner_tint;
    made = kind;
    shown(world);
}
