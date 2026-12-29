// Light from the sky for each direction. `sky_sharp` is the sky itself, `sky_soft` the same in six rows: five times blurred for rough
// surfaces, and last what a matt surface gets from all around.
layout(set = 1, binding = 3) uniform sampler2D sky_sharp;
layout(set = 1, binding = 4) uniform sampler2D sky_soft;
vec2 on_globe(vec3 d) { return vec2(atan(d.z, abs(d.x) + abs(d.z) < 0.00001 ? 0.00001 : d.x) / 6.2831853 + 0.5, acos(clamp(d.y, -1.0, 1.0)) / 3.14159265); }
vec3 sky_row(vec3 d, float row) {
    vec2 uv = on_globe(d);
    return textureLod(sky_soft, vec2(uv.x, (clamp(uv.y * 64.0, 0.5, 63.5) + row * 64.0) / 384.0), 0.0).rgb;
}
vec3 sky_mirrored(vec3 d, float rough) {
    if (rough < 0.2) return mix(textureLod(sky_sharp, on_globe(d), 0.0).rgb, sky_row(d, 0.0), rough * 5.0);
    float x = min(rough * 5.0 - 1.0, 4.0), low = min(floor(x), 3.0);
    return mix(sky_row(d, low), sky_row(d, low + 1.0), x - low);
}
// The air between the eye and a place: its colour, and how much of the place still comes through.
vec4 haze_to(vec3 world) {
    vec3 eye = scene.eye.xyz - scene.back.xyz * scene.below.w, way = world - eye;
    float far = length(way);
    if (scene.fog.w <= 0.0) return vec4(0.0, 0.0, 0.0, 1.0);
    float thick = scene.fog.w * far;
    if (scene.haze.y > 0.0) {
        float low = clamp((eye.y - scene.haze.x) * scene.haze.y, -4.0, 60.0), rise = clamp(way.y * scene.haze.y, -60.0, 60.0);
        thick *= exp(-low) * (abs(rise) > 0.001 ? (1.0 - exp(-rise)) / rise : 1.0);
    }
    vec3 d = way / max(far, 0.0001);
    vec3 colour = scene.above.w > 0.0 ? sky_row(normalize(vec3(d.x, max(d.y, 0.0) + 0.03, d.z)), 1.0) : scene.fog.rgb;
    return vec4(colour, exp(-min(thick, 60.0)));
}
