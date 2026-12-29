#version 450
// The last step: glow, brightness, the way of film with bright light, and the grading. After that colours are ready for the screen.
layout(set = 0, binding = 0) uniform sampler2D light;
layout(set = 1, binding = 0) uniform sampler2D glow;
layout(push_constant) uniform How { vec4 a; vec4 b; vec4 tint; };   // brightness, glow, film, dark rim; contrast, colour, warmth, 1 when the light has fewer dots than the screen
layout(location = 0) in vec2 at;
layout(location = 0) out vec4 dot_;
void main() {
    vec3 c = texelFetch(light, ivec2(gl_FragCoord.xy), 0).rgb;
    if (b.w > 0.0) {
        // Enlarged, and its edges made clearer again, but never beyond what lies around.
        vec2 one = 1.0 / vec2(textureSize(light, 0));
        c = textureLod(light, at, 0.0).rgb;
        vec3 l = textureLod(light, at - vec2(one.x, 0.0), 0.0).rgb, r = textureLod(light, at + vec2(one.x, 0.0), 0.0).rgb;
        vec3 u = textureLod(light, at - vec2(0.0, one.y), 0.0).rgb, d = textureLod(light, at + vec2(0.0, one.y), 0.0).rgb;
        c = clamp(c + (c * 4.0 - l - r - u - d) * 0.2, min(c, min(min(l, r), min(u, d))), max(c, max(max(l, r), max(u, d))));
    }
    if (a.y > 0.0) c += textureLod(glow, at, 0.0).rgb * a.y;
    c *= a.x * tint.rgb * vec3(1.0 + b.z * 0.25, 1.0, 1.0 - b.z * 0.25);
    vec2 m = at * 2.0 - 1.0;
    c *= 1.0 - a.w * smoothstep(0.3, 2.0, dot(m, m));
    c = max(c, 0.0);
    // Very bright light goes softly into white.
    if (a.z > 0.0) c = c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14);
    c = pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2));
    c = mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, b.y);
    c = (c - 0.5) * b.x + 0.5;
    // Less than one step of the screen, so that wide skies have no bands.
    float grain = fract(52.9829189 * fract(dot(floor(gl_FragCoord.xy), vec2(0.06711056, 0.00583715)))) - 0.5;
    dot_ = vec4(clamp(c + grain / 255.0, 0.0, 1.0), 1.0);
}
