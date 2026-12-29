#version 450
// Letters from a sheet that says how far each dot is from the edge of its letter: sharp in every size.
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(push_constant) uniform Mine { layout(offset = 32) vec4 mine; float seconds; };   // how wide the rim is, and its colour
layout(location = 0) in vec2 at;
layout(location = 1) in vec4 tint;
layout(location = 0) out vec4 dot_;
void main() {
    float d = texture(sheet, at).a - 0.5, w = max(fwidth(d) * 0.7, 0.0001);
    float inside = clamp(d / w * 0.5 + 0.5, 0.0, 1.0);
    vec4 c = tint * inside;
    if (mine.x > 0.0) { float all = clamp((d + mine.x) / w * 0.5 + 0.5, 0.0, 1.0); c += vec4(mine.yzw, 1.0) * all * (1.0 - inside) * tint.a; }
    dot_ = c;
}
