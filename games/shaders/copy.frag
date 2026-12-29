#version 450
layout(set = 0, binding = 0) uniform sampler2D light;
layout(location = 0) in vec2 at;
layout(location = 0) out vec4 dot_;
void main() { dot_ = textureLod(light, at, 0.0); }
