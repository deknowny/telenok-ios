// The avatar editor's «Tools» tab: PGPhotoToolComposer's composed fragment shader ported from GLSL to Metal
// (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/PGPhotoToolComposer.m:11-160, :264-330 and each
// shader tool's -parameters / -ancillaryShaderString / -shaderString: PGCurvesTool.m:342-430, PGHighlightsTool.m,
// PGContrastTool.m, PGFadeTool.m, PGSaturationTool.m, PGTintTool.m, PGExposureTool.m, PGWarmthTool.m, PGGrainTool.m,
// PGVignetteTool.m). Order, constants and formulas are the stock's (TlkAvatarToolsRules.shaderChain); precision as
// the stock ran on Apple GPUs: lowp/mediump → half, highp → float. The uniforms' values come from
// TlkAvatarToolsRules.parameter(_:value:).

#include <metal_stdlib>
using namespace metal;

struct TlkAvatarToolsVertexOut {
    float4 position [[position]];
    float2 texCoord;
};

// GPUImage's full-screen quad (GPUImageFilter.m imageVertices, noRotation texture coordinates): texCoord (0, 0) is
// the image's first row.
vertex TlkAvatarToolsVertexOut tlkAvatarToolsVertex(uint vid [[vertex_id]]) {
    const float2 positions[4] = { float2(-1.0, -1.0), float2(1.0, -1.0), float2(-1.0, 1.0), float2(1.0, 1.0) };
    const float2 coords[4] = { float2(0.0, 1.0), float2(1.0, 1.0), float2(0.0, 0.0), float2(1.0, 0.0) };
    TlkAvatarToolsVertexOut out;
    out.position = float4(positions[vid], 0.0, 1.0);
    out.texCoord = coords[vid];
    return out;
}

// The composer's uniforms (`aspectRatio`, `width`, `height`, PGPhotoToolFilter :166-200) and each tool's parameter,
// in the shader's order. Colours are the tint tool's `setColorValue:` (r, g, b).
struct TlkAvatarToolsUniforms {
    float aspectRatio;
    float width;
    float height;
    float skipTone;
    float shadows;
    float highlights;
    float contrast;
    float fadeAmount;
    float saturation;
    float shadowsTintIntensity;
    float highlightsTintIntensity;
    float exposure;
    float warmth;
    float grain;
    float vignette;
    float _padding;
    packed_float3 shadowsTintColor;
    packed_float3 highlightsTintColor;
};

// PGCurvesTool `-parameters` (:342-354): four arrays of PGCurveGranularity × PGCurveDataStep = 200 values.
struct TlkAvatarToolsCurves {
    float rgbCurveValues[200];
    float redCurveValues[200];
    float greenCurveValues[200];
    float blueCurveValues[200];
};

// MARK: - PGPhotoToolAncillaryShaderString (PGPhotoToolComposer.m:11-160), the functions the tools use

static float3 tlkRgbToHsl(float3 color) {
    float3 hsl;
    float fmin = min(min(color.r, color.g), color.b);
    float fmax = max(max(color.r, color.g), color.b);
    float delta = fmax - fmin;

    hsl.z = (fmax + fmin) / 2.0;

    if (delta == 0.0) {
        hsl.x = 0.0;
        hsl.y = 0.0;
    } else {
        if (hsl.z < 0.5) {
            hsl.y = delta / (fmax + fmin);
        } else {
            hsl.y = delta / (2.0 - fmax - fmin);
        }

        float deltaR = (((fmax - color.r) / 6.0) + (delta / 2.0)) / delta;
        float deltaG = (((fmax - color.g) / 6.0) + (delta / 2.0)) / delta;
        float deltaB = (((fmax - color.b) / 6.0) + (delta / 2.0)) / delta;

        // GLSL leaves hsl.x unset when no branch matches; ours starts it at 0.
        hsl.x = 0.0;
        if (color.r == fmax) {
            hsl.x = deltaB - deltaG;
        } else if (color.g == fmax) {
            hsl.x = (1.0 / 3.0) + deltaR - deltaB;
        } else if (color.b == fmax) {
            hsl.x = (2.0 / 3.0) + deltaG - deltaR;
        }

        if (hsl.x < 0.0) {
            hsl.x += 1.0;
        } else if (hsl.x > 1.0) {
            hsl.x -= 1.0;
        }
    }
    return hsl;
}

static float tlkHueToRgb(float f1, float f2, float hue) {
    if (hue < 0.0) {
        hue += 1.0;
    } else if (hue > 1.0) {
        hue -= 1.0;
    }
    float res;
    if ((6.0 * hue) < 1.0) {
        res = f1 + (f2 - f1) * 6.0 * hue;
    } else if ((2.0 * hue) < 1.0) {
        res = f2;
    } else if ((3.0 * hue) < 2.0) {
        res = f1 + (f2 - f1) * ((2.0 / 3.0) - hue) * 6.0;
    } else {
        res = f1;
    }
    return res;
}

static float3 tlkHslToRgb(float3 hsl) {
    float3 rgb;
    if (hsl.y == 0.0) {
        rgb = float3(hsl.z);
    } else {
        float f2;
        if (hsl.z < 0.5) {
            f2 = hsl.z * (1.0 + hsl.y);
        } else {
            f2 = (hsl.z + hsl.y) - (hsl.y * hsl.z);
        }
        float f1 = 2.0 * hsl.z - f2;
        rgb.r = tlkHueToRgb(f1, f2, hsl.x + (1.0 / 3.0));
        rgb.g = tlkHueToRgb(f1, f2, hsl.x);
        rgb.b = tlkHueToRgb(f1, f2, hsl.x - (1.0 / 3.0));
    }
    return rgb;
}

static float tlkGetLuma(float3 rgbP) {
    return (0.299 * rgbP.r) + (0.587 * rgbP.g) + (0.114 * rgbP.b);
}

static float3 tlkRgbToYuv(float3 inP) {
    float3 outP;
    outP.r = tlkGetLuma(inP);
    outP.g = (1.0 / 1.772) * (inP.b - outP.r);
    outP.b = (1.0 / 1.402) * (inP.r - outP.r);
    return outP;
}

static half3 tlkYuvToRgb(float3 inP) {
    float y = inP.r;
    float u = inP.g;
    float v = inP.b;
    half3 outP;
    outP.r = half(1.402 * v + y);
    outP.g = half(y - (0.299 * 1.402 / 0.587) * v - (0.114 * 1.772 / 0.587) * u);
    outP.b = half(1.772 * u + y);
    return outP;
}

static half tlkEaseInOutSigmoid(half value, half strength) {
    half t = 1.0h / (1.0h - strength);
    if (value > 0.5h) {
        return 1.0h - pow(2.0h - 2.0h * value, t) * 0.5h;
    } else {
        return pow(2.0h * value, t) * 0.5h;
    }
}

// MARK: - PGCurvesTool (:356-405)

static half3 tlkApplyLuminanceCurve(half3 pixel, constant TlkAvatarToolsCurves &curves) {
    int index = int(clamp(pixel.z / half(1.0 / 200.0), 0.0h, 199.0h));
    float value = half(curves.rgbCurveValues[index]);

    float grayscale = (smoothstep(0.0, 0.1, float(pixel.z)) * (1.0 - smoothstep(0.8, 1.0, float(pixel.z))));
    float saturation = mix(0.0, float(pixel.y), grayscale);
    pixel.y = half(saturation);
    pixel.z = half(value);
    return pixel;
}

static half3 tlkApplyRGBCurve(half3 pixel, constant TlkAvatarToolsCurves &curves) {
    int index = int(clamp(pixel.r / half(1.0 / 200.0), 0.0h, 199.0h));
    float value = half(curves.redCurveValues[index]);
    pixel.r = half(value);

    index = int(clamp(pixel.g / half(1.0 / 200.0), 0.0h, 199.0h));
    value = half(curves.greenCurveValues[index]);
    pixel.g = half(clamp(value, 0.0, 1.0));

    index = int(clamp(pixel.b / half(1.0 / 200.0), 0.0h, 199.0h));
    value = half(curves.blueCurveValues[index]);
    pixel.b = half(clamp(value, 0.0, 1.0));

    return pixel;
}

// MARK: - PGFadeTool (:61-89)

static float3 tlkFadeAdjust(float3 color, float fadeVal) {
    float3 co1 = float3(-0.9772);
    float3 co2 = float3(1.708);
    float3 co3 = float3(-0.1603);
    float3 co4 = float3(0.2878);

    float3 comp1 = co1 * pow(color, float3(3.0));
    float3 comp2 = co2 * pow(color, float3(2.0));
    float3 comp3 = co3 * color;
    float3 comp4 = co4;

    float3 finalComponent = comp1 + comp2 + comp3 + comp4;
    float3 difference = finalComponent - color;
    float3 scalingValue = float3(0.9);

    float3 faded = color + (difference * scalingValue);

    return (color * (1.0 - fadeVal)) + (faded * fadeVal);
}

// MARK: - PGTintTool (:217-256)

static half3 tlkTintRaiseShadowsCurve(half3 color) {
    float3 co1 = float3(-0.003671);
    float3 co2 = float3(0.3842);
    float3 co3 = float3(0.3764);
    float3 co4 = float3(0.2515);

    float3 comp1 = co1 * float3(pow(color, half3(3.0h)));
    float3 comp2 = co2 * float3(pow(color, half3(2.0h)));
    float3 comp3 = co3 * float3(color);
    float3 comp4 = co4;

    return half3(comp1 + comp2 + comp3 + comp4);
}

static half3 tlkTintShadows(half3 texel, half3 tintColor, half tintAmount) {
    float3 raisedShadows = float3(tlkTintRaiseShadowsCurve(texel));

    float3 tintedShadows = mix(float3(texel), raisedShadows, float3(tintColor));
    float3 tintedShadowsWithAmount = mix(float3(texel), tintedShadows, float(tintAmount));

    return half3(clamp(tintedShadowsWithAmount, 0.0, 1.0));
}

static half3 tlkTintHighlights(half3 texel, half3 tintColor, half tintAmount) {
    half3 loweredHighlights = half3(1.0h) - tlkTintRaiseShadowsCurve(half3(1.0h) - texel);

    half3 tintedHighlights = mix(texel, loweredHighlights, (half3(1.0h) - tintColor));
    half3 tintedHighlightsWithAmount = mix(texel, tintedHighlights, tintAmount);

    return clamp(tintedHighlightsWithAmount, 0.0h, 1.0h);
}

// MARK: - PGGrainTool (:67-138)

static float4 tlkRnm(float2 tc) {
    float noise = sin(dot(tc, float2(12.9898, 78.233))) * 43758.5453;

    float noiseR = fract(noise) * 2.0 - 1.0;
    float noiseG = fract(noise * 1.2154) * 2.0 - 1.0;
    float noiseB = fract(noise * 1.3453) * 2.0 - 1.0;
    float noiseA = fract(noise * 1.3647) * 2.0 - 1.0;

    return float4(noiseR, noiseG, noiseB, noiseA);
}

static float tlkFade(float t) {
    return t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
}

static float tlkPnoise3D(float3 p, float permTexUnit, float permTexUnitHalf) {
    float3 pi = permTexUnit * floor(p) + permTexUnitHalf;
    float3 pf = fract(p);

    float perm00 = tlkRnm(pi.xy).a;
    float3 grad000 = tlkRnm(float2(perm00, pi.z)).rgb * 4.0 - 1.0;
    float n000 = dot(grad000, pf);
    float3 grad001 = tlkRnm(float2(perm00, pi.z + permTexUnit)).rgb * 4.0 - 1.0;
    float n001 = dot(grad001, pf - float3(0.0, 0.0, 1.0));

    float perm01 = tlkRnm(pi.xy + float2(0.0, permTexUnit)).a;
    float3 grad010 = tlkRnm(float2(perm01, pi.z)).rgb * 4.0 - 1.0;
    float n010 = dot(grad010, pf - float3(0.0, 1.0, 0.0));
    float3 grad011 = tlkRnm(float2(perm01, pi.z + permTexUnit)).rgb * 4.0 - 1.0;
    float n011 = dot(grad011, pf - float3(0.0, 1.0, 1.0));

    float perm10 = tlkRnm(pi.xy + float2(permTexUnit, 0.0)).a;
    float3 grad100 = tlkRnm(float2(perm10, pi.z)).rgb * 4.0 - 1.0;
    float n100 = dot(grad100, pf - float3(1.0, 0.0, 0.0));
    float3 grad101 = tlkRnm(float2(perm10, pi.z + permTexUnit)).rgb * 4.0 - 1.0;
    float n101 = dot(grad101, pf - float3(1.0, 0.0, 1.0));

    float perm11 = tlkRnm(pi.xy + float2(permTexUnit, permTexUnit)).a;
    float3 grad110 = tlkRnm(float2(perm11, pi.z)).rgb * 4.0 - 1.0;
    float n110 = dot(grad110, pf - float3(1.0, 1.0, 0.0));
    float3 grad111 = tlkRnm(float2(perm11, pi.z + permTexUnit)).rgb * 4.0 - 1.0;
    float n111 = dot(grad111, pf - float3(1.0, 1.0, 1.0));

    float4 n_x = mix(float4(n000, n001, n010, n011), float4(n100, n101, n110, n111), tlkFade(pf.x));
    float2 n_xy = mix(n_x.xy, n_x.zw, tlkFade(pf.y));
    float n_xyz = mix(n_xy.x, n_xy.y, tlkFade(pf.z));
    return n_xyz;
}

static half2 tlkCoordRot(half2 tc, half angle) {
    half rotX = ((tc.x * 2.0h - 1.0h) * cos(angle)) - ((tc.y * 2.0h - 1.0h) * sin(angle));
    half rotY = ((tc.y * 2.0h - 1.0h) * cos(angle)) + ((tc.x * 2.0h - 1.0h) * sin(angle));
    rotX = rotX * 0.5h + 0.5h;
    rotY = rotY * 0.5h + 0.5h;
    return half2(rotX, rotY);
}

// MARK: - The composed main (PGPhotoToolComposer.m:316-327, fragments in TlkAvatarToolsRules.shaderChain order)

fragment half4 tlkAvatarToolsFragment(TlkAvatarToolsVertexOut in [[stage_in]],
                                      texture2d<half> sourceImage [[texture(0)]],
                                      constant TlkAvatarToolsUniforms &u [[buffer(0)]],
                                      constant TlkAvatarToolsCurves &curves [[buffer(1)]]) {
    // GPUImageFramebuffer's texture options: GL_LINEAR, GL_CLAMP_TO_EDGE.
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    float2 texCoord = in.texCoord;

    half4 source = sourceImage.sample(linearSampler, texCoord);
    half4 result = source;
    const half toolEpsilon = 0.005h;

    // The lowp/mediump uniforms.
    half skipTone = half(u.skipTone);
    half shadows = half(u.shadows);
    half highlights = half(u.highlights);
    half contrast = half(u.contrast);
    half fadeAmount = half(u.fadeAmount);
    half saturation = half(u.saturation);
    half shadowsTintIntensity = half(u.shadowsTintIntensity);
    half highlightsTintIntensity = half(u.highlightsTintIntensity);
    half3 shadowsTintColor = half3(float3(u.shadowsTintColor));
    half3 highlightsTintColor = half3(float3(u.highlightsTintColor));
    half exposure = half(u.exposure);
    half warmth = half(u.warmth);
    half grain = half(u.grain);
    half vignette = half(u.vignette);
    // Consts (PGSaturationTool.m:46, PGHighlightsTool.m:46, PGGrainTool.m:47-49).
    const half3 satLuminanceWeighting = half3(0.2126h, 0.7152h, 0.0722h);
    const half3 hsLuminanceWeighting = half3(0.3h, 0.3h, 0.3h);
    const half permTexUnit = half(1.0 / 256.0);
    const half permTexUnitHalf = half(0.5 / 256.0);
    const half grainsize = 2.3h;

    // Curves (order 1).
    if (skipTone < toolEpsilon) {
        result = half4(tlkApplyRGBCurve(half3(tlkHslToRgb(float3(tlkApplyLuminanceCurve(half3(tlkRgbToHsl(float3(result.rgb))), curves)))), curves), result.a);
    }

    // Shadows (order 4) has no fragment; highlights (order 5) reads both.
    {
        half hsLuminance = dot(result.rgb, hsLuminanceWeighting);
        half shadow = clamp((pow(hsLuminance, 1.0h / shadows) + (-0.76h) * pow(hsLuminance, 2.0h / shadows)) - hsLuminance, 0.0h, 1.0h);
        half highlight = clamp((1.0h - (pow(1.0h - hsLuminance, 1.0h / (2.0h - highlights)) + (-0.8h) * pow(1.0h - hsLuminance, 2.0h / (2.0h - highlights)))) - hsLuminance, -1.0h, 0.0h);
        half3 hsresult = half3(0.0h) + ((hsLuminance + shadow + highlight) - 0.0h) * ((result.rgb - half3(0.0h)) / (hsLuminance - 0.0h));

        half contrastedLuminance = ((hsLuminance - 0.5h) * 1.5h) + 0.5h;
        half whiteInterp = contrastedLuminance * contrastedLuminance * contrastedLuminance;
        half whiteTarget = clamp(highlights, 1.0h, 2.0h) - 1.0h;
        hsresult = mix(hsresult, half3(1.0h), whiteInterp * whiteTarget);

        half invContrastedLuminance = 1.0h - contrastedLuminance;
        half blackInterp = invContrastedLuminance * invContrastedLuminance * invContrastedLuminance;
        half blackTarget = 1.0h - clamp(shadows, 0.0h, 1.0h);
        hsresult = mix(hsresult, half3(0.0h), blackInterp * blackTarget);

        result = half4(hsresult.rgb, result.a);
    }

    // Contrast (order 6).
    result = half4(clamp(((result.rgb - half3(0.5h)) * contrast + half3(0.5h)), 0.0h, 1.0h), result.a);

    // Fade (order 7).
    if (abs(fadeAmount) > toolEpsilon) {
        result.rgb = half3(tlkFadeAdjust(float3(result.rgb), float(fadeAmount)));
    }

    // Saturation (order 8).
    {
        half satLuminance = dot(result.rgb, satLuminanceWeighting);
        half3 greyScaleColor = half3(satLuminance);
        result = half4(clamp(mix(greyScaleColor, result.rgb, saturation), 0.0h, 1.0h), result.a);
    }

    // Tint (order 9).
    if (abs(shadowsTintIntensity) > toolEpsilon) {
        result.rgb = tlkTintShadows(result.rgb, shadowsTintColor, shadowsTintIntensity * 2.0h);
    }
    if (abs(highlightsTintIntensity) > toolEpsilon) {
        result.rgb = tlkTintHighlights(result.rgb, highlightsTintColor, highlightsTintIntensity * 2.0h);
    }

    // Exposure (order 10).
    if (abs(exposure) > toolEpsilon) {
        half mag = exposure * 1.045h;
        half exppower = 1.0h + abs(mag);
        if (mag < 0.0h) {
            exppower = 1.0h / exppower;
        }
        result.r = 1.0h - pow((1.0h - result.r), exppower);
        result.g = 1.0h - pow((1.0h - result.g), exppower);
        result.b = 1.0h - pow((1.0h - result.b), exppower);
    }

    // Warmth (order 11).
    if (abs(warmth) > toolEpsilon) {
        float3 yuvVec;
        if (warmth > 0.0h) {
            yuvVec = float3(0.1765, -0.1255, 0.0902);
        } else {
            yuvVec = -float3(0.0588, 0.1569, -0.1255);
        }
        float3 yuvColor = tlkRgbToYuv(float3(result.rgb));
        float luma = yuvColor.r;
        float curveScale = sin(luma * 3.14159);
        yuvColor += 0.375 * float(warmth) * curveScale * yuvVec;
        result.rgb = tlkYuvToRgb(yuvColor);
    }

    // Grain (order 12).
    if (abs(grain) > toolEpsilon) {
        float3 rotOffset = float3(1.425, 3.892, 5.835);
        float2 rotCoordsR = float2(tlkCoordRot(half2(texCoord), half(rotOffset.x)));
        float3 noise = float3(tlkPnoise3D(float3(rotCoordsR * float2(u.width / float(grainsize), u.height / float(grainsize)), 0.0), float(permTexUnit), float(permTexUnitHalf)));

        half3 lumcoeff = half3(0.299h, 0.587h, 0.114h);
        half luminance = dot(result.rgb, lumcoeff);
        // GLSL smoothstep(0.2, 0.0, x) with the edges reversed, as the GPU evaluated it (Metal leaves edge0 > edge1
        // undefined): t = clamp((x - 0.2) / (0.0 - 0.2), 0, 1), t² (3 − 2t).
        half lumT = clamp((luminance - 0.2h) / (0.0h - 0.2h), 0.0h, 1.0h);
        half lum = lumT * lumT * (3.0h - 2.0h * lumT);
        lum += luminance;

        noise = mix(noise, float3(0.0), float(pow(lum, 4.0h)));
        result.rgb = result.rgb + half3(noise * float(grain));
    }

    // Vignette (order 13).
    if (abs(vignette) > toolEpsilon) {
        const half midpoint = 0.7h;
        const half fuzziness = 0.62h;

        half radDist = half(length(texCoord - 0.5) / sqrt(0.5));
        half mag = tlkEaseInOutSigmoid(radDist * midpoint, fuzziness) * vignette * 0.645h;
        result.rgb = mix(pow(result.rgb, half3(1.0h / (1.0h - mag))), half3(0.0h), mag * mag);
    }

    return result;
}

// MARK: - PGPhotoSharpenPass (PGPhotoSharpenPass.m:6-73, PGSharpenFilter :75-121), before the composer
// (TlkAvatarToolsRules.passChain). The vertex shader's neighbours one texel apart (`imageWidthFactor` = 1 / width,
// `imageHeightFactor` = 1 / height), centre × (1 + 4 · sharpness) less the four neighbours × sharpness; alpha from
// the bottom neighbour as the stock. `sharpness` = TlkAvatarToolsRules.parameter(.sharpen, value:).

struct TlkAvatarSharpenVertexOut {
    float4 position [[position]];
    float2 texCoord;
    float2 leftTexCoord;
    float2 rightTexCoord;
    float2 topTexCoord;
    float2 bottomTexCoord;
    float centerMultiplier;
    float edgeMultiplier;
};

struct TlkAvatarSharpenUniforms {
    float imageWidthFactor;
    float imageHeightFactor;
    float sharpness;
};

vertex TlkAvatarSharpenVertexOut tlkAvatarSharpenVertex(uint vid [[vertex_id]], constant TlkAvatarSharpenUniforms &u [[buffer(0)]]) {
    const float2 positions[4] = { float2(-1.0, -1.0), float2(1.0, -1.0), float2(-1.0, 1.0), float2(1.0, 1.0) };
    const float2 coords[4] = { float2(0.0, 1.0), float2(1.0, 1.0), float2(0.0, 0.0), float2(1.0, 0.0) };
    float2 inputTexCoord = coords[vid];
    float2 widthStep = float2(u.imageWidthFactor, 0.0);
    float2 heightStep = float2(0.0, u.imageHeightFactor);
    TlkAvatarSharpenVertexOut out;
    out.position = float4(positions[vid], 0.0, 1.0);
    out.texCoord = inputTexCoord;
    out.leftTexCoord = inputTexCoord - widthStep;
    out.rightTexCoord = inputTexCoord + widthStep;
    out.topTexCoord = inputTexCoord + heightStep;
    out.bottomTexCoord = inputTexCoord - heightStep;
    out.centerMultiplier = 1.0 + 4.0 * u.sharpness;
    out.edgeMultiplier = u.sharpness;
    return out;
}

fragment half4 tlkAvatarSharpenFragment(TlkAvatarSharpenVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    float3 textureColor = float3(sourceImage.sample(linearSampler, in.texCoord).rgb);
    float3 leftTextureColor = float3(sourceImage.sample(linearSampler, in.leftTexCoord).rgb);
    float3 rightTextureColor = float3(sourceImage.sample(linearSampler, in.rightTexCoord).rgb);
    float3 topTextureColor = float3(sourceImage.sample(linearSampler, in.topTexCoord).rgb);
    float3 bottomTextureColor = float3(sourceImage.sample(linearSampler, in.bottomTexCoord).rgb);
    float3 rgb = textureColor * in.centerMultiplier - (leftTextureColor * in.edgeMultiplier + rightTextureColor * in.edgeMultiplier + topTextureColor * in.edgeMultiplier + bottomTextureColor * in.edgeMultiplier);
    return half4(half3(rgb), sourceImage.sample(linearSampler, in.bottomTexCoord).a);
}

// MARK: - PGPhotoEnhancePass (PGPhotoEnhanceColorConversionFilter.m:5-26, PGPhotoEnhanceInterpolationFilter.m:5-55),
// first in the pass chain (TlkAvatarToolsRules.passChain). `highp` → float. The image goes to HSV in an 8-bit target;
// TlkAvatarEnhanceRules.lut builds the 256 × 16 LUT from its value byte; the interpolation fragment blends the four
// nearest tiles' CDFs (the LUT sampled linearly, clamped, as GPUImage's default texture options).

static float3 tlkEnhanceRgbToHsv(float3 c) {
    float4 K = float4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
    float4 p = c.g < c.b ? float4(c.bg, K.wz) : float4(c.gb, K.xy);
    float4 q = c.r < p.x ? float4(p.xyw, c.r) : float4(c.r, p.yzx);

    float d = q.x - min(q.w, q.y);
    float e = 1.0e-10;
    return float3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

static float3 tlkEnhanceHsvToRgb(float3 c) {
    float4 K = float4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    float3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

fragment float4 tlkAvatarEnhanceToHsvFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<float> sourceImage [[texture(0)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    float4 texel = sourceImage.sample(linearSampler, in.texCoord);
    return float4(tlkEnhanceRgbToHsv(texel.rgb), texel.a);
}

static float tlkEnhanceValue(float value, float2 texCoord, texture2d<float> lut) {
    constexpr sampler lutSampler(filter::linear, address::clamp_to_edge);
    const float2 offset = float2(0.001953125, 0.03125); // float2(0.5 / 256.0, 0.5 / 16.0)
    value = value + offset.x;

    float2 coord = (clamp(texCoord, 0.125, 1.0 - 0.125001) - 0.125) * 4.0;
    float2 frac = fract(coord);
    coord = floor(coord); // float2(0..3, 0..3)

    // 1.0 / 16.0 = 0.0625
    float p00 = float(coord.y * 4.0 + coord.x) * 0.0625 + offset.y;
    float p01 = float(coord.y * 4.0 + coord.x + 1.0) * 0.0625 + offset.y;
    float p10 = float((coord.y + 1.0) * 4.0 + coord.x) * 0.0625 + offset.y;
    float p11 = float((coord.y + 1.0) * 4.0 + coord.x + 1.0) * 0.0625 + offset.y;

    float3 c00 = lut.sample(lutSampler, float2(value, p00)).rgb;
    float3 c01 = lut.sample(lutSampler, float2(value, p01)).rgb;
    float3 c10 = lut.sample(lutSampler, float2(value, p10)).rgb;
    float3 c11 = lut.sample(lutSampler, float2(value, p11)).rgb;

    // r - cdf, g - cdfMin, b - cdfMax
    float c1 = ((c00.r - c00.g) / (c00.b - c00.g));
    float c2 = ((c01.r - c01.g) / (c01.b - c01.g));
    float c3 = ((c10.r - c10.g) / (c10.b - c10.g));
    float c4 = ((c11.r - c11.g) / (c11.b - c11.g));

    float c1_2 = mix(c1, c2, frac.x);
    float c3_4 = mix(c3, c4, frac.x);

    return mix(c1_2, c3_4, frac.y);
}

// `intensity` = TlkAvatarToolsRules.parameter(.enhance, value:) (value / 100).
fragment float4 tlkAvatarEnhanceFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<float> sourceImage [[texture(0)]], texture2d<float> lut [[texture(1)]], constant float &intensity [[buffer(0)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    float4 texel = sourceImage.sample(linearSampler, in.texCoord);
    float4 hsv = texel;

    hsv.y = min(1.0, hsv.y * 1.2);
    hsv.z = min(1.0, tlkEnhanceValue(hsv.z, in.texCoord, lut) * 1.1);

    return float4(tlkEnhanceHsvToRgb(mix(texel.xyz, hsv.xyz, intensity)), texel.w);
}

// MARK: - PGPhotoBlurPass (PGPhotoGaussianBlurFilter.m:39-180, PGPhotoBlurPass.m:7-55), last of the passes
// (TlkAvatarToolsRules.passChain). GPUImage generated the Gaussian as text per radius; TlkAvatarBlurRules.kernel gives
// the same taps (six-decimal constants) and this loop reads them: centre, then each tap at +offset and −offset with the
// tap's weight, `lowp vec4 sum` → half. Two passes into 8-bit targets: vertical (step 1 / height), then horizontal
// (step 1 / width).

struct TlkAvatarBlurUniforms {
    float2 step;
    float centerWeight;
    uint tapCount;
};

struct TlkAvatarBlurTap {
    float offset;
    float weight;
};

fragment half4 tlkAvatarGaussianFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]], constant TlkAvatarBlurUniforms &u [[buffer(0)]], constant TlkAvatarBlurTap *taps [[buffer(1)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 sum = half4(0.0h);
    sum += sourceImage.sample(linearSampler, in.texCoord) * half(u.centerWeight);
    for (uint i = 0; i < u.tapCount; i++) {
        float2 offset = u.step * taps[i].offset;
        sum += sourceImage.sample(linearSampler, in.texCoord + offset) * half(taps[i].weight);
        sum += sourceImage.sample(linearSampler, in.texCoord - offset) * half(taps[i].weight);
    }
    return sum;
}

// The focus filters (GPUImageTwoInputFilter: sharp image first, blurred second, both at the same coordinates).
// `excludeSize`, `excludePoint`, `excludeFalloff` are lowp uniforms → half; `aspectRatio` (height / width) and
// `angle` (the value's angle + π/2, TlkAvatarBlurRules.shaderAngle) highp.
struct TlkAvatarFocusUniforms {
    float2 excludePoint;
    float excludeSize;
    float excludeFalloff;
    float aspectRatio;
    float angle;
};

// GLSL smoothstep(1.0, excludeFalloff, x) with the edges reversed, as the GPU evaluated it (Metal leaves edge0 > edge1
// undefined): t = clamp((x − 1) / (falloff − 1), 0, 1), t² (3 − 2t).
static float tlkFocusSmoothstep(float falloff, float x) {
    float t = clamp((x - 1.0) / (falloff - 1.0), 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
}

fragment half4 tlkAvatarRadialFocusFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]], texture2d<half> blurredImage [[texture(1)]], constant TlkAvatarFocusUniforms &u [[buffer(0)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 sharpImageColor = sourceImage.sample(linearSampler, in.texCoord);
    half4 blurredImageColor = blurredImage.sample(linearSampler, in.texCoord);

    float2 excludePoint = float2(half2(u.excludePoint));
    float excludeSize = float(half(u.excludeSize));
    float excludeFalloff = float(half(u.excludeFalloff));
    float2 texCoordToUse = float2(in.texCoord.x, (in.texCoord.y * u.aspectRatio + 0.5 - 0.5 * u.aspectRatio));
    float distanceFromCenter = distance(excludePoint, texCoordToUse);

    return mix(blurredImageColor, sharpImageColor, half(tlkFocusSmoothstep(excludeFalloff, clamp(distanceFromCenter / excludeSize, 0.0, 1.0))));
}

fragment half4 tlkAvatarLinearFocusFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]], texture2d<half> blurredImage [[texture(1)]], constant TlkAvatarFocusUniforms &u [[buffer(0)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 sharpImageColor = sourceImage.sample(linearSampler, in.texCoord);
    half4 blurredImageColor = blurredImage.sample(linearSampler, in.texCoord);

    float2 excludePoint = float2(half2(u.excludePoint));
    float excludeSize = float(half(u.excludeSize));
    float excludeFalloff = float(half(u.excludeFalloff));
    float2 texCoordToUse = float2(in.texCoord.x, (in.texCoord.y * u.aspectRatio + 0.5 - 0.5 * u.aspectRatio));
    float distanceFromCenter = abs((texCoordToUse.x - excludePoint.x) * cos(u.angle) + (texCoordToUse.y - excludePoint.y) * sin(u.angle));

    return mix(blurredImageColor, sharpImageColor, half(tlkFocusSmoothstep(excludeFalloff, clamp(distanceFromCenter / excludeSize, 0.0, 1.0))));
}

// MARK: - PGPhotoSkinPass (YUGPUImageHighPassSkinSmoothingFilter.m:7-152, GPUImageToneCurveFilter.m:9-24,
// GPUImageDissolveBlendFilter.m:3-19), first of the passes when the editor found faces. `precision lowp` → half.
// The mask: green/blue overlay → high pass over the Gaussian (tlkAvatarGaussianFragment at
// TlkAvatarSkinRules.highPassSigma) → boost; the image through the skin tone curve (TlkAvatarSkinRules.toneCurveTexels),
// dissolved by `amount`, composed through the mask, then GPUImageSharpenFilter (tlkAvatarSharpen*) at 0.4 · amount.

fragment half4 tlkAvatarSkinOverlayFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 source = sourceImage.sample(linearSampler, in.texCoord);
    half4 image = half4(source.rgb * pow(2.0h, -1.0h), source.w);
    half4 base = half4(image.g, image.g, image.g, 1.0h);
    half4 overlay = half4(image.b, image.b, image.b, 1.0h);
    half ba = 2.0h * overlay.b * base.b + overlay.b * (1.0h - base.a) + base.b * (1.0h - overlay.a);
    return half4(ba, ba, ba, image.a);
}

fragment half4 tlkAvatarSkinHighPassFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]], texture2d<half> blurredImage [[texture(1)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 image = sourceImage.sample(linearSampler, in.texCoord);
    half4 blurred = blurredImage.sample(linearSampler, in.texCoord);
    return half4((image.rgb - blurred.rgb + half3(0.5h, 0.5h, 0.5h)), image.a);
}

fragment half4 tlkAvatarSkinMaskBoostFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 color = sourceImage.sample(linearSampler, in.texCoord);

    half hardLightColor = color.b;
    for (int i = 0; i < 3; ++i) {
        if (hardLightColor < 0.5h) {
            hardLightColor = hardLightColor * hardLightColor * 2.0h;
        } else {
            hardLightColor = 1.0h - (1.0h - hardLightColor) * (1.0h - hardLightColor) * 2.0h;
        }
    }

    half k = 255.0h / (164.0h - 75.0h);
    hardLightColor = (hardLightColor - 75.0h / 255.0h) * k;

    return half4(half3(hardLightColor), color.a);
}

// GPUImageToneCurveFilter: the curve texture (256 × 1) sampled at the channel's value, linear and clamped.
fragment half4 tlkAvatarSkinToneCurveFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]], texture2d<half> toneCurveTexture [[texture(1)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 textureColor = sourceImage.sample(linearSampler, in.texCoord);
    half redCurveValue = toneCurveTexture.sample(linearSampler, float2(float(textureColor.r), 0.0)).r;
    half greenCurveValue = toneCurveTexture.sample(linearSampler, float2(float(textureColor.g), 0.0)).g;
    half blueCurveValue = toneCurveTexture.sample(linearSampler, float2(float(textureColor.b), 0.0)).b;
    return half4(redCurveValue, greenCurveValue, blueCurveValue, textureColor.a);
}

// GPUImageDissolveBlendFilter: `mixturePercent` (lowp) = amount.
fragment half4 tlkAvatarSkinDissolveFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]], texture2d<half> toneCurvedImage [[texture(1)]], constant float &mixturePercent [[buffer(0)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 textureColor = sourceImage.sample(linearSampler, in.texCoord);
    half4 textureColor2 = toneCurvedImage.sample(linearSampler, in.texCoord);
    return mix(textureColor, textureColor2, half(mixturePercent));
}

fragment half4 tlkAvatarSkinComposeFragment(TlkAvatarToolsVertexOut in [[stage_in]], texture2d<half> sourceImage [[texture(0)]], texture2d<half> toneCurvedImage [[texture(1)]], texture2d<half> maskImage [[texture(2)]]) {
    constexpr sampler linearSampler(filter::linear, address::clamp_to_edge);
    half4 image = sourceImage.sample(linearSampler, in.texCoord);
    half4 toneCurved = toneCurvedImage.sample(linearSampler, in.texCoord);
    half4 mask = maskImage.sample(linearSampler, in.texCoord);
    return half4(mix(image.rgb, toneCurved.rgb, 1.0h - mask.b), 1.0h);
}
