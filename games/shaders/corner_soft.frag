#version 450
// Evens the pattern of four by four dots out, but not across edges.
layout(set = 1, binding = 8) uniform sampler2D raw;
layout(location = 0) in vec2 at;
layout(location = 0) out vec2 open;
void main() {
    ivec2 c = ivec2(gl_FragCoord.xy), end = textureSize(raw, 0) - 1;
    float far = texelFetch(raw, c, 0).g, sum = 0.0, all = 0.0;
    for (int y = -2; y < 2; y++) for (int x = -2; x < 2; x++) {
        vec2 s = texelFetch(raw, clamp(c + ivec2(x, y), ivec2(0), end), 0).rg;
        float w = max(1.0 - abs(s.g - far) / far * 12.0, 0.0) + 0.0001;
        sum += s.r * w; all += w;
    }
    open = vec2(sum / all, far);
}
