/*
 * AURORA - Made by Uddi
 * 16-tap spiral over a blurred mip level: wide glow, one pass.
 */
#ifndef AURORA_BLOOM_GLSL
#define AURORA_BLOOM_GLSL

vec3 computeCinematicBloom(sampler2D colorTex, vec2 uv, vec2 texelSize) {
    vec3 sum = vec3(0.0);
    float total = 0.0;
    for (int i = 0; i < 16; i++) {
        float r = sqrt((float(i) + 0.5) / 16.0);
        float a = float(i) * 2.39996;
        float w = exp(-r * r * 2.5);
        vec3 c = texture2D(colorTex, uv + vec2(cos(a), sin(a)) * r * 36.0 * texelSize, 1.0).rgb;
        float l = getLuminance(c);
        // Only light brighter than normal daylight surfaces blooms; capped to avoid blowouts.
        sum += c * (min(max(l - 0.95, 0.0), 4.0) / max(l, 0.001)) * w;
        total += w;
    }
    return sum / total;
}
#endif
