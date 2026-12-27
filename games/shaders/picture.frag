#version 450
// The sheet and the tint both have their colour multiplied by how solid they are.
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(location = 0) in vec2 at;
layout(location = 1) in vec4 colour;
layout(location = 0) out vec4 dot_;
void main() { dot_ = texture(sheet, at) * colour; }
