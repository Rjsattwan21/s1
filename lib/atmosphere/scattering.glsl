/*
 * AURORA - Made by Uddi
 * Analytic single scattering: Rayleigh + Mie + ozone, no ray marching.
 */
#ifndef AURORA_SCATTERING_GLSL
#define AURORA_SCATTERING_GLSL

// Zenith optical depths at roughly 680 / 550 / 440 nm
const vec3  BETA_RAYLEIGH = vec3(0.046, 0.108, 0.265);
const vec3  BETA_OZONE    = vec3(0.021, 0.029, 0.002);
const float BETA_MIE      = 0.021;

// Kasten-Young relative air mass (1 at zenith, about 38 at the horizon)
float opticalAirMass(float cosZenith) {
    float y = clamp(cosZenith, 0.0, 1.0);
    float elev = degrees(asin(y));
    return 1.0 / (y + 0.50572 * pow(elev + 6.07995, -1.6364));
}

// Henyey-Greenstein, scaled so that isotropic = 1
float miePhase(float cosTheta, float g) {
    float d = max(1.0 + g * g - 2.0 * g * cosTheta, 0.002);
    return (1.0 - g * g) / (d * sqrt(d));
}

float rayleighPhase(float cosTheta) {
    return 0.75 * (1.0 + cosTheta * cosTheta);
}

vec3 sunTransmittance(float sunY, float pathScale) {
    vec3 tau = BETA_RAYLEIGH + vec3(BETA_MIE) + BETA_OZONE;
    return exp(-tau * opticalAirMass(sunY) * pathScale);
}

vec3 getSunColor(float sunElevation, float rainStr) {
    vec3 sunCol = sunTransmittance(sunElevation, 0.72) * vec3(1.16, 1.14, 1.12);
    sunCol = mix(sunCol, vec3(getLuminance(sunCol) * 0.6), rainStr * 0.85);
    return sunCol * smoothstep(-0.05, 0.08, sunElevation);
}

vec3 getMoonColor(float moonElevation, float rainStr) {
    vec3 moonCol = vec3(0.14, 0.19, 0.30) * smoothstep(-0.08, 0.10, moonElevation);
    return mix(moonCol, vec3(0.07, 0.09, 0.12), rainStr * 0.78);
}

vec3 computeSkyAtmosphere(vec3 worldDir, vec3 sunWorldDir, float rainStr, bool includeDisc) {
    vec3 dir    = safeNormalize(worldDir);
    vec3 sunDir = safeNormalize(sunWorldDir);
    float viewY = dir.y;
    float sunY  = sunDir.y;
    float VoS = dot(dir, sunDir);
    float VoM = -VoS;

    float day   = smoothstep(-0.14, 0.07, sunY);
    float night = smoothstep(0.06, -0.16, sunY);
    float up    = max(viewY, 0.0);
    float horizon = exp(-up * 4.0);
    float sunward = VoS * 0.5 + 0.5;

    vec3  bR = BETA_RAYLEIGH * float(RAYLEIGH_INTENSITY);
    float bM = BETA_MIE * float(MIE_INTENSITY);
    vec3  ext = bR + vec3(bM);

    // Air high overhead is lit through much less atmosphere than the horizon.
    float lightPath = mix(0.10, 0.90, horizon * horizon * mix(0.45, 1.0, sunward));
    vec3 lightT = sunTransmittance(sunY, lightPath);

    float viewAir = min(opticalAirMass(up), 13.0);
    vec3 scattered = (bR * rayleighPhase(VoS) + vec3(bM) * min(miePhase(VoS, 0.76), 11.0)) / ext;
    vec3 sky = scattered * (1.0 - exp(-ext * viewAir)) * lightT * day * 1.55;
    // Cheap stand-in for multiple scattering: keeps dusk zenith blue.
    sky += vec3(0.020, 0.036, 0.085) * smoothstep(-0.16, 0.10, sunY) * (1.0 - 0.6 * horizon)
         * float(RAYLEIGH_INTENSITY);

    vec3 nightSky = mix(vec3(0.005, 0.009, 0.022), vec3(0.015, 0.025, 0.048), horizon);
    float halo = safePow(max(VoM, 0.0), 24.0) * 0.08;
    nightSky += vec3(0.22, 0.32, 0.52) * halo * smoothstep(-0.05, 0.12, -sunY) * (1.0 - rainStr);
    sky += nightSky * night;

    sky *= mix(1.0, 0.45, smoothstep(0.0, -0.25, viewY));

    vec3 overcast = mix(vec3(0.012, 0.015, 0.022), mix(vec3(0.24, 0.27, 0.31), vec3(0.34, 0.37, 0.41), horizon), day);
    sky = mix(sky, overcast, rainStr * 0.88);

    if (includeDisc) {
        float clearSky = 1.0 - rainStr * 0.92;
        sky += getSunColor(sunY, rainStr) * 9.0 * smoothstep(0.99915, 0.99968, VoS)
             * clearSky * smoothstep(-0.03, 0.03, viewY);
        sky += vec3(0.9, 1.0, 1.15) * smoothstep(0.99925, 0.99968, VoM)
             * clearSky * night * smoothstep(-0.02, 0.05, viewY);
        if (night > 0.05 && viewY > 0.04) {
            vec2 starUV = dir.xz / (dir.y + 0.35) * 140.0;
            float rnd = hash21(floor(starUV));
            if (rnd > 0.986) {
                float dot_ = smoothstep(0.28, 0.02, length(fract(starUV) - 0.5));
                sky += vec3(0.7, 0.8, 0.95) * dot_ * night * clearSky * smoothstep(0.04, 0.25, viewY) * 0.7;
            }
        }
    }
    return max(sky, vec3(0.0));
}

#endif
