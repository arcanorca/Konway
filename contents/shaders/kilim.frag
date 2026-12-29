#version 440

// Kilim: every cell is a patch of weft-faced weave, coloured by family from five yarns.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float phase;
    vec2 texSize;
    float cellPx;
    float contrast;
    float saturation;
    vec4 groundColor;
    vec4 yarn0;
    vec4 yarn1;
    vec4 yarn2;
    vec4 yarn3;
    vec4 yarn4;
} ubuf;

layout(binding = 1) uniform sampler2D stateTexture;

// Same as in life_step.frag.
const float HOLD = 3.0;
const float FADE = 4.0;

vec3 yarnColor(float stored)
{
    float k = max(stored * 255.0 - 1.0, 0.0) / 254.0 * 5.0;
    if (k < 1.0) return ubuf.yarn0.rgb;
    if (k < 2.0) return ubuf.yarn1.rgb;
    if (k < 3.0) return ubuf.yarn2.rgb;
    if (k < 4.0) return ubuf.yarn3.rgb;
    return ubuf.yarn4.rgb;
}

void main()
{
    vec2 p = qt_TexCoord0 * ubuf.texSize;
    vec2 cellIndex = clamp(floor(p), vec2(0.0), ubuf.texSize - vec2(1.0));
    vec4 cell = texture(stateTexture, (cellIndex + vec2(0.5)) / ubuf.texSize);
    float ease = ubuf.phase * ubuf.phase * (3.0 - 2.0 * ubuf.phase);

    // Most cells of a busy area are born and die again within a few generations. Drawing
    // each of these changes flickers, so a dead stitch stays for HOLD generations and fades
    // over the next FADE. A cell reborn meanwhile continues from what is still showing.
    float cover;
    if (cell.r > 0.5) {
        float code = cell.g * 255.0;
        cover = code < 3.5 ? mix(floor(code + 0.5) / 3.0, 1.0, ease) : 1.0;
    } else {
        float gone = (1.0 - cell.g) * 255.0 + ubuf.phase;
        cover = 1.0 - smoothstep(HOLD, HOLD + FADE, gone);
    }

    // Abrash: slow bands where one dye bath ends and the next begins.
    float abrash = 0.5 * sin(p.y * 0.19 + 1.0) + 0.5 * sin(p.y * 0.071 + 0.6 * sin(p.x * 0.03));
    vec3 ground = ubuf.groundColor.rgb;
    vec3 yarn = mix(ground, yarnColor(cell.b), ubuf.contrast);
    // Mixed as light, not as sRGB values: half-faded yarn stays a clear color.
    vec3 color = sqrt(mix(ground * ground, yarn * yarn, cover)) * (1.0 + 0.04 * abrash);

    // Weft threads run across, passing over the warps in brick order. The relief fades
    // out when a thread gets too thin to draw, so small cells never shimmer.
    float threads = clamp(floor(ubuf.cellPx / 5.0 + 0.5), 2.0, 6.0);
    float detail = smoothstep(1.5, 3.6, ubuf.cellPx / threads);
    if (detail > 0.0) {
        // The same relief looks stronger on pale wool, so it is eased there.
        float depth = 0.34 - 0.14 * ground.g;
        float across = p.y * threads + 0.16 * sin(p.x * 1.1 + 0.7 * sin(p.y * 0.9));
        float row = floor(across);
        float along = p.x * 1.5 + 0.5 * mod(row, 2.0);
        float bead = floor(along);
        vec2 local = vec2(along - bead, across - row) - vec2(0.5);
        float relief = 0.22 - 1.1 * local.x * local.x - 1.5 * local.y * local.y;
        float fibre = fract(sin(bead * 12.9898 + row * 78.233) * 437.5853) - 0.5;
        color *= 1.0 + detail * (depth * relief + 0.07 * fibre - 0.05 * local.y);
    }

    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    color = mix(vec3(luma), color, ubuf.saturation);
    fragColor = vec4(clamp(color, 0.0, 1.0), 1.0) * ubuf.qt_Opacity;
}
