# SVA接入任务清单

根据RTL和设计规格，为目标模块建立SVA验证接入。

## 执行顺序

1. 阅读规格和RTL，列出端口方向、参数、时钟域、复位类型、接口协议、延迟和异常行为。
2. 阅读`reports/library_inventory.md`和`reports/library_inventory.json`，优先复用已核实的VC Static Checker，再检查VCS SVA Library。未核实的宏不得使用。
3. 先给出属性矩阵：Assume / Assert / Cover、规格依据、时钟、复位、触发条件、检查窗口、失败含义和vacuity风险。
4. 生成完整SystemVerilog Checker、bind文件、必要的Formal Top、Assumption、Assertion和Cover文件。
5. 保持DUT RTL不变。多时钟域拆分Checker。复位检查与功能属性分离。
6. 列出VCS仿真的正常场景和故障场景。Formal Tcl命令须通过本机帮助核实。
7. 执行`python3 scripts/check_project.py`，并报告真实检查结果。

优先编写简单、有界、可解释的SVA。使用`$past`时检查历史有效性，为蕴含属性检查空成功。Assume描述DUT外部环境，Cover检查重要场景是否可达。提交前按设计规格审查。
