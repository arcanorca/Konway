#version 440

layout(location = 0) in vec2 cellCoord;
layout(location = 1) in vec3 groundColor;
layout(location = 2) in vec3 lightColor;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float phase;
    vec2 texSize;
    float cellPx;
    float flowTime;
    float colorFromKin;
    float contrast;
    float saturation;
    // The clock, see ../ui/components/ClockTexture.qml.
    vec4 clockArea;
    float clockPitch;
    vec3 clockTurn;
    // Own colors: how many of the tints count, 0 for all hues. A ground with alpha 0 is not used.
    float tints;
    vec4 tint0;
    vec4 tint1;
    vec4 tint2;
    vec4 tint3;
    vec4 ownGround;
} ubuf;

layout(binding = 1) uniform sampler2D stateTexture;
layout(binding = 2) uniform sampler2D clockTexture;

// Size of a cell between two generations: 0 is absent, 1 is full grown.
float cellSize(vec4 cell, float ease)
{
    if (cell.r > 0.5) {
        // Joined another family without ever being gone, see life_step.frag.
        if (cell.r < 0.9 && fract((cell.r - 0.58) * 10.0) > 0.5) {
            return 1.0;
        }
        // 0..3 of 255: born in this generation.
        return cell.g < 0.014 ? ease : 1.0;
    }
    return cell.g > 0.998 ? 1.0 - ease : 0.0;
}

vec3 tintAt(float i)
{
    float k = mod(i + ubuf.tints, ubuf.tints);
    return k < 0.5 ? ubuf.tint0.rgb : (k < 1.5 ? ubuf.tint1.rgb : (k < 2.5 ? ubuf.tint2.rgb : ubuf.tint3.rgb));
}

// The tints in a circle, each pure in the middle of its share. Mixed as light, so that the
// colors in between stay clear. Same in flow.vert.
vec3 tintColor(float turns)
{
    float x = fract(turns) * ubuf.tints - 0.5;
    vec3 a = tintAt(floor(x));
    vec3 b = tintAt(floor(x) + 1.0);
    return sqrt(mix(a * a, b * b, smoothstep(0.0, 1.0, fract(x))));
}

// Fourier fit of oklch(0.83, 0.125, hue): same lightness and chroma as the light field.
vec3 kinColor(float stored)
{
    float turns = max(stored * 255.0 - 1.0, 0.0) / 254.0;
    if (ubuf.tints > 0.5) {
        return tintColor(turns);
    }
    float angle = turns * 6.2831853;
    float c = cos(angle);
    float s = sin(angle);
    return vec3(0.7252, 0.7602, 0.7416)
        + c * vec3(0.3268, -0.1220, -0.0112)
        + s * vec3(0.1300, 0.0004, -0.3238)
        + (2.0 * c * c - 1.0) * vec3(-0.0544, -0.0004, 0.0447)
        + (2.0 * s * c) * vec3(-0.0440, -0.0032, -0.0013);
}

// How much light a cell of the clock gives, see ../ui/lib/clockFace.js: the digits are
// living cells, and the cells beside them glow like a trail. x is the body, y the dust.
vec2 clockLight(float role)
{
    return vec2(role > 7.5 ? 1.0 : 0.0, role > 7.5 ? 0.0 : (role > 6.5 ? 0.35 : (role > 5.5 ? 0.8 : 0.0)));
}

void main()
{
    vec2 cellIndex = clamp(floor(cellCoord), vec2(0.0), ubuf.texSize - vec2(1.0));
    vec4 cell = texture(stateTexture, (cellIndex + vec2(0.5)) / ubuf.texSize);
    vec3 color = groundColor;

    float gone = (1.0 - cell.g) * 255.0 + ubuf.phase;
    if (cell.r > 0.5 || gone < 30.0) {
        float ease = ubuf.phase * ubuf.phase * (3.0 - 2.0 * ubuf.phase);
        float size = cellSize(cell, ease);
        float dist = length(cellCoord - cellIndex - vec2(0.5));
        vec3 light = ubuf.colorFromKin > 0.5 ? kinColor(cell.b) : lightColor;
        if (cell.r > 0.5 && cell.r < 0.9 && ubuf.colorFromKin > 0.5) {
            // Taken over by another family, see life_step.frag: the light changes over.
            float before = (floor((cell.r - 0.58) * 10.0) + 0.5) / 3.0;
            light = mix(kinColor((floor(before * 254.0) + 1.0) / 255.0), light, ease);
        }

        if (cell.r < 0.5) {
            float dust = exp(-gone / 7.0) * (1.0 - smoothstep(0.10, 0.45, dist));
            color = mix(color, light * 0.56, 0.55 * dust);
        }
        if (size > 0.0) {
            float edge = 1.2 / max(ubuf.cellPx, 1.0);
            float radius = 0.44 * sqrt(size);
            float body = (1.0 - smoothstep(radius - edge, radius + edge, dist)) * smoothstep(0.0, 0.15, size);
            color = mix(color, light, body);
        }
    }

    vec2 clockPos = cellCoord / ubuf.clockPitch - ubuf.clockArea.xy;
    if (ubuf.clockTurn.z > 0.5 && all(greaterThanEqual(clockPos, vec2(0.0))) && all(lessThan(clockPos, ubuf.clockArea.zw))) {
        vec2 clockCell = floor(clockPos);
        vec2 roles = floor(texture(clockTexture, (clockCell + vec2(0.5)) / ubuf.clockArea.zw).rg * 15.0 + 0.5);
        if (roles.x + roles.y > 0.5) {
            // Each cell of a new time grows or shrinks in its own moment.
            vec2 change = ubuf.clockTurn.y > 0.5 ? roles : roles.yx;
            float moment = fract(52.9829189 * fract(dot(clockCell, vec2(0.06711056, 0.00583715)))) * 0.7;
            float turned = smoothstep(moment, moment + 0.3, ubuf.clockTurn.x);
            vec2 glow = mix(clockLight(change.x), clockLight(change.y), turned);
            float digit = (change.x < 7.5 || (change.y > 7.5 && turned > 0.5) ? change.y : change.x) - 8.0;
            vec3 light = ubuf.colorFromKin > 0.5 ? kinColor(fract(0.08 + digit * 0.23)) : lightColor;
            float dist = length(clockPos - clockCell - vec2(0.5));
            float edge = 1.2 / max(ubuf.cellPx * ubuf.clockPitch, 1.0);
            float radius = 0.44 * sqrt(glow.x);
            color = mix(color, light * 0.56, 0.55 * glow.y * (1.0 - smoothstep(0.10, 0.45, dist)));
            color = mix(color, light, (1.0 - smoothstep(radius - edge, radius + edge, dist)) * smoothstep(0.0, 0.15, glow.x));
        }
    }

    color = mix(groundColor, color, ubuf.contrast);
    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    color = mix(vec3(luma), color, ubuf.saturation);
    // Half a step of noise keeps the dark gradient free of visible bands.
    color += (fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;
    fragColor = vec4(clamp(color, 0.0, 1.0), 1.0) * ubuf.qt_Opacity;
}
