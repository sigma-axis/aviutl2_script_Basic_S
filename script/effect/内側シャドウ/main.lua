--information:内側シャドウ@Basic_S ${PACKAGE_VERSION} by ${AUTHOR}
---$script_tips:オブジェクト自身に外側から影が落ちているような効果を描画します．
--label:Basic_S\装飾
--filter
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

---$select:合成モード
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
---alpha_add = 100
---alpha_max = 101
---alpha_sub = 102
---alpha_add2 = 103
---rgba_add = 104
local blend = 0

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
---     :  blend: string?,
---     :  file_image: string?,
---     :  img_X: number?,
---     :  img_Y: number?,
---     :  img_origin: string?,
---     :  blur_dist: string?,
---     :}
---$value:PI
local PI = {}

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
const blend_name = basic_s.PI.blend_mode(PI.blend, blend);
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
img_X = math.floor(0.5 + img_X);
img_Y = math.floor(0.5 + img_Y);
local has_image = #file_image >= 4;
img_origin = math.min(math.max(math.floor(0.5 + img_origin), 0), 1);
blur_dist = math.min(math.max(math.floor(0.5 + blur_dist), 0), 2);

--#endregion PI / normalize parameters.

-- prepare for blending.
const cache_name, w, h = "cache:basic_s/inner_shadow/obj", obj.w, obj.h;
assert(obj.copybuffer(cache_name, "object"));
if blur > 0 then basic_s.effect.prec_blur(blur, blur, 0, false, blur_dist) end
if X ~= 0 or Y ~= 0 or blur > 0 then
	obj.setoption("drawtarget", "tempbuffer", w, h);
	obj.draw(X, Y);
	if not has_image then
		assert(obj.copybuffer("object", "tempbuffer"));
	end
else assert(obj.copybuffer("tempbuffer", "object")) end

-- color the blurred shape.
if has_image then
	local cx, cy = obj.getvalue("center");
	cx += obj.cx; cy += obj.cy;
	if img_origin > 0 then cx += X; cy += Y end
	img_X += cx; img_Y += cy;

	const obj_props = basic_s.save_obj_props();
	if obj.load("image", file_image) then
		obj.pixelshader("recol_img@ドロップシャドウ@Basic_S", "tempbuffer", { "tempbuffer", "object" }, {
			math.floor((w - obj.w) / 2) + img_X, math.floor((h - obj.h) / 2) + img_Y;
			obj.w, obj.h;
			-alpha, alpha; 1;
		});
	else has_image = false end

	assert(obj.copybuffer("object", "tempbuffer"));
	basic_s.load_obj_props(obj_props);
end
if not has_image then
	const r, g, b, a = basic_s.rgba_color_opt(color);
	obj.pixelshader("recol_one@ドロップシャドウ@Basic_S", "object", "tempbuffer", { r, g, b, a; -alpha, alpha; 1; });
end

-- prepare the target to draw.
obj.pixelshader("unalpha@合成@Basic_S", "tempbuffer", cache_name);

-- draw using the selected blend mode.
obj.setoption("drawtarget", "tempbuffer");
const prev_blend = obj.getoption("blend");
obj.setoption("blend", blend_name);
obj.draw();
obj.setoption("blend", prev_blend);

-- carve the image.
obj.pixelshader("mask@合成@Basic_S", "tempbuffer", cache_name, { 1 }, "mask");
assert(obj.copybuffer("object", "tempbuffer"));
