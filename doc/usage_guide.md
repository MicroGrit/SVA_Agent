# 使用指南

## 1. 对一个新DUT建立SVA

1. 将DUT RTL、filelist、规格和时钟/复位说明放到工作区。
2. 运行库扫描，确保`reports/library_inventory.md`对应当前服务器环境。
3. 编制接口摘要和属性矩阵，再编写Checker。
4. 审核Assume / Assert / Cover分类；先确认环境约束不会排除DUT的错误输入场景。
5. 生成Checker和bind；尽量不改DUT。
6. 先做静态检查，再做VCS编译和仿真，再执行本机版本已核实的FPV/FTA/Coverage流程。

## 2. AEP输入顺序

若AEP已经运行，先完整阅读`AEP/verbose.txt`，再核对RTL、filelist、参数、时钟和复位约束、属性文件及其他报告。[AEP审查清单](../prompts/aep_first_review_zh.md)

## 3. 多时钟域

每个时钟域建立独立Checker实例，显式连接该域的时钟和复位。跨域协议需要单独的CDC/handshake contract，不要简单把两个时钟放入同一个时序属性。

## 4. Assume的审查

Assume仅用于约束外部Master/Slave、外部响应、时钟/复位前提和接口环境。DUT的READY、GRANT、FIFO状态、状态机输出等通常属于DUT行为，应使用Assert检查，而不是Assume。

## 5. 结果解释

- Compile PASS：语法/ elaboration通过，不等于属性正确。
- Simulation PASS：当前激励下没有观察到失败，不等于所有场景正确。
- FPV PASS：工具在当前约束和模型下证明了属性，不等于约束合理或属性非空成功。
- Cover PASS：目标场景存在可达轨迹，不等于DUT全部功能正确。
- Vacuous PASS：前件没有触发时implication仍可能PASS，必须检查配套Cover。
