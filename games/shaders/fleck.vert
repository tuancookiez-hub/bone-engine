#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
#include "sky_read.glsl"
// A small picture in the world that always faces the camera, or lies along its way.
layout(location = 0) in vec4 place;    // and size
layout(location = 1) in vec4 way;      // how it is drawn out, turn
layout(location = 2) in vec4 tint;
layout(location = 3) in vec4 part;
layout(location = 4) in vec4 how;      // bright, how much it takes light, soft, adds
layout(location = 0) out vec2 at;
layout(location = 1) flat out vec4 colour;
layout(location = 2) flat out vec4 kind;
layout(location = 3) flat out vec4 air;
layout(location = 4) flat out vec3 around;
layout(location = 5) out vec3 world;
void main() {
    vec2 c = vec2(gl_VertexIndex & 1, gl_VertexIndex >> 1), d = (c - 0.5) * place.w * vec2(1.0, how.z < 0.0 ? -how.z : 1.0);
    vec3 x = normalize(scene.right.xyz), y = normalize(scene.up.xyz);
    float s = sin(way.w), k = cos(way.w);
    vec2 q = vec2(d.x * k - d.y * s, d.x * s + d.y * k);
    world = place.xyz + x * q.x + y * q.y;
    float len = length(way.xyz);
    if (len > 0.0001) {
        // Drawn out along its way, as wide as it is towards the camera.
        vec3 along = way.xyz / len, across = cross(along, scene.eye.xyz - place.xyz);
        across = length(across) > 0.0001 ? normalize(across) : x;
        world = place.xyz + across * d.x + along * (c.y - 0.5) * (len + place.w);
    }
    at = mix(part.xy, part.zw, vec2(c.x, 1.0 - c.y));
    colour = vec4(pow(tint.rgb, vec3(2.2)) * how.x, tint.a);
    kind = how;
    air = haze_to(place.xyz);
    around = (scene.above.w > 0.0 ? sky_row(vec3(0.0, 1.0, 0.0), 5.0) * 0.7 + sky_row(vec3(0.0, -1.0, 0.0), 5.0) * 0.3 : (scene.above.rgb + scene.below.rgb) * 0.5) + scene.sun_tint.rgb * 0.16;
    gl_Position = scene.see * vec4(world, 1.0);
}
