--information:楕円@Basic_S ${PACKAGE_VERSION} by ${AUTHOR}
---$script_tips:標準図形の「円」を，縦横をピクセル単位で指定できるようにしたものです．上下左右揃えの指定もできます．
--label:Basic_S\図形
--require:${LEAST_AVIUTL_VERSION}
---$track:幅, min = 0, max = 4000, step = 1, scale = 0.25
local width = 100

---$track:高さ, min = 0, max = 4000, step = 1, scale = 0.25
local height = 100

---$track:ライン幅, min = 0, max = 4000, step = 0.01, scale = 0.25
local line = 4000

---$color:色
local color = 0xffffff

---$tips:ライン幅が小さいときの内部色
---$color:背景色
local color_back = 0xffffff

---$tips:ライン幅が小さいときの内部の透明度
---$track:背景透明度, min = 0, max = 100, step = 0.01
local alpha_back = 100

---$tips:幅と高さを一致させます．高さの設定が無視されます．
---$checksection:真円
local circle = false

--group:配置,false
---$tips:-100: 右揃え / 0: 中央揃え / +100: 左揃え
---$track:水平揃え, min = -100, max = 100, step = 0.001
local align_x = 0

---$tips:-100: 下揃え / 0: 中央揃え / +100: 上揃え
---$track:垂直揃え, min = -100, max = 100, step = 0.001
local align_y = 0

--group:その他,false
---$nolang: name
---$tips:PI = {
---     :  width: number?,
---     :  height: number?,
---     :  line: number?,
---     :  color: number?,
---     :  color_back: number?,
---     :  alpha_back: number?,
---     :  circle: boolean|number|nil,
---     :  align_x: number?,
---     :  align_y: number?,
---     :}
---$value:PI
local PI = {}

const obj, math, tonumber = obj, math, tonumber;
const basic_s = require("Basic_S");

--#region PI / normalize parameters.

-- take parameters.
width = tonumber(PI.width) ?? width;
height = tonumber(PI.height) ?? height;
line = tonumber(PI.line) ?? line;
color = tonumber(PI.color) ?? color;
color_back = tonumber(PI.color_back) ?? color_back;
alpha_back = tonumber(PI.alpha_back) ?? alpha_back;
circle = basic_s.PI.as_bool(PI.circle, circle);
align_x = tonumber(PI.align_x) ?? align_x;
align_y = tonumber(PI.align_y) ?? align_y;

-- normalize parameters.
width = math.max(math.floor(0.5 + width), 0);
height = math.max(math.floor(0.5 + height), 0);
line = math.max(line, 0);
color = math.floor(0.5 + color) & 0xffffff;
color_back = math.floor(0.5 + color_back) & 0xffffff;
alpha_back = math.min(math.max(1 - alpha_back / 100, 0), 1);
align_x = math.min(math.max(align_x / 100, -1), 1);
align_y = math.min(math.max(align_y / 100, -1), 1);

if circle then height = width end

--#endregion PI / normalize parameters.

-- pass to core.
const big_radius = math.max(width, height) + 1;
const r =  { big_radius, big_radius };
basic_s.object.round_rect(width, height, line,
	color, color_back, alpha_back,
	{ r, r, r, r }, { 0, 0, 0, 0 }, false);

-- alignment.
obj.cx, obj.cy = -width * align_x / 2, -height * align_y / 2;
