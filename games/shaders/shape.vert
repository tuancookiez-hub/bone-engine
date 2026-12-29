#version 450
// A shape: a rectangle whose corners may be round, up to a circle. The same 32 bytes as a picture; in place of a part of the sheet come
// how round, how thick the rim (0: filled) and how soft, each from 0 to 1 as a share of half the shorter side.
layout(push_constant) uniform Page { vec4 ways; vec2 shift; float dot_size; } page;
layout(location = 0) in vec4 box;
layout(location = 1) in float turn;
layout(location = 2) in vec4 tint;
layout(location = 3) in vec4 kind;
layout(location = 0) out vec2 at;
layout(location = 1) flat out vec4 colour;
layout(location = 2) flat out vec2 half_;
layout(location = 3) flat out vec4 sizes;   // round, rim, width of the edge, whether that is soft
// A number of 32 bits from two of 16, from -1 to 1.
float long_(vec2 v) { return (v.x + v.y / 65535.0) * 2.0 - 1.0; }
void main() {
    if (turn > 99999.0) {
        // A triangle: two corners as they are, the third from the first.
        vec2 p = gl_VertexIndex == 0 ? box.xy : gl_VertexIndex == 1 ? box.zw : box.xy + vec2(long_(kind.xy), long_(kind.zw)) * (turn - 100000.0);
        gl_Position = vec4(page.ways.xy * p.x + page.ways.zw * p.y + page.shift, 0.0, 1.0);
        at = vec2(0.0); half_ = vec2(4.0); sizes = vec4(0.0, 0.0, 1.0, 0.0); colour = tint;
        return;
    }
    half_ = abs(box.zw) * 0.5;
    float small = min(half_.x, half_.y);
    float edge = max(page.dot_size, kind.z * small * 2.0);
    sizes = vec4(kind.x * small, kind.y * small, edge, kind.z > 0.0 ? 1.0 : 0.0);
    // Larger than the shape by its soft edge.
    vec2 corner = vec2(gl_VertexIndex & 1, gl_VertexIndex >> 1);
    at = (corner * 2.0 - 1.0) * (half_ + edge * 0.5 + page.dot_size);
    float s = sin(turn), c = cos(turn);
    vec2 place = box.xy + vec2(at.x * c - at.y * s, at.x * s + at.y * c);
    gl_Position = vec4(page.ways.xy * place.x + page.ways.zw * place.y + page.shift, 0.0, 1.0);
    colour = tint;
}
