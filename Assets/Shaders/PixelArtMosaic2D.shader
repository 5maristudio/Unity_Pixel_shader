Shader "Custom/PixelArtMosaic2D"
{
    Properties
    {
        [PerRendererData][MainTexture] _MainTex("Texture", 2D) = "white" {}
        [MainColor] _Color("Tint", Color) = (1,1,1,1)
        _BlockSize("Pixel Block Size", Range(1, 64)) = 4
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Transparent"
            "Queue" = "Transparent"
            "RenderPipeline" = "UniversalPipeline"
            "UniversalMaterialType" = "Unlit"
            "CanUseSpriteAtlas" = "True"
        }

        Pass
        {
            Name "ForwardUnlit"
            Tags { "LightMode" = "UniversalForward" }

            Blend SrcAlpha OneMinusSrcAlpha
            Cull Off
            ZWrite Off

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                half4 _Color;
                float _BlockSize;
            CBUFFER_END

            Varyings vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = TRANSFORM_TEX(input.uv, _MainTex);
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                uint texWidth;
                uint texHeight;
                _MainTex.GetDimensions(texWidth, texHeight);

                float2 textureSize = float2((float)texWidth, (float)texHeight);
                float block = max(_BlockSize, 1.0);

                // UVをテクスチャピクセル座標に変換してからブロック単位で量子化
                float2 pixelCoord = input.uv * textureSize;
                float2 snappedCoord = (floor(pixelCoord / block) + 0.5) * block;
                float2 snappedUV = snappedCoord / textureSize;

                half4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, snappedUV) * _Color;
                return col;
            }
            ENDHLSL
        }
    }
}
