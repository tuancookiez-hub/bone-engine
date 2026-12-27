#version 450
#extension GL_GOOGLE_include_directive : require
// Six rows from the sky: five as rougher and rougher surfaces mirror it, and what a matt one gets.
layout(set = 1, binding = 3) uniform sampler2D sky_sharp;
layout(location = 0) in vec2 at;
layout(location = 0) out vec4 dot_;
vec2 on_globe(vec3 d) { return vec2(atan(d.z, abs(d.x) + abs(d.z) < 0.00001 ? 0.00001 : d.x) / 6.2831853 + 0.5, acos(clamp(d.y, -1.0, 1.0)) / 3.14159265); }
void main() {
    float row = floor(at.y * 6.0), a = (at.x - 0.5) * 6.2831853, b = fract(at.y * 6.0) * 3.14159265;
    vec3 n = vec3(cos(a) * sin(b), cos(b), sin(a) * sin(b));
    vec3 side = normalize(cross(abs(n.y) < 0.99 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0), n)), top = cross(n, side);
    float rough = (row + 1.0) * 0.2, a2 = pow(rough, 4.0), all = 0.0;
    vec3 sum = vec3(0.0);
    const int COUNT = 96;
    for (int i = 0; i < COUNT; i++) {
        float u = (float(i) + 0.5) / float(COUNT), t = float(i) * 2.3999632;
        if (row > 4.5) {
            float s = sqrt(u);
            vec3 l = (side * cos(t) + top * sin(t)) * s + n * sqrt(1.0 - u);
            sum += textureLod(sky_sharp, on_globe(l), 0.0).rgb; all += 1.0;
        } else {
            float c = sqrt((1.0 - u) / (1.0 + (a2 - 1.0) * u)), s = sqrt(1.0 - c * c);
            vec3 h = (side * cos(t) + top * sin(t)) * s + n * c, l = 2.0 * dot(n, h) * h - n;
            float nl = dot(n, l);
            if (nl > 0.0) { sum += textureLod(sky_sharp, on_globe(l), 0.0).rgb * nl; all += nl; }
        }
    }
    dot_ = vec4(sum / all, 1.0);
}
