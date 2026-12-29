/*
 * AURORA Shader Pack - Made by Uddi
 * Texture-free ALU procedural noise (saves DDR4 bandwidth on Vega 3)
 */

#ifndef AURORA_NOISE_GLSL
#define AURORA_NOISE_GLSL

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

vec2 hash22(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.xx + p3.yz) * p3.zy);
}

uniform sampler2D noisetex;

float valueNoise2D(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return texture2D(noisetex, (i + f + 0.5) / 256.0).r;
}

// 2-octave FBM (ultra-cheap for Performance mode)
float fbm2(vec2 p) {
    float v = 0.0;
    float a = 0.55;
    mat2 rot = mat2(0.80, 0.60, -0.60, 0.80);
    v += a * valueNoise2D(p);
    p = rot * p * 2.03 + vec2(17.1, 31.7);
    a *= 0.5;
    v += a * valueNoise2D(p);
    return v;
}

// 3-octave FBM (Balanced / Cinematic)
float fbm3(vec2 p) {
    float v = 0.0;
    float a = 0.52;
    mat2 rot = mat2(0.80, 0.60, -0.60, 0.80);
    for (int i = 0; i < 3; i++) {
        v += a * valueNoise2D(p);
        p = rot * p * 2.02 + vec2(19.3, 47.1);
        a *= 0.48;
    }
    return v;
}

#endif
