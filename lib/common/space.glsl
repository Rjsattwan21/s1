/*
 * AURORA Shader Pack - Made by Uddi
 * Coordinate Space Transformations
 */

#ifndef AURORA_SPACE_GLSL
#define AURORA_SPACE_GLSL

vec3 screenToView(vec3 screenPos, mat4 projInv) {
    vec4 ndc = vec4(screenPos * 2.0 - 1.0, 1.0);
    vec4 view = projInv * ndc;
    return view.xyz / max(abs(view.w), 1e-6) * sign(view.w + 1e-7);
}

vec3 viewToScreen(vec3 viewPos, mat4 proj) {
    vec4 clip = proj * vec4(viewPos, 1.0);
    return (clip.xyz / max(abs(clip.w), 1e-6)) * 0.5 + 0.5;
}

vec3 viewToPlayer(vec3 viewPos, mat4 mvInv) {
    return (mvInv * vec4(viewPos, 1.0)).xyz;
}

vec3 viewDirToWorldDir(vec3 viewDir, mat4 mvInv) {
    return mat3(mvInv) * viewDir;
}

float linearizeDepth(float depth, float nearPlane, float farPlane) {
    return (2.0 * nearPlane * farPlane) / max(farPlane + nearPlane - (depth * 2.0 - 1.0) * (farPlane - nearPlane), 0.0001);
}

// Single-cascade shadow map distortion (gives high resolution near player without multi-cascade cost!)
vec2 distortShadowCoord(vec2 shadowXY) {
    float dist = length(shadowXY);
    float distortFactor = mix(1.0, dist, 0.82);
    return shadowXY / max(distortFactor, 0.001);
}

#endif
