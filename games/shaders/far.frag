#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
// How far away each dot is, in metres.
layout(set = 1, binding = 7) uniform sampler2DMS fars;
layout(location = 0) out float far;
void main() { float d = texelFetch(fars, ivec2(gl_FragCoord.xy), 0).r; far = d > 0.0 ? min(scene.back.w / d, 60000.0) : 60000.0; }
