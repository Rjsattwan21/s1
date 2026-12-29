/*
 * AURORA Shader Pack v2.0.0 - Made by Uddi
 * Natural Environmental Lighting (Balanced to eliminate oversaturation)
 */

#ifndef AURORA_LIGHTING_GLSL
#define AURORA_LIGHTING_GLSL

vec3 computeTerrainLighting(
    vec3 albedoLinear,
    vec3 worldNormal,
    vec3 lightWorldDir,
    vec3 sunWorldDir,
    vec2 lightmap,
    float shadowVis,
    float vanillaAO,
    float rainStr,
    float matID
) {
    float sunY = sunWorldDir.y;
    float dayFac = smoothstep(-0.10, 0.22, sunY);
    float twilightFac = smoothstep(-0.14, 0.05, sunY) * (1.0 - smoothstep(0.08, 0.34, sunY));

    // Direct sun / moon irradiance (balanced for neutral non-oversaturated look)
    vec3 sunIrradiance  = getSunColor(sunY, rainStr) * 2.05;
    vec3 moonIrradiance = getMoonColor(-sunY, rainStr) * 0.80;
    vec3 directColor = mix(moonIrradiance, sunIrradiance, smoothstep(-0.04, 0.06, sunY));

    float NdotL = dot(worldNormal, lightWorldDir);
    bool isFoliage = (abs(matID - MAT_FOLIAGE) < 0.04);
    float diffuse = isFoliage ? (max(NdotL, 0.0) * 0.70 + 0.30) : max(NdotL, 0.0);

    float skyMask = smoothstep(0.05, 0.88, lightmap.y);
    vec3 directLight = directColor * diffuse * shadowVis * skyMask;

    // Balanced Atmospheric Hemisphere Ambient (natural sky fill, not cartoon-blue)
    vec3 skyAmbDay   = vec3(0.36, 0.43, 0.53);
    vec3 skyAmbTwil  = vec3(0.38, 0.31, 0.36);
    vec3 skyAmbNight = vec3(0.032, 0.046, 0.082);
    vec3 skyAmbient  = mix(skyAmbNight, skyAmbDay, dayFac);
    skyAmbient       = mix(skyAmbient, skyAmbTwil, twilightFac * 0.65);
    skyAmbient       = mix(skyAmbient, vec3(0.24, 0.26, 0.30) * (dayFac * 0.8 + 0.15), rainStr * 0.80);

    float hemi = worldNormal.y * 0.5 + 0.5;
    vec3 groundBounce = skyAmbient * vec3(0.64, 0.60, 0.55);
    vec3 envAmbient = mix(groundBounce, skyAmbient, hemi) * (0.16 + 0.84 * sqr(lightmap.y));

    vec3 caveAmbient = vec3(0.022, 0.026, 0.034);

    // Warm Natural Torch / Blocklight (controlled warmth, not neon-orange)
    float bl = saturate(lightmap.x);
    float blockCurve = sqr(bl) * 0.65 + safePow(bl, 4.2) * 1.30;
    vec3 blockColor = mix(vec3(0.95, 0.60, 0.30), vec3(1.12, 0.88, 0.64), bl);
    vec3 blockLight = blockColor * blockCurve * 1.15 * float(EMISSIVE_BOOST);

    float ao = mix(0.38, 1.0, vanillaAO);

    vec3 totalLight = directLight + (envAmbient + caveAmbient) * ao + blockLight * (0.68 + 0.32 * ao);
    vec3 lit = albedoLinear * totalLight;

    if (abs(matID - MAT_EMISSIVE) < 0.05) {
        lit += albedoLinear * (1.25 * float(EMISSIVE_BOOST));
    }

    return lit;
}

#endif
