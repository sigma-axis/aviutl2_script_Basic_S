Texture2D src : register(t0);
cbuffer constant0 : register(b0) {
	float4 color;
	float2 lin_a;
};
float4 recol_one(float4 pos : SV_Position) : SV_Target
{
	const float4 col = src[pos.xy];
	return saturate(dot(lin_a, float2(col.a, 1))) * color;
}
