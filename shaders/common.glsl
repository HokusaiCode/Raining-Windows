// Shared helpers. Lengths are in "reference pixels": the picture is always
// 1200 units tall, so drops keep their size relative to the screen.

uint pcg(uint v)
{
    uint s = v * 747796405u + 2891336453u;
    uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return (w >> 22u) ^ w;
}

vec4 rnd(int x, int y, int z)
{
    uint a = pcg(uint(x + 32768) + pcg(uint(y + 32768) + pcg(uint(z + 32768))));
    uint b = pcg(a);
    uint c = pcg(b);
    uint d = pcg(c);
    return vec4(float(a >> 8u), float(b >> 8u), float(c >> 8u), float(d >> 8u)) / 16777216.0;
}

float valueNoise(vec2 p, int seed)
{
    vec2 i = floor(p);
    vec2 f = p - i;
    f = f * f * (3.0 - 2.0 * f);
    ivec2 k = ivec2(i);
    return mix(mix(rnd(k.x, k.y, seed).x, rnd(k.x + 1, k.y, seed).x, f.x),
               mix(rnd(k.x, k.y + 1, seed).x, rnd(k.x + 1, k.y + 1, seed).x, f.x), f.y);
}

// A flattened, irregular drop. d: offset from the centre divided by the radius.
// Returns the surface slope in xy and the coverage in z.
vec3 dropShape(vec2 d, vec4 r)
{
    float ang = atan(d.y, d.x);
    float wobble = 1.0 + 0.16 * sin(2.0 * ang + r.x * 6.2832) + 0.10 * sin(3.0 * ang + r.y * 6.2832);
    vec2 q = d / wobble;
    float l = length(q);
    return vec3(q * (0.45 + 0.55 * l * l), 1.0 - smoothstep(0.82, 1.0, l));
}
