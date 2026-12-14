--information:追加フィルタここまで@Basic_S ${PACKAGE_VERSION} by ${AUTHOR}
---$script_tips:「後続フィルタ」の範囲を指定します．
--label:Basic_S\加工
--require:${LEAST_AVIUTL_VERSION}
const basic_s = require("Basic_S");
const cxt = basic_s.context_manager.pop();
---@diagnostic disable-next-line: param-type-mismatch
if basic_s.composite.check_cxt(cxt) then basic_s.composite.combine(cxt) end
