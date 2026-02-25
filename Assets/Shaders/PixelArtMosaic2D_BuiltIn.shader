Shader "Custom/PixelArtMosaic2D_BuiltIn"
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
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _MainTex_TexelSize;
            fixed4 _Color;
            float _BlockSize;

            v2f vert(appdata_t IN)
            {
                v2f OUT;
                OUT.vertex = UnityObjectToClipPos(IN.vertex);
                OUT.uv = TRANSFORM_TEX(IN.texcoord, _MainTex);
                OUT.color = IN.color * _Color;
                return OUT;
            }

            fixed4 frag(v2f IN) : SV_Target
            {
                float2 textureSize = _MainTex_TexelSize.zw;
                float block = max(_BlockSize, 1.0);

                float2 pixelCoord = IN.uv * textureSize;
                float2 snappedCoord = (floor(pixelCoord / block) + 0.5) * block;
                float2 snappedUV = snappedCoord / textureSize;

                fixed4 col = tex2D(_MainTex, snappedUV) * IN.color;
                return col;
            }
            ENDCG
        }
    }
}
