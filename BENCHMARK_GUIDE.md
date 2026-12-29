# AURORA — Reproducible Performance Benchmarking Procedure
**Target System:** HP 255 G8 — AMD Ryzen 3 (3200U / 3250U), AMD Radeon Vega 3 iGPU, 16 GB RAM, Windows.

## Preparation
1. Use **Minecraft Java Edition + Fabric + Sodium + Iris Shaders**.
2. Set Render Distance to `8 chunks`, Simulation Distance to `6 chunks`, V-Sync `OFF`, Max Framerate `Unlimited`.
3. Test at **1280×720** (primary target) and optionally **1920×1080** (native).
4. Use **MSI Afterburner + RivaTuner (RTSS)** or **AMD Adrenalin Performance Overlay** to record:
   - Average FPS
   - 1% Low FPS
   - Frame time (ms) & stability
   - GPU Utilization (%) & CPU Utilization (%)
   - Shared GPU / System RAM usage (MB)

## 8 Standardized Test Scenarios (Record 60 seconds each across Performance, Balanced, Cinematic)
1. **Open Plains (Daytime, `/time set 6000`)** — Baseline sky scattering, clouds, shadows, and distant fog.
2. **Dense Forest (`/time set 4000`)** — Shadow filtering, foliage sway, AO, and light shafts through canopy.
3. **Sunrise & Sunset (`/time set 23000` & `/time set 12500`)** — Horizon Rayleigh/Mie warmth, golden caustics, and twilight mist.
4. **Rainy Weather (`/weather rain`)** — Overcast sky blending, thickened fog, weather particles, and dimmed caustics.
5. **Shallow River (`/time set 5000`)** — Looking down at animated caustics on riverbed, shoreline clarity, and Fresnel reflections.
6. **Deep Underwater / Ocean (`/time set 6000`)** — Submerged caustics depth fade, underwater fog, and cave skylight masking.
7. **Dense Village (`/time set 6000`)** — Entity + shadow + AO stress test.
8. **Nighttime with Torches (`/time set 18000`)** — Warm blocklight falloff, stars, moon glow, and zero nighttime caustics.
