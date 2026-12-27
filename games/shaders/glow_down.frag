#version 450
// Half as many dots each way, for the glow. The first time only what is bright goes along.
layout(set = 0, binding = 0) uniform sampler2D from;
layout(push_constant) uniform How { vec4 how; };   // from which brightness; 1 for the first time
layout(location = 0) in vec2 at;
layout(location = 0) out vec4 dot_;
vec3 look(vec2 o) {
    vec4 c = textureLod(from, at + o / vec2(textureSize(from, 0)), 0.0);
    if (how.y == 0.0) return c.rgb;
    float top = max(c.r, max(c.g, c.b)), over = top - how.x, soft = clamp(over + how.x * 0.5, 0.0, how.x);
    soft = soft * soft / (2.0 * how.x + 0.0001);
    vec3 l = min(c.rgb, vec3(200.0)) * max(over, soft) / max(top, 0.0001) * clamp(c.a, 0.0, 1.0);
    // Single very bright dots would flicker.
    return l / (1.0 + max(l.r, max(l.g, l.b)) * 0.15);
}
void main() {
    vec3 middle = look(vec2(0.0)) * 0.125;
    vec3 inner = (look(vec2(-1, -1)) + look(vec2(1, -1)) + look(vec2(-1, 1)) + look(vec2(1, 1))) * 0.125;
    vec3 sides = (look(vec2(-2, 0)) + look(vec2(2, 0)) + look(vec2(0, -2)) + look(vec2(0, 2))) * 0.0625;
    vec3 ends = (look(vec2(-2, -2)) + look(vec2(2, -2)) + look(vec2(-2, 2)) + look(vec2(2, 2))) * 0.03125;
    dot_ = vec4(middle + inner + sides + ends, 1.0);
}
