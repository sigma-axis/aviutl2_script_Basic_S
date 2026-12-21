--information:合成@Basic_S ${PACKAGE_VERSION} by ${AUTHOR}
---$script_tips:画像や動画，図形やテキストなどをオブジェクトに合成します．
--label:Basic_S\加工
--filter
--require:${LEAST_AVIUTL_VERSION}
---$tips:PI = {
---     :  source_type: string?,
---     :  file_path: string?,
---     :  video_start: number?,
---     :  video_rate: number?,
---     :  video_loop: boolean|number|nil,
---     :  text_content: string?,
---     :  text_font_size: number?,
---     :  text_font_name: string?,
---     :  text_color_main: number?,
---     :  text_color_sub: number?,
---     :  text_decoration: string?,
---     :  text_is_bold: boolean|number|nil,
---     :  text_is_italic: boolean|number|nil,
---     :  text_space_char: number?,
---     :  text_space_line: number?,
---     :  text_speed: number?,
---     :  text_align: string?,
---     :  fig_name: string?,
---     :  fig_size: number?,
---     :  fig_aspect: number?,
---     :  fig_line: number?,
---     :  fig_color: number?,
---     :  fig_round: boolean|number|nil,
---     :  layer_index_base: string?,
---     :  layer_index: number?,
---     :  layer_effect: boolean|number|nil,
---     :  layer_position: boolean|number|nil,
---     :  layer_rotation: boolean|number|nil,
---     :  layer_alpha: boolean|number|nil,
---     :  buff_type: string?,
---     :  buff_keep_center: boolean|number|nil,
---     :  buff_keep_alpha: boolean|number|nil,
---     :  buff_clear_frm: boolean|number|nil,
---     :  buff_name: string?,
---     :  buff_restore_params: boolean|number|nil,
---     :  ...
---     :}
---$select:種類
---画像ファイル = 0
---動画ファイル = 1
---テキスト = 2
---図形 = 3
---別レイヤー = 4
---画像バッファ = 5
local source_type = 0

---$file:ファイル
local file_path = ""

--hide@file_path:source_type>1
--group@video_group:動画ファイル設定,true
--hide@video_group:source_type~=1
---$track:video::再生開始秒, min = 0, max = 36000, step = 0.001, scale = 0.0083333
local video_start = 0

--hide@video_start:source_type~=1
---$tips:再生位置は，経過時間×再生速度という単純な計算式のため，途中で再生速度を変えるとジャンプが発生することがあります．
---$track:video::再生速度, min = -2000, max = 2000, step = 0.001, scale = 0.4
local video_rate = 100

--hide@video_rate:source_type~=1
---$check:video::ループ再生
local video_loop = false

--hide@video_loop:source_type~=1
---$text:text::テキスト
local text_content = ""

--hide@text_content:source_type~=2
--group@text_group_font:フォント設定,true
--hide@text_group_font:source_type~=2
---$track:text::サイズ, min = 1, max = 1000, step = 0.01, scale = 0.256
local text_font_size = 40

--hide@text_font_size:source_type~=2
---$font:text::フォント
local text_font_name = "Yu Gothic UI"

--hide@text_font_name:source_type~=2
---$color:text::文字色
local text_color_main = 0xffffff

--hide@text_color_main:source_type~=2
---$color:text::影・縁色
local text_color_sub = 0x000000

--hide@text_color_sub:source_type~=2
---$select:text::文字装飾
---標準文字 = 0
---影付き文字 = 1
---影付き文字(薄) = 2
---縁取り文字 = 3
---縁取り文字(細) = 4
---縁取り文字(太) = 5
---縁取り文字(角) = 6
local text_decoration = 0

--hide@text_decoration:source_type~=2
---$checksection:text::太字
local text_is_bold = false

--hide@text_is_bold:source_type~=2
---$checksection:text::斜体
local text_is_italic = false

--hide@text_is_italic:source_type~=2
--group@text_group_format:書式設定,true
--hide@text_group_format:source_type~=2
---$track:text::字間, min = -500, max = 500, step = 0.01, scale = 0.1
local text_space_char = 0

--hide@text_space_char:source_type~=2
---$track:text::行間, min = -500, max = 500, step = 0.01, scale = 0.1
local text_space_line = 0

--hide@text_space_line:source_type~=2
---$nolang: zero_label
---$track:text::表示速度, min = 0, max = 100, step = 0.01, zero_label=---
local text_speed = 0

--hide@text_speed:source_type~=2
---$select:text::文字揃え
---左寄せ[上] = 0
---中央揃え[上] = 1
---右寄せ[上] = 2
---左寄せ[中] = 3
---中央揃え[中] = 4
---右寄せ[中] = 5
---左寄せ[下] = 6
---中央揃え[下] = 7
---右寄せ[下] = 8
---縦書 上寄[右] = 9
---縦書 中央[右] = 10
---縦書 下寄[右] = 11
---縦書 上寄[中] = 12
---縦書 中央[中] = 13
---縦書 下寄[中] = 14
---縦書 上寄[左] = 15
---縦書 中央[左] = 16
---縦書 下寄[左] = 17
local text_align = 0

--hide@text_align:source_type~=2
--group@fig_group:図形設定,true
--hide@fig_group:source_type~=1
---$tips:ボタンクリックで SVG ファイルも選択できます．
---$figure:fig::図形の種類
local fig_name = "円"

--hide@fig_name:source_type~=3
---$track:fig::サイズ, min = 0, max = 4000, step = 1, scale = 0.125
local fig_size = 100

--hide@fig_size:source_type~=3
---$tips:正で縦長 / 負で横長
---$track:fig::縦横比, min = -100, max = 100, step = 0.001
local fig_aspect = 0

--hide@fig_aspect:source_type~=3
---$track:fig::ライン幅, min = 0, max = 4000, step = 1, scale = 0.125
local fig_line = 4000

--hide@fig_line:source_type~=3
---$color:fig::色
local fig_color = 0xffffff

--hide@fig_color:source_type~=3
---$checksection:fig::角を丸くする
local fig_round = false

--hide@fig_round:source_type~=3
---$select:layer::レイヤー位置
---絶対指定 = 0
---相対指定 = 1
local layer_index_base = 1

--hide@layer_index_base:source_type~=4
---$value:layer::番号
local layer_index = -1

--hide@layer_index:source_type~=4
--group@layer_group_restore:復元項目,true
--hide@layer_group_restore:source_type~=4
---$checksection:layer::フィルタ効果
local layer_effect = true

--hide@layer_effect:source_type~=4
---$checksection:layer::位置の復元
local layer_position = false

--hide@layer_position:source_type~=4
---$checksection:layer::回転拡大の復元
local layer_rotation = false

--hide@layer_rotation:source_type~=4
---$checksection:layer::透明度の復元
local layer_alpha = false

--hide@layer_alpha:source_type~=4
--group@buff_group:バッファ設定,true
--hide@buff_group:source_type~=1
---$select:buff::バッファの種類
---このオブジェクト = 0
---フレームバッファ = 1
---仮想バッファ = 2
---一時キャッシュ = 3
---長期キャッシュ = 4
local buff_type = 2

--hide@buff_type:source_type~=5
---$checksection:buff::回転中心を維持
local buff_keep_center = true

--hide@buff_keep_center:source_type~=5
--hide@buff_keep_center:buff_type~=0
---$checksection:buff::アルファチャンネルを維持
local buff_keep_alpha = true

--hide@buff_keep_alpha:source_type~=5
--hide@buff_keep_alpha:buff_type~=1
---$checksection:buff::フレームバッファをクリア
local buff_clear_frm = false

--hide@buff_clear_frm:source_type~=5
--hide@buff_clear_frm:buff_type~=1
---$tips:一時キャッシュの場合は "cache:---" の "---" 部分．
---$string:buff::キャッシュ名
local buff_name = "my_cache"

--hide@buff_name:source_type~=5
--hide@buff_name:buff_type<3
---$checksection:buff::位置や回転を復元
local buff_restore_params = false

--hide@buff_restore_params:source_type~=5
--hide@buff_restore_params:buff_type<3
--separator@buff_ILS_note:「長期キャッシュ」や「位置や回転を復元」には InlineScene_S が必要です．
--hide@buff_ILS_note:source_type~=5
--hide@buff_ILS_note:buff_type<3
--group:描画,true
---$nolang: name
---$track:X, min = -4000, max = 4000, step = 0.01, scale = 0.25
local X = 0

---$nolang: name
---$track:Y, min = -4000, max = 4000, step = 0.01, scale = 0.25
local Y = 0

--trackgroup@X,Y:pos
---$select:アンカー基準
---回転中心 = 0
---左上 = 1
---上 = 2
---右上 = 3
---左 = 4
---中央 = 5
---右 = 6
---左下 = 7
---下 = 8
---右下 = 9
local mode_anchor_base = 0

---$track:拡大率, min = 0, max = 5000, step = 0.001, scale = 0.16
local zoom = 100

---$track:回転, min = -1440, max = 1440, step = 0.01, scale = 0.25
local rotate = 0

---$track:透明度, min = 0, max = 100, step = 0.01
local alpha = 0

---$checksection:サイズ固定
local fixed_size = false

--hide@fixed_size:filter~=0
--group:配置,false
---$checksection:補間なし
local no_smooth = false

---$select:画像ループ
---なし = 0
---横 = 1
---縦 = 2
---縦横 = 3
local mode_tile = 0

--group:合成,false
---$select:モード
---前方から合成 = 0
---前方から合成(クリッピング) = 1
---後方から合成 = 2
---後方から合成(クリッピング) = 3
---アルファ値を乗算 = 4
---色情報を上書き = 5
---輝度をアルファ値として上書き = 6
---輝度をアルファ値として乗算 = 7
local mode_draw = 0

--hide@fixed_size:mode_tile~=0
--hide@fixed_size:mode_draw==1
--hide@fixed_size:mode_draw>3
--hide@fixed_size:filter~=0
---$nolang: option:alpha_add, option:alpha_max, option:alpha_sub, option:alpha_add2, option:rgba_add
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

--hide@blend:mode_draw>3
--group:追加効果,false
---$tips:合成前に，ロードした画像にフィルタ効果を適用できます．
---     :「後続フィルタ」の範囲は「追加フィルタここまで」で区切ることができます．
---     :フィルタオブジェクトの場合「後続フィルタ」は効果ありません．
---$select:追加のフィルタ効果
---なし = 0
---後続フィルタ = 1
---スクリプト実行 = 2
local extra_filter = 0

---$tips:スクリプト内では追加で以下の変数が使用できます:
---     :X, Y, zoom, rotate, alpha, src_w, src_h
---$text:追加スクリプト
local extra_script = ""

--hide@extra_script:extra_filter~=2
--group:その他,false
---$nolang: name
---$tips:PI = {
---     :  ...,
---     :  X, Y: number?,
---     :  mode_anchor_base: string?,
---     :  zoom: number?,
---     :  rotate: number?,
---     :  alpha: number?,
---     :  fixed_size: boolean|number|nil,
---     :  no_smooth: boolean|number|nil,
---     :  mode_tile: string?,
---     :  mode_draw: string?,
---     :  blend: string?,
---     :  extra_filter: string?,
---     :  extra_script: string?,
---     :}
---$value:PI
local PI = {}

--[[pixelshader@tile:
---$include "tile.hlsl"
]]
--[[pixelshader@mask:
---$include "mask.hlsl"
]]
--[[pixelshader@unalpha:
---$include "unalpha.hlsl"
]]
--[[pixelshader@replace_col:
---$include "replace_col.hlsl"
]]
--[[pixelshader@luma_as_alpha:
---$include "luma_as_alpha.hlsl"
]]
--[[pixelshader@mask_by_luma:
---$include "mask_by_luma.hlsl"
]]
const obj, math, type, tonumber = obj, math, type, tonumber;
const basic_s = require("Basic_S");

-- set anchors.
if obj.getoption("gui") then
	const cx, cy = basic_s.anchor_base_pos(mode_anchor_base);
	obj.setanchor("X,Y", 0, "line", "offset", cx, cy);
end

--#region PI / normalize common parameters.

-- take common parameters.
if type(PI.source_type) == "string" then
	const name2num = {
		["画像ファイル"] = 0,
		["動画ファイル"] = 1,
		["テキスト"] = 2,
		["図形"] = 3,
		["別レイヤー"] = 4,
		["画像バッファ"] = 5,
	};
	source_type = name2num[PI.source_type] ?? source_type;
end

X = tonumber(PI.X) ?? X;
Y = tonumber(PI.Y) ?? Y;
zoom = tonumber(PI.zoom) ?? zoom;
rotate = tonumber(PI.rotate) ?? rotate;
alpha = tonumber(PI.alpha) ?? alpha;
fixed_size = basic_s.PI.as_bool(PI.fixed_size, fixed_size);
no_smooth = basic_s.PI.as_bool(PI.no_smooth, no_smooth);
mode_tile = basic_s.PI.tile_mode(PI.mode_tile, mode_tile);
mode_draw = basic_s.PI.composite_mode(PI.mode_draw, mode_draw);
const blend_name = basic_s.PI.blend_mode(PI.blend, blend);
if type(PI.extra_filter) == "string" then
	const name2num = { ["追加のフィルタ効果"] = 0, ["なし"] = 0, ["後続フィルタ"] = 1, ["スクリプト実行"] = 2, };
	extra_filter = name2num[PI.extra_filter] ?? extra_filter;
end

-- normalize common parameters.
source_type = math.min(math.max(math.floor(0.5 + source_type), 0), 5);

do	const cx, cy = basic_s.anchor_base_pos(mode_anchor_base);
	X += cx; Y += cy;
end
zoom = math.min(math.max(zoom / 100, 0), 50);
rotate = 2 * math.pi * ((rotate / 360) % 1);
alpha = math.min(math.max(1 - alpha / 100, 0), 1);
if obj.getinfo("filter") then
	if extra_filter == 1 then extra_filter = 0 end
	fixed_size = true;
end

--#endregion PI / normalize common parameters.

-- backup the current states.
const w, h, obj_props = obj.w, obj.h, basic_s.save_obj_props();
const cache_name = "cache:basic_s/combine/obj#"..obj.effect_id;
assert(obj.copybuffer(cache_name, "object"));

--#region type-specific loading process.

local load_state = 0; -- 0: failed to load, 1: successful load, 2: should skip this filter.
if source_type <= 1 then -- image or video file.
	--#region PI / normalize parameters.
	file_path = type(PI.file_path) == "string" ? PI.file_path : file_path;

	if source_type == 1 then
		video_start = tonumber(PI.video_start) ?? video_start;
		video_rate = tonumber(PI.video_rate) ?? video_rate;
		video_loop = basic_s.PI.as_bool(PI.video_loop, video_loop);
	end

	-- normalize.
	video_start = math.max(video_start, 0);
	video_rate = video_rate / 100;

	--#endregion PI / normalize parameters.

	-- try loading.
	if #file_path >= 4 then
		if source_type == 0 then
			load_state = obj.load("image", file_path) ? 1 : 0;
		else
			const f, r, s = obj.load("movie.info", file_path);
			if f > 0 and r > 0 and s > 0 then
				const video_len = f * s / r;

				local video_pos = video_start + video_rate * obj.time;
				if video_loop then video_pos = video_pos % video_len;
				else video_pos = math.min(math.max(video_pos, 0), video_len) end

				load_state = (obj.load("movie", file_path, math.max(video_pos, 0)) > 0
					and obj.w > 0 and obj.h > 0) ? 1 : 0;
			end
		end
	else load_state = 2 end -- assume no file is specified.

elseif source_type == 2 then -- text.
	--#region PI / normalize parameters.
	if type(PI.text_content) == "string" then text_content = PI.text_content end
	text_font_size = tonumber(PI.text_font_size) ?? text_font_size;
	if type(PI.text_font_name) == "string" then text_font_name = PI.text_font_name end
	text_color_main = tonumber(PI.text_color_main) ?? text_color_main;
	text_color_sub = tonumber(PI.text_color_sub) ?? text_color_sub;
	if type(PI.text_decoration) == "string" then
		const name2num = {
			["標準文字"] = 0, ["影付き文字"] = 1, ["影付き文字(薄)"] = 2,
			["縁取り文字"] = 3, ["縁取り文字(細)"] = 4, ["縁取り文字(太)"] = 5, ["縁取り文字(角)"] = 6,
		};
		text_decoration = name2num[PI.text_decoration] ?? text_decoration;
	end
	text_is_bold = basic_s.PI.as_bool(PI.text_is_bold, text_is_bold);
	text_is_italic = basic_s.PI.as_bool(PI.text_is_italic, text_is_italic);
	text_space_char = tonumber(PI.text_space_char) ?? text_space_char;
	text_space_line = tonumber(PI.text_space_line) ?? text_space_line;
	text_speed = tonumber(PI.text_speed) ?? text_speed;
	if type(PI.text_align) == "string" then
		const name2num = {
			["左寄せ[上]"] = 0, ["中央揃え[上]"] = 1, ["右寄せ[上]"] = 2,
			["左寄せ[中]"] = 3, ["中央揃え[中]"] = 4, ["右寄せ[中]"] = 5,
			["左寄せ[下]"] = 6, ["中央揃え[下]"] = 7, ["右寄せ[下]"] = 8,

			["縦書 上寄[右]"] =  9, ["縦書 中央[右]"] = 10, ["縦書 下寄[右]"] = 11,
			["縦書 上寄[中]"] = 12, ["縦書 中央[中]"] = 13, ["縦書 下寄[中]"] = 14,
			["縦書 上寄[左]"] = 15, ["縦書 中央[左]"] = 16, ["縦書 下寄[左]"] = 17,
		};
		text_align = name2num[PI.text_align] ?? text_align;
	end

	-- normalize.
	text_font_size = math.min(math.max(text_font_size, 1), 1000);
	text_color_main = math.floor(0.5 + text_color_main) & 0xffffff;
	text_color_sub = math.floor(0.5 + text_color_sub) & 0xffffff;
	text_decoration = math.min(math.max(math.floor(0.5 + text_decoration), 0), 6);
	text_space_char = math.min(math.max(text_space_char, -500), 500);
	text_space_line = math.min(math.max(text_space_line, -500), 500);
	text_speed = math.min(math.max(text_speed, 0), 100);
	text_align = math.min(math.max(math.floor(0.5 + text_align), 0), 17);

	--#endregion PI / normalize parameters.

	-- try loading.
	local prev_font = { obj.getfont() };
	obj.setfont(text_font_name, text_font_size,
		text_decoration, text_color_main, text_color_sub,
		text_is_bold, text_is_italic, text_space_char, text_space_line);
	text_content = basic_s.execute_text_script(text_content);
	load_state = obj.load("text", text_content, text_speed, obj.time, text_align) ? 1 : 2;
	obj.setfont(unpack(prev_font));

elseif source_type == 3 then -- figure.
	--#region PI / normalize parameters.
	if type(PI.fig_name) == "string" then fig_name = PI.fig_name end
	fig_size = tonumber(PI.fig_size) ?? fig_size;
	fig_aspect = tonumber(PI.fig_aspect) ?? fig_aspect;
	fig_line = tonumber(PI.fig_line) ?? fig_line;
	fig_color = tonumber(PI.fig_color) ?? fig_color;
	fig_round = basic_s.PI.as_bool(PI.fig_round, fig_round);

	-- normalize.
	fig_size = math.min(math.max(math.floor(0.5 + fig_size), 0), 4000);
	fig_aspect = math.min(math.max(fig_aspect / 100, -1), 1);
	fig_line = math.min(math.max(math.floor(0.5 + fig_line), 0), 4000);
	fig_color = math.floor(0.5 + fig_color) & 0xffffff;

	--#endregion PI / normalize parameters.

	-- try loading.
	if fig_size > 0 and -1 < fig_aspect and fig_aspect < 1 then
		load_state = obj.load("figure", fig_name, fig_color, fig_size, fig_line, fig_round, fig_aspect) ? 1 : 0;
	else load_state = 2 end

elseif source_type == 4 then -- another layer.
	--#region PI / normalize parameters.
	if type(PI.layer_index_base) == "string" then
		const name2num = {
			["絶対指定"] = 0,
			["相対指定"] = 1,
		};
		layer_index_base = name2num[PI.layer_index_base] ?? layer_index_base;
	end
	layer_index = tonumber(PI.layer_index) ?? layer_index;
	layer_effect = basic_s.PI.as_bool(PI.layer_effect, layer_effect);
	layer_position = basic_s.PI.as_bool(PI.layer_position, layer_position);
	layer_rotation = basic_s.PI.as_bool(PI.layer_rotation, layer_rotation);
	layer_alpha = basic_s.PI.as_bool(PI.layer_alpha, layer_alpha);

	-- normalize.
	layer_index_base = math.min(math.max(math.floor(0.5 + layer_index_base), 0), 1);
	if layer_index_base == 1 then layer_index += obj.layer end

	--#endregion PI / normalize parameters.

	-- try loading.
	const hdr = "layer"..layer_index;
	if layer_index ~= obj.layer and layer_index > 0
		and obj.getvalue(hdr)
		and obj.load("layer", layer_index, layer_effect)
		and obj.w > 0 and obj.h > 0 then
		-- restore properties.
		if layer_position then
			local x, y, z = obj.getvalue(hdr..".pos");
			---@diagnostic disable-next-line: assign-type-mismatch
			obj.ox += x; obj.oy += y; obj.oz += z;
			x, y, z = obj.getvalue(hdr..".center");
			---@diagnostic disable-next-line: assign-type-mismatch
			obj.cx += x; obj.cy += y; obj.cz += z;
		else obj.ox, obj.oy, obj.oz, obj.cx, obj.cy, obj.cz = 0, 0, 0, 0, 0, 0 end
		if layer_rotation then
			local x, y, z = obj.getvalue(hdr..".angle");
			---@diagnostic disable-next-line: assign-type-mismatch
			obj.rx += x; obj.ry += y; obj.rz += z;
			x, y, z = obj.getvalue(hdr..".scale");
			---@diagnostic disable-next-line: assign-type-mismatch
			obj.sx *= x; obj.sy *= y; obj.sz *= z;
		else obj.rx, obj.ry, obj.rz, obj.sx, obj.sy, obj.sz = 0, 0, 0, 1, 1, 1 end
		if layer_alpha then
			---@diagnostic disable-next-line: assign-type-mismatch
			obj.alpha *= obj.getvalue(hdr..".alpha");
		else obj.alpha = 1 end

		load_state = 1;
	else load_state = 2 end

elseif source_type == 5 then -- buffer.
	--#region PI / normalize parameters.
	if type(PI.buff_type) == "string" then
		const name2num = {
			["このオブジェクト"] = 0,
			["フレームバッファ"] = 1,
			["仮想バッファ"] = 2,
			["一時キャッシュ"] = 3,
			["長期キャッシュ"] = 4,
		};
		buff_type = name2num[PI.buff_type] ?? buff_type;
	end
	buff_keep_center = basic_s.PI.as_bool(PI.buff_keep_center, buff_keep_center);
	buff_keep_alpha = basic_s.PI.as_bool(PI.buff_keep_alpha, buff_keep_alpha);
	buff_clear_frm = basic_s.PI.as_bool(PI.buff_clear_frm, buff_clear_frm);
	if type(PI.buff_name) == "string" then buff_name = PI.buff_name end
	buff_restore_params = basic_s.PI.as_bool(PI.buff_restore_params, buff_restore_params);

	-- normalize.
	buff_type = math.min(math.max(math.floor(0.5 + buff_type), 0), 4);
	if buff_type == 3 then buff_name = "cache:"..buff_name end

	--#endregion PI / normalize parameters.

	-- try loading.
	if buff_type == 0 then
		load_state = 1;
		obj.ox, obj.oy, obj.oz = 0, 0, 0;
		if not buff_keep_center then obj.cx = 0;obj.cy = 0 end
		obj.cz = 0;
		obj.rx, obj.ry, obj.rz = 0, 0, 0;
		obj.sx, obj.sy, obj.sz = 1, 1, 1;
		obj.alpha = 1;
	elseif buff_type == 1 then
		load_state = obj.load("framebuffer",
			0, 0, obj.screen_w, obj.screen_h, buff_keep_alpha) ? 1 : 0;
		if load_state == 1 and buff_clear_frm then obj.clearbuffer("framebuffer") end
	elseif buff_type == 2 then load_state = obj.load("tempbuffer") ? 1 : 0;
	else
		local ils, ils_err = nil, nil;
		if buff_type == 4 or buff_restore_params then
			ils, ils_err = basic_s.ils_module();
		end

		if buff_type == 3 then
			-- common (shared) cache by AviUtl2.
			load_state = obj.copybuffer("object", buff_name) ? 1 : 0;
		elseif ils ~= nil then
			-- long-term cache by InlineScene_S.
			const list = ils.get_cache_list();
			if list[buff_name] ~= nil then
				obj.effect("InlineScene_S.Load", "name", buff_name);
				load_state = (obj.w > 0 and obj.h > 0) ? 1 : 0;
			end
		else
			-- explicitly show the error message to the user.
			const prev_font = { obj.getfont() };
			obj.setfont("Consolas", 40);
			load_state = obj.load("text", ils_err ?? "") ? 1 : 0;
			obj.setfont(unpack(prev_font));
		end

		if load_state == 1 and buff_restore_params and ils ~= nil then
			const p = ils.get_cache_data(buff_name,
				buff_type == 3 ? "shared" : "managed",
				obj.scene_id, obj.getinfo("rendering_id"), obj.getinfo("reference_frame"));
			if p then
				obj.ox, obj.oy = p.x, p.y;
				obj.cx, obj.cy = p.cx, p.cy;
				obj.rz = p.rz;
				obj.sx, obj.sy = p.sx, p.sy;
				obj.alpha = p.alpha;
			end
		end
	end
end
if load_state == 0 then return basic_s.void_return(); -- error case.
elseif load_state == 2 then
	-- replace with a dummy image.
	obj.clearbuffer("object", 1, 1);
	obj.ox, obj.oy, obj.oz = 0, 0, 0;
	obj.cx, obj.cy, obj.cz = 0, 0, 0;
	obj.rx, obj.ry, obj.rz = 0, 0, 0;
	obj.sx, obj.sy, obj.sz = 1, 1, 1;
	obj.alpha = 1;
end

--#endregion type-specific loading process.

-- apply extra filters if necessary.
local cxt; cxt = basic_s.composite.make_cxt(w, h, obj_props, cache_name,
	X, Y, zoom, rotate, alpha,
	fixed_size, no_smooth, mode_tile, mode_draw, blend_name,
	load_state == 2);
if extra_filter == 1 then

	-- push the context.
	basic_s.context_manager.push(cxt);

	-- apply subsequent filters.
	obj.effect();

	-- pop the context.
	cxt = basic_s.composite.check_cxt(basic_s.context_manager.pop(obj.effect_id));
elseif extra_filter == 2 then
	if not basic_s.execute_user_script(extra_script, "X,Y,zoom,rotate,alpha,src_w,src_h",
		X, Y, zoom, 2 * math.pi / 180 * rotate, alpha, w, h) then
		return basic_s.void_return();
	end
end
if obj.w <= 0 or obj.h <= 0 then return end -- assume subsequent filters already drew to framebuffer.

-- combine the two buffers.
if cxt then basic_s.composite.combine(cxt) end

if extra_filter == 1 then
	-- draw to the framebuffer.
	obj.setoption("drawtarget", "framebuffer");
	obj.draw();
end
