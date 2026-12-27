#version 450
#extension GL_GOOGLE_include_directive : require
#include "phone_solid.glsl"
// A corner of a shape, and the thing that has this shape: 48 bytes for each.
layout(location = 0) in vec3 corner;
layout(location = 1) in vec3 looks;
layout(location = 2) in vec2 on_sheet;
layout(location = 3) in vec3 place;
layout(location = 4) in vec4 tint;
layout(location = 5) in vec4 spin;
layout(location = 6) in vec3 size;
layout(location = 7) in vec4 kind;     // rough, metal, glow
layout(location = 0) out vec3 world;
layout(location = 1) out vec3 normal;
layout(location = 2) out vec2 at;
layout(location = 3) flat out vec4 colour;
layout(location = 4) flat out vec4 made;
vec3 turned(vec3 p) { vec3 t = 2.0 * cross(spin.xyz, p); return p + spin.w * t + cross(spin.xyz, t); }
void main() {
    world = place + turned(corner * size);
    normal = turned(looks / size);
    at = on_sheet;
    colour = tint;
    made = kind;
    gl_Position = scene.see * vec4(world, 1.0);
}
