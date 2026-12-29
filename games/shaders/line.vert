#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
// A line between two places in the world, as wide on the screen near and far.
layout(location = 0) in vec3 from;
layout(location = 1) in vec4 tint;
layout(location = 2) in vec3 to;
layout(location = 3) in float width;
layout(location = 0) out vec4 colour;
layout(location = 1) noperspective out float side;
layout(location = 2) flat out float half_;
layout(location = 3) out float far;
void main() {
    vec2 size = vec2(scene.right.w, scene.up.w) / scene.sun.w;
    vec4 a = scene.see * vec4(from, 1.0), b = scene.see * vec4(to, 1.0);
    // What is behind the camera is cut off where it begins to see.
    float near = max(a.z, 0.0001);
    if (a.w < near && b.w < near) { gl_Position = vec4(2.0, 2.0, 2.0, 1.0); return; }
    if (a.w < near) a = mix(a, b, (near - a.w) / (b.w - a.w));
    if (b.w < near) b = mix(b, a, (near - b.w) / (a.w - b.w));
    vec2 way = (b.xy / b.w - a.xy / a.w) * size;
    way = length(way) > 0.0001 ? normalize(way) : vec2(1.0, 0.0);
    vec4 p = (gl_VertexIndex & 1) == 0 ? a : b;
    side = (gl_VertexIndex >> 1) == 0 ? -1.0 : 1.0;
    half_ = max(width, 1.0) * 0.5;
    float out_ = half_ + 1.0;
    p.xy += vec2(-way.y, way.x) * side * out_ * 2.0 / size * p.w;
    side *= out_;
    gl_Position = p;
    colour = tint;
    far = p.w;
}
