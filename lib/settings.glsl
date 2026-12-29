/*
 * AURORA Shader Pack v3.0.0 - Made by Uddi
 * Central Configuration & OptiFine/Iris Option Declarations
 */

#ifndef AURORA_SETTINGS_GLSL
#define AURORA_SETTINGS_GLSL

// --- Atmosphere, Fog & God Rays ---
#define RAYLEIGH_INTENSITY 1.0  // [0.5 0.75 1.0 1.25 1.5]
#define MIE_INTENSITY      1.0  // [0.0 0.5 0.75 1.0 1.35 1.75]
#define FOG_QUALITY        1    // [0 1 2 3]
#define FOG_DENSITY        1.10 // [0.4 0.7 1.0 1.10 1.35 1.75 2.2]
#define GOD_RAYS
#define GOD_RAYS_INTENSITY 1.0  // [0.4 0.7 1.0 1.35 1.75]
#define CLOUD_QUALITY      1    // [0 1 2 3]

// --- Lighting & Soft Shadows ---
#define SHADOW_QUALITY     1    // [0 1 2 3]
#define SHADOW_SOFTNESS    1.30 // [0.6 0.9 1.15 1.30 1.60 2.00]
const int shadowMapResolution = 1024; // [512 1024 1536 2048]
const float shadowDistance    = 96.0; // [64.0 96.0 128.0 160.0 192.0]
const float shadowIntervalSize = 2.0;
const float sunPathRotation   = -32.0;
const bool shadowHardwareFiltering = true;
#define AO_QUALITY         1    // [0 1 2 3]
#define EMISSIVE_BOOST     1.0  // [0.5 0.75 1.0 1.25 1.5]

// --- Water, Planar Reflections & Caustics ---
#define WATER_QUALITY        1    // [1 2 3]
#define PLANAR_REFLECTIONS   1    // [0 1 2 3]
#define GROUND_REFLECTIONS   2    // [0 1 2]
#define GROUND_REFLECTION_STRENGTH 1.0 // [0.5 0.75 1.0 1.5 2.0]
#define REFLECTION_INTENSITY 1.0  // [0.5 0.75 1.0 1.25 1.5]
#define WATER_CAUSTICS       1    // [0 1 2 3]
#define CAUSTICS_INTENSITY   1.0  // [0.25 0.5 0.75 1.0 1.35 1.75]
#define CAUSTICS_DISTANCE    48.0 // [24.0 36.0 48.0 64.0 80.0 96.0]

// --- Post-Processing (Fixed Oversaturation + Soft Bloom) ---
#define BLOOM_ENABLED
#define BLOOM_STRENGTH     0.26 // [0.10 0.18 0.26 0.36 0.48]
#define SATURATION         0.94 // [0.75 0.85 0.94 1.00 1.08 1.15]
#define EXPOSURE           1.02 // [0.75 0.90 1.02 1.12 1.25]
#define VIGNETTE_STRENGTH  0.14 // [0.0 0.08 0.14 0.24 0.35]
//#define FXAA_ENABLED

// --- Adaptive Performance ---
#define ADAPTIVE_QUALITY   1    // [0 1]
#define DIST_LOD_SCALE     1.0  // [0.6 0.8 1.0 1.25 1.5]

// --- About / Attribution Info (Read-only display entries) ---
#define AURORA_INFO_1 0 // [0]
#define AURORA_INFO_2 0 // [0]
#define AURORA_INFO_3 0 // [0]

// Material IDs encoded into colortex2.b (0.0 to 1.0)
#define MAT_SKY       0.00
#define MAT_TERRAIN   0.10
#define MAT_FOLIAGE   0.25
#define MAT_WATER     0.50
#define MAT_GLASS     0.65
#define MAT_SMOOTH    0.35
#define MAT_EMISSIVE  0.85
#define MAT_HAND      0.95

#endif
