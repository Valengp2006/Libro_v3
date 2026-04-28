Shader "Custom/ChromaKey"
{
    Properties
    {
        _MainTex ("Video Texture", 2D) = "white" {}
        _KeyColor ("Color a Eliminar (Verde)", Color) = (0,1,0,1)
        _Threshold ("Umbral (Sensibilidad)", Range(0, 1)) = 0.4
        _EdgeSmoothing ("Suavizado de Bordes", Range(0, 1)) = 0.1
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" }
        LOD 100
        ZWrite Off
        Blend SrcAlpha OneMinusSrcAlpha

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _KeyColor;
            float _Threshold;
            float _EdgeSmoothing;

            v2f vert (appdata v) {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target {
                fixed4 col = tex2D(_MainTex, i.uv);
                
                // Calculamos la distancia entre el color del video y el verde clave
                float diff = distance(col.rgb, _KeyColor.rgb);
                
                // Aplicamos la transparencia basada en el umbral y suavizado
                float mask = smoothstep(_Threshold, _Threshold + _EdgeSmoothing, diff);
                
                return fixed4(col.rgb, mask);
            }
            ENDCG
        }
    }
}