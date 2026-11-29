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

sampler2D S2D_Image : register(s0) = sampler_state
{
    MinFilter = Point;
    MagFilter = Point;
    MipFilter = Point;
    AddressU = Border;
    AddressV = Border;
};

//sampler2D S2D_Background : register(s1);
//sampler2D _Texture : register(s1);

/***********************************************************/
/* Variables */
/***********************************************************/

struct PS_INPUT
{
    float4 Tint : COLOR0;
    float2 texCoord : TEXCOORD0;
    float2 bgCoord : TEXCOORD1;
};

    float   _Mixing,
            _VectorH, _VectorV,
            _OffsetX, _OffsetY,
            _Alpha,
            _Footer,

            fPixelWidth, fPixelHeight;
    
    bool    _Axis, _Flip;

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
    float4 Tint     : COLOR0;
    float2 texCoord : TEXCOORD0;
    float4 Position : POSITION;
};

/************************************************************/
/* Vertex Shader */
/************************************************************/

VS_OUTPUT vs_main(VS_INPUT In)
{
	VS_OUTPUT Out;

	float2 _PixelSize = float2(fPixelWidth, fPixelHeight);
	float2 _DirCorner = sign(In.texCoord - 0.5);
    float2 _Vector = !_Axis ? float2(_VectorH, _VectorV) / _PixelSize.xy : float2(_VectorV, _VectorH) / _PixelSize.xy;

        float2 _Expanded = float(_Alpha > 0.0f) * abs(float2(_OffsetX, _OffsetY)) + abs(_Vector) + float2(64.0, 64.0);
        float2 _PixelPadding = _Expanded * _PixelSize;
        float4 _PosExpanded = In.Position;

            _PosExpanded.xy += _DirCorner * _Expanded;

	Out.Position = mul(_PosExpanded, transformMatrix);
	Out.Position = mul(Out.Position, projectionMatrix);

	Out.Tint = In.Tint;
	Out.texCoord = In.texCoord + _DirCorner * _PixelPadding;

	return Out;
}

/************************************************************/
/* Pixel Shader */
/************************************************************/

float Fun_PixelInside(float2 In) {
	return all(In >= 0.0 && In <= 1.0);
}

float4 Fun_PixelSample(sampler2D _Sampler, float2 In) {
	return tex2D(_Sampler, saturate(In)) * Fun_PixelInside(In);
}

float4 ps_main(VS_OUTPUT In) : COLOR0
//float4 ps_main(in PS_INPUT In) : COLOR0
{
    float4 _Render_Texture = Fun_PixelSample(S2D_Image, In.texCoord) * In.Tint;
    float2 _PixelSize = float2(fPixelWidth, fPixelHeight);

    // reflection
    float2 _Vector = (float2(_VectorH, _VectorV));

        float2 UV = In.texCoord + float2(_OffsetX, _OffsetY) * _PixelSize;
        if(_Axis) {
            float _Anchor = 1.0 - (_Footer * _PixelSize.y);
            _Anchor = _Flip ? 1.0 - _Anchor : _Anchor;

            UV.y = _Anchor + (_Anchor - UV.y) / _Vector.x;
            UV.x += (UV.y - _Anchor) * _Vector.y;
        }
        else {
            float _Anchor = 1.0 - (_Footer * _PixelSize.x);
            _Anchor = _Flip ? 1.0 - _Anchor : _Anchor;

            UV.x = _Anchor + (_Anchor - UV.x) / _Vector.x;
            UV.y += (UV.x - _Anchor) * _Vector.y;
        }

    float4 _Render_Reflection = Fun_PixelSample(S2D_Image, UV) * In.Tint;
    _Render_Reflection.a *= _Alpha;

    // result
        float4 _Result = lerp(_Render_Texture, _Render_Reflection, _Mixing * saturate(_Render_Reflection.a - _Render_Texture.a));

    return _Result;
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