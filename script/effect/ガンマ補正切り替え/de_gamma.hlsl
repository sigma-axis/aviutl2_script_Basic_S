Texture2D src : register(t0);
float3 to_lin(float3 c)
{
	static const float4 K = { 0.055, 1 / 1.055, 1 / 12.92, 0.04045 };
	return abs(c) <= K.w ? K.z * c : sign(c) * pow((abs(c) + K.x) * K.y, 2.4);
}
float4 de_gamma(float4 pos : SV_Position) : SV_Target
{
	float4 c = src[pos.xy];
	c.rgb = c.a != 0 ? c.rgb / c.a : 0;
	c.rgb = to_lin(c.rgb);
	c.rgb *= c.a;
	return c;
}
