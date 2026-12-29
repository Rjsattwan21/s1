# AURORA v3.0.0 technical notes - Made by Uddi
BSL 10.1.10 and IterationT 3.2.0 were used only as technique references.

| Pass | Resolution | Work |
|---|---|---|
| shadow | shadow map | depth, water excluded |
| gbuffers | full | forward lighting, soft shadows |
| deferred | full | sky, clouds, AO, opaque copy |
| composite | 1/4 | volumetric fog and God Rays |
| composite1 | 1/2 | mirror reflections (water, flat ground) |
| composite2 | 1/4 | bloom |
| composite3 | full | water, caustics, fog upsample, colour grade |
| final | full | FXAA, dither |

Buffers: R11F_G11F_B10F for scene, opaque copy and bloom; RGBA8 for normals and material; RGBA16F for fog and reflections.

Not included: TAA, path tracing, volumetric clouds, a render-scale option.
