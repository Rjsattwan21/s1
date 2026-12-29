/*
 * AURORA Shader Pack - Made by Uddi
 * Lightweight Procedural Clouds with Directional Sun Illumination
 * Zero 3D volume textures; pure low-instruction planar FBM projection.
 */

#ifndef AURORA_CLOUDS_GLSL
#define AURORA_CLOUDS_GLSL

vec4 computeProceduralClouds(vec3 worldDir, vec3 sunWorldDir, vec3 skyCol, float timeSec, float rainStr) {
    #if CLOUD_QUALITY == 0
    return vec4(0.0);
    #endif

    if (worldDir.y <= 0.015) return vec4(0.0);

    // Project view ray onto cloud plane (height ~ 240 blocks above eye)
    float planeDist = 1.0 / (worldDir.y + 0.08);
    vec2 cloudPos = worldDir.xz * planeDist * 1.45;
    vec2 wind = vec2(timeSec * 0.012, timeSec * 0.005);

    // Base coverage increases naturally during rain
    float coverage = mix(0.47, 0.26, rainStr);

    #if CLOUD_QUALITY == 1
        float n = fbm2(cloudPos + wind);
        float density = smoothstep(coverage, coverage + 0.30, n);
        float lightSample = fbm2(cloudPos + wind + sunWorldDir.xz * 0.14);
    #elif CLOUD_QUALITY == 2
        float n1 = fbm3(cloudPos + wind);
        float n2 = fbm2(cloudPos * 2.1 - wind * 0.7);
        float n = n1 * 0.72 + n2 * 0.28;
        float density = smoothstep(coverage, coverage + 0.28, n);
        float lightSample = fbm2(cloudPos + wind + sunWorldDir.xz * 0.18);
    #else
        float n1 = fbm3(cloudPos + wind);
        float n2 = fbm3(cloudPos * 2.3 - wind * 0.65);
        float n = n1 * 0.68 + n2 * 0.32;
        float density = smoothstep(coverage, coverage + 0.25, n);
        float lightSample = fbm3(cloudPos + wind + sunWorldDir.xz * 0.20);
    #endif

    // Smooth horizon fade so clouds melt seamlessly into atmospheric haze
    float horizonFade = smoothstep(0.015, 0.24, worldDir.y);
    density *= horizonFade * 0.88;
    if (density < 0.002) return vec4(0.0);

    // Cloud lighting: silver lining + sun-facing rim + ambient sky bottom
    float sunY = sunWorldDir.y;
    float dayFac = smoothstep(-0.12, 0.20, sunY);
    float VoS = max(dot(worldDir, sunWorldDir), 0.0);

    float selfShadow = saturate(1.0 - (lightSample - n) * 2.4);
    float silverLining = safePow(VoS, 6.0) * (1.0 - density * 0.55) * 0.65 * (1.0 - rainStr * 0.85);

    vec3 sunLitCol = getSunColor(sunY, rainStr) * (1.10 + silverLining);
    vec3 ambientCloud = mix(vec3(0.05, 0.07, 0.12), vec3(0.38, 0.46, 0.58), dayFac);
    ambientCloud = mix(ambientCloud, vec3(0.24, 0.27, 0.31) * (dayFac * 0.75 + 0.15), rainStr);

    vec3 cloudColor = mix(ambientCloud, sunLitCol, selfShadow * (0.35 + 0.65 * dayFac));
    // Blend softly into distant horizon sky
    cloudColor = mix(skyCol, cloudColor, smoothstep(0.02, 0.30, worldDir.y));

    return vec4(cloudColor, density);
}

#endif
