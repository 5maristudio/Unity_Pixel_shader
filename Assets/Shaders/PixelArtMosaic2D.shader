Shader "Custom/PixelArtMosaic2D"
{
    Properties
    {
        [PerRendererData][MainTexture] _MainTex("Texture", 2D) = "white" {}
        [MainColor] _Color("Tint", Color) = (1,1,1,1)
        _BlockSize("Pixel Block Size (Legacy UV)", Range(1, 64)) = 4
        _WorldBlockSize("World Pixel Size", Range(0.001, 1.0)) = 0.05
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
                float3 positionWS : TEXCOORD1;
            };

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                half4 _Color;
                float _BlockSize;
                float _WorldBlockSize;
            CBUFFER_END

            Varyings vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = TRANSFORM_TEX(input.uv, _MainTex);
                output.positionWS = TransformObjectToWorld(input.positionOS.xyz);
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                uint texWidth;
                uint texHeight;
                _MainTex.GetDimensions(texWidth, texHeight);

                float2 textureSize = float2((float)texWidth, (float)texHeight);
                float block = max(_BlockSize, 1.0);
                float worldBlock = max(_WorldBlockSize, 0.001);

                // ワールド座標ベースでグリッドにスナップ（回転してもグリッド方向は固定）
                float2 worldXY = input.positionWS.xy;
                float2 snappedWorldXY = (floor(worldXY / worldBlock) + 0.5) * worldBlock;
                float2 worldDelta = snappedWorldXY - worldXY;

                // worldDelta -> uvDelta を微分から復元
                float2 dWdx = ddx(worldXY);
                float2 dWdy = ddy(worldXY);
                float2 dUdx = ddx(input.uv);
                float2 dUdy = ddy(input.uv);

                float det = dWdx.x * dWdy.y - dWdx.y * dWdy.x;
                float2 snappedUV = input.uv;

                if (abs(det) > 1e-6)
                {
                    float invDet = 1.0 / det;
                    float screenDx = (worldDelta.x * dWdy.y - worldDelta.y * dWdy.x) * invDet;
                    float screenDy = (-worldDelta.x * dWdx.y + worldDelta.y * dWdx.x) * invDet;
                    float2 uvDelta = dUdx * screenDx + dUdy * screenDy;
                    snappedUV = input.uv + uvDelta;
                }
                else
                {
                    // 微分が不安定な場合は従来UV量子化へフォールバック
                    float2 pixelCoord = input.uv * textureSize;
                    float2 snappedCoord = (floor(pixelCoord / block) + 0.5) * block;
                    snappedUV = snappedCoord / textureSize;
                }

                half4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, snappedUV) * _Color;
                return col;
            }
            ENDHLSL
        }
    }
}
