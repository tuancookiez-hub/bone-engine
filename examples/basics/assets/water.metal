#pragma clang diagnostic ignored "-Wmissing-prototypes"
#include <metal_stdlib>
#include <simd/simd.h>
using namespace metal;
struct Lamp
{
    float4 place;
    float4 tint;
    float4 way;
    float4 cone;
};
struct Surface
{
    float3 colour;
    float solid;
    float rough;
    float metal;
    float3 glow;
    float3 normal;
    float2 at;
    float3 place;
    float3 eye;
};
struct Scene
{
    float4x4 see;
    float4x4 sun_see[4];
    float4 eye;
    float4 right;
    float4 up;
    float4 back;
    float4 sun;
    float4 sun_tint;
    float4 sun_dots;
    float4 shade;
    float4 above;
    float4 below;
    float4 fog;
    float4 haze;
    float4 cells;
    float4 day;
    float4 day_tint;
    float4 air;
    float4 cloud;
    float4 night;
    float4 extra;
};
struct Lamp_1
{
    float4 place;
    float4 tint;
    float4 way;
    float4 cone;
};
struct Lamps
{
    float4x4 see[16];
    Lamp_1 _all[1024];
    uint cells[3456];
    uint near[32768];
};
struct Paint
{
    char _m0_pad[64];
    float4 paint;
    float4 more;
};
struct shader_out
{
    float4 dot_ [[color(0)]];
};
struct shader_in
{
    float3 world [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float2 at [[user(locn2)]];
    float4 colour [[user(locn3)]];
    float4 made [[user(locn4), flat]];
};
static inline __attribute__((always_inline))
float2 on_globe(thread const float3& d)
{
    float _113;
    if ((abs(d.x) + abs(d.z)) < 9.9999997473787516355514526367188e-06)
    {
        _113 = 9.9999997473787516355514526367188e-06;
    }
    else
    {
        _113 = d.x;
    }
    return float2((precise::atan2(d.z, _113) / 6.283185482025146484375) + 0.5, acos(fast::clamp(d.y, -1.0, 1.0)) / 3.1415927410125732421875);
}
static inline __attribute__((always_inline))
float3 sky_row(thread const float3& d, thread const float& row, texture2d<float> sky_soft, sampler sky_softSmplr)
{
    float3 param = d;
    float2 uv = on_globe(param);
    return sky_soft.sample(sky_softSmplr, float2(uv.x, (fast::clamp(uv.y * 64.0, 0.5, 63.5) + (row * 64.0)) / 384.0), level(0.0)).xyz;
}
static inline __attribute__((always_inline))
float4 haze_to(thread const float3& world, texture2d<float> sky_soft, sampler sky_softSmplr, constant Scene& scene)
{
    float3 eye = scene.eye.xyz - (scene.back.xyz * scene.below.w);
    float3 way = world - eye;
    float far = length(way);
    if (scene.fog.w <= 0.0)
    {
        return float4(0.0, 0.0, 0.0, 1.0);
    }
    float thick = scene.fog.w * far;
    if (scene.haze.y > 0.0)
    {
        float low = fast::clamp((eye.y - scene.haze.x) * scene.haze.y, -4.0, 60.0);
        float rise = fast::clamp(way.y * scene.haze.y, -60.0, 60.0);
        float _292;
        if (abs(rise) > 0.001000000047497451305389404296875)
        {
            _292 = (1.0 - exp(-rise)) / rise;
        }
        else
        {
            _292 = 1.0;
        }
        thick *= (exp(-low) * _292);
    }
    float3 d = way / float3(fast::max(far, 9.9999997473787516355514526367188e-05));
    float3 _318;
    if (scene.above.w > 0.0)
    {
        float3 param = fast::normalize(float3(d.x, fast::max(d.y, 0.0) + 0.02999999932944774627685546875, d.z));
        float param_1 = 1.0;
        _318 = sky_row(param, param_1, sky_soft, sky_softSmplr);
    }
    else
    {
        _318 = scene.fog.xyz;
    }
    float3 colour = _318;
    return float4(colour, exp(-fast::min(thick, 60.0)));
}
static inline __attribute__((always_inline))
void surface(thread Surface& s, constant Scene& scene, constant Paint& _1328)
{
    float2 p = s.place.xz * _1328.more.w;
    float2 slope = float2(cos((p.x * 2.0) + (scene.haze.z * 1.7000000476837158203125)) + cos(((p.x * 1.10000002384185791015625) + (p.y * 1.89999997615814208984375)) + (scene.haze.z * 2.2999999523162841796875)), cos((p.y * 2.2999999523162841796875) - (scene.haze.z * 1.2999999523162841796875)) + cos(((p.x * 1.7000000476837158203125) - (p.y * 1.2000000476837158203125)) + scene.haze.z));
    s.normal = fast::normalize(s.normal + (float3(slope.x, 0.0, slope.y) * _1328.more.z));
    s.colour = mix(float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.1599999964237213134765625), float3(0.02999999932944774627685546875, 0.3400000035762786865234375, 0.37999999523162841796875), float3(fast::clamp((slope.x * 0.25) + 0.5, 0.0, 1.0)));
    s.rough = 0.119999997317790985107421875;
    float ring = fract((length(s.place.xz) * 0.3499999940395355224609375) - (scene.haze.z * 0.25));
    s.glow = float3(0.100000001490116119384765625, 0.5, 0.5) * smoothstep(0.939999997615814208984375, 1.0, ring);
}
static inline __attribute__((always_inline))
float3 lit(thread const float& rough, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread float3& shine)
{
    shine = float3(0.0);
    float nl = dot(n, l);
    if (nl <= 0.0)
    {
        return float3(0.0);
    }
    float3 h = fast::normalize(v + l);
    float nv = fast::max(dot(n, v), 0.001000000047497451305389404296875);
    float nh = fast::max(dot(n, h), 0.0);
    float vh = fast::max(dot(v, h), 0.0);
    float a = rough * rough;
    float a2 = a * a;
    float d = ((nh * nh) * (a2 - 1.0)) + 1.0;
    float hide = 0.5 / ((nl * sqrt(((nv * nv) * (1.0 - a2)) + a2)) + (nv * sqrt(((nl * nl) * (1.0 - a2)) + a2)));
    float3 f = f0 + ((fast::max(float3(fast::clamp(1.2000000476837158203125 - rough, 0.1500000059604644775390625, 1.0)), f0) - f0) * powr(fast::max(1.0 - vh, 0.0), 5.0));
    shine = (f * ((a2 / ((3.1415927410125732421875 * d) * d)) * hide)) * nl;
    return ((float3(1.0) - f) / float3(3.1415927410125732421875)) * nl;
}
static inline __attribute__((always_inline))
float shade_look(thread const float2& uv, thread const float& far, thread const float2& from, thread const float& wide, constant Scene& scene, depth2d<float> shade, sampler shadeSmplr)
{
    float2 p = (uv * wide) + float2(0.5);
    float2 base = floor(p);
    float2 s = p - base;
    float2 w0 = float2(4.0) - (s * 3.0);
    float2 w2 = float2(1.0) + (s * 3.0);
    float2 o0 = ((float2(3.0) - (s * 2.0)) / w0) - float2(2.0);
    float2 o1 = (float2(3.0) + s) / float2(7.0);
    float2 o2 = (s / w2) + float2(2.0);
    base -= float2(0.5);
    float sum = 0.0;
    float _532;
    float _541;
    float _553;
    float _561;
    float _575;
    float _583;
    float _593;
    float _601;
    for (int y = 0; y < 3; y++)
    {
        for (int x = 0; x < 3; x++)
        {
            if (x == 0)
            {
                _532 = o0.x;
            }
            else
            {
                if (x == 1)
                {
                    _541 = o1.x;
                }
                else
                {
                    _541 = o2.x;
                }
                _532 = _541;
            }
            if (y == 0)
            {
                _553 = o0.y;
            }
            else
            {
                if (y == 1)
                {
                    _561 = o1.y;
                }
                else
                {
                    _561 = o2.y;
                }
                _553 = _561;
            }
            float2 o = float2(_532, _553);
            if (x == 0)
            {
                _575 = w0.x;
            }
            else
            {
                if (x == 1)
                {
                    _583 = 7.0;
                }
                else
                {
                    _583 = w2.x;
                }
                _575 = _583;
            }
            if (y == 0)
            {
                _593 = w0.y;
            }
            else
            {
                if (y == 1)
                {
                    _601 = 7.0;
                }
                else
                {
                    _601 = w2.y;
                }
                _593 = _601;
            }
            float w = _575 * _593;
            float3 _634 = float3((from + fast::clamp(base + o, float2(1.0), float2(wide - 1.0))) / scene.shade.xy, far);
            sum += (w * shade.sample_compare(shadeSmplr, _634.xy, _634.z, level(0.0)));
        }
    }
    return sum / 144.0;
}
static inline __attribute__((always_inline))
float sun_step(thread const int& i, thread const float3& world, thread const float3& n, thread const float& slope, thread float& rim, constant Scene& scene, depth2d<float> shade, sampler shadeSmplr)
{
    float4 p = scene.sun_see[i] * float4(world + ((n * scene.sun_dots[i]) * (0.800000011920928955078125 + (2.599999904632568359375 * slope))), 1.0);
    rim = 1.0 - fast::max(abs(p.x), abs(p.y));
    if (rim <= 0.0)
    {
        return 1.0;
    }
    float2 param = (p.xy * 0.5) + float2(0.5);
    float param_1 = fast::clamp(p.z, 0.0, 1.0);
    float2 param_2 = float2(float(i & 1), float(i >> 1)) * scene.shade.z;
    float param_3 = scene.shade.z;
    return shade_look(param, param_1, param_2, param_3, scene, shade, shadeSmplr);
}
static inline __attribute__((always_inline))
float sunlight(thread const float3& world, thread const float3& n, thread const float& far, constant Scene& scene, depth2d<float> shade, sampler shadeSmplr)
{
    int steps = int(scene.sun_tint.w);
    if (steps == 0)
    {
        return 1.0;
    }
    float c = dot(n, scene.sun.xyz);
    float slope = sqrt(fast::max(1.0 - (c * c), 0.0));
    float param_4;
    float _796;
    float param_9;
    for (int i = 0; i < steps; i++)
    {
        float4 p = scene.sun_see[i] * float4(world, 1.0);
        if (fast::max(abs(p.x), abs(p.y)) > 0.9700000286102294921875)
        {
            continue;
        }
        int param = i;
        float3 param_1 = world;
        float3 param_2 = n;
        float param_3 = slope;
        float _780 = sun_step(param, param_1, param_2, param_3, param_4, scene, shade, shadeSmplr);
        float rim = param_4;
        float here = _780;
        float mixed = fast::clamp((rim - 0.02999999932944774627685546875) * 8.0, 0.0, 1.0);
        if (mixed < 1.0)
        {
            if ((i + 1) < steps)
            {
                int param_5 = i + 1;
                float3 param_6 = world;
                float3 param_7 = n;
                float param_8 = slope;
                float _810 = sun_step(param_5, param_6, param_7, param_8, param_9, scene, shade, shadeSmplr);
                float r = param_9;
                _796 = _810;
            }
            else
            {
                _796 = 1.0;
            }
            here = mix(_796, here, mixed);
        }
        return here;
    }
    return 1.0;
}
static inline __attribute__((always_inline))
uint lamp_cell(thread const float& far, constant Scene& scene, const device Lamps& lamps, thread float4& gl_FragCoord)
{
    uint2 xy = min(uint2((gl_FragCoord.xy / float2(scene.right.w, scene.up.w)) * scene.cells.xy), (uint2(scene.cells.xy) - uint2(1u)));
    uint z = uint(fast::clamp((log(fast::max(far, 9.9999997473787516355514526367188e-05)) * scene.cells.z) + scene.cells.w, 0.0, 23.0));
    return lamps.cells[(((z * 9u) + xy.y) * 16u) + xy.x];
}
static inline __attribute__((always_inline))
float lamp_shade(thread const Lamp& l, thread const float3& world, thread const float3& n, thread const float3& way, thread const float& far, constant Scene& scene, depth2d<float> shade, sampler shadeSmplr, const device Lamps& lamps)
{
    int tile = int(l.tint.w);
    float3 at = world + (((n * far) * l.cone.z) * 2.5);
    if (l.cone.w > 1.5)
    {
        float3 d = at - l.place.xyz;
        float3 a = abs(d);
        bool _857 = a.x >= a.y;
        bool _865;
        if (_857)
        {
            _865 = a.x >= a.z;
        }
        else
        {
            _865 = _857;
        }
        int _866;
        if (_865)
        {
            _866 = (d.x > 0.0) ? 0 : 1;
        }
        else
        {
            int _879;
            if (a.y >= a.z)
            {
                _879 = (d.y > 0.0) ? 2 : 3;
            }
            else
            {
                _879 = (d.z > 0.0) ? 4 : 5;
            }
            _866 = _879;
        }
        tile += _866;
    }
    float4 p = lamps.see[tile] * float4(at, 1.0);
    if (p.w <= 0.0)
    {
        return 1.0;
    }
    float wide = scene.shade.w;
    float2 param = ((p.xy / float2(p.w)) * 0.5) + float2(0.5);
    float param_1 = fast::clamp(p.z / p.w, 0.0, 1.0);
    float2 param_2 = (float2(float(tile & 7), float(tile >> 3)) * wide) + float2(0.0, 2.0 * scene.shade.z);
    float param_3 = wide;
    return shade_look(param, param_1, param_2, param_3, scene, shade, shadeSmplr);
}
static inline __attribute__((always_inline))
void lamps_at(thread const float3& world, thread const float3& n, thread const float3& flat_, thread const float3& v, thread const float& far, thread const float& rough, thread const float3& f0, thread float3& under, thread float3& over, constant Scene& scene, depth2d<float> shade, sampler shadeSmplr, const device Lamps& lamps, thread float4& gl_FragCoord)
{
    if (scene.eye.w == 0.0)
    {
        return;
    }
    float param = far;
    uint cell = lamp_cell(param, scene, lamps, gl_FragCoord);
    uint first = cell & 65535u;
    uint count = cell >> uint(16);
    Lamp l;
    float3 param_6;
    for (uint i = first; i < (first + count); i++)
    {
        l.place = lamps._all[lamps.near[i]].place;
        l.tint = lamps._all[lamps.near[i]].tint;
        l.way = lamps._all[lamps.near[i]].way;
        l.cone = lamps._all[lamps.near[i]].cone;
        float3 way = l.place.xyz - world;
        float d2 = dot(way, way);
        float d = sqrt(d2);
        float left = fast::clamp(1.0 - powr(d / l.place.w, 4.0), 0.0, 1.0);
        if (left <= 0.0)
        {
            continue;
        }
        way /= float3(fast::max(d, 9.9999997473787516355514526367188e-05));
        float power = (left * left) / fast::max(d2, 0.00999999977648258209228515625);
        if (l.way.w > 0.0)
        {
            float c = fast::clamp((dot(-way, l.way.xyz) * l.cone.x) + l.cone.y, 0.0, 1.0);
            power *= (c * c);
        }
        if ((power * fast::max(l.tint.x, fast::max(l.tint.y, l.tint.z))) < 0.00019999999494757503271102905273438)
        {
            continue;
        }
        float param_1 = rough;
        float3 param_2 = f0;
        float3 param_3 = n;
        float3 param_4 = v;
        float3 param_5 = way;
        float3 _1155 = lit(param_1, param_2, param_3, param_4, param_5, param_6);
        float3 shine = param_6;
        float3 matt = _1155;
        if (all(matt == float3(0.0)) && all(shine == float3(0.0)))
        {
            continue;
        }
        if (l.tint.w >= 0.0)
        {
            Lamp param_7 = l;
            float3 param_8 = world;
            float3 param_9 = flat_;
            float3 param_10 = way;
            float param_11 = d;
            power *= lamp_shade(param_7, param_8, param_9, param_10, param_11, scene, shade, shadeSmplr, lamps);
        }
        under += ((matt * l.tint.xyz) * power);
        over += ((shine * l.tint.xyz) * power);
    }
}
static inline __attribute__((always_inline))
float open_here(thread const float& far, constant Scene& scene, thread float4& gl_FragCoord, texture2d<float> corners, sampler cornersSmplr)
{
    if (scene.extra.x <= 0.0)
    {
        return 1.0;
    }
    float2 p = (gl_FragCoord.xy * 0.5) - float2(0.5);
    float2 f = fract(p);
    int2 low = int2(floor(p));
    int2 end = int2(corners.get_width(), corners.get_height()) - int2(1);
    float sum = 0.0;
    float _all = 0.0;
    float _1266;
    float _1279;
    for (int i = 0; i < 4; i++)
    {
        int2 c = int2(i & 1, i >> 1);
        float2 s = corners.read(uint2(clamp(low + c, int2(0), end)), 0).xy;
        if (c.x == 0)
        {
            _1266 = 1.0 - f.x;
        }
        else
        {
            _1266 = f.x;
        }
        if (c.y == 0)
        {
            _1279 = 1.0 - f.y;
        }
        else
        {
            _1279 = f.y;
        }
        float w = ((_1266 * _1279) / (0.0199999995529651641845703125 + (abs(s.y - far) / fast::max(far - scene.below.w, 0.100000001490116119384765625)))) + 9.9999997473787516355514526367188e-05;
        sum += (s.x * w);
        _all += w;
    }
    return sum / _all;
}
static inline __attribute__((always_inline))
float3 sky_mirrored(thread const float3& d, thread const float& rough, texture2d<float> sky_soft, sampler sky_softSmplr, texture2d<float> sky_sharp, sampler sky_sharpSmplr)
{
    if (rough < 0.20000000298023223876953125)
    {
        float3 param = d;
        float3 param_1 = d;
        float param_2 = 0.0;
        return mix(sky_sharp.sample(sky_sharpSmplr, on_globe(param), level(0.0)).xyz, sky_row(param_1, param_2, sky_soft, sky_softSmplr), float3(rough * 5.0));
    }
    float x = fast::min((rough * 5.0) - 1.0, 4.0);
    float low = fast::min(floor(x), 3.0);
    float3 param_3 = d;
    float param_4 = low;
    float3 param_5 = d;
    float param_6 = low + 1.0;
    return mix(sky_row(param_3, param_4, sky_soft, sky_softSmplr), sky_row(param_5, param_6, sky_soft, sky_softSmplr), float3(x - low));
}
fragment shader_out shader(shader_in in [[stage_in]], constant Paint& _1328 [[buffer(30)]], constant Scene& scene [[buffer(4)]], const device Lamps& lamps [[buffer(6)]], texture2d<float> sheet [[texture(0)]], texture2d<float> bumps [[texture(1)]], texture2d<float> parts [[texture(2)]], texture2d<float> glows [[texture(3)]], depth2d<float> shade [[texture(5)]], texture2d<float> sky_sharp [[texture(7)]], texture2d<float> sky_soft [[texture(8)]], texture2d<float> corners [[texture(9)]], texture2d<float> fars [[texture(10)]], sampler sheetSmplr [[sampler(0)]], sampler bumpsSmplr [[sampler(1)]], sampler partsSmplr [[sampler(2)]], sampler glowsSmplr [[sampler(3)]], sampler shadeSmplr [[sampler(5)]], sampler sky_sharpSmplr [[sampler(7)]], sampler sky_softSmplr [[sampler(8)]], sampler cornersSmplr [[sampler(9)]], sampler farsSmplr [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])
{
    shader_out out = {};
    float2 uv = in.at * _1328.more.x;
    int has = int(_1328.paint.y);
    float4 cover = sheet.sample(sheetSmplr, uv) * in.colour;
    float3 base = powr(cover.xyz / float3(fast::max(cover.w, 0.0040000001899898052215576171875)), float3(2.2000000476837158203125));
    float _1463;
    if ((has & 16) != 0)
    {
        _1463 = cover.w;
    }
    else
    {
        _1463 = 1.0;
    }
    float solid = _1463;
    float3 param = in.world;
    float4 air = haze_to(param, sky_soft, sky_softSmplr, scene);
    if ((has & 8) != 0)
    {
        float3 own = base;
        if (in.made.z > 0.0)
        {
            own *= (1.0 + (in.made.z * 4.0));
        }
        else
        {
            if (scene.haze.w > 0.0)
            {
                float3 a = (base * 2.4300000667572021484375) - float3(2.5099999904632568359375);
                float3 b = (base * 0.589999973773956298828125) - float3(0.02999999932944774627685546875);
                float3 c = base * 0.14000000059604644775390625;
                own = ((-b) - sqrt((b * b) - ((a * 4.0) * c))) / (a * 2.0);
            }
        }
        own /= float3(abs(scene.haze.w));
        bool _1557 = (has & 16) == 0;
        bool _1563;
        if (_1557)
        {
            _1563 = in.made.z == 0.0;
        }
        else
        {
            _1563 = _1557;
        }
        out.dot_ = float4(((own * air.w) + (air.xyz * (1.0 - air.w))) * solid, _1563 ? 0.0 : solid);
        return out;
    }
    float3 n = fast::normalize(in.normal);
    float3 v = fast::normalize(scene.eye.xyz - in.world);
    if (!gl_FrontFacing)
    {
        n = -n;
    }
    float3 flat_ = n;
    if ((has & 1) != 0)
    {
        float3 dx = dfdx(in.world);
        float3 dy = dfdy(in.world);
        float2 ux = dfdx(uv);
        float2 uy = dfdy(uv);
        float3 a_1 = cross(dy, n);
        float3 b_1 = cross(n, dx);
        float3 t = (a_1 * ux.x) + (b_1 * uy.x);
        float3 s = (a_1 * ux.y) + (b_1 * uy.y);
        float k = fast::max(dot(t, t), dot(s, s));
        if (k > 0.0)
        {
            float3 m = (bumps.sample(bumpsSmplr, uv).xyz * 2.0) - float3(1.0);
            float3 _1660 = m;
            float2 _1662 = _1660.xy * _1328.paint.z;
            m.x = _1662.x;
            m.y = _1662.y;
            n = fast::normalize(((((t * m.x) - (s * m.y)) * rsqrt(k)) * ((dot(cross(dx, dy), n) < 0.0) ? (-1.0) : 1.0)) + (n * fast::max(m.z, 0.0500000007450580596923828125)));
        }
    }
    float rough = in.made.x;
    float metal = in.made.y;
    if ((has & 2) != 0)
    {
        float4 p = parts.sample(partsSmplr, uv);
        rough *= p.y;
        metal *= p.z;
    }
    float3 made_glow = float3(0.0);
    Surface s_1 = Surface{ base, solid, rough, metal, float3(0.0), n, uv, in.world, scene.eye.xyz };
    Surface param_1 = s_1;
    surface(param_1, scene, _1328);
    s_1 = param_1;
    base = s_1.colour;
    solid = s_1.solid;
    rough = s_1.rough;
    metal = s_1.metal;
    n = fast::normalize(s_1.normal);
    made_glow = s_1.glow;
    float3 bend_x = dfdx(n);
    float3 bend_y = dfdy(n);
    rough = fast::clamp(sqrt(sqrt(powr(fast::max(rough, 0.0500000007450580596923828125), 4.0) + fast::min(dot(bend_x, bend_x) + dot(bend_y, bend_y), 0.180000007152557373046875))), 0.0500000007450580596923828125, 1.0);
    float far = dot(scene.eye.xyz - in.world, scene.back.xyz);
    float param_2 = rough;
    float3 param_3 = mix(float3(0.039999999105930328369140625), base, float3(metal));
    float3 param_4 = n;
    float3 param_5 = v;
    float3 param_6 = scene.sun.xyz;
    float3 param_7;
    float3 _1801 = lit(param_2, param_3, param_4, param_5, param_6, param_7);
    float3 shine = param_7;
    float3 matt = _1801;
    float3 param_8 = in.world;
    float3 param_9 = flat_;
    float param_10 = far;
    float3 sun = scene.sun_tint.xyz * sunlight(param_8, param_9, param_10, scene, shade, shadeSmplr);
    float3 under = matt * sun;
    float3 over = shine * sun;
    float3 param_11 = in.world;
    float3 param_12 = n;
    float3 param_13 = flat_;
    float3 param_14 = v;
    float param_15 = far;
    float param_16 = rough;
    float3 param_17 = mix(float3(0.039999999105930328369140625), base, float3(metal));
    float3 param_18 = under;
    float3 param_19 = over;
    lamps_at(param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, param_19, scene, shade, shadeSmplr, lamps, gl_FragCoord);
    under = param_18;
    over = param_19;
    float3 matt_base = base * (1.0 - metal);
    under *= matt_base;
    float param_20 = far;
    float open = open_here(param_20, scene, gl_FragCoord, corners, cornersSmplr);
    float3 r = reflect(-v, n);
    float3 around;
    float3 mirrored;
    if (scene.above.w > 0.0)
    {
        float3 param_21 = n;
        float param_22 = 5.0;
        around = sky_row(param_21, param_22, sky_soft, sky_softSmplr);
        float3 param_23 = r;
        float param_24 = rough;
        mirrored = sky_mirrored(param_23, param_24, sky_soft, sky_softSmplr, sky_sharp, sky_sharpSmplr);
    }
    else
    {
        around = mix(scene.below.xyz, scene.above.xyz, float3((n.y * 0.5) + 0.5));
        mirrored = mix(scene.below.xyz, scene.above.xyz, float3(smoothstep((-rough) - 0.100000001490116119384765625, rough + 0.100000001490116119384765625, r.y)));
    }
    float nv = fast::max(dot(n, v), 0.001000000047497451305389404296875);
    float4 q = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);
    float w = (fast::min(q.x * q.x, exp2((-9.27999973297119140625) * nv)) * q.x) + q.y;
    float2 ab = (float2(-1.03999996185302734375, 1.03999996185302734375) * w) + q.zw;
    under += ((around * matt_base) * open);
    over += (((mirrored * ((mix(float3(0.039999999105930328369140625), base, float3(metal)) * ab.x) + float3(ab.y * fast::clamp(1.2000000476837158203125 - rough, 0.1500000059604644775390625, 1.0)))) * fast::clamp((powr(nv + open, exp2(((-16.0) * rough) - 1.0)) - 1.0) + open, 0.0, 1.0)) * fast::clamp(1.0 + dot(r, flat_), 0.0, 1.0));
    float3 own_1 = ((base * in.made.z) * 4.0) + made_glow;
    if ((has & 4) != 0)
    {
        own_1 += (powr(glows.sample(glowsSmplr, uv).xyz, float3(2.2000000476837158203125)) * _1328.paint.w);
    }
    bool _2023 = _1328.more.y > 0.0;
    bool _2029;
    if (_2023)
    {
        _2029 = scene.extra.y > 0.0;
    }
    else
    {
        _2029 = _2023;
    }
    if (_2029)
    {
        float deep = fast::max(fars.read(uint2(int2(gl_FragCoord.xy)), 0).x - far, 0.0);
        solid *= (1.0 - exp(((-3.0) * deep) / _1328.more.y));
        over *= fast::clamp(deep * 12.0, 0.0, 1.0);
    }
    float3 light = ((under + own_1) * solid) + over;
    out.dot_ = float4((light * air.w) + ((air.xyz * (1.0 - air.w)) * solid), solid);
    return out;
}