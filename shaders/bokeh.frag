#version 440
// Disc blur that keeps bright lights as round spots. Only runs when the
// picture, the size or the frost setting changes; the result is cached.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    float framed;
    vec2 area;
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D pane;

void main()
{
    const int taps = 160;
    vec3 sum = vec3(0.0);
    float total = 0.0;
    for (int i = 0; i < taps; ++i) {
        float r = sqrt((float(i) + 0.5) / float(taps)) * radius;
        float a = float(i) * 2.3999632;
        vec2 at = qt_TexCoord0 + r * vec2(cos(a), sin(a)) / area;
        vec3 c = texture(source, at).rgb;
        c *= c;
        float l = max(c.r, max(c.g, c.b));
        float w = 1.0 + 5.0 * l * l;
        // The frame must not bleed into the view.
        if (framed > 0.5)
            w *= texture(pane, at).a;
        sum += c * w;
        total += w;
    }
    if (total < 0.001) {
        fragColor = texture(source, qt_TexCoord0) * qt_Opacity;
        return;
    }
    fragColor = vec4(sqrt(sum / total), 1.0) * qt_Opacity;
}
