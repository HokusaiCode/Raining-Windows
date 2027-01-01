#version 440
// The only pass that runs every frame: running drops, their trails and the
// drops that come and go, laid over the cached layers.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;       // seconds, wraps at 3600 without a visible jump
    float rainAmount;
    float mist;
    float dropAmount;
    float dropSize;
    float tone;
    float fallTime;   // like time, but runs at the speed of the falling rain
    float fallSpeed;  // mean fall speed, 1 = light rain
    float fallSize;   // mean drop diameter, 1 = the heaviest rain
    float streaks;    // rain falling outside, behind the glass
    float wind;       // slant of the falling rain
    float frost;
    float framed;     // 1 = it rains only on the pane, not on the whole picture
    float patterned;  // 1 = some of the glass is pressed glass, 2 = with another view behind it
    vec2 area;
};
layout(binding = 1) uniform sampler2D frosted;
layout(binding = 2) uniform sampler2D clearView;
layout(binding = 3) uniform sampler2D beads;
layout(binding = 4) uniform sampler2D picture;
layout(binding = 5) uniform sampler2D pane;
layout(binding = 6) uniform sampler2D relief;
#include "common.glsl"

const float WRAP = 3600.0;

float pathX(float y, vec4 r)
{
    return 0.50 * sin(y * 0.0083 + r.x * 60.0) + 0.27 * sin(y * 0.026 + r.y * 60.0)
         + 0.13 * sin(y * 0.071 + r.z * 60.0) + 0.05 * sin(y * 0.19 + r.w * 60.0);
}

void put(vec3 shape, inout vec3 water)
{
    water = mix(water, vec3(shape.xy, 1.0), shape.z);
}

void runners(vec2 p, float width, int seed, inout vec3 water, inout float wiped)
{
    float shifted = p.x + float(seed) * 0.37 * width;
    int col = int(floor(shifted / width));
    vec4 a = rnd(col, seed, 0);
    float cycles = floor(mix(38.0, 95.0, a.x));
    float phase = time / WRAP * cycles + a.y;
    int turn = int(floor(phase)) % int(cycles);
    phase = fract(phase);
    vec4 b = rnd(col, seed, turn + 1);
    if (b.x > rainAmount)
        return;
    vec4 c = rnd(col, seed, turn + 1001);
    vec4 e = rnd(col, seed, turn + 2001);

    float top = mix(-60.0, 560.0, b.y * b.y);
    float bottom = b.z < 0.6 ? 1290.0 : mix(top + 160.0, 1200.0, b.w);
    float fall = mix(0.10, 0.42, c.x);
    float t = min(phase / fall, 1.0);
    float stops = floor(mix(2.0, 8.0, c.y)) * 6.2832;
    float head = mix(top, bottom, t - 0.93 * sin(stops * t) / stops);
    float radius = mix(4.0, 8.5, c.z * c.z) * dropSize;
    float swing = min(0.30 * width, 24.0);
    float mid = (float(col) + 0.5) * width;

    // Trail left behind by the head; it dries from the top down.
    float along = (p.y - top) / (bottom - top);
    float age = phase - fall * along;
    float wet = (1.0 - smoothstep(0.22, 0.85, age)) * (1.0 - smoothstep(0.88, 0.99, phase));
    wet *= smoothstep(0.0, 40.0, p.y - top) * step(p.y, head);
    float dx = shifted - mid - swing * pathX(p.y, e);
    if (wet > 0.0 && abs(dx) < 3.0 * radius) {
        float uneven = valueNoise(vec2(p.y * 0.035, float(turn)), col + seed);
        float w = radius * mix(0.22, 0.55, uneven);
        float cover = 1.0 - smoothstep(radius * 0.8, radius * 1.7, abs(dx) + 2.5 * uneven);
        wiped = max(wiped, cover * wet);
        float q = dx / w;
        put(vec3(q * 0.8, 0.0, (1.0 - smoothstep(0.75, 1.0, abs(q))) * wet * 0.85), water);

        int bead = int(floor(p.y / 15.0));
        vec4 h = rnd(col * 64 + seed, bead, turn);
        if (h.x < 0.45) {
            float r = mix(1.6, 0.55 * radius, h.y);
            vec2 d = vec2(dx - (h.z - 0.5) * radius, p.y - (float(bead) + 0.5) * 15.0) / r;
            vec3 shape = dropShape(d, h.yzwx);
            shape.z *= wet;
            put(shape, water);
        }
    }

    // The head itself: round below, drawn out above.
    vec2 d = vec2(shifted - mid - swing * pathX(head, e), p.y - head) / radius;
    d.y *= d.y < 0.0 ? 0.52 : 0.95;
    if (dot(d, d) < 2.0) {
        vec3 shape = dropShape(d, c * 0.35);
        shape.z *= smoothstep(0.0, 0.01, phase) * (1.0 - smoothstep(0.8, 0.98, phase));
        put(shape, water);
    }
}

// New drops land, stay for a while, then slowly shrink away.
void visitors(vec2 p, float cell, int seed, inout vec3 water)
{
    vec2 g = p / cell + float(seed) * 0.31;
    ivec2 id = ivec2(floor(g));
    vec4 a = rnd(id.x, id.y, seed);
    float cycles = floor(mix(60.0, 170.0, a.x));
    float phase = time / WRAP * cycles + a.y;
    int turn = int(floor(phase)) % int(cycles);
    phase = fract(phase);
    vec4 b = rnd(id.x * 131 + seed, id.y, turn + 5);
    if (b.x > 0.75 * rainAmount + 0.1 * dropAmount)
        return;
    vec4 c = rnd(id.x * 131 + seed, id.y, turn + 3005);
    float radius = mix(2.2, 9.5, c.x * c.x) * dropSize;
    radius *= smoothstep(0.0, 0.006, phase) * (1.0 - 0.9 * smoothstep(0.55, 1.0, phase));
    radius = min(radius, 0.24 * cell);
    vec2 d = (fract(g) - (0.3 + 0.4 * b.yz)) * cell / max(radius, 0.01);
    if (dot(d, d) > 2.0)
        return;
    d.y *= 0.86;
    put(dropShape(d, c.yzwx), water);
}

// Fall speed in m/s of a drop of d millimetres (Atlas et al. 1973, a fit to
// the measurements of Gunn and Kinzer 1949).
float terminalVelocity(float d)
{
    return 9.65 - 10.3 * exp(-0.6 * d);
}

// One depth of rain falling through the air outside.
// cell: spacing across and along, speed in units per second.
float fallingRain(vec2 p, vec2 cell, float speed, float len, float thick, int seed)
{
    p.x += p.y * wind * 0.22 + float(seed) * 17.0;
    int col = int(floor(p.x / cell.x));
    vec4 a = rnd(col, seed, 0);
    // Drops differ in size, and within one shower the big ones overtake the
    // small ones. Each falls at a constant speed, as real drops do by then.
    float size = mix(0.65, 1.6, a.x * a.x);
    float pace = terminalVelocity(1.5 * size) / terminalVelocity(1.5);
    float rows = floor(speed * pace * WRAP / cell.y);
    float along = p.y / cell.y - fallTime / WRAP * rows + a.y;
    float row = floor(along);
    int id = int(row) % int(rows);
    id = id < 0 ? id + int(rows) : id;
    vec4 b = rnd(col, seed, id + 1);
    if (b.x > streaks)
        return 0.0;
    float l = min(len * pace * fallSpeed * mix(0.6, 1.3, b.y) / cell.y, 0.95);
    float y = (along - row - b.z * (1.0 - l)) / l;
    if (y < 0.0 || y > 1.0)
        return 0.0;
    // Thinner than a pixel cannot be drawn, so it gets fainter instead.
    float wanted = thick * size * fallSize;
    float width = max(wanted, 0.65);
    float x = (p.x / cell.x - float(col) - (0.25 + 0.5 * b.w)) * cell.x / width;
    float body = y * y * (1.0 - y) * 6.75;   // fades in from the tail, brightest near the front
    return exp(-x * x) * body * mix(0.45, 1.0, a.z) * sqrt(wanted / width);
}

void main()
{
    vec2 uv = qt_TexCoord0;
    float inside = framed > 0.5 ? texture(pane, uv).a : 1.0;
    if (inside <= 0.0) {
        fragColor = vec4(texture(picture, uv).rgb, 1.0) * qt_Opacity;
        return;
    }
    vec2 p = uv * vec2(1200.0 * area.x / area.y, 1200.0);

    vec3 water = vec3(0.0);   // slope, coverage
    float wiped = 0.0;
    vec3 moving = vec3(0.0);
    visitors(p, 46.0, 41, moving);
    visitors(p, 71.0, 43, moving);
    runners(p, 74.0, 51, moving, wiped);
    runners(p, 121.0, 53, moving, wiped);
    runners(p, 187.0, 57, moving, wiped);

    vec3 rest = texture(beads, uv).rgb;
    rest = vec3(rest.rg * 2.0 - 1.0, rest.b * (1.0 - wiped));
    water = mix(rest, vec3(moving.xy, 1.0), moving.z);

    // Pressed glass: the relief bends the view behind it, and its own light and
    // shade go on top, so no scenery or frost can hide the pattern.
    float shade = 1.0;
    vec2 behind = uv;
    if (patterned > 0.5) {
        vec2 px = 1.5 / area;
        shade = texture(relief, uv).r * 2.55;
        vec2 slope = vec2(texture(relief, uv + vec2(px.x, 0.0)).r - texture(relief, uv - vec2(px.x, 0.0)).r,
                          texture(relief, uv + vec2(0.0, px.y)).r - texture(relief, uv - vec2(0.0, px.y)).r);
        behind += slope * (patterned > 1.5 ? 110.0 : 60.0) / area * area.y / 1200.0;
    }

    vec3 blurred = texture(frosted, behind).rgb;
    float luma = dot(blurred, vec3(0.299, 0.587, 0.114));
    vec3 milk = mix(vec3(luma), vec3(0.80, 0.85, 0.88), 0.16) * 1.06 + 0.02;
    vec3 fogged = mix(blurred, milk, 0.55 * mist);
    vec3 view = mix(fogged, texture(clearView, behind).rgb * 0.94, 0.8 * wiped);

    // Rain in the air is behind the glass: soft through the frost, crisper
    // where a trail has wiped it. It comes in waves, like real gusts.
    if (streaks > 0.0) {
        float soft = mix(1.0 + 1.6 * frost, 1.0, wiped);
        float gust = 0.55 + 0.9 * valueNoise(vec2(p.x / 520.0 + fallTime * 0.35, p.y / 1500.0 - fallTime * 0.5), 91);
        float air = 0.50 * fallingRain(p, vec2(9.0, 210.0), 1150.0, 70.0, 0.8 * soft, 61)
                  + 0.70 * fallingRain(p, vec2(17.0, 330.0), 1600.0, 120.0, 1.0 * soft, 62)
                  + 0.90 * fallingRain(p, vec2(37.0, 560.0), 2200.0, 210.0, 1.4 * soft, 63)
                  + 0.80 * fallingRain(p, vec2(97.0, 950.0), 3000.0, 380.0, 2.4 * soft, 64);
        // Lighter than a dark background, slightly darker than a bright sky.
        float viewLuma = dot(view, vec3(0.299, 0.587, 0.114));
        float contrast = mix(0.26, -0.13, smoothstep(0.50, 0.78, viewLuma));
        view += min(air * gust, 1.2) * contrast * mix(vec3(0.92, 0.98, 1.05), view / max(viewLuma, 0.05), 0.35);
    }

    if (patterned > 1.5) {
        // A dark view would swallow the pattern, so the glass catches room light.
        float pressed = smoothstep(0.0, 0.012, abs(shade - 1.0));
        view = mix(view, vec3(0.60, 0.64, 0.65), 0.15 * pressed);
        view = view * pow(shade, 1.25) + max(shade - 1.03, 0.0) * vec3(0.30, 0.32, 0.29);
    } else if (patterned > 0.5) {
        view *= shade;
    }

    // Each drop is a small lens: it shows the scenery upside down.
    vec2 bend = -water.xy * vec2(0.075 * area.y / area.x, 0.11);
    // Next to the frame a drop looks the other way, or it would show the wood.
    if (framed > 0.5) {
        if (texture(pane, uv + vec2(bend.x, 0.0)).a < 0.5) bend.x = -bend.x;
        if (texture(pane, uv + bend).a < 0.5) bend.y = -bend.y;
    }
    vec3 lens = texture(clearView, clamp(uv + bend, 0.002, 0.998)).rgb;
    lens *= 1.0 + 0.30 * water.y - 0.28 * dot(water.xy, water.xy);
    float glint = smoothstep(0.80, 0.97, dot(water.xy, normalize(vec2(-0.45, -0.8))) + 0.35);
    lens += glint * (0.10 + 0.35 * luma);

    vec3 col = mix(view, lens, water.z * 0.92);
    col *= mix(vec3(1.0), tone > 0.0 ? vec3(1.10, 1.0, 0.86) : vec3(0.88, 0.99, 1.12), abs(tone));
    if (inside < 1.0)
        col = mix(texture(picture, uv).rgb, col, inside);
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
