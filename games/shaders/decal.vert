#version 450
// The box in which a picture lies on what is there: solid.vert, and how the box stands.
layout(push_constant) uniform View { mat4 see; } view;
layout(location = 0) in vec3 corner;
layout(location = 1) in vec3 looks;
layout(location = 2) in vec2 on_sheet;
layout(location = 3) in vec3 place;
layout(location = 4) in vec4 tint;
layout(location = 5) in vec4 spin;
layout(location = 6) in vec3 size;
layout(location = 7) in vec4 kind;
layout(location = 11) in vec4 corner_tint;
layout(location = 0) out vec3 world;
layout(location = 1) flat out vec3 middle;
layout(location = 2) flat out vec4 stands;
layout(location = 3) flat out vec4 colour;
layout(location = 4) flat out vec4 made;
layout(location = 5) flat out vec3 wide;
vec3 turned(vec3 p) { vec3 t = 2.0 * cross(spin.xyz, p); return p + spin.w * t + cross(spin.xyz, t); }
void main() {
    world = place + turned(corner * size);
    middle = place; stands = spin; wide = size;
    colour = tint * corner_tint; made = kind;
    gl_Position = view.see * vec4(world, 1.0);
    // Never cut off by what the camera sees nearest: it covers all distances anyway.
    gl_Position.z = clamp(gl_Position.z, 0.0, gl_Position.w);
}
