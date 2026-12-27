// The iPhone's solid things, plainer than the ones of `solid.*`: what both programs know about the scene. 16 lamps at most.
struct Lamp { vec4 place; vec4 tint; };          // place and reach; colour times strength
layout(set = 1, binding = 0) uniform Scene {
    mat4 see;
    mat4 sun_see;
    vec4 eye;       // place, how many lamps
    vec4 sun;       // the way to it, size of a dot of the shadow image in metres
    vec4 sun_tint;  // colour times strength, 1 with shadows
    vec4 sky;       // light from above
    vec4 ground;    // light from below
    vec4 fog;       // colour, how thick for each metre
    Lamp lamps[16];
} scene;
