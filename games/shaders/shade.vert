#version 450
// The same corners as the sun, a lamp or the camera sees them, when only distances are kept.
layout(push_constant) uniform View { mat4 see; } view;
layout(location = 0) in vec3 corner;
layout(location = 2) in vec2 on_sheet;
layout(location = 3) in vec3 place;
layout(location = 4) in vec4 tint;
layout(location = 5) in vec4 spin;
layout(location = 6) in vec3 size;
layout(location = 0) out vec2 at;
layout(location = 1) flat out float solid;
invariant gl_Position;
vec3 turned(vec3 p) { vec3 t = 2.0 * cross(spin.xyz, p); return p + spin.w * t + cross(spin.xyz, t); }
void main() {
    vec3 world = place + turned(corner * size);
    at = on_sheet;
    solid = tint.a;
    gl_Position = view.see * vec4(world, 1.0);
    // What stands between the sun and its image still throws a shadow.
    if (gl_Position.w == 1.0) gl_Position.z = max(gl_Position.z, 0.0);
}
