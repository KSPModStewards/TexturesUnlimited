Shader "SSTU/PBR/StockMetallicBumpedMasked"
{
	Properties
	{
		_MainTex("_MainTex (RGB)", 2D) = "white" {}
		_MaskColor1("Mask Color 1", Color) = (1,1,1,1)
        _MaskColor2("Mask Color 2", Color) = (1,1,1,1)
        _MaskColor3("Mask Color 3", Color) = (1,1,1,1)
        _MaskTex("Mask", 2D) = "black" {}
		_MetallicGlossMap("_MetallicGlossMap (RGB)", 2D) = "white" {}
		_BumpMap("_BumpMap (NRM)", 2D) = "bump" {}
		_AOMap("_AOMap (Grayscale)", 2D) = "white" {}
        _Metal("_Metal", Range(0,1)) = 1
        _Smoothness("_Smoothness", Range(0,1)) = 1
		_Emissive("Emission", 2D) = "white" {}
		_EmissiveColor("EmissionColor", Color) = (0,0,0)
		_Opacity("Emission Opacity", Range(0,1) ) = 1
		_RimFalloff("_RimFalloff", Range(0.01,5) ) = 0.1
		_RimColor("_RimColor", Color) = (0,0,0,0)
		_TemperatureColor("_TemperatureColor", Color) = (0,0,0,0)
		_BurnColor ("Burn Color", Color) = (1,1,1,1)
	}

	SubShader
	{
		Tags {"RenderType"="Opaque"}
		ZWrite On
		ZTest LEqual
		Blend SrcAlpha OneMinusSrcAlpha

		CGPROGRAM

		#pragma surface surf Standard keepalpha
		#pragma target 3.0
        #pragma multi_compile __ ALBEDOALPHA_INVERT
		#include "SSTUShaders.cginc"

		sampler2D _MainTex;
		sampler2D _Emissive;
		sampler2D _MetallicGlossMap;
		sampler2D _BumpMap;
		sampler2D _AOMap;

        float _Metal;
        float _Smoothness;
		float _Opacity;
		sampler2D _MaskTex;
        float4 _MaskColor1;
        float4 _MaskColor2;
        float4 _MaskColor3;
		float4 _EmissiveColor;
		float4 _TemperatureColor;
		float4 _RimColor;
		float _RimFalloff;

		struct Input
		{
			float2 uv_MainTex;
			float3 viewDir;
		};

		// struct SurfaceOutputStandard
        // {
            // fixed3 Albedo;		// base (diffuse or specular) color
            // fixed3 Normal;		// tangent space normal, if written
            // half3 Emission;
            // half Metallic;		// 0=non-metal, 1=metal
            // half Smoothness;	// 0=rough, 1=smooth
            // half Occlusion;		// occlusion (default 1)
            // fixed Alpha;		// alpha for transparencies
        // };

		void surf (Input IN, inout SurfaceOutputStandard o)
		{
			fixed4 color = tex2D(_MainTex,(IN.uv_MainTex));
			fixed4 spec = tex2D(_MetallicGlossMap, (IN.uv_MainTex));
			fixed3 normal = UnpackNormal(tex2D(_BumpMap, IN.uv_MainTex));
			fixed4 ao = tex2D(_AOMap, (IN.uv_MainTex));
			fixed4 glow = tex2D(_Emissive, (IN.uv_MainTex));
            #if ALBEDOALPHA_INVERT
                color.a = 1 - color.a;
            #endif

			half3 mask = tex2D(_MaskTex, IN.uv_MainTex).rgb;
            half remaining = saturate(1 - dot(mask, half3(1, 1, 1)));
            half3 tint = remaining + mask.r * _MaskColor1.rgb
                + mask.g * _MaskColor2.rgb + mask.b * _MaskColor3.rgb;
            half smoothnessMask = remaining + dot(mask, half3(_MaskColor1.a, _MaskColor2.a, _MaskColor3.a));
            o.Albedo = color.rgb * tint;
			o.Normal = normal;
			o.Emission = glow.rgb * glow.aaa * _EmissiveColor.rgb *_EmissiveColor.aaa + stockEmit(IN.viewDir, normal, _RimColor, _RimFalloff, _TemperatureColor) * _Opacity;
			o.Metallic = spec.r * _Metal;
			o.Smoothness = saturate(color.a * _Smoothness * smoothnessMask);
			o.Occlusion = ao.r;
			o.Alpha = _Opacity;
		}
		ENDCG
	}
	Fallback "Bumped Specular"
}