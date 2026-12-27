#version 450
// One picture per instance; its four corners come from the number of the corner.
layout(push_constant) uniform Page { vec4 ways; vec2 shift; float dot_size; } page;
layout(location = 0) in vec4 box;    // middle, size
layout(location = 1) in float turn;
layout(location = 2) in vec4 tint;
layout(location = 3) in vec4 part;   // of the sheet: left, top, right, bottom
layout(location = 0) out vec2 at;
layout(location = 1) out vec4 colour;
void main() {
    vec2 corner = vec2(gl_VertexIndex & 1, gl_VertexIndex >> 1);
    vec2 d = (corner - 0.5) * box.zw;
    float s = sin(turn), c = cos(turn);
    vec2 place = box.xy + vec2(d.x * c - d.y * s, d.x * s + d.y * c);
    gl_Position = vec4(page.ways.xy * place.x + page.ways.zw * place.y + page.shift, 0.0, 1.0);
    at = mix(part.xy, part.zw, corner);
    colour = tint;
}
