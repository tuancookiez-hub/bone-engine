#version 450
#extension GL_GOOGLE_include_directive : require
#include "skin.glsl"
// The same corners when only distances are kept. What it hands on is the same as in `shade.vert`.
layout(location = 2) in vec2 on_sheet;
layout(location = 4) in vec4 tint;
layout(location = 0) out vec2 at;
layout(location = 1) flat out float solid;
void main() {
    vec4 a, b, c;
    pulled(a, b, c);
    at = on_sheet;
    solid = tint.a;
    shown(stands(a, b, c));
}
