/*
 * AURORA Shader Pack - Made by Uddi
 * Lightweight Fast Approximate Anti-Aliasing (FXAA)
 */

#ifndef AURORA_FXAA_GLSL
#define AURORA_FXAA_GLSL

vec3 applyFXAA(sampler2D tex, vec2 uv, vec2 invRes) {
    vec3 rgbM  = texture2D(tex, uv).rgb;
    #ifndef FXAA_ENABLED
    return rgbM;
    #else
    vec3 rgbNW = texture2D(tex, uv + vec2(-1.0, -1.0) * invRes).rgb;
    vec3 rgbNE = texture2D(tex, uv + vec2( 1.0, -1.0) * invRes).rgb;
    vec3 rgbSW = texture2D(tex, uv + vec2(-1.0,  1.0) * invRes).rgb;
    vec3 rgbSE = texture2D(tex, uv + vec2( 1.0,  1.0) * invRes).rgb;

    vec3 lumaW = vec3(0.299, 0.587, 0.114);
    float lumaM  = dot(rgbM,  lumaW);
    float lumaNW = dot(rgbNW, lumaW);
    float lumaNE = dot(rgbNE, lumaW);
    float lumaSW = dot(rgbSW, lumaW);
    float lumaSE = dot(rgbSE, lumaW);

    float lumaMin = min(lumaM, min(min(lumaNW, lumaNE), min(lumaSW, lumaSE)));
    float lumaMax = max(lumaM, max(max(lumaNW, lumaNE), max(lumaSW, lumaSE)));
    float lumaRange = lumaMax - lumaMin;

    if (lumaRange < max(0.0312, lumaMax * 0.125)) {
        return rgbM;
    }

    vec2 dir;
    dir.x = -((lumaNW + lumaNE) - (lumaSW + lumaSE));
    dir.y =  ((lumaNW + lumaSW) - (lumaNE + lumaSE));

    float dirReduce = max((lumaNW + lumaNE + lumaSW + lumaSE) * 0.03125, 0.0078125);
    float rcpDirMin = 1.0 / (min(abs(dir.x), abs(dir.y)) + dirReduce);
    dir = clamp(dir * rcpDirMin, vec2(-6.0), vec2(6.0)) * invRes;

    vec3 rgbA = 0.5 * (
        texture2D(tex, uv + dir * (1.0 / 3.0 - 0.5)).rgb +
        texture2D(tex, uv + dir * (2.0 / 3.0 - 0.5)).rgb
    );
    vec3 rgbB = rgbA * 0.5 + 0.25 * (
        texture2D(tex, uv + dir * -0.5).rgb +
        texture2D(tex, uv + dir *  0.5).rgb
    );

    float lumaB = dot(rgbB, lumaW);
    return (lumaB < lumaMin || lumaB > lumaMax) ? rgbA : rgbB;
    #endif
}

#endif
