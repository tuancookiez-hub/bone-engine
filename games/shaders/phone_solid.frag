#version 450
#extension GL_GOOGLE_include_directive : require
#include "phone_solid.glsl"
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(set = 1, binding = 1) uniform sampler2DShadow shade;
layout(location = 0) in vec3 world;
layout(location = 1) in vec3 normal;
layout(location = 2) in vec2 at;
layout(location = 3) flat in vec4 colour;
layout(location = 4) flat in vec4 made;
layout(location = 0) out vec4 dot_;

// Light that comes back from a surface: a matt part and a shine (GGX).
vec3 lit(vec3 base, float rough, float metal, vec3 n, vec3 v, vec3 l) {
    float nl = dot(n, l);
    if (nl <= 0.0) return vec3(0.0);
    vec3 h = normalize(v + l);
    float nv = max(dot(n, v), 0.001), nh = max(dot(n, h), 0.0), vh = max(dot(v, h), 0.0);
    float a = rough * rough, a2 = a * a;
    float d = nh * nh * (a2 - 1.0) + 1.0;
    float shine = a2 / (3.14159265 * d * d);
    float hide = 0.5 / (nl * sqrt(nv * nv * (1.0 - a2) + a2) + nv * sqrt(nl * nl * (1.0 - a2) + a2));
    vec3 f0 = mix(vec3(0.04), base, metal);
    vec3 f = f0 + (1.0 - f0) * pow(max(1.0 - vh, 0.0), 5.0);
    return ((1.0 - f) * (1.0 - metal) * base / 3.14159265 + shine * hide * f) * nl;
}

// How much of the sun arrives, from nine soft looks.
float sunlight(vec3 n) {
    if (scene.sun_tint.w == 0.0) return 1.0;
    float slope = sqrt(max(1.0 - pow(max(dot(n, scene.sun.xyz), 0.0), 2.0), 0.0));
    vec4 p = scene.sun_see * vec4(world + n * scene.sun.w * (1.0 + 2.5 * slope), 1.0);
    vec2 uv = p.xy * 0.5 + 0.5;
    if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) return 1.0;
    vec2 step_ = 1.0 / vec2(textureSize(shade, 0));
    float sum = 0.0;
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) sum += texture(shade, vec3(uv + vec2(x, y) * step_, clamp(p.z, 0.0, 1.0)));
    return sum / 9.0;
}

void main() {
    vec4 paint = texture(sheet, at) * colour;
    vec3 base = pow(paint.rgb, vec3(2.2));
    float rough = max(made.x, 0.05), metal = made.y;
    vec3 n = normalize(normal), v = normalize(scene.eye.xyz - world);
    vec3 light = lit(base, rough, metal, n, v, scene.sun.xyz) * scene.sun_tint.rgb * sunlight(n);
    for (int i = 0; i < int(scene.eye.w); i++) {
        vec3 way = scene.lamps[i].place.xyz - world;
        float far = length(way), left = clamp(1.0 - pow(far / scene.lamps[i].place.w, 4.0), 0.0, 1.0);
        light += lit(base, rough, metal, n, v, way / max(far, 0.0001)) * scene.lamps[i].tint.rgb * left * left / max(far * far, 0.01);
    }
    vec3 around = mix(scene.ground.rgb, scene.sky.rgb, n.y * 0.5 + 0.5);
    vec3 r = reflect(-v, n);
    vec3 mirrored = mix(scene.ground.rgb, scene.sky.rgb, smoothstep(-rough - 0.1, rough + 0.1, r.y));
    light += around * base * (1.0 - metal) + mirrored * mix(vec3(0.04), base, metal) * (1.0 - 0.5 * rough);
    light += base * made.z * 4.0;
    // Very bright light goes softly into white.
    light = clamp(light * (2.51 * light + 0.03) / (light * (2.43 * light + 0.59) + 0.14), 0.0, 1.0);
    // The haze has exactly the colour of the background, so it comes after that.
    light = mix(scene.fog.rgb, light, exp(-scene.fog.w * length(scene.eye.xyz - world)));
    dot_ = vec4(pow(light, vec3(1.0 / 2.2)), 1.0);
}
