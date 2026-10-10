# Formal / ABV Review Checklist

## 规格和设计理解

- [ ] DUT顶层、参数覆盖、宏定义和filelist已确认。
- [ ] 每条属性可追溯到规格条款或明确的设计假设。
- [ ] Clock Domain、时钟频率/关系、复位极性/同步性已确认。
- [ ] FIFO满/空同时读写策略、握手时序、异常响应行为已确认。

## Synopsys库复用

- [ ] VC Static SVAcheckerLib已优先扫描。
- [ ] VCS SVA Library已扫描。
- [ ] 宏名、参数、展开语义和include依赖来自真实安装文件。
- [ ] 已确认Checker的Formal / Simulation支持情况。
- [ ] 已根据本机安装及其帮助核实使用的宏和命令。

## Assume / Assert / Cover

- [ ] Assume只约束DUT外部环境。
- [ ] 没有把DUT输出或内部行为错误写成Assume。
- [ ] 关键Assert的antecedent有Cover。
- [ ] 重要完整事务、Backpressure、边界和异常场景有Cover。
- [ ] 无界时序有明确规格依据和Liveness策略。

## SVA语义

- [ ] `|->` / `|=>` 和`##N`延迟关系已Review。
- [ ] `$past`的历史有效性已处理。
- [ ] `$rose`用于多bit表达式时已确认LSB语义。
- [ ] `disable iff`未被误当作复位功能检查。
- [ ] 位宽、有符号性、常量扩展和溢出已Review。
- [ ] 多时钟属性和复杂序列操作符已单独Review。

## AEP / FPV / FTA / Formal Coverage

- [ ] AEP `verbose.txt`已优先完整阅读。
- [ ] AEP提取结果和FPV证明结果已区分。
- [ ] FPV的FAIL/UNKNOWN/timeout/partition结果已分类。
- [ ] Counterexample已定位到最早失败采样点。
- [ ] Vacuity已分析，前件触发情况有证据。
- [ ] Unreachable属性已排查过约束、时钟、复位、bind和初始化。
- [ ] FTA结果按本机工具实际定义解释。
- [ ] Coverage统计口径、未覆盖原因和约束依赖已Review。

## 签核

- [ ] VCS编译/仿真日志可追溯。
- [ ] Formal工具版本、命令脚本、约束、RTL版本和报告可追溯。
- [ ] 所有waived/disabled属性有责任人、理由和复查条件。
- [ ] 未将工具PASS等同于验证充分。
- [ ] 设计/验证负责人已人工批准。
