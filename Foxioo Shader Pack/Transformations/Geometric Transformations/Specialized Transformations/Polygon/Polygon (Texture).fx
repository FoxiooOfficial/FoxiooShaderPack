/***********************************************************/

/* Copyright (c) 2024-2026 Foxioo */
/* Project repository page: https://github.com/FoxiooOfficial/FoxiooShaderPack */
/* MIT License; for more details, see: https://github.com/FoxiooOfficial/FoxiooShaderPack/blob/main/LICENSE */
/* Information about the shader version can be found in the effect's .xml file */

/***********************************************************/

sampler2D S2D_Image : register(s0) = sampler_state
{
    MinFilter = Point;
    MagFilter = Point;
    MipFilter = Point;

    AddressU = Border;
    AddressV = Border;

    BorderColor = float4(0.0, 0.0, 1.0, 0.0);
};

/***********************************************************/
/* Variables */
/***********************************************************/

    float   xA, yA,
            xB, yB,
            xC, yC,
            xD, yD,

            _Error,
            //fPixelWidth, fPixelHeight,

            _PosX, _PosY,
            _Scale,
            _ScaleX, _ScaleY;

    int     _A, _B, _C, _D;

    float4x4    transformMatrix,
                projectionMatrix;

struct VS_INPUT
{
    float4 Tint     : COLOR0;
    float2 texCoord : TEXCOORD0;
    float4 Position : POSITION;
};

struct VS_OUTPUT
{
    float4 Tint       : COLOR0;
    float2 texCoord   : TEXCOORD0;
    float4 Position   : POSITION;
    float3 Polygon    : TEXCOORD1;
    float  WReflected : TEXCOORD2;
};

/************************************************************/
/* Main Vertex */
/************************************************************/

VS_OUTPUT vs_main(VS_INPUT In)
{
    VS_OUTPUT Out;

    float4 _World = mul(In.Position, transformMatrix);
    Out.Position = mul(_World, projectionMatrix);

    Out.Tint = In.Tint;
    Out.texCoord = In.texCoord;
    float a11 = xC - xB;
    float a12 = xC - xD;
    float b1  = xB + xD - xA - xC;

    float a21 = yC - yB;
    float a22 = yC - yD;
    float b2  = yB + yD - yA - yC;

    float _Denom = a11 * a22 - a12 * a21;

    if (abs(_Denom) < _Error)
    {
        Out.Polygon = float3(0.0, 0.0, 0.0);
        Out.WReflected = 0.0;
        return Out;
    }
    else
    {
        float H20 = (b1 * a22 - a12 * b2) / _Denom;
        float H21 = (a11 * b2 - b1 * a21) / _Denom;

        float H00 = xB * (H20 + 1.0) - xA;
        float H10 = yB * (H20 + 1.0) - yA;
        float H01 = xD * (H21 + 1.0) - xA;
        float H11 = yD * (H21 + 1.0) - yA;

        float DET_H = H00 * (H11 - yA * H21) -
                    H01 * (H10 - yA * H20) +
                    xA  * (H10 * H21 - H11 * H20);

        if (abs(DET_H) < _Error)
        {
            Out.Polygon = float3(0.0, 0.0, 0.0);
            Out.WReflected = 0.0;
            return Out;
        }
        else
        {
            float INV_H = 1.0 / DET_H;

            float C00 = (H11 - yA * H21) * INV_H;
            float C01 = (yA * H20 - H10) * INV_H;
            float C02 = (H10 * H21 - H11 * H20) * INV_H;

            float C10 = (xA * H21 - H01) * INV_H;
            float C11 = (H00 - xA * H20) * INV_H;
            float C12 = (H01 * H20 - H00 * H21) * INV_H;

            float C20 = (H01 * yA - xA * H11) * INV_H;
            float C21 = (xA * H10 - H00 * yA) * INV_H;
            float C22 = (H00 * H11 - H01 * H10) * INV_H;

            float _U = C00 * In.texCoord.x + C10 * In.texCoord.y + C20;
            float _V = C01 * In.texCoord.x + C11 * In.texCoord.y + C21;
            float _W = C02 * In.texCoord.x + C12 * In.texCoord.y + C22;

            Out.Polygon = float3(_U, _V, _W);

            float _WReflected = 0.0;
            if (_A == 1)        _WReflected = C02 * xA + C12 * yA + C22;
            else if (_B == 1)   _WReflected = C02 * xB + C12 * yB + C22;
            else if (_C == 1)   _WReflected = C02 * xC + C12 * yC + C22;
            else if (_D == 1)   _WReflected = C02 * xD + C12 * yD + C22;
            else                _WReflected = C02 * xA + C12 * yA + C22;

            if (abs(_WReflected) < 1e-4)
            {
                float wB = C02 * xB + C12 * yB + C22;
                float wC = C02 * xC + C12 * yC + C22;
                float wD = C02 * xD + C12 * yD + C22;

                if      (abs(wB) > 1e-4)    _WReflected = wB;
                else if (abs(wC) > 1e-4)    _WReflected = wC;
                else if (abs(wD) > 1e-4)    _WReflected = wD;
                else                        _WReflected = 1.0;
            }

            Out.WReflected = _WReflected;

            return Out;
        }
    }
}

/************************************************************/
/* Main */
/************************************************************/

float4 ps_main(VS_OUTPUT In) : COLOR0
{
    if (abs(In.Polygon.z) <= 1e-4)               clip(-1);
    if (In.Polygon.z * In.WReflected <= 0.0)     clip(-1);

    float2 _UV = In.Polygon.xy / In.Polygon.z;

    if (any(_UV < 0.0) || any(_UV > 1.0))        clip(-1);

    _UV = frac(_UV * _Scale * float2(_ScaleX, _ScaleY) + float2(_PosX, _PosY));
    return tex2D(S2D_Image, _UV) * In.Tint;
}

/************************************************************/
/* Tech Main */
/************************************************************/

technique tech_main
{
    pass P0
    {
        PixelShader = compile ps_2_0 ps_main();
        VertexShader = compile vs_1_1 vs_main();
    }
}