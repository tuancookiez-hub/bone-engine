#version 450
layout(location = 0) in vec4 colour;
layout(location = 1) noperspective in float side;
layout(location = 2) flat in float half_;
layout(location = 0) out vec4 dot_;
void main() { dot_ = colour * clamp(half_ + 0.5 - abs(side), 0.0, 1.0); }
