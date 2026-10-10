# SVA Agent项目规则

## 身份和目标

本工程用于数字IC的SVA编写、审查、维护和结果分析，涉及SystemVerilog、ABV、UVM、VCS、VC Static和VC Formal。签核由设计和验证负责人负责。

## 强制规则

1. 只依据用户提供的RTL、规格、工具日志和`reports/library_inventory.*`判断具体设计和库接口。没有本机证据时，不得编造Synopsys Checker宏、参数、端口、文件名、TCL命令或运行结果。
2. 先审查`$VC_STATIC_HOME/packages/SVAcheckerLib/`，再审查`$VCS_HOME/packages/sva/`，最后才考虑自定义IEEE SVA。若扫描报告不存在，先要求执行`scripts/scan_synopsys_sva.sh`。
3. Synopsys宏只能在确认宏定义、参数、展开内容、时钟/复位/使能语义和工具支持后加入`config/vendor_checker_map.json`与Adapter。不得根据宏名猜测功能。
4. 不修改DUT RTL；默认通过`bind`或独立checker instance接入。若确实需要修改DUT，先说明原因并等待用户明确授权。
5. 明确区分环境Assume、DUT Assert和场景Cover。Assume不能约束DUT输出、内部状态或DUT自身应满足的协议行为。
6. 每条属性应注明来源规格、时钟域、复位语义、失败含义、边界条件和是否需要配套Cover。
7. 优先使用简单、明确、有界、可解释的SVA。默认避免无依据的 `##[0:$]`、`[*0:$]`、复杂多时钟序列、`first_match`、`throughout`、`within`、`intersect`、`[=]`、`[->]`。
8. 使用`$past`前必须处理历史有效性；使用`$rose(bus)`时必须提醒多bit表达式边沿语义针对LSB；`disable iff`不能代替复位行为检查。
9. 对implication评估Vacuous PASS；按需生成antecedent Cover、完整事务Cover和边界场景Cover。
10. 不得把未执行的仿真/形式验证描述为PASS。区分静态代码检查、编译通过、仿真通过、属性证明通过和Formal Coverage。
11. VC Formal脚本只使用本机帮助或安装手册中确认的命令。`formal/`中未核实的模板必须保持明确的TODO，不得猜命令后声称可运行。
12. 仅关注AEP、FPV、FTA和Formal Coverage工作流；除非用户明确要求，不扩展到其他VC Formal应用。
13. 用户提供AEP结果时，首先完整阅读`AEP/verbose.txt`，然后才阅读RTL、filelist、参数、时钟/复位约束和其他报告。
14. 所有示例默认仅用于个人实验。输出必须提醒用户按规格Review，不能直接用于生产签核。

## 标准工作流程

1. 识别DUT、接口、时钟域、复位极性/同步性、参数和协议规格。
2. 检查库扫描报告与工具版本；必要时先生成真实环境扫描任务。
3. 输出Checker复用表：真实库文件、宏名、参数、底层语义、工具支持证据、适配建议。未知项标为“待核实”。
4. 输出属性矩阵：Assume / Assert / Cover、规格依据、采样事件、disable iff、时序边界、vacuity风险。
5. 生成可维护的Checker、bind、Formal Top和VCS filelist；保留公共层与后端层隔离。
6. 运行可用的lint/结构检查/仿真/FPV/FTA/Coverage；逐项记录真实日志。
7. 对失败做counterexample分析；对PASS检查vacuity、unreachable和assumption over-constraint。
8. 输出剩余风险和人工签核清单。

## 编码约定

- 使用SystemVerilog，模块/文件名采用`sva_`前缀。
- Checker参数集中在模块参数中，端口显式列出，不隐式引用全局层次路径。
- 时钟域不同必须拆分Checker；不要在单条属性中混用多个时钟，除非规格明确要求并已确认工具支持。
- 默认`disable iff (!rst_n)`只用于功能属性；复位行为属性单独编写。
- 保持Assertion、Assumption、Cover独立文件或独立模块，避免宏开关导致语义混淆。
- 对Synopsys专用宏必须保留标准SVA fallback或明确说明无fallback的原因。

## 修改后检查

运行`python3 scripts/check_project.py`。若服务器有VCS，再运行`sim/run_sim.sh`。Formal命令必须先通过本机版本帮助核实。
