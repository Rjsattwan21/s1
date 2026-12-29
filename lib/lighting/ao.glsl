/*
 * AURORA - Made by Uddi
 * Noise-free ambient occlusion: opposite depth pairs compared in 1/z.
 * Flat surfaces give exactly zero, so no halos and no grain.
 */
#ifndef AURORA_AO_GLSL
#define AURORA_AO_GLSL

float computeLightweightAO(
    vec2 uv, float centerDepth, vec3 viewPos, vec3 viewNormal, float dither,
    sampler2D depthSampler, mat4 proj, mat4 projInv
) {
#if AO_QUALITY == 0
    return 1.0;
#else
    float z = -viewPos.z;
    if (z > 62.0 || centerDepth >= 0.9999) return 1.0;
    #if AO_QUALITY == 1
        const int PAIRS = 2;
    #elif AO_QUALITY == 2
        const int PAIRS = 3;
    #else
        const int PAIRS = 4;
    #endif
    float r = clamp(0.35 * proj[1][1] / z, 0.002, 0.06);
    vec2 aspect = vec2(proj[0][0] / proj[1][1], 1.0);
    float occ = 0.0;
    for (int i = 0; i < PAIRS; i++) {
        float a = (float(i) + 0.35) * PI / float(PAIRS);
        vec2 o = vec2(cos(a), sin(a)) * r * aspect * (mod(float(i), 2.0) < 0.5 ? 1.0 : 0.55);
        float z1 = -screenToView(vec3(uv + o, texture2D(depthSampler, uv + o).r), projInv).z;
        float z2 = -screenToView(vec3(uv - o, texture2D(depthSampler, uv - o).r), projInv).z;
        float plane = 2.0 / (1.0 / max(z1, 0.05) + 1.0 / max(z2, 0.05));
        float valid = step(abs(z - z1), 1.5) * step(abs(z - z2), 1.5);
        occ += saturate((z - plane) * 3.0 - 0.02) * valid;
    }
    return 1.0 - 0.45 * occ / float(PAIRS) * (1.0 - smoothstep(32.0, 62.0, z));
#endif
}
#endif
