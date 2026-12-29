#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
#include "sky_read.glsl"
#include "lights.glsl"
// The finished light once more: blurred where it is not in focus and where the camera moves quickly. The next picture also takes from here what surfaces mirror.
layout(set = 0, binding = 0) uniform sampler2D light;
layout(set = 1, binding = 6) uniform sampler2D fars;
layout(location = 0) in vec2 at;
layout(location = 0) out vec4 dot_;
float far_at(vec2 uv) { return textureLod(fars, uv, 0.0).r; }
// How wide a dot spreads out, as a share of the picture's height.
float spread(float far) { return clamp(abs(far - scene.last.y) / max(far, 0.1) * scene.last.z * 0.02, 0.0, 0.03); }
void main() {
    vec4 c = textureLod(light, at, 0.0);
    float far = far_at(at);
    if (scene.last.w > 0.0) {
        vec2 mid = (scene.see * vec4(-scene.back.xyz, 0.0)).xy;
        vec3 p = scene.eye.xyz + (scene.right.xyz * (at.x * 2.0 - 1.0 - mid.x) - scene.up.xyz * (at.y * 2.0 - 1.0 - mid.y) - scene.back.xyz) * far;
        vec4 q = scene.before_see * vec4(p, 1.0);
        vec2 way = q.w > 0.0 ? (at - (q.xy / q.w * 0.5 + 0.5)) * scene.last.w * 0.5 : vec2(0.0);
        float most = length(way);
        if (most > 0.05) way *= 0.05 / most;
        if (most * scene.up.w > 0.7) {
            float turn = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5;
            vec4 sum = vec4(0.0);
            for (int i = 0; i < 10; i++) sum += textureLod(light, at + way * ((float(i) + 0.5 + turn) / 10.0 - 0.5), 0.0);
            c = sum / 10.0;
        }
    }
    if (scene.last.z > 0.0) {
        float own = spread(far), all = 1.0, turn = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) * 6.2831853;
        vec2 shape = vec2(scene.up.w / scene.right.w, 1.0);
        vec4 sum = c;
        for (int i = 0; i < 40; i++) {
            float r = sqrt((float(i) + 0.5) / 40.0) * 0.03, a = float(i) * 2.3999632 + turn;
            vec2 uv = at + vec2(cos(a), sin(a)) * r * shape;
            float f = far_at(uv), s = spread(f);
            // What lies behind does not spread over what is sharp before it.
            if (f > far) s = min(s, own);
            float w = smoothstep(r - 0.002, r + 0.002, s) / max(s * s * 1111.0, 0.02);
            sum += min(textureLod(light, uv, 0.0), vec4(60.0)) * w; all += w;
        }
        float w0 = 1.0 / max(own * own * 1111.0, 0.02);
        c = (sum - c + c * w0) / (all - 1.0 + w0);
    }
    for (int m = 0; m < 8; m++) {
        // Clouds of fog: as thick in the middle as told, and nothing at the rim. The sum along the way of sight is known exactly.
        vec4 place = lamps.mists[m * 3], size = lamps.mists[m * 3 + 1], tone = lamps.mists[m * 3 + 2];
        if (tone.w <= 0.0) continue;
        vec2 mid = (scene.see * vec4(-scene.back.xyz, 0.0)).xy;
        vec3 ray = scene.right.xyz * (at.x * 2.0 - 1.0 - mid.x) - scene.up.xyz * (at.y * 2.0 - 1.0 - mid.y) - scene.back.xyz;
        vec3 o = (scene.eye.xyz - place.xyz) / size.xyz, d = ray / size.xyz;
        float dd = dot(d, d), od = dot(o, d), oo = dot(o, o), root = od * od - dd * (oo - 1.0);
        if (root <= 0.0) continue;
        root = sqrt(root);
        float t0 = max((-od - root) / dd, 0.0), t1 = min((-od + root) / dd, far);
        if (t1 <= t0) continue;
        float sum = (1.0 - oo) * (t1 - t0) - od * (t1 * t1 - t0 * t0) - dd * (t1 * t1 * t1 - t0 * t0 * t0) / 3.0;
        vec3 light = (scene.above.w > 0.0 ? sky_row(vec3(0.0, 1.0, 0.0), 5.0) : scene.above.rgb) + scene.sun_tint.rgb * 0.1 * sunlight(scene.eye.xyz + ray * (t0 + t1) * 0.5, vec3(0.0), (t0 + t1) * 0.5);
        c.rgb = mix(tone.rgb * light, c.rgb, exp(-max(sum, 0.0) * length(ray) * tone.w));
    }
    if (scene.dusty.x > 0.0 && scene.sun_tint.w > 0.0) {
        // Along the way of sight: how much of it lies in the sun.
        vec2 mid = (scene.see * vec4(-scene.back.xyz, 0.0)).xy;
        vec3 ray = scene.right.xyz * (at.x * 2.0 - 1.0 - mid.x) - scene.up.xyz * (at.y * 2.0 - 1.0 - mid.y) - scene.back.xyz;
        float end = min(far, scene.dusty.y), turn = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))), sum = 0.0;
        for (int i = 0; i < 32; i++) { float t = end * (float(i) + turn) / 32.0; sum += sunlight(scene.eye.xyz + ray * t, vec3(0.0), t); }
        float c0 = dot(normalize(ray), scene.sun.xyz), g = 0.6;
        // Dust throws most of the light onwards: shafts are brightest when looking towards the sun.
        float dust = (1.0 - g * g) / pow(1.0 + g * g - 2.0 * g * c0, 1.5) * 0.08 + 0.03;
        c.rgb += scene.sun_tint.rgb * (sum / 32.0) * dust * (1.0 - exp(-end * 0.05)) * scene.dusty.x * 0.4;
    }
    dot_ = c;
}
