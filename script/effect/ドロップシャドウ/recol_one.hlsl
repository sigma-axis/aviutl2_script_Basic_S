Texture2D src : register(t0);
cbuffer constant0 : register(b0) {
	float4 color;
	float2 lin_a;
	float col_alpha;
};
float4 recol_one(float4 pos : SV_Position) : SV_Target
{
	float4 col = src[pos.xy];
	col = lin_a.x * col + lin_a.y;
	return lerp(rcp(max(1, col.a)) * col,
		saturate(col.a) * color, col_alpha);
}
