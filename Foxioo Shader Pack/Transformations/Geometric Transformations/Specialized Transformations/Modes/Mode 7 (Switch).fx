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
    AddressU = Border;
    AddressV = Border;
    BorderColor = float4(0, 0, 1, 0);
};

sampler2D S2D_Background : register(s1) = sampler_state 
{
    MinFilter = Point;
    MagFilter = Point;
    AddressU = Border;
    AddressV = Border;
    BorderColor = float4(0, 0, 1, 0);
};

/***********************************************************/
/* Variables */
/***********************************************************/

struct PS_INPUT
{
    float4 Tint : COLOR0;
    float2 texCoord : TEXCOORD0;
    float2 bgCoord : TEXCOORD1;
};
            
    float   _PosX, _PosY, _PosZ,

            _RotX, _RotY, _RotZ, _OffsetX,

            _ScaleX, _ScaleY, _Scale,
            _Distortion,

            _RotXPointX, _RotXPointY,
            _RotYPointX, _RotYPointY,

            _PosOffsetX, _PosOffsetY;

    int     _Looping_Mode;

    bool    _Render_Sky, _Blending_Mode;

    #define RAD 0.0174532925

    struct PS_OUTPUT
    {
        float4 Color : COLOR0;
    };

/***********************************************************/
/* Mode 7 */
/***********************************************************/

float2 Fun_Mode7(float2 In)
{
    /* THE REAL, M O D E  7  E F F E C T (the best function :3) */

        /* Perspective */
        float2 _UV = In / (In.y * _Distortion - 0.5);

    return _UV * _PosZ;
}


float2 Fun_Rotation(float2 In, float2 _Pivot, float _Mul, float _Off, float _Rot, float _RotSub)
{
    float2 _UV = float2(In.x + _Pivot.x, In.y + _Pivot.y) * _Mul;

    float _Rot_Temp = (_Rot - _RotSub) * RAD;

        float _Sin, _Cos;
        /*  sincos(_Rot_Temp, _Sin, _Cos)?
            Theoretically more optimized than this:
                -> cos(_Rot_Temp);
                -> sin(_Rot_Temp);
        */
        sincos(_Rot_Temp, _Sin, _Cos);
    
        /*  It could be optimized, but since it's working fine RIGHT NOW,
            I'm not going to touch it; 

            +-->I might change it in future updates if it goes over the limit in ps_2_x AGAIN
            |       wait, this should be in TODO... ^^^ ah right...
            +-------(TODO:)
                    fixed.
        */
        _UV = _Off + mul(float2x2(_Cos, _Sin, -_Sin, _Cos), _UV - _Off);

    return _UV;
}

float Fun_Loop(float _UV, int _Mode)
{
    if(_Mode == 0) return frac(_UV);
    else if(_Mode == 1) return abs(frac(_UV / 2.0) * 2.0 - 1.0);
    else if(_Mode == 2) return clamp(_UV, 0.0, 1.0);
    else return _UV;
}

bool Fun_CheckEdge(float _UV, int _Mode) { return (_Mode == 3 && (_UV < 0.0 || _UV > 1.0)); }

void Fun_SetLoop(int _Looping, out int2 _Mode)
{
    if(_Looping == 0) _Mode = int2(0, 0);
    else if(_Looping == 1) _Mode = int2(1, 1);
    else if(_Looping == 2) _Mode = int2(2, 2);
    else if(_Looping == 3) _Mode = int2(3, 3);
    else if(_Looping == 4) _Mode = int2(1, 0);
    else if(_Looping == 5) _Mode = int2(2, 0);
    else if(_Looping == 6) _Mode = int2(3, 0);
    else if(_Looping == 7) _Mode = int2(0, 1);
    else if(_Looping == 8) _Mode = int2(2, 1);
    else if(_Looping == 9) _Mode = int2(3, 1);
    else if(_Looping == 10) _Mode = int2(0, 2);
    else if(_Looping == 11) _Mode = int2(1, 2);
    else if(_Looping == 12) _Mode = int2(3, 2);
    else if(_Looping == 13) _Mode = int2(0, 3);
    else if(_Looping == 14) _Mode = int2(1, 3);
    else if(_Looping == 15) _Mode = int2(2, 3);
    else _Mode = int2(2, 2);
}

/************************************************************/
/* Main */
/************************************************************/

PS_OUTPUT ps_main(float2 In: TEXCOORD)
{   
    PS_OUTPUT Out;

    In = Fun_Rotation(In, float2(_RotYPointX, _RotYPointY), 1.0, 0.5, _RotY, 180.0);

    In.y += _RotZ * RAD;
    In.x += _OffsetX - 0.5;

    float2 _UV = Fun_Mode7(In);

        /* _PosX -> Camera rotation AROUND ITSELF */
        _UV = Fun_Rotation(_UV, float2(_RotXPointX, _RotXPointY), 0.5, 0.0, _RotX, 0.0);

        /* "Translation"
            (why is it called that? :sob:) ugh, whatever, change of position... wait
            these are points for scale!!!??
            AHHH WHY AM I EVEN COMMENTING ON THIS
        */
        /* +X; -Y */
         _UV += float2(_PosOffsetX, -_PosOffsetY + 0.5);

        /* "Scale"
            Changing the scale of texCoords -> the closer to zero, the larger texture!
        */
        _UV *= float2(_ScaleX, _ScaleY) * _Scale;

        /* "Translation" (but for real)
            The actual change in the "camera" position!!!
        */
        /* +X; -Y */
       _UV += float2(_PosX, -_PosY) + float2(0.5, 0.5);

            /* "Looping Mode"
                Specifies how the texture should loop
            */
            int2 _Mode;
            float2 _In_Orginal = _UV;
            Fun_SetLoop(_Looping_Mode, _Mode);

                _UV = float2(
                    Fun_Loop(_UV.x, _Mode.x),
                    Fun_Loop(_UV.y, _Mode.y)
                );

            if(Fun_CheckEdge(_In_Orginal.x, _Mode.x) || Fun_CheckEdge(_In_Orginal.y, _Mode.y)) discard;
            /* HEL YEA */


        /* Rendering */
        float4 _Render_Texture = tex2D(S2D_Image, _UV);
        float4 _Render_Background = tex2D(S2D_Background, _UV);

        float4 _Render = lerp(_Render_Texture, float4(_Render_Background.rgb, _Render_Texture.a), _Blending_Mode);

        /* REMOVE THE SKY WHEN *necessary*; 

        -> check if _PosZ is positive
        -> check if the ground render is greater than 0.5

            I tried using IF/ELSE, but main goal is to get this function working on D3D9 at all

            (i have to comment on this because the code is becoming less readable due to optimization :sob:)
        */
        _Render *= lerp(abs(step(0.0, _PosZ) - step(0.5, In.y * _Distortion)), 1.0, _Render_Sky);

    Out.Color = _Render;
    return Out;
}

/************************************************************/
/* Tech Main */
/************************************************************/

technique tech_main { pass P0 { PixelShader = compile ps_3_0 ps_main(); } }
