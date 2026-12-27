/***********************************************************/

/* Copyright (c) 2024-2026 Foxioo */
/* Project repository page: https://github.com/FoxiooOfficial/FoxiooShaderPack */
/* MIT License; for more details, see: https://github.com/FoxiooOfficial/FoxiooShaderPack/blob/main/LICENSE */
/* Information about the shader version can be found in the effect's .xml file */

/***********************************************************/

/* ####################################################### */

/***********************************************************/
/* Samplers */
/***********************************************************/

/*
sampler2D S2D_Image : register(s0);
sampler2D S2D_Background : register(s1);
*/

texture T_Image;
texture T_Background;

/***********************************************************/
/* Variables */
/***********************************************************/

/*
struct PS_INPUT
{
    float4 Tint : COLOR0;
    float2 texCoord : TEXCOORD0;
    float2 bgCoord : TEXCOORD1;
};

    bool    _Blending_Mode,
            _X, _Y;
*/

float _Blending_Mode;
float _X;
float _Y;

/************************************************************/
/* Main */
/************************************************************/

/*
float4 ps_main(in PS_INPUT In) : COLOR0
{   
    float4 _Render;

        if(_Blending_Mode)
        {
            float2 UV = abs(float2(_X, _Y) - In.bgCoord);

            _Render.rgb = tex2D(S2D_Background, UV).rgb;
            _Render.a = tex2D(S2D_Image, In.texCoord).a;
        }
        else
        {
            float2 UV = abs(float2(_X, _Y) - In.texCoord);
            _Render = tex2D(S2D_Image, UV);
        }
        
    return _Render * In.Tint;
}
*/

/************************************************************/
/* Tech Main */
/************************************************************/

technique tech_main
{
    pass P0
    {
        Texture[0] = <T_Image>;
        MinFilter[0] = LINEAR;
        MagFilter[0] = LINEAR;
        MipFilter[0] = LINEAR;
        AddressU[0] = WRAP;
        AddressV[0] = WRAP;

        Texture[2] = <T_Background>;
        MinFilter[2] = LINEAR;
        MagFilter[2] = LINEAR;
        MipFilter[2] = LINEAR;
        AddressU[2] = WRAP;
        AddressV[2] = WRAP;

        PixelShaderConstant[0] = <_Blending_Mode>;
        PixelShaderConstant[1] = <_X>;
        PixelShaderConstant[2] = <_Y>;

        PixelShader = asm
        {
            ps.1.4
            def c3, 0, 0, 0, -1
            texld r0, t0
            texcrd r1.xyz, t0
            texcrd r2.xyz, t1
            mov r3.x, c1.x
            mov r3.yz, c2.x
            add r2.xy, -r2, r3
            cmp r2.xy, r2, r2, -r2
            add r1.xyz, r3, -r1
            cmp r1.xyz, r1, r1, -r1
            + mov r0.w, r0.w
            mov r2.z, r0.w
            phase
            texld r0, r1
            texld r1, r2
            mov r2.w, r2.z
            + mov r2.xyz, r1
            mul r1.w, c0.x, c3.w
            cmp r0, r1.w, r0, r2
            mul r0, r0, v0
        };
    }
}