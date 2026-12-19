--information:回転中心アンカー指定@Basic_S ${PACKAGE_VERSION} by ${AUTHOR}
---$script_tips:オブジェクトの回転中心を，アンカーによるマウス操作で指定できます．ここで変更した回転中心は，後続のフィルタ効果にのみ影響します．
--label:Basic_S\配置
--require:${LEAST_AVIUTL_VERSION}
---$nolang: name
---$track:X, min = -4000, max = 4000, step = 0.01, scale = 0.25
local X = 0

---$nolang: name
---$track:Y, min = -4000, max = 4000, step = 0.01, scale = 0.25
local Y = 0

---$nolang: name
---$track:Z, min = -4000, max = 4000, step = 0.01, scale = 0.25
local Z = 0

--trackgroup@X,Y,Z:pos
---$select:アンカー範囲
---平面 = 0
---空間 = 1
---平面(画面基準) = 2
---空間(画面基準) = 3
local space = 1

--hide@Z:space==0
--hide@Z:space==2
---$checksection:相対指定
local relative = false

--hide@relative:space>1
--group:その他,false
---$nolang: name
---$tips:PI = {
---     :  X, Y, Z: number?,
---     :  space: string?,
---     :  relative: boolean|number|nil,
---     :}
---$value:PI
local PI = {}

const obj, tonumber, math = obj, tonumber, math;
const basic_s = require("Basic_S");

-- set anchors.
if obj.getoption("gui") then
	local cx, cy, cz = 0, 0, 0;
	if relative and space < 2 then
		cx, cy, cz = obj.getvalue("center");
		cx += obj.cx; cy += obj.cy; cz += obj.cz;
	end
	if space == 0 then
		obj.setanchor("X,Y", 0, "line", "offset", cx, cy);
	elseif space == 1 then
		obj.setanchor("X,Y,Z", 0, "xyz", "line", "offset.xyz", cx, cy, cz);
	elseif space == 2 then
		obj.setanchor("X,Y", 0, "line", "screen");
	else
		obj.setanchor("X,Y,Z", 0, "xyz", "line", "screen");
	end
end

--#region PI / normalize parameters

-- take parameters.
X = tonumber(PI.X) ?? X;
Y = tonumber(PI.Y) ?? Y;
Z = tonumber(PI.Z) ?? Z;
if type(PI.space) == "string" then
	const name2num = {
		["平面"] = 0, ["空間"] = 1,
		["平面(画面基準)"] = 2, ["空間(画面基準)"] = 3
	};
	space = name2num[PI.space] ?? space;
end
relative = basic_s.PI.as_bool(PI.relative, relative);

-- normalize parameters.
space = math.min(math.max(math.floor(0.5 + space), 0), 3);
relative = relative and space < 2;

--#endregion PI / normalize parameters

-- adjust the anchor position.
if relative or space == 0 then
	local cx, cy, cz = obj.getvalue("center");
	cx += obj.cx; cy += obj.cy; cz += obj.cz;
	if relative then X += cx; Y += cy; Z += cz; end
	if space == 0 then Z = cz end
elseif space >= 2 then
	-- 3D calculation.
	if space == 2 then Z = 0 end

	-- camera control.
	const has_camera = obj.getoption("camera_mode") ~= 0;
	if has_camera then
		const cp = obj.getoption("camera_param");

		-- calculate camera rotation.
		local Zx, Zy, Zz = cp.tx - cp.x, cp.ty - cp.y, cp.tz - cp.z;
		local L = (Zx ^ 2 + Zy ^ 2 + Zz ^ 2) ^ 0.5;
		if L <= 0 then Zx, Zy, Zz = 0, 0, 1;
		else Zx /= L; Zy /= L; Zz /= L end
		local Yx, Yy, Yz = -cp.ux, -cp.uy, -cp.uz;
		local Xx, Xy, Xz = Yy * Zz - Yz * Zy, Yz * Zx - Yx * Zz, Yx * Zy - Yy * Zx;
		L = (Xx ^ 2 + Xy ^ 2 + Xz ^ 2) ^ 0.5;
		Xx /= L; Xy /= L; Xz /= L
		Yx, Yy, Yz = Zy * Xz - Zz * Xy, Zz * Xx - Zx * Xz, Zx * Xy - Zy * Xx;
		L = (Yx ^ 2 + Yy ^ 2 + Yz ^ 2) ^ 0.5;
		Yx /= L; Yy /= L; Yz /= L

		-- adjust by the field of view and the distance.
		Z = cp.d * (1 + Z / 1024);

		-- adjust by the camera rotation and position.
		X, Y, Z =
			cp.x + Xx * X + Yx * Y + Zx * Z,
			cp.y + Xy * X + Yy * Y + Zy * Z,
			cp.z + Xz * X + Yz * Y + Zz * Z;
	end

	-- group controls.
	const group_layer = obj.getoption("group_info", 0);
	const function rotate_inv(x, y, z, rx, ry, rz)
		rx *= math.pi / 180; ry *= math.pi / 180; rz *= math.pi / 180;
		local c, s = math.cos(rx), -math.sin(rx);
		y, z = c * y - s * z, s * y + c * z;
		c, s = math.cos(ry), -math.sin(ry);
		z, x = c * z - s * x, s * z + c * x;
		c, s = math.cos(rz), -math.sin(rz);
		x, y = c * x - s * y, s * x + c * y;
		return x, y, z;
	end
	if obj.effect_layer <= group_layer then
		-- adjust by the group controls.
		const groups = { group_layer };
		local more_groups = false;
		for i = 2, obj.layer - 1 do
			const l = obj.getoption("group_info", i);
			if l <= 0 or obj.effect_layer > group_layer then
				more_groups = l > 0;
				break;
			end
			table.insert(groups, l);
		end

		-- process in the reverse order.
		for i = #groups, 1, -1 do
			const l = groups[i];
			local ox, oy, oz =
				tonumber(obj.getvalue(l, "グループ制御", "X")) ?? 0,
				tonumber(obj.getvalue(l, "グループ制御", "Y")) ?? 0,
				tonumber(obj.getvalue(l, "グループ制御", "Z")) ?? 0;
			const rx, ry, rz, zm =
				(tonumber(obj.getvalue(l, "グループ制御", "X軸回転")) ?? 0) % 360,
				(tonumber(obj.getvalue(l, "グループ制御", "Y軸回転")) ?? 0) % 360,
				(tonumber(obj.getvalue(l, "グループ制御", "Z軸回転")) ?? 0) % 360,
				(tonumber(obj.getvalue(l, "グループ制御", "拡大率")) ?? 100) / 100;
			if not (has_camera or more_groups or i < #groups) then
				-- adjust for the camera center.
				ox *= 1 + Z / 1024; oy *= 1 + Z / 1024;
			end
			X -= ox; Y -= oy; Z -= oz;
			X, Y, Z = rotate_inv(X, Y, Z, rx, ry, rz);
			X /= zm; Y /= zm; Z /= zm;
		end
	end

	-- revert local transforms.
	-- offset.
	local ox, oy, oz = obj.getvalue("pos");
	ox += obj.ox; oy += obj.oy oz += obj.oz;
	if not (has_camera or group_layer > 0) then
		-- adjust for the camera center.
		X /= 1 + Z / 1024; Y /= 1 + Z / 1024;
	end
	X -= ox; Y -= oy; Z -= oz;

	-- rotation.
	local rx, ry, rz = obj.getvalue("angle");
	rx += obj.rx; ry += obj.ry; rz += obj.rz;
	X, Y, Z = rotate_inv(X, Y, Z, rx, ry, rz);

	-- scale.
	local sx, sy, sz = obj.getvalue("scale");
	sx *= obj.sx; sy *= obj.sy; sz *= obj.sz;
	X /= sx; Y /= sy; Z /= sz;

	-- center.
	local cx, cy, cz = obj.getvalue("center");
	cx += obj.cx; cy += obj.cy; cz += obj.cz;
	X += cx; Y += cy; Z += cz;
end

-- apply.
basic_s.set_rotation_center(X, Y, Z, true);
