#pragma clang diagnostic ignored "-Wmissing-prototypes"
#include <metal_stdlib>
#include <simd/simd.h>
using namespace metal;
struct Mine
{
    char _m0_pad[32];
    float4 mine;
    float seconds;
};
struct shader_out
{
    float4 dot_ [[color(0)]];
};
struct shader_in
{
    float2 at_ [[user(locn0)]];
    float4 tint_ [[user(locn1)]];
};
static inline __attribute__((always_inline))
float4 picture(thread float2& at, thread const float4& tint, constant Mine& _25, texture2d<float> sheet, sampler sheetSmplr)
{
    at.y += ((sin((at.x * 9.0) + (_25.seconds * 5.0)) * _25.mine.x) * at.x);
    bool _51 = at.y < 0.0;
    bool _59;
    if (!_51)
    {
        _59 = at.y > 1.0;
    }
    else
    {
        _59 = _51;
    }
    if (_59)
    {
        return float4(0.0);
    }
    float4 c = sheet.sample(sheetSmplr, at) * tint;
    float4 _87 = c;
    float3 _89 = _87.xyz * (0.85000002384185791015625 + (0.25 * cos((at.x * 9.0) + (_25.seconds * 5.0))));
    c.x = _89.x;
    c.y = _89.y;
    c.z = _89.z;
    return c;
}
fragment shader_out shader(shader_in in [[stage_in]], constant Mine& _25 [[buffer(30)]], texture2d<float> sheet [[texture(0)]], sampler sheetSmplr [[sampler(0)]])
{
    shader_out out = {};
    float2 param = in.at_;
    float4 param_1 = in.tint_;
    float4 _110 = picture(param, param_1, _25, sheet, sheetSmplr);
    out.dot_ = _110;
    return out;
}