`ifndef SVA_STATIC_LIB_SVH
`define SVA_STATIC_LIB_SVH

// 仅在VC_STATIC_HOME已由用户配置且include路径指向真实安装包时启用。
// sva_lib.h是用户指定的候选顶层头文件；其内容、嵌套include和宏API
// 必须先通过scripts/scan_synopsys_sva.sh及人工检查确认。
`ifdef SVA_ENABLE_VC_STATIC_HEADER
  `include "sva_lib.h"
`endif

`endif
