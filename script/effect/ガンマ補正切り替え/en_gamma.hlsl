Texture2D src : register(t0);
float3 from_lin(float3 c)
{
	static const float4 K = { 0.055, 1.055, 12.92, 0.0031308 };
	return abs(c) <= K.w ? K.z * c : sign(c) * (K.y * pow(abs(c), 1 / 2.4) - K.x);
}
float4 en_gamma(float4 pos : SV_Position) : SV_Target
{
	float4 c = src[pos.xy];
	c.rgb = c.a != 0 ? c.rgb / c.a : 0;
	c.rgb = from_lin(c.rgb);
	c.rgb *= c.a;
	return c;
}
