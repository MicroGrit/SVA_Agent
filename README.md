# SVA Agent

> **本工程仅用于个人实验和学习。属性、Tcl脚本和验证结论须按设计规格、本机工具及运行结果审查。生产签核由设计和验证负责人负责。**

## 1. 项目定位

SVA Agent用于数字IC的基于断言验证（ABV）和形式验证，部署在Linux服务器上。Checker通过`bind`接入，DUT RTL保持独立。

本工程按以下优先级组织验证实现：

1. **VC Static SVA Checker Library**：优先检查并复用`$VC_STATIC_HOME/packages/SVAcheckerLib/`中当前安装版本真实存在的Checker、Macro、Property和Assertion。
2. **VCS SVA Library**：用于VCS动态仿真和兼容性检查，检查`$VCS_HOME/packages/sva/`中当前安装版本的真实内容。
3. **IEEE SystemVerilog Assertions**：只有在已安装库中没有合适实现，或需要明确表达设计专有时序时，才使用公共层自定义SVA。

首次部署时，在目标服务器执行库扫描和工具探测。根据本机安装文件确认宏名、参数和接口，根据本机工具帮助确认VC Formal命令。扫描报告记录文件清单、include关系、宏签名和声明索引。

## 2. 工程能力

- 项目规则覆盖Assume/Assert/Cover分工、复位语义、空成功审查和工具兼容性。
- 审查流程覆盖SVA编写、Synopsys库接口核实和Formal结果分析。
- 公共Checker：Reset、Valid/Ready Handshake、FIFO（含Shadow FIFO数据顺序检查）、FSM、Arbitration、Register、Data和APB基础协议检查。
- 后端隔离：公共IEEE SVA、VC Static库接入点、VCS仿真接入点相互分离。
- Demo：简单Valid/Ready FIFO、FSM、Arbiter，提供正常实例和可配置故障注入实例。
- Formal示例：独立的环境Assumption、DUT Assertion、Cover文件和FPV/FTA/AEP/覆盖率流程模板。
- 工具探测：提取`VC_STATIC_HOME`、`VCS_HOME`、安装文件结构、宏签名、include关系和工具可执行文件路径。

## 3. 目录结构

```text
SVA_Agent/
├── AGENTS.md                         # 项目规则
├── .agents/skills/                   # 项目工作流
│   ├── sva-agent/SKILL.md
│   ├── sva-library-audit/SKILL.md
│   └── sva-formal-review/SKILL.md
├── config/
│   ├── sva_agent_config.json         # 项目级默认配置
│   └── vendor_checker_map.json       # 经本机核实后的Synopsys Checker映射
├── common/                           # 与工具后端无关的公共Checker
├── vc_static/                        # VC Static专用接入层
├── vcs/                              # VCS专用接入层和filelist
├── demo/                              # 演示DUT、TB、bind和Formal Top
├── formal/                            # AEP/FPV/FTA/Coverage工作流模板
├── sim/                               # VCS仿真入口
├── scripts/                           # 环境扫描、工具探测和静态检查
├── prompts/                           # 任务说明
└── doc/                               # 架构、使用、Checker参考和签核清单
```

## 4. 部署前提

- Linux服务器；建议Bash 4+、Python 3.8+、GNU `find`、`grep`、`awk`。
- 已安装并配置Synopsys VCS、VC Static/VC Formal；工具实际版本以服务器安装为准。
- 本工程不包含Synopsys软件、许可证、手册或专有Checker库。

## 5. 安装和首次部署

### 5.1 克隆工程

```bash
git clone git@github.com:MicroGrit/SVA_Agent.git
cd SVA_Agent
```

### 5.2 配置Synopsys环境

根据你服务器的真实安装路径设置环境变量。不要把下面示例路径原样当作真实路径：

```bash
export VCS_HOME=/your/synopsys/vcs
export VC_STATIC_HOME=/your/synopsys/vc_static
export PATH="$VCS_HOME/bin:$PATH"
```

如果VC Formal的启动程序不在`PATH`中，请按公司EDA环境配置文件加载。不要为了让脚本通过而伪造环境变量。

### 5.3 第一步必须扫描真实SVA库

```bash
./scripts/scan_synopsys_sva.sh
```

默认扫描：

- `$VC_STATIC_HOME/packages/SVAcheckerLib/`
- `$VCS_HOME/packages/sva/`

报告写入`reports/`：

- `library_inventory.md`：文件清单、include关系、宏签名、Checker/Property/Sequence声明索引。
- `library_inventory.json`：用于检索和核对库接口的结构化索引。
- `scan_environment.txt`：环境变量、扫描目录和扫描时间。

如果报告提示文件不存在，先确认`VC_STATIC_HOME` / `VCS_HOME`是否指向实际安装根目录。扫描器不会自动猜测其他安装目录。

### 5.4 探测VC Formal命令

```bash
./scripts/probe_vcf.sh
```

脚本只定位可能的启动程序并打印下一步探测建议，不会执行未经确认的VC Formal命令。请根据本机启动方式进入VC Formal命令环境，收集`help`、`help <具体命令>`、版本信息和应用帮助输出，并保存到`reports/vcf_help/`。命令和选项以本机安装及应用模式的帮助为准。

### 5.5 使用`read_file -sva`载入SVA检查器

以下示例将`test9.v`作为SystemVerilog读取，顶层模块为`top`。运行前，在Tcl会话中将`testDir`设为`test9.v`所在目录，将`VC_STATIC_HOME`设为实际安装根目录。若已在Shell中导出`VC_STATIC_HOME`，可在Tcl中用`set VC_STATIC_HOME $::env(VC_STATIC_HOME)`读取。

**关键选项是`-assert svaext+checker`。** 在使用此示例时，将它完整保留在`-vcs`的引号内，保持`svaext+checker`为一个参数。

```tcl
read_file -sva -top top \
    -vcs "$testDir/test9.v \
    -sverilog \
    -assert svaext+checker \
    +incdir+$VC_STATIC_HOME/packages/SVACheckerLib \
    +define+SVA_GLOBAL_CLOCK"
```

Linux路径区分大小写。请按本机实际安装路径核对`+incdir+`后的目录名，例如`SVACheckerLib`或`SVAcheckerLib`。运行前用本机帮助核实`read_file`及其选项。这个示例也收录在[FPV模板](formal/fpv/run_fpv.tcl.template)的注释中。

### 5.6 项目规则与工作流

项目规则见[AGENTS.md](AGENTS.md)。SVA编写、库接口核实和形式验证结果审查的流程定义位于`.agents/skills/`。

## 6. 推荐首次工作顺序

<img src="flow.svg" alt="SVA验证流程图" width="50%">

流程从分析设计规格和RTL开始，经Checker选型与属性编写，进入工具验证和结果审查。

1. 执行`scan_synopsys_sva.sh`，得到本机真实库清单。
2. 探测VC Formal版本、FPV/AEP/FTA/Coverage应用帮助和可用命令。
3. 收集目标DUT的RTL、filelist、参数覆盖、顶层模块、时钟/复位定义、接口协议规格和elaboration日志。
4. 已运行AEP时，先完整阅读`AEP/verbose.txt`，再核对RTL、配置、约束和其他报告。
5. 根据实际库文件编制Checker映射和属性清单，审查后再实现。
6. 先运行静态检查和VCS Demo，再按本机核实过的TCL命令执行FPV、FTA和覆盖率分析。
7. 对所有失败、空成功、不可达属性和未覆盖场景逐条Review；不可把工具PASS等同于验证充分。

## 7. 常用任务

- **评估Checker复用**。结合`reports/library_inventory.md`和`reports/library_inventory.json`，检查本机VC Static库中是否存在与`common/sva_handshake_checker.sv`语义一致的Checker。
- **为模块建立SVA**。审查规格、端口、参数和时钟复位，编制Assume/Assert/Cover属性表，再编写Checker、`bind`和验证配置。[SVA任务清单](prompts/generate_sva_zh.md)
- **审查AEP结果**。先完整阅读`AEP/verbose.txt`，记录属性来源、提取结果以及需要进一步检查的属性。[AEP审查清单](prompts/aep_first_review_zh.md)
- **分析FPV、FTA和Formal Coverage**。根据本机帮助、完整日志和报告区分断言失败、空成功、不可达、假设冲突及证明超时。反例记录首个异常采样点和相关约束。

## 8. 哪些文件需要修改

| 修改目标 | 应修改文件 |
|---|---|
| 调整项目规则 | `AGENTS.md` |
| 调整SVA生成和Review工作流 | `.agents/skills/sva-agent/SKILL.md` |
| 调整Synopsys库扫描和宏审计流程 | `.agents/skills/sva-library-audit/SKILL.md` |
| 调整AEP/FPV/FTA/Coverage结果分析流程 | `.agents/skills/sva-formal-review/SKILL.md` |
| 修改工程默认参数 | `config/sva_agent_config.json` |
| 登记经本机文件核实的Synopsys宏 | `config/vendor_checker_map.json` |
| 新增/修改公共SVA Checker | `common/*.sv` |
| 增加VC Static专用适配 | `vc_static/` |
| 增加VCS专用适配 | `vcs/` |
| 修改演示DUT或故障注入 | `demo/rtl/` |
| 修改Formal Top/Assume/Assert/Cover | `demo/formal/` |
| 填入本机核实过的VC Formal TCL命令 | `formal/fpv/`、`formal/fta/`、`formal/aep/`、`formal/coverage/` |
| 修改仿真filelist和启动参数 | `sim/sva_demo.f`、`sim/run_sim.sh` |

**不要直接修改Synopsys安装目录中的库文件。** 只在本工程建立Wrapper/Adapter，并保留原始库路径和版本信息。

## 9. Formal工作流范围

本工程重点支持以下操作范围：

- **AEP**：分析自动提取/生成的属性、verbose日志和属性质量；先读`verbose.txt`，再读其他必需文件。
- **FPV**：运行属性证明，分析PASS/FAIL/UNKNOWN、反例、证明深度、超时和环境约束。
- **FTA**：分析Formal Testbench/属性触发条件、Vacuity和相关测试台问题；具体功能名称和命令以安装版本帮助为准。
- **Formal Coverage**：检查属性触发、状态/转移/场景覆盖和可达性；覆盖类型及命令以当前版本帮助为准。

本工程不把其他VC Formal应用纳入默认执行范围。常用命令以整段注释的形式收录在[FPV模板](formal/fpv/run_fpv.tcl.template)和[FTA模板](formal/fta/run_fta.tcl.template)。启用示例前，须用本机帮助核实命令和语法。

## 10. 在Tcl中添加Assume、Assert和Cover

从项目根目录启动VC Formal，在Tcl会话中依次执行以下命令。先载入`formal_top`并配置时钟和复位，再添加属性，随后初始化复位状态并运行FPV。示例时钟周期为`100`，复位`rst_n`低有效。用于其他设计时，按规格调整信号、周期和复位条件。

```tcl
set_fml_appmode FPV
read_file -top formal_top -sva -format sverilog -vcs {-f demo/formal/formal.f}
create_clock clk -period 100
create_reset rst_n -sense low

fvassume tcl_source_keeps_valid -expr {@(posedge clk) ((rst_n && s_valid && !s_ready) |=> (!rst_n || s_valid))}
fvassert tcl_output_keeps_valid -expr {@(posedge clk) ((rst_n && m_valid && !m_ready) |=> (!rst_n || m_valid))}
fvcover tcl_output_stall -expr {@(posedge clk) (rst_n && m_valid && !m_ready)}

sim_run -stable
sim_save_reset
check_fv -block
report_fv -list
```

三条属性都在`clk`上升沿采样。用大括号将`-expr`后的表达式作为一个Tcl参数传入。

- `fvassume`添加环境假设。如果采样到复位已释放且上游在反压期间拉高`s_valid`（`s_ready=0`），则下一拍在复位仍释放时，上游须保持`s_valid=1`。
- `fvassert`检查DUT输出。如果采样到复位已释放且DUT在反压期间拉高`m_valid`（`m_ready=0`），则下一拍在复位仍释放时，DUT须保持`m_valid=1`。
- `fvcover`检查输出反压场景`rst_n && m_valid && !m_ready`是否可达。覆盖命中表明上述断言的前件能够触发。在`report_fv -list`中分别查看`tcl_output_stall`的覆盖状态和`tcl_output_keeps_valid`的证明状态。

这三条属性使用独立名称，便于在Demo已有的SVA属性中辨认。个人实验前请按设计规格审查属性，并用本机帮助核实命令选项。[FPV模板中的注释示例](formal/fpv/run_fpv.tcl.template)

## 11. Demo和检查

```bash
python3 scripts/check_project.py
```

如果服务器已安装VCS：

```bash
./sim/run_sim.sh
```

Demo故意包含若干错误实例，预期能观察到对应Assertion失败。`demo/formal/formal_top.sv`提供`BUG_*`参数，可在每次elaboration时单独打开一种故障；具体参数覆盖命令需按本机帮助确认。错误实例的失败是演示目的，不代表工程本身验证通过。VCS未安装或许可证不可用时，仿真不能运行；不要把静态检查结果描述成仿真结果。

## 12. 重要边界

- 本工程的公共Checker是模板，不是完整协议VIP，也不替代设计规格和独立验证计划。
- FIFO同时读写、满时读写、空时旁路等行为必须按DUT规格调整，不能套用统一假设。
- 异步复位的真实行为需要结合采样事件、复位断言/释放要求和工具建模方式单独Review。
- `$isunknown`属于四态仿真检查；Formal通常采用二态抽象，不能默认等价。
- `assume`只约束DUT外部环境。不要把DUT输出、内部状态或DUT应保证的行为写成Assume。
- 每条Assertion都应关联规格条款、时钟域、复位语义、失败解释和必要的Cover。
- 所有Formal PASS都需要配合vacuity、可达性、覆盖率、约束审查和反例审查。

## 13. 参考资料

- [SVA笔记](SVA笔记.md)
- [VC Formal命令核实清单](formal/command_reference.md)
- [公共Checker参考](doc/checker_reference.md)
