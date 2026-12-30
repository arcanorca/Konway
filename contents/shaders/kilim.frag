#version 440

// Kilim: every cell is a patch of weft-faced weave, coloured by family from five yarns.
// The weave itself is a photograph of real wool tapestry, see ../textures/CREDITS.md.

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
    vec2 motifSize;
    float motifMirrored;
    // The clock, see ../ui/components/ClockTexture.qml.
    vec4 clockArea;
    float clockPitch;
    float clockShown;
} ubuf;

layout(binding = 1) uniform sampler2D stateTexture;
layout(binding = 2) uniform sampler2D woolTexture;
layout(binding = 3) uniform sampler2D motifTexture;
layout(binding = 4) uniform sampler2D clockTexture;

// Same as in life_step.frag.
const float HOLD = 3.0;
const float FADE = 4.0;

// Mixed as light, not as sRGB values: half-faded yarn stays a clear color. mix() can round to
// just below 0 where a channel is 0, and the root of that is black on some GPUs.
vec3 mixLight(vec3 a, vec3 b, float t)
{
    return sqrt(max(mix(a * a, b * b, t), vec3(0.0)));
}

// Weft threads in one repeat of the wool photograph.
const float WOOL_WEFTS = 54.0;

vec3 yarnColor(float stored)
{
    float k = max(stored * 255.0 - 1.0, 0.0) / 254.0 * 5.0;
    if (k < 1.0) return ubuf.yarn0.rgb;
    if (k < 2.0) return ubuf.yarn1.rgb;
    if (k < 3.0) return ubuf.yarn2.rgb;
    if (k < 4.0) return ubuf.yarn3.rgb;
    return ubuf.yarn4.rgb;
}

float lumaOf(vec3 color)
{
    return dot(color, vec3(0.2126, 0.7152, 0.0722));
}

// The yarn of the digits: the first one, unless it is too close to the field to be read.
// Then the one that stands out most, bleached or darkened as far as needed.
vec3 clockInk(vec3 field)
{
    const float ENOUGH = 0.4;
    float back = lumaOf(field);
    vec3 ink = ubuf.yarn0.rgb;
    float apart = abs(lumaOf(ink) - back);
    if (apart < ENOUGH) {
        vec3 yarn = ubuf.yarn1.rgb;
        for (int i = 0; i < 4; ++i) {
            yarn = i == 1 ? ubuf.yarn2.rgb : (i == 2 ? ubuf.yarn3.rgb : (i == 3 ? ubuf.yarn4.rgb : yarn));
            float other = abs(lumaOf(yarn) - back);
            if (other > apart) {
                ink = yarn;
                apart = other;
            }
        }
    }
    if (apart < ENOUGH) {
        float goal = back < 0.5 ? back + ENOUGH : back - ENOUGH;
        float luma = lumaOf(ink);
        ink = goal > luma ? mix(ink, vec3(1.0), (goal - luma) / max(1.0 - luma, 0.001))
            : ink * goal / max(luma, 0.001);
    }
    return ink;
}

// What the clock weaves into a cell, see ../ui/lib/clockFace.js. The panel is a rug of its
// own: a field a shade away from the ground, a border of teeth, and the digits in the
// palest or darkest yarn with a one-stitch outline.
vec3 clockColor(float role, vec3 around)
{
    vec3 ground = ubuf.groundColor.rgb;
    vec3 field = ground * (ground.g > 0.5 ? 1.07 : 0.74);
    if (role < 0.5) return around;
    if (role < 1.5) return field;
    if (role < 2.5) return mix(ground, ubuf.yarn1.rgb, ubuf.contrast);
    if (role < 3.5) return mix(ground, ubuf.yarn2.rgb, ubuf.contrast);
    if (role < 4.5) return field;
    if (role < 5.5) return mix(ground, ubuf.yarn4.rgb, ubuf.contrast);
    if (role < 6.5) return ground * (ground.g > 0.5 ? 0.9 : 0.5);
    if (role < 7.5) return field;
    vec3 ink = clockInk(field);
    if (role > 13.5 && abs(lumaOf(ubuf.yarn1.rgb) - lumaOf(field)) > 0.25) {
        ink = ubuf.yarn1.rgb;
    }
    return mix(ground, ink, ubuf.contrast);
}

void main()
{
    vec2 p = qt_TexCoord0 * ubuf.texSize;

    // Light and shade of the wool, 0.5 on average. Each repeat is moved sideways along a
    // weft, so the same spot never lines up into a pattern. Mipmaps average the weave away
    // when a thread gets too thin to draw, so small cells never shimmer.
    float threads = clamp(floor(ubuf.cellPx / 5.0 + 0.5), 2.0, 6.0);
    vec2 woolPos = p * threads / WOOL_WEFTS;
    woolPos.x += 0.382 * floor(woolPos.y);
    float wool = texture(woolTexture, woolPos).r - 0.5;

    // Yarn bulges over the edge of its cell where the weave does.
    vec2 bulge = vec2(0.22, 0.14) * wool;
    vec2 clockPos = (p + bulge * min(ubuf.clockPitch, 1.0)) / ubuf.clockPitch - ubuf.clockArea.xy;
    p += bulge;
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
    // Ground pattern, one texel per cell, repeated from the middle of the screen: 1 is the
    // drawing, 0 the plain ground and below 0 the filling. A zero size means no pattern.
    float motif = 0.0;
    if (ubuf.motifSize.x > 0.5) {
        vec2 stitch = cellIndex - floor(ubuf.texSize * 0.5);
        // A mirrored pattern turns its left half towards the left.
        if (ubuf.motifMirrored > 0.5) stitch.x = abs(stitch.x);
        stitch = mod(stitch, ubuf.motifSize);
        motif = (texture(motifTexture, (stitch + vec2(0.5)) / ubuf.motifSize).r * 255.0 - 128.0) / 127.0;
    }
    // The pattern is lighter than a dark ground and a little darker than a pale one.
    vec3 ground = ubuf.groundColor.rgb;
    float lift = 0.3 - 0.48 * ground.g;
    // Without a least amount it would vanish on grounds between the two.
    lift = lift < 0.0 ? min(lift, -0.12) : max(lift, 0.12);
    ground *= 1.0 + lift * motif;
    vec3 yarn = mix(ground, yarnColor(cell.b), ubuf.contrast);
    if (cell.r > 0.5 && cell.r < 0.9) {
        // The stitch still shows the family it had before, see life_step.frag.
        float before = (floor((cell.r - 0.58) * 10.0) + 0.5) / 3.0;
        vec3 old = mix(ground, yarnColor((floor(before * 254.0) + 1.0) / 255.0), ubuf.contrast);
        yarn = mixLight(old, yarn, ease);
    }
    vec3 color = mixLight(ground, yarn, cover);

    if (ubuf.clockShown > 0.5 && all(greaterThanEqual(clockPos, vec2(0.0))) && all(lessThan(clockPos, ubuf.clockArea.zw))) {
        vec2 clockCell = floor(clockPos);
        float role = floor(texture(clockTexture, (clockCell + vec2(0.5)) / ubuf.clockArea.zw).r * 15.0 + 0.5);
        if (role > 0.5) {
            color = clockColor(role, color);
        }
    }
    color *= 1.0 + 0.04 * abrash;

    // The same relief looks stronger on pale wool, so it is eased there.
    color *= 1.0 + (1.15 - 0.8 * ubuf.groundColor.g) * wool;

    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    color = mix(vec3(luma), color, ubuf.saturation);
    fragColor = vec4(clamp(color, 0.0, 1.0), 1.0) * ubuf.qt_Opacity;
}
