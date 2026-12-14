--information:XY軸変形@Basic_S ${PACKAGE_VERSION} by ${AUTHOR}
---$script_tips:X, Y 軸方向に伸びたアンカーをマウス操作することで変形します．
--label:Basic_S\変形
--require:${LEAST_AVIUTL_VERSION}
---$track:X軸移動先X, min = -4000, max = 4000, step = 0.01, scale = 0.25
local xX = 100

---$track:X軸移動先Y, min = -4000, max = 4000, step = 0.01, scale = 0.25
local xY = 0

--trackgroup@xX,xY:axis_x
---$tips:X 軸方向に拡大縮小します．
---$checksection:X長さ変更
local stretch_X = false

---$track:Y軸移動先X, min = -4000, max = 4000, step = 0.01, scale = 0.25
local yX = 0

---$track:Y軸移動先Y, min = -4000, max = 4000, step = 0.01, scale = 0.25
local yY = -100

--trackgroup@yX,yY:axis_y
---$tips:Y 軸方向に拡大縮小します．
---$checksection:Y長さ変更
local stretch_Y = false

---$checksection:中心の位置を変更
local move_center = true

--group:その他,false
---$nolang: name
---$tips:PI = {
---     :  xX, xY: number?,
---     :  stretch_X: boolean|number|nil,
---     :  yX, yY: number?,
---     :  stretch_Y: boolean|number|nil,
---     :  move_center: boolean|number|nil,
---     :}
---$value:PI
local PI = {}

---$value:X軸
local axis_X = {}

--hide@axis_X
---$value:Y軸
local axis_Y = {}

--hide@axis_Y
local obj, math, tonumber = obj, math, tonumber;
local basic_s = require("Basic_S");

-- set anchors.
if obj.getoption("gui") then
	local cx, cy = 0, 0;
	if not move_center then
		cx, cy = obj.getvalue("center");
		cx, cy = cx + obj.cx, cy + obj.cy;
	end
	obj.setanchor("xX,xY", 0, "line", "rgba", 0xf05050c0, "offset", cx, cy);
	obj.setanchor("yX,yY", 0, "line", "rgba", 0x208020c0, "offset", cx, cy);
	obj.setanchor({ 0, 0, xX, xY }, 2, "line", "color", 0xf05050, "offset", cx, cy);
	obj.setanchor({ 0, 0, yX, yY }, 2, "line", "color", 0x208020, "offset", cx, cy);
end

--#region PI / normalize parameters.

-- take parameters.
xX = tonumber(axis_X[1]) or tonumber(PI.xX) or xX;
xY = tonumber(axis_X[2]) or tonumber(PI.xY) or xY;
stretch_X = basic_s.PI.as_bool(PI.stretch_X, stretch_X);
yX = tonumber(axis_Y[1]) or tonumber(PI.yX) or yX;
yY = tonumber(axis_Y[2]) or tonumber(PI.yY) or yY;
stretch_Y = basic_s.PI.as_bool(PI.stretch_Y, stretch_Y);
move_center = basic_s.PI.as_bool(PI.move_center, move_center);

-- normalize parameters.
local w, h = obj.w, obj.h;
if not stretch_X then
	local l = (xX ^ 2 + xY ^ 2) ^ 0.5;
	if l <= 0 then xX, xY, l = 1, 0, 1 end
	l = l ^ -1 * w / 2;
	xX, xY = l * xX, l * xY;
end
if not stretch_Y then
	local l = (yX ^ 2 + yY ^ 2) ^ 0.5;
	if l <= 0 then yX, yY, l = 0, 1, 1 end
	l = l ^ -1 * h / 2;
	yX, yY = l * yX, l * yY;
end

--#endregion PI / normalize parameters.

-- draw.
obj.setoption("drawtarget", "tempbuffer",
	2 * math.ceil(math.abs(xX) + math.abs(yX)),
	2 * math.ceil(math.abs(xY) + math.abs(yY)));
obj.drawpoly(
	-xX + yX, -xY + yY, 0,  xX + yX,  xY + yY, 0,
	 xX - yX,  xY - yY, 0, -xX - yX, -xY - yY, 0);
assert(obj.copybuffer("object", "tempbuffer"));

-- adjust the center.
if not move_center then
	local cx, cy, _ = obj.getvalue("center");
	cx, cy = cx + obj.cx, cy + obj.cy;
	local Cx, Cy =
		xX * 2 * cx / w - yX * 2 * cy / h,
		xY * 2 * cx / w - yY * 2 * cy / h;
	obj.cx, obj.cy = obj.cx + Cx - cx, obj.cy + Cy - cy;
end
