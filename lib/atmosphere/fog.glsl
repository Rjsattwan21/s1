/*
 * AURORA - Made by Uddi
 * Ray-marched volumetric fog (runs at quarter resolution) and underwater fog.
 */
#ifndef AURORA_FOG_GLSL
#define AURORA_FOG_GLSL

float fogRange(float farPlane) { return min(farPlane, 160.0); }

#ifdef VOLUMETRIC_PASS
// rgb = light scattered toward the camera, a = transmittance
vec4 marchVolumetricFog(
    vec3 playerPos, vec3 sunWorldDir, vec3 camPos, float dither, float timeSec,
    float rainStr, float farPlane, float skyVis,
    mat4 shadowMV, mat4 shadowProj, sampler2DShadow shadowTex
) {
    #if FOG_QUALITY == 1
        const int STEPS = 6;
    #elif FOG_QUALITY == 2
        const int STEPS = 10;
    #else
        const int STEPS = 16;
    #endif
    float dist = length(playerPos);
    vec3 dir = playerPos / max(dist, 0.001);
    float len = min(dist, fogRange(farPlane));
    float stepLen = len / float(STEPS);

    float sunY = sunWorldDir.y;
    float dawnDusk = smoothstep(-0.12, 0.02, sunY) * (1.0 - smoothstep(0.08, 0.35, sunY));
    float base = 0.0015 * float(FOG_DENSITY) * (1.0 + dawnDusk * 1.3 + rainStr * 2.0);

    vec3 lightCol = sunY > -0.02 ? getSunColor(sunY, rainStr) : getMoonColor(-sunY, rainStr) * 0.35;
    vec3 lightDir = sunY > -0.02 ? sunWorldDir : -sunWorldDir;
    float phase = 0.10 + 0.055 * miePhase(dot(dir, lightDir), 0.62) * min(float(MIE_INTENSITY), 1.5);
    vec3 ambient = computeSkyAtmosphere(vec3(dir.x, 0.12, dir.z), sunWorldDir, rainStr, false)
                 * 0.68 * mix(0.12, 1.0, skyVis);

    vec3 scatter = vec3(0.0);
    float trans = 1.0;
    for (int i = 0; i < STEPS; i++) {
        float t = (float(i) + dither) * stepLen;
        vec3 p = dir * t;
        vec3 w = p + camPos;
        float height = exp(-max(w.y - 64.0, 0.0) * 0.045);
        float patches = 0.45 + 1.1 * valueNoise2D(w.xz * 0.035 + vec2(timeSec * 0.05, w.y * 0.04));
        float sigma = base * height * patches * smoothstep(4.0, 28.0, t);
        float stepT = exp(-sigma * stepLen);

        float lit = skyVis;
        #if defined(GOD_RAYS) && SHADOW_QUALITY > 0
            vec4 s = shadowProj * (shadowMV * vec4(p, 1.0));
            vec3 sc = s.xyz / max(abs(s.w), 1e-5);
            sc.xy = distortShadowCoord(sc.xy);
            sc.z *= 0.25;
            sc = sc * 0.5 + 0.5;
            if (sc.x > 0.01 && sc.x < 0.99 && sc.y > 0.01 && sc.y < 0.99 && sc.z < 1.0)
                lit = shadow2D(shadowTex, vec3(sc.xy, sc.z - 0.0002)).r;
        #endif

        vec3 sunIn = lightCol * phase * lit;
        #ifdef GOD_RAYS
            sunIn *= float(GOD_RAYS_INTENSITY) * 3.2;
            vec3 amb = ambient * (0.45 + 0.55 * lit);
        #else
            vec3 amb = ambient;
        #endif
        scatter += trans * (1.0 - stepT) * (amb + sunIn);
        trans *= stepT;
    }
    return vec4(scatter, trans);
}
#endif

vec4 computeUnderwaterFog(float dist, vec3 sunWorldDir, float rainStr) {
    float dayFac = smoothstep(-0.12, 0.20, sunWorldDir.y);
    vec3 col = mix(vec3(0.005, 0.016, 0.030), vec3(0.020, 0.150, 0.240), dayFac);
    col = mix(col, vec3(0.012, 0.040, 0.058), rainStr * 0.55);
    float amount = 1.0 - exp(-dist * 0.055 * (0.7 + 0.3 * float(FOG_DENSITY)));
    return vec4(col, saturate(amount));
}

#endif
