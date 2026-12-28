// Corners that bones move. For each thing its matrices lie one after the other: three rows of four numbers for each bone.
layout(push_constant) uniform View { mat4 see; } view;
layout(set = 2, binding = 0) readonly buffer Bones { vec4 rows[]; } bones;
layout(location = 0) in vec3 corner;
layout(location = 3) in vec3 place;
layout(location = 5) in vec4 spin;
layout(location = 6) in vec3 size;
layout(location = 8) in uvec4 which;
layout(location = 9) in vec4 strong;
layout(location = 10) in uint first;
// How far each corner has gone to another shape, two rows for each: its place, and where it looks. All ones: not at all.
layout(location = 12) in uint melts;
// The same place to the last digit in both programs, or figures would hide themselves.
invariant gl_Position;
vec3 turned(vec3 p) { vec3 t = 2.0 * cross(spin.xyz, p); return p + spin.w * t + cross(spin.xyz, t); }
void pulled(out vec4 a, out vec4 b, out vec4 c) {
    a = vec4(0.0); b = vec4(0.0); c = vec4(0.0);
    for (int i = 0; i < 4; i++) {
        if (strong[i] == 0.0) continue;
        uint at = (first + which[i]) * 3u;
        a += bones.rows[at] * strong[i];
        b += bones.rows[at + 1u] * strong[i];
        c += bones.rows[at + 2u] * strong[i];
    }
}
vec3 melted() { return melts == 0xffffffffu ? corner : corner + bones.rows[melts + uint(gl_VertexIndex) * 2u].xyz; }
vec3 melted_look(vec3 look) { return melts == 0xffffffffu ? look : look + bones.rows[melts + uint(gl_VertexIndex) * 2u + 1u].xyz; }
vec3 stands(vec4 a, vec4 b, vec4 c) { vec4 p = vec4(melted(), 1.0); return place + turned(vec3(dot(a, p), dot(b, p), dot(c, p)) * size); }
void shown(vec3 world) {
    gl_Position = view.see * vec4(world, 1.0);
    if (gl_Position.w == 1.0) gl_Position.z = max(gl_Position.z, 0.0);
}
