#version 450
layout(location = 0) in vec2 at;
layout(location = 1) flat in vec4 colour;
layout(location = 2) flat in vec2 half_;
layout(location = 3) flat in vec4 sizes;
layout(location = 0) out vec4 dot_;
float cover(float d) {
    float s = clamp(0.5 - d / sizes.z, 0.0, 1.0);
    return sizes.w > 0.0 ? s * s * (3.0 - 2.0 * s) : s;
}
void main() {
    vec2 q = abs(at) - half_ + sizes.x;
    float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - sizes.x;
    float solid = cover(d);
    if (sizes.y > 0.0) solid = max(solid - cover(d + sizes.y), 0.0);
    dot_ = colour * solid;
}
