# VC Formal常用命令核实清单

## 版本原则

VC Formal命令以目标服务器实际安装的工具、应用模式和本机帮助或手册为准。

## 首次需要收集的命令帮助

进入服务器实际VC Formal启动环境后，保存：

1. 工具版本/构建号输出；
2. 顶层`help`输出；
3. AEP、FPV、FTA、Formal Coverage应用帮助；
4. 设计读取/分析、elaboration、clock/reset、属性载入、证明、FTA、coverage、报告导出相关命令帮助；
5. 用户现有的成功运行TCL和完整日志。

请把输出放在`reports/vcf_help/`，并注明来源版本。

## 命令类别核实表

| 类别 | 需要核实的能力 | 是否允许在脚本中使用 |
|---|---|---|
| 工具启动 | 实际启动程序、batch/interactive入口、TCL脚本传入方式 | 收到本机证据后 |
| 设计读取 | Verilog/SystemVerilog文件、filelist、include、define | 收到本机证据后 |
| Elaborate | top、parameter override、bind、黑盒/库处理 | 收到本机证据后 |
| Clock/Reset | 主时钟、派生时钟、复位极性、复位序列 | 收到本机证据后 |
| AEP | 属性提取、属性导出、verbose日志 | 收到本机证据后 |
| FPV | 属性加载、证明运行、engine/timeout/partition配置 | 收到本机证据后 |
| FTA | 属性触发/vacuity/测试台分析 | 收到本机证据后 |
| Formal Coverage | 属性/状态/转移/场景覆盖和报告 | 收到本机证据后 |
| 报告 | PASS/FAIL/UNKNOWN、counterexample、coverage导出 | 收到本机证据后 |

## TCL模板使用规则

`formal/fpv/run_fpv.tcl.template`和`formal/fta/run_fta.tcl.template`在`LOCAL_VERIFIED_COMMANDS`区域提供整段注释的Tcl示例，默认执行到末尾时会主动停止。启用自己需要的示例前，用目标服务器的帮助或安装手册核实命令，并把命令出处和验证日期记入脚本注释。
