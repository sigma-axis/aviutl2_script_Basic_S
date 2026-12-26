--information:ドロップシャドウ@Basic_S ${PACKAGE_VERSION} by ${AUTHOR}
---$script_tips:標準よりも濃い影やパターン画像，合成モードの指定できるドロップシャドウ．
--label:Basic_S\装飾
--require:${LEAST_AVIUTL_VERSION}
---$nolang: name
---$track:X, min = -1000, max = 1000, step = 0.01, scale = 0.2
local X = -40

---$nolang: name
---$track:Y, min = -1000, max = 1000, step = 0.01, scale = 0.2
local Y = 24

--trackgroup@X,Y:pos
---$track:濃さ, min = 0, max = 3200, step = 0.01, scale = 0.03125
local alpha = 40

---$track:拡散, min = 0, max = 500, step = 0.01, scale = 0.1
local blur = 10

---$color:影色
local color = 0x000000

---$track:影色強さ, min = 0, max = 100, step = 0.01
local col_alpha = 100

--group:描画設定
---$checksection:影を別オブジェクトで描画
local draw = false

---$select:合成モード
---元の合成モード = -1
---通常 = 0
---加算 = 1
---減算 = 2
---乗算 = 3
---スクリーン = 4
---オーバーレイ = 5
---比較(明) = 6
---比較(暗) = 7
---輝度 = 8
---色差 = 9
---陰影 = 10
---明暗 = 11
---差分 = 12
local blend = 0

--hide@blend:draw==0
--group:パターン画像設定,false
---$file:パターン画像
local file_image = ""

--hide@color:file_image~=0
---$track:画像X, min = -4000, max = 4000, step = 1, scale = 0.25
local img_X = 0

--hide@img_X:file_image==0
---$track:画像Y, min = -4000, max = 4000, step = 1, scale = 0.25
local img_Y = 0

--hide@img_Y:file_image==0
--trackgroup@img_X,img_Y:img_pos
---$select:image::位置基準
---元画像 = 0
---影部分 = 1
local img_origin = 1

--hide@img_origin:file_image==0
--group:その他,false
---$select:ぼかしの種類
---矩形分布 = 0
---三角分布 = 1
---ガウス分布 = 2
local blur_dist = 1

---$nolang: name
---$tips:PI = {
---     :  X, Y: number?,
---     :  alpha: number?,
---     :  blur: number?,
---     :  color: number?,
---     :  col_alpha: number?,
---     :  draw: boolean|number|nil,
---     :  blend: string?,
---     :  file_image: string?,
---     :  img_X: number?,
---     :  img_Y: number?,
---     :  img_origin: string?,
---     :  blur_dist: string?,
---     :}
---$value:PI
local PI = {}

--[[pixelshader@recol_img:
---$include "recol_img.hlsl"
]]
--[[pixelshader@recol_one:
---$include "recol_one.hlsl"
]]
const obj, math, tonumber, type, assert = obj, math, tonumber, type, assert;
const basic_s = require("Basic_S");

-- set anchors.
if #file_image >= 4 and obj.getoption("gui") then
	local cx, cy = obj.getvalue("center");
	cx += obj.cx; cy += obj.cy;
	if img_origin > 0 then cx += X; cy += Y end
	obj.setanchor("img_X,img_Y", 0, "line", "offset", cx, cy);
end

--#region PI / normalize parameters.

-- take parameters.
X = tonumber(PI.X) ?? X;
Y = tonumber(PI.Y) ?? Y;
alpha = tonumber(PI.alpha) ?? alpha;
blur = tonumber(PI.blur) ?? blur;
color = tonumber(PI.color) ?? color;
col_alpha = tonumber(PI.col_alpha) ?? col_alpha;
draw = basic_s.PI.as_bool(PI.draw, draw);
const blend_name, blend_force = basic_s.PI.blend_mode_frame(PI.blend, blend);
file_image = type(PI.file_image) == "string" ? PI.file_image : file_image;
img_X = tonumber(PI.img_X) ?? img_X;
img_Y = tonumber(PI.img_Y) ?? img_Y;
if PI.img_origin then
	const name2num = { ["元画像"] = 0, ["影部分"] = 1 };
	img_origin = name2num[img_origin] ?? img_origin;
end
if PI.blur_dist then
	const name2num = {
		["矩形分布"] = 0, ["三角分布"] = 1, ["ガウス分布"] = 2
	};
	blur_dist = name2num[PI.blur_dist] ?? blur_dist;
end

-- normalize parameters.
alpha = math.max(alpha / 100, 0);
blur = math.max(blur, 0);
color = math.floor(0.5 + color) & 0xffffff;
col_alpha = math.min(math.max(col_alpha / 100, 0), 1);
local has_image = #file_image >= 4;
img_X = math.floor(0.5 + img_X);
img_Y = math.floor(0.5 + img_Y);
img_origin = math.min(math.max(math.floor(0.5 + img_origin), 0), 1);
blur_dist = math.min(math.max(math.floor(0.5 + blur_dist), 0), 2);

--#endregion PI / normalize parameters.

-- prepare for blending.
const cache_name, w, h = "cache:basic_s/drop_shadow/obj", obj.w, obj.h;
assert(obj.copybuffer(cache_name, "object"));
if blur > 0 then basic_s.effect.prec_blur(blur, blur, 0, false, blur_dist) end
const blur_l, blur_t = (obj.w - w) / 2, (obj.h - h) / 2;
local blur_r, blur_b = blur_l, blur_t;

-- color the blurred shape.
if has_image then
	const dx, dy = X % 1, Y % 1;
	if dx > 0 or dy > 0 then
		-- erase fractional moves.
		if dx > 0 then blur_r += 1; X += 0.5 - dx end
		if dy > 0 then blur_b += 1; Y += 0.5 - dy end
		obj.setoption("drawtarget", "tempbuffer",
			blur_l + w + blur_r, blur_t + h + blur_b);
		obj.draw(dx, dy);
	end

	local cx, cy = obj.getvalue("center");
	cx += obj.cx; cy += obj.cy;
	if img_origin > 0 then cx += X + dx; cy += Y + dy end

	const cache_blur = draw and dx == 0 and dy == 0 ?
		"cache:basic_s/drop_shadow/blur" : "tempbuffer";
	if dx == 0 and dy == 0 then
		assert(obj.copybuffer(cache_blur, "object"));
	end
	const obj_props = basic_s.save_obj_props();
	if obj.load("image", file_image) then
		obj.pixelshader("recol_img", cache_blur, { cache_blur, "object" }, {
			math.floor(0.5 + blur_l + (w - obj.w) / 2 + cx - X) + img_X,
			math.floor(0.5 + blur_t + (h - obj.h) / 2 + cy - Y) + img_Y;
			obj.w, obj.h;
			alpha, 0; col_alpha;
		});
	else has_image = false end

	assert(obj.copybuffer("object", cache_blur));
	basic_s.load_obj_props(obj_props);
end
if not has_image then
	const r, g, b, a = basic_s.rgba_color_opt(color);
	obj.pixelshader("recol_one", "object", "object", {
		r, g, b, a;
		alpha, 0; col_alpha;
	});
end

if draw then
	-- draw directly to the framebuffer.
	obj.setoption("drawtarget", "framebuffer");

	const prev_blend = obj.getoption("blend");
	if blend_force then obj.setoption("blend", blend_name, "force");
	else obj.setoption("blend", blend_name) end
	obj.draw(X, Y);
	if blend_force then obj.setoption("blend", prev_blend, "force");
	else obj.setoption("blend", prev_blend) end
	obj.setoption("draw_state", false);
	assert(obj.copybuffer("object", cache_name));
else
	-- calculate the canvas size.
	const pad_l, pad_r, pad_t, pad_b =
		math.ceil(math.max(blur_l - X, 0)),
		math.ceil(math.max(blur_r + X, 0)),
		math.ceil(math.max(blur_t - Y, 0)),
		math.ceil(math.max(blur_b + Y, 0));
	const dcx, dcy = (pad_l - pad_r) / 2, (pad_t - pad_b) / 2;

	-- draw to tempbuffer.
	if pad_l == 0 and pad_r == 0 and pad_t == 0 and pad_b == 0 then
		assert(obj.copybuffer("tempbuffer", "object"));
		obj.setoption("drawtarget", "tempbuffer");
	else
		obj.setoption("drawtarget", "tempbuffer",
			pad_l + w + pad_r, pad_t + h + pad_b);
		obj.draw(dcx + X, dcy + Y);
	end
	assert(obj.copybuffer("object", cache_name));
	obj.draw(dcx, dcy);

	-- load tempbuffer.
	assert(obj.copybuffer("object", "tempbuffer"));
	obj.cx += dcx; obj.cy += dcy;
end
