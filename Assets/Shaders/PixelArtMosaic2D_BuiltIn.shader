Shader "Custom/PixelArtMosaic2D_BuiltIn"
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
            "Queue" = "Transparent"
            "IgnoreProjector" = "True"
            "RenderType" = "Transparent"
            "PreviewType" = "Plane"
            "CanUseSpriteAtlas" = "True"
        }

        Cull Off
        Lighting Off
        ZWrite Off
        Blend One OneMinusSrcAlpha

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata_t
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD0;
                fixed4 color : COLOR;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
                fixed4 color : COLOR;
                float3 worldPos : TEXCOORD1;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _MainTex_TexelSize;
            fixed4 _Color;
            float _BlockSize;
            float _WorldBlockSize;

            v2f vert(appdata_t IN)
            {
                v2f OUT;
                OUT.vertex = UnityObjectToClipPos(IN.vertex);
                OUT.uv = TRANSFORM_TEX(IN.texcoord, _MainTex);
                OUT.color = IN.color * _Color;
                OUT.worldPos = mul(unity_ObjectToWorld, IN.vertex).xyz;
                return OUT;
            }

            fixed4 frag(v2f IN) : SV_Target
            {
                float2 textureSize = _MainTex_TexelSize.zw;
                float block = max(_BlockSize, 1.0);
                float worldBlock = max(_WorldBlockSize, 0.001);

                float2 worldXY = IN.worldPos.xy;
                float2 snappedWorldXY = (floor(worldXY / worldBlock) + 0.5) * worldBlock;
                float2 worldDelta = snappedWorldXY - worldXY;

                float2 dWdx = ddx(worldXY);
                float2 dWdy = ddy(worldXY);
                float2 dUdx = ddx(IN.uv);
                float2 dUdy = ddy(IN.uv);

                float det = dWdx.x * dWdy.y - dWdx.y * dWdy.x;
                float2 snappedUV = IN.uv;

                if (abs(det) > 1e-6)
                {
                    float invDet = 1.0 / det;
                    float screenDx = (worldDelta.x * dWdy.y - worldDelta.y * dWdy.x) * invDet;
                    float screenDy = (-worldDelta.x * dWdx.y + worldDelta.y * dWdx.x) * invDet;
                    float2 uvDelta = dUdx * screenDx + dUdy * screenDy;
                    snappedUV = IN.uv + uvDelta;
                }
                else
                {
                    float2 pixelCoord = IN.uv * textureSize;
                    float2 snappedCoord = (floor(pixelCoord / block) + 0.5) * block;
                    snappedUV = snappedCoord / textureSize;
                }

                fixed4 col = tex2D(_MainTex, snappedUV) * IN.color;
                return col;
            }
            ENDCG
        }
    }
}
