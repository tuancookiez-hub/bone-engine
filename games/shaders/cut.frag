#version 450
#extension GL_GOOGLE_include_directive : require
#include "cut.glsl"
// Distances of things with holes.
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(push_constant) uniform Paint { layout(offset = 64) vec4 paint; vec4 more; };
layout(location = 0) in vec2 at;
layout(location = 1) flat in float solid;
void main() {
    float a = texture(sheet, at * more.x).a * solid;
    gl_SampleMask[0] = cut_samples(a, paint.x, fwidth(a));
}
