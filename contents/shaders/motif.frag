#version 440

// A ground pattern of Kilim for its card in the settings: a few stitches, drawn more
// boldly than on the desktop, where the living cells have to stand out.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 motifSize;
    vec2 stitches;
    vec4 groundColor;
    vec4 inkColor;
} ubuf;

layout(binding = 1) uniform sampler2D motifTexture;

void main()
{
    vec3 color = ubuf.groundColor.rgb;
    if (ubuf.motifSize.x > 0.5) {
        // One texel per stitch, repeated from the middle, as in kilim.frag.
        vec2 stitch = mod(floor((qt_TexCoord0 - 0.5) * ubuf.stitches) + floor(ubuf.motifSize * 0.5), ubuf.motifSize);
        float motif = (texture(motifTexture, (stitch + vec2(0.5)) / ubuf.motifSize).r * 255.0 - 128.0) / 127.0;
        color = motif > 0.0 ? mix(color, ubuf.inkColor.rgb, 0.6 * motif) : color * (1.0 + 0.35 * motif);
    }
    fragColor = vec4(color, 1.0) * ubuf.qt_Opacity;
}
