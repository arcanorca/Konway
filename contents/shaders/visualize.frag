#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 aliveColor;
    vec4 deadColor;
    vec4 backgroundColor;
    float contrast;
    float safeMode;
    float safeSaturation;
    float dyingPower;
    vec2 texSize;
    float cellShapeMode;
    float goBoardGrid;
    // The clock, see ../ui/components/ClockTexture.qml.
    vec4 clockArea;
    float clockPitch;
    vec3 clockTurn;
    // Rules that track cells, see life_step.frag: rival families, length of the trails or 0.
    vec2 tracked;
} ubuf;

layout(binding = 1) uniform sampler2D stateTexture;
layout(binding = 2) uniform sampler2D prevStateTexture;
layout(binding = 3) uniform sampler2D clockTexture;

// Rival families wear the cell color and the two colors a third of the way around the
// color circle from it, equally light. Greys have no such colors, so they differ in depth.
vec3 familyColor(float stored)
{
    float k = min(floor(max(stored * 255.0 - 1.0, 0.0) / 254.0 * 3.0), 2.0);
    vec3 color = ubuf.aliveColor.rgb;
    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    vec3 chroma = color - vec3(luma);
    float vivid = smoothstep(0.02, 0.2, max(abs(chroma.r), max(abs(chroma.g), abs(chroma.b))));
    vec3 turned = k < 0.5 ? color : (k < 1.5 ? color.brg : color.gbr);
    float turnedLuma = max(dot(turned, vec3(0.2126, 0.7152, 0.0722)), 0.001);
    turned = turnedLuma > luma ? turned * luma / turnedLuma
        : mix(turned, vec3(1.0), (luma - turnedLuma) / max(1.0 - turnedLuma, 0.001));
    return mix(mix(color, ubuf.deadColor.rgb, k * 0.3), turned, vivid);
}

void main()
{
    vec4 stateSample = texture(stateTexture, qt_TexCoord0);
    float alive = step(0.5, stateSample.r);
    float prevAlive = step(0.5, texture(prevStateTexture, qt_TexCoord0).r);
    float dyingTrail = clamp(stateSample.g, 0.0, 1.0);
    if (ubuf.tracked.y > 0.5) {
        dyingTrail = max(1.0 - (1.0 - stateSample.g) * 255.0 / ubuf.tracked.y, 0.0);
    }
    vec3 aliveColor = ubuf.tracked.x > 0.5 ? familyColor(stateSample.b) : ubuf.aliveColor.rgb;
    float instantDying = (1.0 - alive) * prevAlive;
    float dying = max(dyingTrail, instantDying) * clamp(ubuf.dyingPower, 0.0, 1.0);
    float activity = max(alive, dying);

    vec2 cellUv = fract(qt_TexCoord0 * ubuf.texSize);

    vec2 clockPos = qt_TexCoord0 * ubuf.texSize / ubuf.clockPitch - ubuf.clockArea.xy;
    if (ubuf.clockTurn.z > 0.5 && all(greaterThanEqual(clockPos, vec2(0.0))) && all(lessThan(clockPos, ubuf.clockArea.zw))) {
        vec2 cellIndex = floor(clockPos);
        vec2 roles = floor(texture(clockTexture, (cellIndex + vec2(0.5)) / ubuf.clockArea.zw).rg * 15.0 + 0.5);
        if (roles.x + roles.y > 0.5) {
            // The digits are living cells, see ../ui/lib/clockFace.js. A new time flips each
            // cell in its own moment.
            vec2 change = ubuf.clockTurn.y > 0.5 ? roles : roles.yx;
            float moment = fract(52.9829189 * fract(dot(cellIndex, vec2(0.06711056, 0.00583715))));
            activity = step(7.5, ubuf.clockTurn.x > moment ? change.y : change.x);
            aliveColor = ubuf.aliveColor.rgb;
            cellUv = clockPos - cellIndex;
        }
    }

    vec2 centeredUv = cellUv - vec2(0.5);
    float dist2 = dot(centeredUv, centeredUv);
    float circleMask = 1.0 - smoothstep(0.20, 0.26, dist2);
    float roundedMode = step(0.5, ubuf.cellShapeMode);
    float shapedActivity = activity * mix(1.0, circleMask, roundedMode);

    float centered = (shapedActivity - 0.5) * ubuf.contrast + 0.5;
    float balanced = clamp(centered, 0.0, 1.0);
    vec3 color = mix(ubuf.deadColor.rgb, aliveColor, balanced);
    color = mix(ubuf.backgroundColor.rgb, color, 0.9);

    if (ubuf.goBoardGrid > 0.5) {
        float edgeDist = min(min(cellUv.x, 1.0 - cellUv.x), min(cellUv.y, 1.0 - cellUv.y));
        float gridLine = 1.0 - smoothstep(0.0, 0.06, edgeDist);
        float bgLuma = dot(ubuf.backgroundColor.rgb, vec3(0.2126, 0.7152, 0.0722));
        float lighten = mix(0.10, 0.24, 1.0 - bgLuma);
        vec3 gridColor = mix(ubuf.backgroundColor.rgb, vec3(1.0), lighten);
        float gridAlpha = gridLine * mix(0.24, 0.08, shapedActivity);
        color = mix(color, gridColor, gridAlpha);
    }

    if (ubuf.safeMode > 0.5) {
        float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
        color = mix(vec3(luma), color, clamp(ubuf.safeSaturation, 0.0, 1.0));
    }

    fragColor = vec4(color, 1.0) * ubuf.qt_Opacity;
}
