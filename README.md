# AURORA v3.0.0 - Made by Uddi
An optimized cinematic Minecraft shader for low-end integrated graphics (target: Radeon Vega 3).

## Install
Put the ZIP (not extracted) in `.minecraft/shaderpacks`, select it in Video Settings > Shader Packs, then pick the Performance profile. If settings from v2 carry over oddly, press Reset in the shader settings.

## Changes since v2.0.0
Fixed
- Two decimal values inside `#if` (strict GLSL compilers reject them; 9 passes failed on Mesa).
- Buffer formats were set in shaders.properties, where they are ignored. They are now in program/final.glsl, so light above 1.0 is kept.
- Shadow lookup did not apply the 0.25 depth scale used by the shadow pass.
- God Rays was tested with `#if defined`, which Iris does not list as an on/off option.
- Foliage sway moved with the camera; plants now stay rooted and sway in world space.
- Rain glowed at night. Water surface seen from below was black.

Changed
- Rayleigh, Mie and ozone sky rewritten as analytic single scattering.
- Soft shadows: fixed filter, extra samples only on shadow edges (no grain).
- AO: paired depth samples (no grain).
- Ray-marched volumetric fog at quarter resolution, with God Rays ON/OFF.
- New filmic curve with a saturation limiter.
- Bloom at quarter resolution from a blurred mip level.
- Cheaper texture-noise caustics.
- Real-time mirror reflections at half resolution, on water and flat ground.

## Reflections: what they can and cannot do
Iris has no second camera pass, so these are screen-space reflections off a flat mirror plane, not true planar reflections. Objects that are off screen or hidden cannot appear; sky fills in on water, smooth blocks and wet ground.

Ground Reflections setting: Off / Smooth blocks + rain / All flat ground. Smooth blocks are listed under block.10060 in block.properties.

## Cost
No FPS measurements exist yet. By code count, fog, reflections and bloom now run at reduced resolution. Ground reflections are new work. If FPS drops, set Ground Reflections to "Smooth blocks + rain", then lower Volumetric Fog.

## Testing status
Compiled and linked on Mesa OpenGL (all presets and dimensions) and rendered on a small test scene. Not tested inside Minecraft, Iris or AMD drivers. Nether and End are compile-checked only.
