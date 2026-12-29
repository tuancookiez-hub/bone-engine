// What all programs for 3D know about the scene. `Eye` places are in metres, colours are light without an upper end.
struct Lamp {
    vec4 place;     // where, and how far it reaches
    vec4 tint;      // colour times strength, and its first tile with shadows or -1
    vec4 way;       // where it points, and 1 for a cone
    vec4 cone;      // how the edge of the cone fades: times, plus; size of a dot of its shadow at one metre; how many tiles
    vec4 body;      // half of a long lamp, as a way, and how thick it is
    vec4 face;      // which square of the lamp pictures it throws, counted from 1, and how far to the side it shines one metre ahead
};
layout(set = 1, binding = 0) uniform Scene {
    mat4 see;
    mat4 sun_see[4];
    vec4 eye;        // place, how many lamps
    vec4 right;      // to the right edge of what is seen one metre ahead, width of the window
    vec4 up;         // to the upper edge, height of the window
    vec4 back;       // against the direction of view, nearest distance
    vec4 sun;        // the way to the light, how many dots 3D has for one of the screen, in each direction
    vec4 sun_tint;   // colour times strength, how many steps of shadows
    vec4 sun_dots;   // size of a dot of each step in metres
    vec4 shade;      // width and height of the shadow image, width of a step, width of a lamp's tile
    vec4 above;      // light from above, 1 with a sky
    vec4 below;      // and from below, how many metres the camera stands farther back than it says
    vec4 fog;        // colour, how thick for each metre
    vec4 haze;       // from which height it gets thinner, by how much for each metre, seconds, brightness of the last step (less than 0 without film)
    vec4 cells;      // how the picture is divided for the lamps: across, down, and two numbers for the depth
    vec4 day;        // the way to the real sun, strength
    vec4 day_tint;   // its colour down here, 1 when the sky is a picture
    vec4 air;        // tint, dust
    vec4 cloud;      // how much is covered, stars, how far the wind has come
    vec4 night;      // the way to the moon, how much it is night
    vec4 extra;      // shade in corners, whether distances are known, how a picture of the sky is turned, brightness of the night
    mat4 before_see; // how the camera stood in the picture before
    vec4 last;       // how much nearby things are mirrored; which distance is sharp, how blurred the rest is; how blurred quick movement is
    vec4 dusty;      // shafts of light: how strong, and how far they are looked for; how long the small shadows at the foot of things are; how bright the brightest dot of a sky picture is, 0 for a usual one
} scene;
