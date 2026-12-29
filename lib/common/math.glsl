/*
 * AURORA Shader Pack - Made by Uddi
 * Fast, NaN-safe math utilities for AMD GCN / Radeon Vega 3
 */

#ifndef AURORA_MATH_GLSL
#define AURORA_MATH_GLSL

const float PI      = 3.14159265;
const float TWO_PI  = 6.28318530;
const float INV_PI  = 0.31830988;

float saturate(float x) { return clamp(x, 0.0, 1.0); }
vec2  saturate(vec2  x) { return clamp(x, 0.0, 1.0); }
vec3  saturate(vec3  x) { return clamp(x, 0.0, 1.0); }
vec4  saturate(vec4  x) { return clamp(x, 0.0, 1.0); }

float sqr(float x) { return x * x; }
vec3  sqr(vec3  x) { return x * x; }

// NaN-safe power for AMD drivers
float safePow(float base, float expVal) {
    return pow(max(base, 0.00001), expVal);
}

vec3 safePow3(vec3 base, vec3 expVal) {
    return pow(max(base, vec3(0.00001)), expVal);
}

vec3 safeNormalize(vec3 v) {
    float lenSq = dot(v, v);
    return (lenSq > 1e-8) ? (v * inversesqrt(lenSq)) : vec3(0.0, 1.0, 0.0);
}

float getLuminance(vec3 col) {
    return dot(col, vec3(0.2126, 0.7152, 0.0722));
}

// Fast gamma conversions (sRGB approx)
vec3 toLinear(vec3 srgb) {
    return safePow3(srgb, vec3(2.2));
}

vec3 toSRGB(vec3 lin) {
    return safePow3(lin, vec3(1.0 / 2.2));
}

// Interleaved Gradient Noise (Jorge Jimenez, ultra-fast, no texture fetch!)
float interleavedGradientNoise(vec2 pixelPos) {
    vec3 magic = vec3(0.06711056, 0.00583715, 52.9829189);
    return fract(magic.z * fract(dot(pixelPos, magic.xy)));
}

// Encode/decode view-space normals to 8-bit RGB cleanly
vec3 encodeNormal(vec3 n) {
    return saturate(safeNormalize(n) * 0.5 + 0.5);
}

vec3 decodeNormal(vec3 enc) {
    return safeNormalize(enc * 2.0 - 1.0);
}

#endif
