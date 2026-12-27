// The sky worked out from where the sun stands: light that air, dust and ozone scatter on its way to the eye. Comes after solid.glsl.
const float EARTH = 6371000.0;
const vec3 AIR = vec3(5.802, 13.558, 33.1) * 1e-6;
const vec3 OZONE = vec3(0.65, 1.881, 0.085) * 1e-6;
// How much air of a layer that thins out with height lies on a slanted way, compared with straight up from the ground (after Chapman).
float slant(float x, float h, float c) {
    float k = sqrt(x + h);
    if (c >= 0.0) return k / (k * c + 1.0) * exp(-h);
    float low = sqrt(max(1.0 - c * c, 0.0)) * (x + h);
    return 2.0 * sqrt(low) * exp(min(x - low, 40.0)) - k / (1.0 - k * c) * exp(-h);
}
vec3 air_light(vec3 d) {
    d = normalize(vec3(d.x, max(d.y, 0.0) + 0.004, d.z));
    float dust = 3.996e-6 * scene.air.w, r0 = EARTH + 300.0, b = r0 * d.y, top = EARTH + 80000.0;
    float end = -b + sqrt(b * b + top * top - r0 * r0), c = dot(d, scene.day.xyz);
    float round_ = 0.0596831 * (1.0 + c * c), g = 0.78;
    float ahead = 0.1193662 * (1.0 - g * g) * (1.0 + c * c) / ((2.0 + g * g) * pow(1.0 + g * g - 2.0 * g * c, 1.5));
    vec3 sum = vec3(0.0), behind = vec3(0.0);
    float t0 = 0.0;
    const int STEPS = 16;
    for (int i = 0; i < STEPS; i++) {
        float k = float(i + 1) / float(STEPS), t1 = end * k * k, len = t1 - t0, t = (t0 + t1) * 0.5;
        t0 = t1;
        vec3 p = vec3(0.0, r0, 0.0) + d * t;
        float r = length(p), high = r - EARTH, up = dot(p, scene.day.xyz) / r;
        float a = exp(-high / 8000.0), m = exp(-high / 1200.0), o = max(1.0 - abs(high - 25000.0) / 15000.0, 0.0);
        vec3 step_ = (AIR * a + vec3(dust * 1.1) * m + OZONE * o) * len;
        vec3 mid = behind + step_ * 0.5;
        behind += step_;
        vec3 sun = AIR * 8000.0 * slant(EARTH / 8000.0, high / 8000.0, up) + vec3(dust * 1.1) * 1200.0 * slant(EARTH / 1200.0, high / 1200.0, up)
            + OZONE * 15000.0 * slant(EARTH / 15000.0, max(high - 25000.0, 0.0) / 15000.0, up);
        // The even part stands for light that was scattered more than once.
        sum += exp(-mid - sun) * (AIR * a * (round_ + 0.05) + vec3(dust * m) * (ahead + 0.05)) * len;
    }
    return sum * scene.day.w * scene.air.rgb;
}

float hash1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec3 hash3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
float smooth_noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    return mix(mix(hash1(i), hash1(i + vec2(1, 0)), f.x), mix(hash1(i + vec2(0, 1)), hash1(i + vec2(1, 1)), f.x), f.y);
}
float cloud_at(vec2 p) {
    float sum = 0.0, k = 0.5;
    for (int i = 0; i < 6; i++) { sum += smooth_noise(p) * k; p = mat2(1.6, 1.2, -1.2, 1.6) * p + 7.3; k *= 0.5; }
    return sum;
}

// All of the sky without the sun itself.
vec3 sky_light(vec3 d) {
    vec3 air = air_light(d);
    // The last light of the night: a little from everywhere, more near the ground.
    air += vec3(0.016, 0.026, 0.055) * scene.extra.w * scene.night.w * (1.0 + 1.5 * pow(1.0 - clamp(d.y, 0.0, 1.0), 4.0)) * scene.air.rgb;
    float moon = max(dot(d, scene.night.xyz), 0.0);
    air += vec3(0.16, 0.20, 0.30) * scene.extra.w * scene.night.w * (pow(moon, 700.0) * 0.5 + pow(moon, 30.0) * 0.06);
    if (scene.cloud.x > 0.0 && d.y > 0.0) {
        vec2 p = d.xz / (d.y + 0.12) * 1.7 + scene.cloud.zw;
        float most = 1.0 - scene.cloud.x, thick = cloud_at(p) - most * 0.62 - 0.12;
        float cover = smoothstep(0.0, 0.22, thick);
        if (cover > 0.0) {
            // Thick towards the sun means dark on this side.
            float next = cloud_at(p + scene.sun.xz * 0.16) - most * 0.62 - 0.12;
            float bright = exp(-max(next, 0.0) * 5.0) * (0.65 + 0.35 * exp(-max(thick, 0.0) * 4.0));
            float c = max(dot(d, scene.day.xyz), 0.0);
            vec3 sun = scene.day_tint.rgb * (0.17 + 0.5 * pow(c, 12.0) * exp(-max(thick, 0.0) * 9.0));
            vec3 shaded = air_light(vec3(d.x, 0.5, d.z)) * 0.9 + vec3(0.012, 0.017, 0.032) * scene.extra.w * scene.night.w;
            vec3 colour = sun * bright + shaded + vec3(0.05, 0.065, 0.1) * scene.extra.w * scene.night.w * bright * 0.6;
            // Far clouds sink into the air.
            air = mix(air, colour, cover * smoothstep(0.02, 0.22, d.y) * 0.92);
        }
    }
    // Under the horizon lies the ground, matt and in the same light.
    if (d.y < 0.0) {
        vec3 light = scene.day_tint.rgb * max(scene.day.y, 0.0) / 3.14159 + air_light(vec3(0.3, 0.7, 0.3)) + vec3(0.016, 0.026, 0.055) * scene.extra.w * scene.night.w;
        air = mix(air, light * scene.below.rgb * 4.0, smoothstep(0.0, 0.25, -d.y));
    }
    return air;
}
