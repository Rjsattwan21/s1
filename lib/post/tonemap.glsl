/*
 * AURORA - Made by Uddi
 * Gentle filmic curve that keeps hue, with a limiter for over-saturated colours.
 */
#ifndef AURORA_TONEMAP_GLSL
#define AURORA_TONEMAP_GLSL

vec3 applyColorGrading(vec3 col, vec2 uv) {
    col *= float(EXPOSURE);
    float l = max(getLuminance(col), 0.0001);
    vec3 perChannel = vec3(1.0) - exp(-col * 1.12);   // soft highlights
    vec3 keepHue = col * ((1.0 - exp(-l * 1.12)) / l); // no hue shifts
    col = saturate(mix(perChannel, keepHue, 0.35));

    // Vibrance limiter: the more saturated a colour is, the more it is eased back.
    float mx = max(col.r, max(col.g, col.b));
    float mn = min(col.r, min(col.g, col.b));
    float chroma = (mx - mn) / max(mx, 0.001);
    col = mix(vec3(getLuminance(col)), col,
              float(SATURATION) * (1.0 - 0.18 * smoothstep(0.35, 0.95, chroma)));

    vec3 srgb = toSRGB(saturate(col));
    srgb = mix(srgb, srgb * srgb * (3.0 - 2.0 * srgb), 0.34); // mild contrast
    vec2 c = uv - 0.5;
    srgb *= clamp(1.0 - dot(c, c) * float(VIGNETTE_STRENGTH) * 1.4, 0.7, 1.0);
    return srgb;
}
#endif
