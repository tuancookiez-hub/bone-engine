#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
#include "sky_read.glsl"
#include "lights.glsl"
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(set = 1, binding = 6) uniform sampler2D fars;
layout(push_constant) uniform Paint { layout(offset = 64) vec4 paint; vec4 more; };
layout(location = 0) in vec3 world;
layout(location = 1) flat in vec3 middle;
layout(location = 2) flat in vec4 stands;
layout(location = 3) flat in vec4 colour;
layout(location = 4) flat in vec4 made;
layout(location = 5) flat in vec3 wide;
layout(location = 0) out vec4 dot_;
vec3 turned(vec4 q, vec3 p) { vec3 t = 2.0 * cross(q.xyz, p); return p + q.w * t + cross(q.xyz, t); }
void main() {
    // The place that is really seen here.
    vec3 way = world - scene.eye.xyz;
    float far = texelFetch(fars, ivec2(gl_FragCoord.xy), 0).r;
    vec3 p = scene.eye.xyz + way * (far / max(dot(-way, scene.back.xyz), 0.0001));
    vec3 n = normalize(cross(dFdy(p), dFdx(p)));
    vec3 v = normalize(scene.eye.xyz - p);
    if (dot(n, v) < 0.0) n = -n;
    vec3 q = turned(vec4(-stands.xyz, stands.w), p - middle) / wide, axis = turned(stands, vec3(0.0, 0.0, 1.0));
    if (any(greaterThan(abs(q), vec3(0.5)))) discard;
    // How fine the picture is here, from the distance: neighbouring dots may lie on something else.
    vec2 dots = vec2(textureSize(sheet, 0)) / abs(wide.xy) * far * 2.0 * length(scene.up.xyz) / scene.up.w;
    vec4 cover = textureLod(sheet, vec2(q.x + 0.5, 0.5 - q.y), max(log2(max(dots.x, dots.y)), 0.0)) * colour;
    // It fades towards its front and back, and on sides that it only grazes.
    float solid = cover.a * clamp((0.5 - abs(q.z)) * 8.0, 0.0, 1.0) * clamp((dot(n, axis) - 0.15) * 4.0, 0.0, 1.0);
    if (solid < 0.004) discard;
    vec3 base = pow(cover.rgb / max(cover.a, 0.004), vec3(2.2)), light;
    vec4 air = haze_to(p);
    if ((int(paint.y) & 8) != 0) light = base / abs(scene.haze.w);
    else {
        float rough = clamp(made.x, 0.05, 1.0), metal = made.y;
        vec3 f0 = mix(vec3(0.04), base, metal), shine, matt = lit(rough, f0, n, v, scene.sun.xyz, shine);
        vec3 sun = scene.sun_tint.rgb * sunlight(p, n, far), under = matt * sun, over = shine * sun;
        lamps_at(p, n, n, v, far, rough, f0, under, over);
        vec3 around = scene.above.w > 0.0 ? sky_row(n, 5.0) : mix(scene.below.rgb, scene.above.rgb, n.y * 0.5 + 0.5);
        light = (under + around) * base * (1.0 - metal) + over + base * made.z * 4.0;
    }
    dot_ = vec4((light * air.a + air.rgb * (1.0 - air.a)) * solid, solid);
}
