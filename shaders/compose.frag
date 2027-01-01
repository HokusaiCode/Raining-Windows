#version 440
// Another view behind a built-in window. The frame, and the iron bars outside
// the glass, stay in front of it. Drawn once, then cached.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float barred;
    float strength;
};
layout(binding = 1) uniform sampler2D picture;
layout(binding = 2) uniform sampler2D scenery;
layout(binding = 3) uniform sampler2D hole;
layout(binding = 4) uniform sampler2D pane;
layout(binding = 5) uniform sampler2D grille;

void main()
{
    vec2 uv = qt_TexCoord0;
    vec4 view = texture(scenery, uv);
    float share = texture(hole, uv).a * texture(pane, uv).a * strength * view.a;
    if (barred > 0.5)
        share *= 1.0 - texture(grille, uv).r;
    fragColor = vec4(mix(texture(picture, uv).rgb, view.rgb / max(view.a, 0.001), share), 1.0) * qt_Opacity;
}
