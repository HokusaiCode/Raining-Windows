#version 440
// Resting droplets, drawn once into a texture: slope in rg, coverage in b.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float dropAmount;
    float clustering;
    float dropSize;
    vec2 area;
};
#include "common.glsl"

void layer(vec2 p, float cell, int seed, float presence, float lo, float hi, inout vec3 best)
{
    vec2 g = p / cell;
    ivec2 base = ivec2(floor(g));
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 id = base + ivec2(x, y);
            vec4 r = rnd(id.x, id.y, seed);
            vec4 s = rnd(id.x, id.y, seed + 1);
            vec2 centre = vec2(id) + 0.15 + 0.7 * r.xy;
            vec2 world = centre * cell;
            float crowd = 0.6 * valueNoise(world / vec2(170.0, 260.0), 7) + 0.4 * valueNoise(world / vec2(55.0, 90.0), 8);
            float here = presence * mix(1.0, 2.0 * smoothstep(0.36, 0.66, crowd), clustering);
            if (r.z > here)
                continue;
            float radius = mix(lo, hi, s.x * s.x * s.x) / cell;
            vec2 d = (g - centre) / radius;
            d.y *= mix(0.72, 1.0, s.y);
            vec3 shape = dropShape(d, s.zwxy);
            if (shape.z > best.z)
                best = shape;
        }
    }
}

void main()
{
    vec2 p = qt_TexCoord0 * vec2(1200.0 * area.x / area.y, 1200.0);
    vec3 best = vec3(0.0);
    layer(p, 7.0 * dropSize, 11, 1.1 * dropAmount, 1.2 * dropSize, 3.4 * dropSize, best);
    layer(p, 17.0 * dropSize, 21, 0.75 * dropAmount, 2.2 * dropSize, 6.5 * dropSize, best);
    layer(p, 58.0 * dropSize, 31, 0.55 * dropAmount, 4.5 * dropSize, 13.0 * dropSize, best);
    fragColor = vec4(best.xy * 0.5 + 0.5, best.z, 1.0);
}
