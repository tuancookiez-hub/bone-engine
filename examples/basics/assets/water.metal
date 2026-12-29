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
    float4 body;
    float4 face;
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
    float4x4 before_see;
    float4 last;
    float4 dusty;
};
struct Lamp_1
{
    float4 place;
    float4 tint;
    float4 way;
    float4 cone;
    float4 body;
    float4 face;
};
struct Lamps
{
    float4x4 see[16];
    Lamp_1 _all[1024];
    uint cells[3456];
    uint near[32768];
    float4 grid[3];
    float4 mists[24];
    float4 probes[12288];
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
    float _126;
    if ((abs(d.x) + abs(d.z)) < 9.9999997473787516355514526367188e-06)
    {
        _126 = 9.9999997473787516355514526367188e-06;
    }
    else
    {
        _126 = d.x;
    }
    return float2((precise::atan2(d.z, _126) / 6.283185482025146484375) + 0.5, acos(fast::clamp(d.y, -1.0, 1.0)) / 3.1415927410125732421875);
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
        float _305;
        if (abs(rise) > 0.001000000047497451305389404296875)
        {
            _305 = (1.0 - exp(-rise)) / rise;
        }
        else
        {
            _305 = 1.0;
        }
        thick *= (exp(-low) * _305);
    }
    float3 d = way / float3(fast::max(far, 9.9999997473787516355514526367188e-05));
    float3 _331;
    if (scene.above.w > 0.0)
    {
        float3 param = fast::normalize(float3(d.x, fast::max(d.y, 0.0) + 0.02999999932944774627685546875, d.z));
        float param_1 = 1.0;
        _331 = sky_row(param, param_1, sky_soft, sky_softSmplr);
    }
    else
    {
        _331 = scene.fog.xyz;
    }
    float3 colour = _331;
    return float4(colour, exp(-fast::min(thick, 60.0)));
}
static inline __attribute__((always_inline))
void surface(thread Surface& s, constant Scene& scene, constant Paint& _2125)
{
    float2 p = s.place.xz * _2125.more.w;
    float2 slope = float2(cos((p.x * 2.0) + (scene.haze.z * 1.7000000476837158203125)) + cos(((p.x * 1.10000002384185791015625) + (p.y * 1.89999997615814208984375)) + (scene.haze.z * 2.2999999523162841796875)), cos((p.y * 2.2999999523162841796875) - (scene.haze.z * 1.2999999523162841796875)) + cos(((p.x * 1.7000000476837158203125) - (p.y * 1.2000000476837158203125)) + scene.haze.z));
    s.normal = fast::normalize(s.normal + (float3(slope.x, 0.0, slope.y) * _2125.more.z));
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
    float _545;
    float _554;
    float _566;
    float _574;
    float _588;
    float _596;
    float _606;
    float _614;
    for (int y = 0; y < 3; y++)
    {
        for (int x = 0; x < 3; x++)
        {
            if (x == 0)
            {
                _545 = o0.x;
            }
            else
            {
                if (x == 1)
                {
                    _554 = o1.x;
                }
                else
                {
                    _554 = o2.x;
                }
                _545 = _554;
            }
            if (y == 0)
            {
                _566 = o0.y;
            }
            else
            {
                if (y == 1)
                {
                    _574 = o1.y;
                }
                else
                {
                    _574 = o2.y;
                }
                _566 = _574;
            }
            float2 o = float2(_545, _566);
            if (x == 0)
            {
                _588 = w0.x;
            }
            else
            {
                if (x == 1)
                {
                    _596 = 7.0;
                }
                else
                {
                    _596 = w2.x;
                }
                _588 = _596;
            }
            if (y == 0)
            {
                _606 = w0.y;
            }
            else
            {
                if (y == 1)
                {
                    _614 = 7.0;
                }
                else
                {
                    _614 = w2.y;
                }
                _606 = _614;
            }
            float w = _588 * _606;
            float3 _647 = float3((from + fast::clamp(base + o, float2(1.0), float2(wide - 1.0))) / scene.shade.xy, far);
            sum += (w * shade.sample_compare(shadeSmplr, _647.xy, _647.z, level(0.0)));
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
    float _809;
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
        float _793 = sun_step(param, param_1, param_2, param_3, param_4, scene, shade, shadeSmplr);
        float rim = param_4;
        float here = _793;
        float mixed = fast::clamp((rim - 0.02999999932944774627685546875) * 8.0, 0.0, 1.0);
        if (mixed < 1.0)
        {
            if ((i + 1) < steps)
            {
                int param_5 = i + 1;
                float3 param_6 = world;
                float3 param_7 = n;
                float param_8 = slope;
                float _823 = sun_step(param_5, param_6, param_7, param_8, param_9, scene, shade, shadeSmplr);
                float r = param_9;
                _809 = _823;
            }
            else
            {
                _809 = 1.0;
            }
            here = mix(_809, here, mixed);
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
        bool _870 = a.x >= a.y;
        bool _878;
        if (_870)
        {
            _878 = a.x >= a.z;
        }
        else
        {
            _878 = _870;
        }
        int _879;
        if (_878)
        {
            _879 = (d.x > 0.0) ? 0 : 1;
        }
        else
        {
            int _892;
            if (a.y >= a.z)
            {
                _892 = (d.y > 0.0) ? 2 : 3;
            }
            else
            {
                _892 = (d.z > 0.0) ? 4 : 5;
            }
            _879 = _892;
        }
        tile += _879;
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
void lamps_at(thread const float3& world, thread const float3& n, thread const float3& flat_, thread const float3& v, thread const float& far, thread const float& rough, thread const float3& f0, thread float3& under, thread float3& over, constant Scene& scene, depth2d<float> shade, sampler shadeSmplr, const device Lamps& lamps, thread float4& gl_FragCoord, texture2d<float> faces, sampler facesSmplr)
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
    float3 param_12;
    for (uint i = first; i < (first + count); i++)
    {
        l.place = lamps._all[lamps.near[i]].place;
        l.tint = lamps._all[lamps.near[i]].tint;
        l.way = lamps._all[lamps.near[i]].way;
        l.cone = lamps._all[lamps.near[i]].cone;
        l.body = lamps._all[lamps.near[i]].body;
        l.face = lamps._all[lamps.near[i]].face;
        float3 way = l.place.xyz - world;
        float d2 = dot(way, way);
        float d = sqrt(d2);
        float left = fast::clamp(1.0 - powr(d / l.place.w, 4.0), 0.0, 1.0);
        if (left <= 0.0)
        {
            continue;
        }
        float3 to = way;
        way /= float3(fast::max(d, 9.9999997473787516355514526367188e-05));
        float power = (left * left) / fast::max(d2, 0.00999999977648258209228515625);
        float3 tone = l.tint.xyz;
        bool _1133 = l.body.w > 0.0;
        bool _1143;
        if (!_1133)
        {
            _1143 = any(l.body.xyz != float3(0.0));
        }
        else
        {
            _1143 = _1133;
        }
        if (_1143)
        {
            float3 h = l.body.xyz;
            float hh = dot(h, h);
            if (hh > 0.0)
            {
                float3 c = to - (h * fast::clamp(dot(to, h) / hh, -1.0, 1.0));
                float near = fast::max(length(c), 9.9999997473787516355514526367188e-05);
                float long_ = sqrt(hh);
                power *= (((near / (near + long_)) * fast::max(d2, 0.00999999977648258209228515625)) / fast::max(near * near, 0.00999999977648258209228515625));
                way = c / float3(near);
                float3 r = reflect(-v, n);
                float rh = dot(r, h);
                float under_ = hh - (rh * rh);
                if (under_ > 9.9999997473787516355514526367188e-05)
                {
                    to -= (h * fast::clamp((dot(to, h) - (dot(r, to) * rh)) / under_, -1.0, 1.0));
                }
            }
            float3 r_1 = reflect(-v, n);
            float3 side = (r_1 * dot(r_1, to)) - to;
            to += (side * fast::clamp(l.body.w / fast::max(length(side), 9.9999997473787516355514526367188e-05), 0.0, 1.0));
        }
        if (l.way.w > 0.0)
        {
            float c_1 = fast::clamp((dot(-way, l.way.xyz) * l.cone.x) + l.cone.y, 0.0, 1.0);
            power *= (c_1 * c_1);
        }
        if ((power * fast::max(l.tint.x, fast::max(l.tint.y, l.tint.z))) < 0.00019999999494757503271102905273438)
        {
            continue;
        }
        if (l.face.x > 0.0)
        {
            float3 b = -l.way.xyz;
            float3 x = fast::normalize(cross(select(float3(0.0, 1.0, 0.0), float3(0.0, 0.0, -1.0), bool3(abs(b.y) > 0.99989998340606689453125)), b));
            float3 y = cross(b, x);
            float ahead = dot(-way, l.way.xyz);
            if (ahead <= 0.0)
            {
                continue;
            }
            float2 uv = ((float2(dot(-way, x), dot(-way, y)) / float2(ahead * l.face.y)) * float2(0.5, -0.5)) + float2(0.5);
            bool _1357 = any(uv < float2(0.0));
            bool _1364;
            if (!_1357)
            {
                _1364 = any(uv > float2(1.0));
            }
            else
            {
                _1364 = _1357;
            }
            if (_1364)
            {
                continue;
            }
            float2 size = float2(int2(faces.get_width(), faces.get_height()));
            float count_1 = fast::max(floor((size.x / size.y) + 0.5), 1.0);
            uv.x = ((l.face.x - 1.0) + fast::clamp(uv.x, 0.0040000001899898052215576171875, 0.995999991893768310546875)) / count_1;
            float4 f = faces.sample(facesSmplr, uv, level(0.0));
            tone *= (f.xyz * f.xyz);
        }
        float param_1 = rough;
        float3 param_2 = f0;
        float3 param_3 = n;
        float3 param_4 = v;
        float3 param_5 = way;
        float3 _1420 = lit(param_1, param_2, param_3, param_4, param_5, param_6);
        float3 shine = param_6;
        float3 matt = _1420;
        bool _1424 = l.body.w > 0.0;
        bool _1433;
        if (!_1424)
        {
            _1433 = any(l.body.xyz != float3(0.0));
        }
        else
        {
            _1433 = _1424;
        }
        if (_1433)
        {
            float wide = fast::clamp((rough * rough) + ((l.body.w + (length(l.body.xyz) * 0.20000000298023223876953125)) / (2.0 * fast::max(d, 0.00999999977648258209228515625))), 0.0, 1.0);
            float param_7 = rough;
            float3 param_8 = f0;
            float3 param_9 = n;
            float3 param_10 = v;
            float3 param_11 = fast::normalize(to);
            float3 _1466 = lit(param_7, param_8, param_9, param_10, param_11, param_12);
            shine = param_12;
            float k = (rough * rough) / fast::max(wide, 9.9999997473787516355514526367188e-05);
            shine *= (k * k);
        }
        if (all(matt == float3(0.0)) && all(shine == float3(0.0)))
        {
            continue;
        }
        if (l.tint.w >= 0.0)
        {
            Lamp param_13 = l;
            float3 param_14 = world;
            float3 param_15 = flat_;
            float3 param_16 = way;
            float param_17 = d;
            power *= lamp_shade(param_13, param_14, param_15, param_16, param_17, scene, shade, shadeSmplr, lamps);
        }
        under += ((matt * tone) * power);
        over += ((shine * tone) * power);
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
    float _1790;
    float _1803;
    for (int i = 0; i < 4; i++)
    {
        int2 c = int2(i & 1, i >> 1);
        float2 s = corners.read(uint2(clamp(low + c, int2(0), end)), 0).xy;
        if (c.x == 0)
        {
            _1790 = 1.0 - f.x;
        }
        else
        {
            _1790 = f.x;
        }
        if (c.y == 0)
        {
            _1803 = 1.0 - f.y;
        }
        else
        {
            _1803 = f.y;
        }
        float w = ((_1790 * _1803) / (0.0199999995529651641845703125 + (abs(s.y - far) / fast::max(far - scene.below.w, 0.100000001490116119384765625)))) + 9.9999997473787516355514526367188e-05;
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
static inline __attribute__((always_inline))
float4 bounced(thread const float3& world, thread const float3& n, const device Lamps& lamps)
{
    if (((device float*)&lamps.grid[0])[3u] <= 0.0)
    {
        return float4(0.0, 0.0, 0.0, -1.0);
    }
    float3 size = lamps.grid[2].xyz;
    float3 p = ((world + ((n * lamps.grid[1].xyz) * 0.3499999940395355224609375)) - lamps.grid[0].xyz) / lamps.grid[1].xyz;
    bool _1556 = any(p < float3(-0.5));
    bool _1566;
    if (!_1556)
    {
        _1566 = any(p > (size - float3(0.5)));
    }
    else
    {
        _1566 = _1556;
    }
    if (_1566)
    {
        return float4(0.0, 0.0, 0.0, -1.0);
    }
    float3 base = fast::clamp(floor(p), float3(0.0), fast::max(size - float3(2.0), float3(0.0)));
    float3 f = fast::clamp(p - base, float3(0.0), float3(1.0));
    float3 much = n * n;
    float4 sum = float4(0.0);
    float _all = 0.0;
    for (int i = 0; i < 8; i++)
    {
        float3 c = float3(float(i & 1), float((i >> 1) & 1), float(i >> 2));
        float3 at = fast::min(base + c, size - float3(1.0));
        int k = int((((at.y * size.z) + at.z) * size.x) + at.x) * 6;
        float4 x = lamps.probes[k + ((n.x > 0.0) ? 0 : 1)];
        float4 y = lamps.probes[k + ((n.y > 0.0) ? 2 : 3)];
        float4 z = lamps.probes[k + ((n.z > 0.0) ? 4 : 5)];
        if (x.w < 0.0)
        {
            continue;
        }
        float3 w3 = mix(float3(1.0) - f, f, c);
        float w = ((w3.x * w3.y) * w3.z) + 9.9999997473787516355514526367188e-05;
        sum += ((((x * much.x) + (y * much.y)) + (z * much.z)) * w);
        _all += w;
    }
    float4 _1712;
    if (_all > 0.0)
    {
        _1712 = (sum / float4(_all)) * float4(float3(((device float*)&lamps.grid[0])[3u]), 1.0);
    }
    else
    {
        _1712 = float4(0.0, 0.0, 0.0, -1.0);
    }
    return _1712;
}
static inline __attribute__((always_inline))
float4 near_mirrored(thread const float3& from, thread const float3& n, thread const float3& r, thread const float& rough, thread const float& far, constant Scene& scene, thread float4& gl_FragCoord, texture2d<float> fars, sampler farsSmplr, texture2d<float> before, sampler beforeSmplr)
{
    float much = scene.last.x * fast::clamp(1.5 - (rough * 3.0), 0.0, 1.0);
    if (much <= 0.0)
    {
        return float4(0.0);
    }
    float turn = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));
    float long_ = fast::max(far, 1.0) * 0.0199999995529651641845703125;
    float t = long_ * (0.5 + turn);
    float was = 0.0;
    float3 start = from + ((n * far) * 0.0040000001899898052215576171875);
    for (int i = 0; i < 32; i++)
    {
        float3 p = start + (r * t);
        float4 s = scene.see * float4(p, 1.0);
        bool _1914 = s.w <= 0.0;
        bool _1924;
        if (!_1914)
        {
            _1924 = abs(s.x) > s.w;
        }
        else
        {
            _1924 = _1914;
        }
        bool _1934;
        if (!_1924)
        {
            _1934 = abs(s.y) > s.w;
        }
        else
        {
            _1934 = _1924;
        }
        if (_1934)
        {
            return float4(0.0);
        }
        float deep = dot(scene.eye.xyz - p, scene.back.xyz);
        float there = fars.sample(farsSmplr, (((s.xy / float2(s.w)) * 0.5) + float2(0.5)), level(0.0)).x;
        if (deep > there)
        {
            float a = was;
            float b = t;
            for (int k = 0; k < 5; k++)
            {
                float m = (a + b) * 0.5;
                p = start + (r * m);
                s = scene.see * float4(p, 1.0);
                deep = dot(scene.eye.xyz - p, scene.back.xyz);
                there = fars.sample(farsSmplr, (((s.xy / float2(s.w)) * 0.5) + float2(0.5)), level(0.0)).x;
                if (deep > there)
                {
                    b = m;
                }
                else
                {
                    a = m;
                }
            }
            if (abs(deep - there) > ((0.0500000007450580596923828125 * deep) + 0.0199999995529651641845703125))
            {
                was = t;
                t += long_;
                long_ *= 1.17999994754791259765625;
                continue;
            }
            float4 q = scene.before_see * float4(p, 1.0);
            if (q.w <= 0.0)
            {
                return float4(0.0);
            }
            float2 uv = ((q.xy / float2(q.w)) * 0.5) + float2(0.5);
            float2 rim = smoothstep(float2(0.0), float2(0.119999997317790985107421875), uv) * smoothstep(float2(0.0), float2(0.119999997317790985107421875), float2(1.0) - uv);
            return float4(fast::min(before.sample(beforeSmplr, uv, level(0.0)).xyz, float3(40.0)), ((much * rim.x) * rim.y) * (1.0 - (float(i) / 32.0)));
        }
        was = t;
        t += long_;
        long_ *= 1.17999994754791259765625;
    }
    return float4(0.0);
}
fragment shader_out shader(shader_in in [[stage_in]], constant Paint& _2125 [[buffer(30)]], constant Scene& scene [[buffer(4)]], const device Lamps& lamps [[buffer(6)]], texture2d<float> sheet [[texture(0)]], texture2d<float> bumps [[texture(1)]], texture2d<float> parts [[texture(2)]], texture2d<float> glows [[texture(3)]], depth2d<float> shade [[texture(5)]], texture2d<float> sky_sharp [[texture(7)]], texture2d<float> sky_soft [[texture(8)]], texture2d<float> corners [[texture(9)]], texture2d<float> fars [[texture(10)]], texture2d<float> before [[texture(13)]], texture2d<float> faces [[texture(14)]], sampler sheetSmplr [[sampler(0)]], sampler bumpsSmplr [[sampler(1)]], sampler partsSmplr [[sampler(2)]], sampler glowsSmplr [[sampler(3)]], sampler shadeSmplr [[sampler(5)]], sampler sky_sharpSmplr [[sampler(7)]], sampler sky_softSmplr [[sampler(8)]], sampler cornersSmplr [[sampler(9)]], sampler farsSmplr [[sampler(10)]], sampler beforeSmplr [[sampler(13)]], sampler facesSmplr [[sampler(14)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])
{
    shader_out out = {};
    float2 uv = in.at * _2125.more.x;
    int has = int(_2125.paint.y);
    if ((has & 512) != 0)
    {
        float3 n0 = fast::normalize(in.normal);
        float3 v0 = fast::normalize(scene.eye.xyz - in.world);
        float3 dx = dfdx(in.world);
        float3 dy = dfdy(in.world);
        if (!gl_FrontFacing)
        {
            n0 = -n0;
        }
        float2 ux = dfdx(uv);
        float2 uy = dfdy(uv);
        float3 a = cross(dy, n0);
        float3 b = cross(n0, dx);
        float det = dot(a, dx);
        if (abs(det) > 0.0)
        {
            float2 go = (((-float2(dot((a * ux.x) + (b * uy.x), v0), dot((a * ux.y) + (b * uy.y), v0))) / float2(det)) * _2125.more.z) / float2(fast::max(dot(n0, v0), 0.1500000059604644775390625));
            float steps = mix(28.0, 10.0, fast::clamp(dot(n0, v0), 0.0, 1.0));
            float deep = 0.0;
            float was = 0.0;
            float2 at0 = uv;
            for (int i = 0; i < 28; i++)
            {
                float there = 1.0 - parts.sample(partsSmplr, uv, gradient2d(ux, uy)).x;
                if (deep >= there)
                {
                    float k = (there - deep) / fast::min((there - deep) - was, -9.9999997473787516355514526367188e-05);
                    uv = mix(uv, uv - (go / float2(steps)), float2(fast::clamp(k, 0.0, 1.0)));
                    break;
                }
                was = there - deep;
                deep += (1.0 / steps);
                uv = at0 + (go * deep);
            }
        }
    }
    float4 cover = sheet.sample(sheetSmplr, uv) * in.colour;
    float3 base = powr(cover.xyz / float3(fast::max(cover.w, 0.0040000001899898052215576171875)), float3(2.2000000476837158203125));
    float _2423;
    if ((has & 16) != 0)
    {
        _2423 = cover.w;
    }
    else
    {
        _2423 = 1.0;
    }
    float solid = _2423;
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
                float3 a_1 = (base * 2.4300000667572021484375) - float3(2.5099999904632568359375);
                float3 b_1 = (base * 0.589999973773956298828125) - float3(0.02999999932944774627685546875);
                float3 c = base * 0.14000000059604644775390625;
                own = ((-b_1) - sqrt((b_1 * b_1) - ((a_1 * 4.0) * c))) / (a_1 * 2.0);
            }
        }
        own /= float3(abs(scene.haze.w));
        bool _2515 = (has & 16) == 0;
        bool _2521;
        if (_2515)
        {
            _2521 = in.made.z == 0.0;
        }
        else
        {
            _2521 = _2515;
        }
        out.dot_ = float4(((own * air.w) + (air.xyz * (1.0 - air.w))) * solid, _2521 ? 0.0 : solid);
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
        float3 dx_1 = dfdx(in.world);
        float3 dy_1 = dfdy(in.world);
        float2 ux_1 = dfdx(uv);
        float2 uy_1 = dfdy(uv);
        float3 a_2 = cross(dy_1, n);
        float3 b_2 = cross(n, dx_1);
        float3 t = (a_2 * ux_1.x) + (b_2 * uy_1.x);
        float3 s = (a_2 * ux_1.y) + (b_2 * uy_1.y);
        float k_1 = fast::max(dot(t, t), dot(s, s));
        if (k_1 > 0.0)
        {
            float3 m = (bumps.sample(bumpsSmplr, uv).xyz * 2.0) - float3(1.0);
            float3 _2615 = m;
            float2 _2617 = _2615.xy * _2125.paint.z;
            m.x = _2617.x;
            m.y = _2617.y;
            n = fast::normalize(((((t * m.x) - (s * m.y)) * rsqrt(k_1)) * ((dot(cross(dx_1, dy_1), n) < 0.0) ? (-1.0) : 1.0)) + (n * fast::max(m.z, 0.0500000007450580596923828125)));
        }
    }
    float rough = in.made.x;
    float metal = in.made.y;
    float3 along = float3(0.0);
    if ((has & 256) != 0)
    {
        float3 dx_2 = dfdx(in.world);
        float3 dy_2 = dfdy(in.world);
        along = (cross(dy_2, flat_) * dfdx(uv).x) + (cross(flat_, dx_2) * dfdy(uv).x);
        float3 _2687;
        if (dot(along, along) > 0.0)
        {
            _2687 = fast::normalize(along);
        }
        else
        {
            _2687 = float3(0.0);
        }
        along = _2687;
    }
    if ((has & 2) != 0)
    {
        float4 p = parts.sample(partsSmplr, uv);
        rough *= p.y;
        metal *= p.z;
    }
    float3 made_glow = float3(0.0);
    Surface s_1 = Surface{ base, solid, rough, metal, float3(0.0), n, uv, in.world, scene.eye.xyz };
    Surface param_1 = s_1;
    surface(param_1, scene, _2125);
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
    float3 _2793 = lit(param_2, param_3, param_4, param_5, param_6, param_7);
    float3 shine = param_7;
    float3 matt = _2793;
    float3 param_8 = in.world;
    float3 param_9 = flat_;
    float param_10 = far;
    float arrives = sunlight(param_8, param_9, param_10, scene, shade, shadeSmplr);
    bool _2806 = scene.dusty.z > 0.0;
    bool _2812;
    if (_2806)
    {
        _2812 = scene.extra.y > 0.0;
    }
    else
    {
        _2812 = _2806;
    }
    bool _2815 = _2812 && (arrives > 0.0);
    bool _2823;
    if (_2815)
    {
        _2823 = far < (scene.dusty.z * 60.0);
    }
    else
    {
        _2823 = _2815;
    }
    if (_2823)
    {
        float turn = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));
        for (int i_1 = 0; i_1 < 12; i_1++)
        {
            float3 p_1 = (in.world + ((flat_ * far) * 0.00200000009499490261077880859375)) + (((scene.sun.xyz * scene.dusty.z) * (float(i_1) + turn)) / float3(12.0));
            float4 s_2 = scene.see * float4(p_1, 1.0);
            float deep_1 = dot(scene.eye.xyz - p_1, scene.back.xyz);
            float over_ = deep_1 - fars.sample(farsSmplr, (((s_2.xy / float2(s_2.w)) * 0.5) + float2(0.5)), level(0.0)).x;
            bool _2902 = over_ > (deep_1 * 0.0030000000260770320892333984375);
            bool _2911;
            if (_2902)
            {
                _2911 = over_ < (scene.dusty.z * 0.60000002384185791015625);
            }
            else
            {
                _2911 = _2902;
            }
            if (_2911)
            {
                arrives *= fast::clamp(float(i_1) / 12.0, 0.0, 1.0);
                break;
            }
        }
    }
    float3 bent = n;
    if (((has & 256) != 0) && any(along != float3(0.0)))
    {
        float3 c_1 = cross(along, v);
        bent = fast::normalize(mix(n, fast::normalize(cross(c_1, along)), float3(0.75)));
        float param_11 = rough;
        float3 param_12 = mix(float3(0.039999999105930328369140625), base, float3(metal));
        float3 param_13 = fast::normalize(mix(n, fast::normalize((scene.sun.xyz + v) - (along * dot(scene.sun.xyz + v, along))), float3(0.75)));
        float3 param_14 = v;
        float3 param_15 = scene.sun.xyz;
        float3 param_16;
        float3 _2983 = lit(param_11, param_12, param_13, param_14, param_15, param_16);
        shine = param_16;
        float3 none = _2983;
        shine *= fast::max(dot(n, scene.sun.xyz), 0.0);
    }
    if ((has & 128) != 0)
    {
        float c_2 = dot(n, scene.sun.xyz);
        float3 soft = fast::clamp((float3(c_2) + float3(0.449999988079071044921875, 0.1599999964237213134765625, 0.0900000035762786865234375)) / float3(1.4500000476837158203125, 1.15999996662139892578125, 1.09000003337860107421875), float3(0.0), float3(1.0));
        matt = ((soft * soft) / float3(3.1415927410125732421875)) * 0.959999978542327880859375;
        arrives = fast::max(arrives, 0.0);
    }
    if ((has & 32) != 0)
    {
        float side = smoothstep(0.0199999995529651641845703125, 0.0599999986588954925537109375, dot(n, scene.sun.xyz) * arrives);
        float spot = (smoothstep(0.0, 0.00999999977648258209228515625, (dot(n, fast::normalize(v + scene.sun.xyz)) - 1.0) + ((rough * rough) * 0.0199999995529651641845703125)) * step(rough, 0.60000002384185791015625)) * side;
        matt = float3(mix(0.0, 0.23999999463558197021484375, side));
        shine = float3((spot * 0.25) + ((0.0599999986588954925537109375 * smoothstep(0.660000026226043701171875, 0.699999988079071044921875, 1.0 - fast::max(dot(n, v), 0.0))) * side));
        arrives = 1.0;
    }
    float3 sun = scene.sun_tint.xyz * arrives;
    float3 under = matt * sun;
    float3 over = shine * sun;
    float3 param_17 = in.world;
    float3 param_18 = n;
    float3 param_19 = flat_;
    float3 param_20 = v;
    float param_21 = far;
    float param_22 = rough;
    float3 param_23 = mix(float3(0.039999999105930328369140625), base, float3(metal));
    float3 param_24 = under;
    float3 param_25 = over;
    lamps_at(param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, scene, shade, shadeSmplr, lamps, gl_FragCoord, faces, facesSmplr);
    under = param_24;
    over = param_25;
    float3 matt_base = base * (1.0 - metal);
    under *= matt_base;
    float param_26 = far;
    float open = open_here(param_26, scene, gl_FragCoord, corners, cornersSmplr);
    float3 r = reflect(-v, bent);
    float3 around;
    float3 mirrored;
    if (scene.above.w > 0.0)
    {
        float3 param_27 = n;
        float param_28 = 5.0;
        around = sky_row(param_27, param_28, sky_soft, sky_softSmplr);
        float3 param_29 = r;
        float param_30 = rough;
        mirrored = sky_mirrored(param_29, param_30, sky_soft, sky_softSmplr, sky_sharp, sky_sharpSmplr);
    }
    else
    {
        around = mix(scene.below.xyz, scene.above.xyz, float3((n.y * 0.5) + 0.5));
        mirrored = mix(scene.below.xyz, scene.above.xyz, float3(smoothstep((-rough) - 0.100000001490116119384765625, rough + 0.100000001490116119384765625, r.y)));
    }
    float3 param_31 = in.world;
    float3 param_32 = n;
    float4 back_ = bounced(param_31, param_32, lamps);
    if (back_.w >= 0.0)
    {
        float3 whole = around;
        around = (around * back_.w) + back_.xyz;
        float k_2 = dot(around, float3(0.33329999446868896484375)) / fast::max(dot(whole, float3(0.33329999446868896484375)), 9.9999997473787516355514526367188e-05);
        mirrored *= fast::min(k_2, 1.0);
    }
    float3 param_33 = in.world;
    float3 param_34 = flat_;
    float3 param_35 = r;
    float param_36 = rough;
    float param_37 = far;
    float4 beside = near_mirrored(param_33, param_34, param_35, param_36, param_37, scene, gl_FragCoord, fars, farsSmplr, before, beforeSmplr);
    mirrored = mix(mirrored, beside.xyz, float3(beside.w));
    float nv = fast::max(dot(n, v), 0.001000000047497451305389404296875);
    float4 q = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);
    float w = (fast::min(q.x * q.x, exp2((-9.27999973297119140625) * nv)) * q.x) + q.y;
    float2 ab = (float2(-1.03999996185302734375, 1.03999996185302734375) * w) + q.zw;
    under += ((around * matt_base) * open);
    over += (((mirrored * ((mix(float3(0.039999999105930328369140625), base, float3(metal)) * ab.x) + float3(ab.y * fast::clamp(1.2000000476837158203125 - rough, 0.1500000059604644775390625, 1.0)))) * fast::clamp((powr(nv + open, exp2(((-16.0) * rough) - 1.0)) - 1.0) + open, 0.0, 1.0)) * fast::clamp(1.0 + dot(r, flat_), 0.0, 1.0));
    if ((has & 32) != 0)
    {
        float3 _3338;
        if (scene.above.w > 0.0)
        {
            float3 param_38 = float3(0.0, 1.0, 0.0);
            float param_39 = 5.0;
            _3338 = sky_row(param_38, param_39, sky_soft, sky_softSmplr);
        }
        else
        {
            _3338 = scene.above.xyz;
        }
        under = ((matt * sun) * matt_base) + ((matt_base * _3338) * 0.800000011920928955078125);
        over = shine * sun;
    }
    if ((has & 64) != 0)
    {
        float coat = 0.039999999105930328369140625 + (0.959999978542327880859375 * powr(1.0 - fast::max(dot(flat_, v), 0.0), 5.0));
        float3 r2 = reflect(-v, flat_);
        float param_40 = 0.07999999821186065673828125;
        float3 param_41 = float3(0.039999999105930328369140625);
        float3 param_42 = flat_;
        float3 param_43 = v;
        float3 param_44 = scene.sun.xyz;
        float3 param_45;
        float3 _3388 = lit(param_40, param_41, param_42, param_43, param_44, param_45);
        float3 bright = param_45;
        float3 _3394;
        if (scene.above.w > 0.0)
        {
            float3 param_46 = r2;
            float param_47 = 0.07999999821186065673828125;
            _3394 = sky_mirrored(param_46, param_47, sky_soft, sky_softSmplr, sky_sharp, sky_sharpSmplr);
        }
        else
        {
            _3394 = mix(scene.below.xyz, scene.above.xyz, float3(smoothstep(-0.180000007152557373046875, 0.180000007152557373046875, r2.y)));
        }
        float3 seen = _3394;
        float3 param_48 = in.world;
        float3 param_49 = flat_;
        float3 param_50 = r2;
        float param_51 = 0.07999999821186065673828125;
        float param_52 = far;
        float4 there_1 = near_mirrored(param_48, param_49, param_50, param_51, param_52, scene, gl_FragCoord, fars, farsSmplr, before, beforeSmplr);
        seen = mix(seen, there_1.xyz, float3(there_1.w));
        under *= (1.0 - coat);
        over = ((over * (1.0 - coat)) + ((seen * coat) * open)) + (bright * sun);
    }
    float3 own_1 = ((base * in.made.z) * 4.0) + made_glow;
    if ((has & 4) != 0)
    {
        own_1 += (powr(glows.sample(glowsSmplr, uv).xyz, float3(2.2000000476837158203125)) * _2125.paint.w);
    }
    bool _3477 = _2125.more.y > 0.0;
    bool _3483;
    if (_3477)
    {
        _3483 = scene.extra.y > 0.0;
    }
    else
    {
        _3483 = _3477;
    }
    if (_3483)
    {
        float deep_2 = fast::max(fars.read(uint2(int2(gl_FragCoord.xy)), 0).x - far, 0.0);
        solid *= (1.0 - exp(((-3.0) * deep_2) / _2125.more.y));
        over *= fast::clamp(deep_2 * 12.0, 0.0, 1.0);
    }
    float3 light = ((under + own_1) * solid) + over;
    out.dot_ = float4((light * air.w) + ((air.xyz * (1.0 - air.w)) * solid), solid);
    return out;
}