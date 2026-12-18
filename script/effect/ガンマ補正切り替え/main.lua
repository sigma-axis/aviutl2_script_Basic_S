--information:ガンマ補正切り替え@Basic_S ${PACKAGE_VERSION} by ${AUTHOR}
---$script_tips:RGB 空間のガンマ補正を解除して線形 RGB に変換したり，逆にガンマ補正をかけたりします．
--label:Basic_S\色調整
--filter
--require:${LEAST_AVIUTL_VERSION}
---$check:ガンマ補正解除
local to_linear = true

--[[pixelshader@en_gamma:
---$include "en_gamma.hlsl"
]]
--[[pixelshader@de_gamma:
---$include "de_gamma.hlsl"
]]
obj.pixelshader(to_linear ? "de_gamma" : "en_gamma", "object", "object");
