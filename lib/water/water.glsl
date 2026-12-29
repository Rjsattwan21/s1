/*
 * AURORA - Made by Uddi
 * Water normals, mirror-plane screen-space reflections and water shading.
 * Iris has no second camera pass, so only what is on screen can be mirrored.
 */
#ifndef AURORA_WATER_GLSL
#define AURORA_WATER_GLSL

vec3 computeWaterNormal(vec3 worldPos, float timeSec) {
    vec2 p = worldPos.xz;
    p += vec2(valueNoise2D(p * 0.11 + timeSec * 0.05), valueNoise2D(p * 0.11 + 19.0 - timeSec * 0.04)) * 3.5;
    vec2 d = vec2(0.0);

    // Layer 1: Primary gentle swells
    vec2 p1 = p * 0.82 + vec2(timeSec * 0.52, timeSec * 0.30);
    d.x += cos(p1.x + sin(p1.y * 0.9)) * 0.036;
    d.y += sin(p1.y + cos(p1.x * 0.9)) * 0.036;

    // Layer 2: Cross-ripples
    vec2 p2 = mat2(0.8, -0.6, 0.6, 0.8) * p * 1.50 + vec2(-timeSec * 0.45, timeSec * 0.58);
    d.x += cos(p2.x * 1.2) * 0.022;
    d.y += sin(p2.y * 1.2) * 0.022;

    #if WATER_QUALITY >= 2
    vec2 p3 = p * 3.05 + vec2(timeSec * 0.82, -timeSec * 0.70);
    float nA = valueNoise2D(p3);
    float nB = valueNoise2D(p3 + vec2(0.15, 0.0));
    float nC = valueNoise2D(p3 + vec2(0.0, 0.15));
    d += vec2(nB - nA, nC - nA) * 0.13;
    #endif

    #if WATER_QUALITY == 3
    vec2 p4 = p * 5.6 + vec2(-timeSec * 1.10, timeSec * 0.92);
    d.x += sin(p4.x + p4.y * 0.7) * 0.010;
    d.y += cos(p4.y - p4.x * 0.7) * 0.010;
    #endif

    return safeNormalize(vec3(-d.x, 1.0, -d.y));
}

/*
 * Mirror-plane screen-space reflection. The reflecting plane is flat, so the
 * march is stable and can run at half resolution. Returns premultiplied colour.
 */
vec4 computePlanarReflection(
    vec3 startView, vec3 reflDir, sampler2D colorTex, sampler2D depthTex,
    mat4 proj, mat4 projInv
) {
#if PLANAR_REFLECTIONS == 0
    return vec4(0.0);
#else
    #if PLANAR_REFLECTIONS == 1
        const int STEPS = 12; const int REFINE = 3; float stepLen = 0.55; const float GROWTH = 1.34;
    #elif PLANAR_REFLECTIONS == 2
        const int STEPS = 18; const int REFINE = 4; float stepLen = 0.40; const float GROWTH = 1.24;
    #else
        const int STEPS = 26; const int REFINE = 5; float stepLen = 0.30; const float GROWTH = 1.18;
    #endif
    vec3 prev = startView;
    vec3 pos = startView + reflDir * (0.12 + 0.004 * length(startView));
    for (int i = 0; i < STEPS; i++) {
        prev = pos;
        pos += reflDir * stepLen;
        if (pos.z > -0.1) break;
        vec3 sc = viewToScreen(pos, proj);
        if (sc.x < 0.0 || sc.x > 1.0 || sc.y < 0.0 || sc.y > 1.0) break;
        float d = texture2D(depthTex, sc.xy).r;
        if (d < 0.9999 && d > 0.56 && sc.z > d) {
            float behind = screenToView(vec3(sc.xy, d), projInv).z - pos.z;
            if (behind > 0.0 && behind < 1.0 + stepLen * 1.2) {
                vec3 lo = prev, hi = pos;
                for (int b = 0; b < REFINE; b++) {
                    vec3 mid = 0.5 * (lo + hi);
                    vec3 m = viewToScreen(mid, proj);
                    if (m.z > texture2D(depthTex, m.xy).r) hi = mid; else lo = mid;
                }
                vec2 uvHit = viewToScreen(hi, proj).xy;
                vec2 edge = smoothstep(vec2(0.0), vec2(0.08), uvHit) * (1.0 - smoothstep(vec2(0.92), vec2(1.0), uvHit));
                float a = edge.x * edge.y * 0.95;
                return vec4(texture2D(colorTex, uvHit).rgb * a, a);
            }
        }
        stepLen *= GROWTH;
    }
    return vec4(0.0);
#endif
}

vec3 shadeWaterSurface(
    vec3 underwaterColor, vec3 waterWorldPos, vec3 worldViewDir, vec3 sunWorldDir,
    float waterThickness, float skylight, float timeSec, float rainStr,
    sampler2D reflTex, vec2 uv, float reflScale
) {
    vec3 waveNormal = computeWaterNormal(waterWorldPos, timeSec);
    vec3 flatNormal = safeNormalize(mix(vec3(0.0, 1.0, 0.0), waveNormal, 0.58));
    vec3 V = -worldViewDir;
    float NdotV = saturate(dot(flatNormal, V));

    vec3 transmittance = exp(-vec3(0.40, 0.15, 0.11) * waterThickness);
    float dayFac = smoothstep(-0.10, 0.22, sunWorldDir.y);
    vec3 deep = mix(vec3(0.003, 0.009, 0.020), vec3(0.008, 0.060, 0.095), dayFac);
    deep = mix(deep, vec3(0.020, 0.035, 0.050), rainStr * 0.55);
    float shore = smoothstep(0.0, 0.42, waterThickness);
    vec3 refracted = mix(deep, underwaterColor, transmittance);
    refracted = mix(underwaterColor, refracted, shore);

    vec3 reflDir = reflect(worldViewDir, flatNormal);
    reflDir.y = max(reflDir.y, 0.015);
    vec3 reflection = computeSkyAtmosphere(reflDir, sunWorldDir, rainStr, false);
    #if CLOUD_QUALITY > 0
    vec4 cl = computeProceduralClouds(reflDir, sunWorldDir, reflection, timeSec, rainStr);
    reflection = mix(reflection, cl.rgb, cl.a * 0.8);
    #endif
    reflection = mix(vec3(0.006, 0.010, 0.014), reflection, smoothstep(0.05, 0.72, skylight));

    #if PLANAR_REFLECTIONS > 0
    // Ripples bend the mirrored image by offsetting the lookup.
    vec2 ruv = clamp(uv + waveNormal.xz * vec2(0.09, 0.14), 0.002, 0.998);
    vec4 hit = texture2D(reflTex, ruv * reflScale);
    reflection = reflection * (1.0 - hit.a) + hit.rgb;
    #endif

    float fresnel = 0.04 + 0.96 * safePow(1.0 - NdotV, 4.4);
    fresnel = clamp(fresnel * 0.94 * float(REFLECTION_INTENSITY), 0.04, 0.94) * shore;

    vec3 H = safeNormalize(sunWorldDir + V);
    float NdotH = saturate(dot(waveNormal, H));
    float spec = safePow(NdotH, WATER_QUALITY == 3 ? 400.0 : 180.0) * 3.0;
    vec3 sunSpec = getSunColor(sunWorldDir.y, rainStr) * spec * (1.0 - rainStr * 0.85)
                 * smoothstep(0.3, 0.9, skylight) * shore;

    return max(mix(refracted, reflection, fresnel) + sunSpec, vec3(0.0));
}
#endif
