#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
#include "lights.glsl"
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(set = 1, binding = 6) uniform sampler2D fars;
layout(location = 0) in vec2 at;
layout(location = 1) flat in vec4 colour;
layout(location = 2) flat in vec4 kind;
layout(location = 3) flat in vec4 air;
layout(location = 4) flat in vec3 around;
layout(location = 5) in vec3 world;
layout(location = 0) out vec4 dot_;
void main() {
    vec4 p = texture(sheet, at);
    float far = dot(scene.eye.xyz - world, scene.back.xyz);
    float a = p.a * colour.a;
    // It fades where it goes into something, and right before the eye.
    if (kind.z > 0.0 && scene.extra.y > 0.0) a *= clamp((texelFetch(fars, ivec2(gl_FragCoord.xy), 0).r - far) / kind.z, 0.0, 1.0);
    a *= clamp((far - scene.back.w) * 2.0, 0.0, 1.0);
    if (a < 0.001) discard;
    vec3 light = vec3(1.0);
    if (kind.y > 0.0) {
        vec3 sum = around;
        if (scene.eye.w > 0.0) {
            uint cell = lamp_cell(far), first = cell & 0xffffu, count = cell >> 16;
            for (uint i = first; i < first + count; i++) {
                Lamp l = lamps.all[lamps.near[i]];
                vec3 way = l.place.xyz - world;
                float d = length(way), left = clamp(1.0 - pow(d / l.place.w, 4.0), 0.0, 1.0), power = left * left / max(d * d, 0.15);
                if (l.way.w > 0.0) { float c = clamp(dot(-way / max(d, 0.0001), l.way.xyz) * l.cone.x + l.cone.y, 0.0, 1.0); power *= c * c; }
                sum += l.tint.rgb * power * 0.16;
            }
        }
        light = mix(light, sum, kind.y);
    }
    vec3 own = colour.rgb * pow(p.rgb / max(p.a, 0.004), vec3(2.2)) * light;
    float covers = a * (1.0 - kind.w);
    dot_ = vec4(own * a * air.a + air.rgb * (1.0 - air.a) * covers, covers);
}
