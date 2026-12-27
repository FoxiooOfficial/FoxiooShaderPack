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

//sampler2D S2D_Image : register(s0);
texture T_Background;

/***********************************************************/
/* Variables */
/***********************************************************/
    
    float _RenderScale;

/************************************************************/
/* Main */
/************************************************************/

/*
float4 ps_main(in PS_INPUT In) : COLOR0
{
    //float4 _Render_Texture = tex2D(S2D_Image, In.texCoord) * In.Tint;
    float3 _Render_Background = tex2D(S2D_Background, In.texCoord * clamp(_RenderScale, 0.0, 1.0)).rgb;
    return float4(_Render_Background.rgb, 1.0);
}
*/

/************************************************************/
/* Tech Main */
/************************************************************/

technique tech_main
{
    pass P0
    {
        Texture[2] = <T_Background>;
        MinFilter[2] = LINEAR;
        MagFilter[2] = LINEAR;
        MipFilter[2] = LINEAR;
        AddressU[2] = WRAP;
        AddressV[2] = WRAP;

        PixelShaderConstant[0] = <_RenderScale>;

        PixelShader = asm
        {
            ps.1.4
            def c1, 0, 0, 0, 1
            texcrd r0.xyz, t0
            mov_sat r1.w, c0.x
            mul r0.xyz, r1.w, r0
            phase
            texld r1, r0
            mov r0.xyz, r1
            + mov r0.w, c1.w
        };
    }
}
