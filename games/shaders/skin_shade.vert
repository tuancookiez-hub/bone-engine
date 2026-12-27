#version 450
#extension GL_GOOGLE_include_directive : require
#include "solid.glsl"
#include "skin.glsl"
// The same corners as the sun sees them.
void main() {
    vec4 a, b, c;
    pulled(a, b, c);
    gl_Position = scene.sun_see * vec4(stands(a, b, c), 1.0);
}
