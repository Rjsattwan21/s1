/*
 * AURORA - Made by Uddi
 * Soft shadows: fixed (noise-free) filter with penumbra detection.
 * 5 probe taps everywhere; extra taps only on shadow edges.
 */
#ifndef AURORA_SHADOWS_GLSL
#define AURORA_SHADOWS_GLSL

float computeSoftShadow(
    vec3 playerPos, vec3 worldNormal, float NdotL, float sunElevation, float dither,
    mat4 shadowMV, mat4 shadowProj, sampler2DShadow shadowTex
) {
#if SHADOW_QUALITY == 0
    return 1.0;
#else
    float dist = length(playerPos);
    if (dist > shadowDistance) return 1.0;

    float slopeBias = (1.0 - saturate(NdotL)) * 0.075 + 0.028;
    vec3 biasedPos = playerPos + worldNormal * (slopeBias * (1.0 + dist * 0.011));
    vec4 sClip = shadowProj * (shadowMV * vec4(biasedPos, 1.0));
    vec3 sCoord = sClip.xyz / max(abs(sClip.w), 1e-5);
    float preDistortLen = length(sCoord.xy);
    sCoord.xy = distortShadowCoord(sCoord.xy);
    sCoord.z *= 0.25; // must match the shadow pass
    sCoord = sCoord * 0.5 + 0.5;
    if (sCoord.x <= 0.002 || sCoord.x >= 0.998 || sCoord.y <= 0.002 || sCoord.y >= 0.998 || sCoord.z >= 1.0) return 1.0;

    float refZ = sCoord.z - (0.00012 + 0.00010 * preDistortLen);
    float softScale = mix(1.35, 1.0, smoothstep(0.05, 0.55, abs(sunElevation)));
    float r = 2.4 * float(SHADOW_SOFTNESS) * softScale / float(shadowMapResolution);

    float probe = shadow2D(shadowTex, vec3(sCoord.xy, refZ)).r
                + shadow2D(shadowTex, vec3(sCoord.xy + vec2( r,  r * 0.4), refZ)).r
                + shadow2D(shadowTex, vec3(sCoord.xy + vec2(-r, -r * 0.4), refZ)).r
                + shadow2D(shadowTex, vec3(sCoord.xy + vec2(-r * 0.4,  r), refZ)).r
                + shadow2D(shadowTex, vec3(sCoord.xy + vec2( r * 0.4, -r), refZ)).r;
    float shadow = probe * 0.2;

    if (probe > 0.02 && probe < 4.98) { // penumbra only
        #if SHADOW_QUALITY == 1
            const int TAPS = 4;
        #elif SHADOW_QUALITY == 2
            const int TAPS = 8;
        #else
            const int TAPS = 12;
        #endif
        float extra = 0.0;
        for (int i = 0; i < TAPS; i++) {
            float a = float(i) * 2.39996 + 0.7;
            float rr = r * sqrt((float(i) + 0.5) / float(TAPS)) * 0.95;
            extra += shadow2D(shadowTex, vec3(sCoord.xy + vec2(cos(a), sin(a)) * rr, refZ)).r;
        }
        shadow = (probe + extra) / float(5 + TAPS);
    }
    return mix(shadow, 1.0, smoothstep(shadowDistance * 0.78, shadowDistance, dist));
#endif
}
#endif
