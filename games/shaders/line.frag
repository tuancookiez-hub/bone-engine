#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
layout(set = 1, binding = 6) uniform sampler2D fars;
layout(location = 0) in vec4 colour;
layout(location = 1) noperspective in float side;
layout(location = 2) flat in float half_;
layout(location = 3) in float far;
layout(location = 0) out vec4 dot_;
void main() {
    float before = texelFetch(fars, ivec2(gl_FragCoord.xy), 0).r;
    dot_ = colour * clamp(half_ + 0.5 - abs(side), 0.0, 1.0) * (far > before * 1.002 + 0.01 ? 0.22 : 1.0);
}
