#version 450
// The wide glow is laid softly over the next narrower one.
layout(set = 0, binding = 0) uniform sampler2D from;
layout(location = 0) in vec2 at;
layout(location = 0) out vec4 dot_;
void main() {
    vec2 s = 1.0 / vec2(textureSize(from, 0));
    vec3 sum = textureLod(from, at, 0.0).rgb * 4.0;
    sum += (textureLod(from, at + vec2(s.x, 0), 0.0).rgb + textureLod(from, at - vec2(s.x, 0), 0.0).rgb + textureLod(from, at + vec2(0, s.y), 0.0).rgb + textureLod(from, at - vec2(0, s.y), 0.0).rgb) * 2.0;
    sum += textureLod(from, at + s, 0.0).rgb + textureLod(from, at - s, 0.0).rgb + textureLod(from, at + vec2(s.x, -s.y), 0.0).rgb + textureLod(from, at + vec2(-s.x, s.y), 0.0).rgb;
    dot_ = vec4(sum / 16.0, 1.0);
}
