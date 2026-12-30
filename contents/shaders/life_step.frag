#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 texSize;
    float density;
    float randomSeed;
    float wrapEdges;
    float seedMode;
    float applyStamp;
    float bornMask;
    float surviveMask;
    vec4 clockRect;
    float clockEnabled;
    float clockPad;
    float dyingDecayStep;
    float lineage;
    float lineageEpoch;
    // Beyond birth and survival, see ../ui/lib/rules.js. All of it needs `lineage`.
    vec2 aging;    // steps a spot stays empty after a death, longest life or 0
    vec4 families; // on, hunters that kill, hunters that take over, steps until one hunts
} ubuf;

layout(binding = 1) uniform sampler2D prevState;
layout(binding = 2) uniform sampler2D stampTexture;

// Sine-free hash: sin() of large arguments differs between GPUs.
float hash21(vec2 p)
{
    vec3 p3 = fract(vec3(p.xyx) * 0.1031 + ubuf.randomSeed * 0.0137);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float smoothHashNoise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);

    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));

    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// How long Kilim keeps a dead stitch before it fades, in generations. Same in kilim.frag.
const float HOLD = 3.0;
const float FADE = 4.0;

vec4 sampleCell(vec2 pixel)
{
    vec2 coord = pixel;
    if (ubuf.wrapEdges > 0.5) {
        // Neighbours are at most one cell outside. Avoids mod(), which may round to texSize.
        coord += ubuf.texSize * (vec2(lessThan(coord, vec2(0.0))) - vec2(greaterThanEqual(coord, ubuf.texSize)));
    } else {
        if (coord.x < 0.0 || coord.y < 0.0 || coord.x >= ubuf.texSize.x || coord.y >= ubuf.texSize.y) {
            return vec4(0.0);
        }
    }

    vec2 uv = (coord + vec2(0.5)) / ubuf.texSize;
    return texture(prevState, uv);
}

float isRuleBitSet(float mask, float neighborCount)
{
    // Exact powers of two: exp2() is only approximate on some GPUs, and a result slightly
    // above 8.0 would make every birth fail.
    float bit = 1.0;
    for (int i = 0; i < 8; ++i) {
        if (float(i) + 0.5 < neighborCount) {
            bit *= 2.0;
        }
    }
    float shifted = floor(mask / bit + 0.001);
    return step(1.0, mod(shifted + 0.25, 2.0));
}

// Lineage hue lives in the blue channel as 1..255; 0 means "no hue yet".
float encodeHue(float turns)
{
    return (floor(fract(turns) * 254.0) + 1.0) / 255.0;
}

float decodeHue(float stored)
{
    return max(stored * 255.0 - 1.0, 0.0) / 254.0;
}

// Steps since a living cell was born or taken over. Codes 0 to 3 are all the first step.
float ageOf(vec4 cell)
{
    return max(floor(cell.g * 255.0 + 0.5) - 3.0, 0.0);
}

// Rival families are three hues: 1 in the place of the family, 0 elsewhere. The hunters of
// each family are one place further, so `.yzx` finds them.
vec3 familyOf(float stored)
{
    float k = min(floor(decodeHue(stored) * 3.0), 2.0);
    return vec3(equal(vec3(k), vec3(0.0, 1.0, 2.0)));
}

float familyHue(vec3 family)
{
    return encodeHue((dot(family, vec3(0.0, 1.0, 2.0)) + 0.5) / 3.0);
}

// The family of a new cell with this many neighbours of each.
vec3 familyOfNewborn(vec3 crowd, vec3 before)
{
    vec3 present = step(vec3(0.5), crowd);
    float most = max(crowd.x, max(crowd.y, crowd.z));
    vec3 claims = step(vec3(most - 0.5), crowd);
    if (ubuf.families.y < 0.5 && abs(dot(present, vec3(1.0)) - 2.0) < 0.5) {
        claims = present;
    }
    // Of two claims, that of the hunters counts. Three cancel out.
    vec3 winner = claims * (vec3(1.0) - claims.yzx);
    return dot(winner, vec3(1.0)) > 0.5 ? winner : before;
}

bool isInsideClockIsolation(vec2 pixel)
{
    if (ubuf.clockEnabled < 0.5) {
        return false;
    }
    float pad = max(0.0, ubuf.clockPad);
    float x0 = ubuf.clockRect.x - pad;
    float y0 = ubuf.clockRect.y - pad;
    float x1 = ubuf.clockRect.x + ubuf.clockRect.z + pad;
    float y1 = ubuf.clockRect.y + ubuf.clockRect.w + pad;
    return pixel.x >= x0 && pixel.y >= y0 && pixel.x < x1 && pixel.y < y1;
}

void main()
{
    vec2 pixel = floor(qt_TexCoord0 * ubuf.texSize);
    vec2 prevUv = (pixel + vec2(0.5)) / max(ubuf.texSize, vec2(1.0));
    vec4 prevSample = texture(prevState, prevUv);
    float prevAlive = step(0.5, prevSample.r);
    float prevDying = clamp(prevSample.g, 0.0, 1.0);

    bool trackLineage = ubuf.lineage > 0.5;
    vec2 kin = vec2(0.0);

    bool rivals = trackLineage && ubuf.families.x > 0.5;
    // Seeds and stamps join the family of their place.
    vec3 homeFamily = rivals ? familyOf(encodeHue(smoothHashNoise(pixel / 11.0) * 1.9 + ubuf.lineageEpoch)) : vec3(0.0);
    vec3 family = prevSample.b > 0.002 ? familyOf(prevSample.b) : homeFamily;
    bool takenOver = false;

    float alive;
    if (ubuf.seedMode > 0.5) {
        vec2 uv = (pixel + vec2(0.5)) / max(ubuf.texSize, vec2(1.0));
        vec2 seedOffset = vec2(ubuf.randomSeed * 0.0013, ubuf.randomSeed * 0.0019);

        float largeScale = smoothHashNoise(uv * 9.0 + seedOffset);
        float midScale = smoothHashNoise(uv * 21.0 + seedOffset * 1.7 + vec2(3.7, 11.3));
        float fineScale = hash21(pixel + vec2(17.0, 47.0));

        float organic = largeScale * 0.58 + midScale * 0.30 + fineScale * 0.12;
        float baseThreshold = mix(0.90, 0.42, clamp(ubuf.density, 0.01, 0.90));
        float patchBias = smoothstep(0.40, 0.82, largeScale) * 0.12;
        float threshold = clamp(baseThreshold - patchBias, 0.35, 0.98);
        // Organic patches on top of an even scatter that covers `density` of the grid.
        float scatter = hash21(pixel + vec2(211.0, 89.0));
        alive = (organic > threshold || scatter < ubuf.density) ? 1.0 : 0.0;
    } else {
        float neighbors = 0.0;
        vec3 crowd = vec3(0.0);
        vec3 grown = vec3(0.0);
        for (int oy = -1; oy <= 1; ++oy) {
            for (int ox = -1; ox <= 1; ++ox) {
                if (ox == 0 && oy == 0) {
                    continue;
                }
                vec4 cell = sampleCell(pixel + vec2(float(ox), float(oy)));
                float cellAlive = step(0.5, cell.r);
                neighbors += cellAlive;
                if (rivals) {
                    vec3 theirs = familyOf(cell.b) * cellAlive;
                    crowd += theirs;
                    grown += theirs * step(ubuf.families.w - 0.5, ageOf(cell));
                } else if (trackLineage && cellAlive > 0.5 && cell.b > 0.002) {
                    float angle = decodeHue(cell.b) * 6.2831853;
                    kin += vec2(cos(angle), sin(angle));
                }
            }
        }

        float current = prevAlive;
        float n = clamp(floor(neighbors + 0.5), 0.0, 8.0);
        float born = isRuleBitSet(ubuf.bornMask, n);
        float survive = isRuleBitSet(ubuf.surviveMask, n);
        alive = current > 0.5 ? survive : born;

        if (trackLineage && current > 0.5) {
            if (ubuf.aging.y > 0.5 && ageOf(prevSample) > ubuf.aging.y - 0.5) {
                alive = 0.0;
            }
        } else if (trackLineage && (1.0 - prevDying) * 255.0 < ubuf.aging.x - 0.5) {
            alive = 0.0;
        }
        if (rivals && current > 0.5) {
            vec3 hunter = family.zxy;
            float hunters = dot(grown, hunter);
            if (ubuf.families.y > 0.5 && hunters > ubuf.families.y - 0.5) {
                alive = 0.0;
            } else if (ubuf.families.z > 0.5 && hunters > ubuf.families.z - 0.5) {
                alive = 1.0;
                takenOver = true;
                family = hunter;
            }
        } else if (rivals && alive > 0.5) {
            family = familyOfNewborn(crowd, family);
        }
    }

    if (ubuf.applyStamp > 0.5) {
        // Red = new cell. Blue without red = clear this cell to make room for a pattern.
        vec4 stamp = texture(stampTexture, (pixel + vec2(0.5)) / ubuf.texSize);
        alive = max(alive * (1.0 - step(0.5, stamp.b)), step(0.5, stamp.r));
        if (rivals && stamp.r > 0.5) {
            takenOver = prevAlive > 0.5 && dot(family, homeFamily) < 0.5;
            family = homeFamily;
        }
    }
    if (isInsideClockIsolation(pixel)) {
        alive = 0.0;
    }

    float aliveBinary = step(0.5, alive);
    float decayStep = clamp(ubuf.dyingDecayStep, 0.0, 1.0);
    float decayedDying = max(0.0, prevDying - decayStep);
    float justDied = (1.0 - aliveBinary) * prevAlive;
    float dying = (1.0 - aliveBinary) * max(justDied, decayedDying);

    if (ubuf.seedMode > 0.5) {
        dying = 0.0;
    }

    if (trackLineage) {
        // Green, dead: 255 - generations since death.
        // Green, alive: 0..3 in the generation of birth, then 4 and up, one per generation.
        // The birth value tells how much of an earlier stitch was still showing (3 = all of
        // it), so a cell that blinks can stay on the cloth instead of flashing.
        // Blue: hue. Newborns take the mean hue of their live neighbours plus a small drift;
        // cells that did not grow from neighbours (seeds, stamps) take one from their place.
        float tick = 1.0 / 255.0;
        if (aliveBinary > 0.5) {
            if (prevAlive > 0.5) {
                dying = min(max(prevDying, 3.0 * tick) + tick, 1.0);
            } else {
                float gone = (1.0 - prevDying) * 255.0 + 1.0;
                float left = prevSample.b > 0.002 ? clamp((HOLD + FADE - gone) / FADE, 0.0, 1.0) : 0.0;
                dying = floor(left * 3.0 + 0.5) * tick;
            }
        } else {
            dying = prevAlive > 0.5 ? 1.0 : max(prevDying - tick, 0.0);
        }
        if (takenOver) {
            dying = 3.0 * tick;
        }
        if (ubuf.seedMode > 0.5) {
            dying = 0.0;
        }

        if (rivals) {
            float yarn = ubuf.seedMode > 0.5 ? familyHue(homeFamily)
                : (aliveBinary > 0.5 || prevSample.b > 0.002 ? familyHue(family) : 0.0);
            // Red, alive: 0.6, 0.7 or 0.8 in the generation in which a spot that still shows
            // the first, second or third family joins another one, and 0.05 more if it was
            // alive all along. Else 1.
            float shows = aliveBinary;
            if (aliveBinary > 0.5 && ubuf.seedMode < 0.5 && prevSample.b > 0.002 && dying > 0.5 * tick
                && dying < 3.5 * tick) {
                vec3 before = familyOf(prevSample.b);
                if (dot(before, family) < 0.5) {
                    shows = 0.6 + 0.1 * dot(before, vec3(0.0, 1.0, 2.0)) + 0.05 * prevAlive;
                }
            }
            fragColor = vec4(shows, dying, yarn, 1.0) * ubuf.qt_Opacity;
            return;
        }

        float hue = prevSample.b;
        if (aliveBinary > 0.5 && (prevAlive < 0.5 || hue < 0.5 * tick)) {
            if (dying > 0.5 * tick && dying < 3.5 * tick) {
                // Still on the cloth: keep the hue it had.
                hue = prevSample.b;
            } else if (dot(kin, kin) > 0.01) {
                float drift = (hash21(pixel + vec2(ubuf.lineageEpoch * 61.0, 7.0)) - 0.5) * 0.07;
                hue = encodeHue(atan(kin.y, kin.x) / 6.2831853 + 1.0 + drift);
            } else {
                hue = encodeHue(smoothHashNoise(pixel / 26.0) * 1.9 + ubuf.lineageEpoch);
            }
        }
        fragColor = vec4(aliveBinary, dying, hue, 1.0) * ubuf.qt_Opacity;
        return;
    }

    fragColor = vec4(aliveBinary, dying, 0.0, 1.0) * ubuf.qt_Opacity;
}
