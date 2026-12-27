#version 450
#extension GL_GOOGLE_include_directive : require
#include "phone_solid.glsl"
// The same corners as the sun sees them. Only how far they are is kept.
layout(location = 0) in vec3 corner;
layout(location = 3) in vec3 place;
layout(location = 5) in vec4 spin;
layout(location = 6) in vec3 size;
vec3 turned(vec3 p) { vec3 t = 2.0 * cross(spin.xyz, p); return p + spin.w * t + cross(spin.xyz, t); }
void main() { gl_Position = scene.sun_see * vec4(place + turned(corner * size), 1.0); }
