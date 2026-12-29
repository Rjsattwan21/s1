/*
 * AURORA - Made by Uddi
 * Caustics from crossing lines of moving noise: 2, 4 or 6 texture fetches.
 */
#ifndef AURORA_CAUSTICS_GLSL
#define AURORA_CAUSTICS_GLSL

float causticRidge(vec2 a, vec2 b) {
    float r = max(1.0 - abs(valueNoise2D(a) - valueNoise2D(b)) * 3.5, 0.0);
    r *= r;
    return r * r;
}

vec3 computeWaterCaustics(
    vec3 worldPos, vec3 worldNormal, vec3 sunWorldDir, float waterDepth,
    float viewDist, float skylight, float t, float rainStr
) {
#if WATER_CAUSTICS == 0
    return vec3(0.0);
#else
    float maxDist = float(CAUSTICS_DISTANCE);
    #if ADAPTIVE_QUALITY == 1
    maxDist *= float(DIST_LOD_SCALE);
    #endif
    vec3 sunDir = safeNormalize(sunWorldDir);
    float k = smoothstep(0.02, 0.28, sunDir.y) * (1.0 - rainStr * 0.8)
            * smoothstep(0.18, 0.78, skylight)
            * smoothstep(0.05, 0.65, waterDepth) * exp(-waterDepth * 0.11)
            * (1.0 - smoothstep(maxDist * 0.58, maxDist, viewDist))
            * saturate(dot(worldNormal, sunDir) * 0.65 + max(worldNormal.y, 0.0) * 0.55);
    if (k <= 0.003) return vec3(0.0);

    vec2 p = worldPos.xz + sunDir.xz / max(sunDir.y, 0.35) * waterDepth * 0.6 + worldPos.y * 0.15;
    #if WATER_CAUSTICS >= 2
    p += vec2(sin(p.y * 0.83 + t * 0.9), sin(p.x * 0.71 - t * 0.8)) * 0.22;
    #endif
    float c = causticRidge(p * 0.93 + vec2(t * 0.41, t * 0.17),
                           p * 1.07 + vec2(-t * 0.29, t * 0.37) + 37.2);
    #if WATER_CAUSTICS >= 2
    vec2 q = mat2(0.8, -0.6, 0.6, 0.8) * p * 1.31;
    c = c * 0.65 + 0.55 * causticRidge(q + vec2(-t * 0.33, t * 0.21) + 71.7,
                                       q * 1.11 + vec2(t * 0.25, -t * 0.39) + 13.9);
    #endif
    #if WATER_CAUSTICS >= 3
    c += 0.25 * causticRidge(p * 2.2 + vec2(t * 0.6, -t * 0.4) + 101.3,
                             p * 2.35 + vec2(-t * 0.5, -t * 0.55) + 157.1);
    #endif
    vec3 tint = sunTransmittance(sunDir.y, 0.55);
    tint /= max(tint.r, 0.001);
    return tint * c * k * 0.8 * float(CAUSTICS_INTENSITY);
#endif
}
#endif
