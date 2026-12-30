#version 440

// Flow: the light field under the cells is smooth, so it is computed once per mesh
// vertex and interpolated instead of being recomputed for every pixel.

layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;

layout(location = 0) out vec2 cellCoord;
layout(location = 1) out vec3 groundColor;
layout(location = 2) out vec3 lightColor;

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
} ubuf;

// OKLCH to sRGB. The hue is in turns.
vec3 oklch(float L, float C, float turns)
{
    float a = C * cos(turns * 6.2831853);
    float b = C * sin(turns * 6.2831853);
    vec3 lms = vec3(L + 0.3963377774 * a + 0.2158037573 * b,
                    L - 0.1055613458 * a - 0.0638541728 * b,
                    L - 0.0894841775 * a - 1.2914855480 * b);
    lms = lms * lms * lms;
    vec3 rgb = vec3(4.0767416621 * lms.x - 3.3077115913 * lms.y + 0.2309699292 * lms.z,
                    -1.2684380046 * lms.x + 2.6097574011 * lms.y - 0.3413193965 * lms.z,
                    -0.0041960863 * lms.x - 0.7034186147 * lms.y + 1.7076147010 * lms.z);
    return pow(clamp(rgb, 0.0, 1.0), vec3(1.0 / 2.2));
}

void main()
{
    cellCoord = qt_MultiTexCoord0 * ubuf.texSize;
    vec2 q = cellCoord / 34.0;
    // Every rate below is a multiple of 0.1, so flowTime can wrap at 20 pi without a jump.
    float t = ubuf.flowTime;
    vec2 w = vec2(0.5) + 0.25 * (sin(vec2(q.x * 1.7 + q.y * 1.1 + t * 2.0, q.y * 1.9 - q.x * 0.8 - t * 1.6))
                               + sin(vec2(q.y * 2.3 - q.x * 0.6 - t * 1.3, q.x * 2.1 + q.y * 0.5 + t * 1.8)));
    float f = 0.5 + 0.25 * (sin(q.x * 0.9 + w.y * 3.6 - t) + sin(q.y * 1.2 + w.x * 3.2 + t * 0.7));
    float hue = 0.02 + f * 1.25 + w.x * 0.35 + t * 0.39788736;

    groundColor = oklch(0.15 + 0.10 * f, 0.045, 0.52 + 0.38 * w.y);
    lightColor = oklch(0.83, 0.125, hue);
    gl_Position = ubuf.qt_Matrix * qt_Vertex;
}
