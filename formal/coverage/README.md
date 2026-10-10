# Formal Coverage工作流

覆盖率分析只纳入用户要求的Formal Coverage范围。不要把仿真Functional Coverage、Code Coverage和Formal Coverage混为一谈。

## 至少检查的内容

- 重要Assertion的antecedent是否触发；
- 完整事务是否完成；
- Backpressure、FIFO Full/Empty、并发请求和异常恢复等场景是否可达；
- 关键FSM状态和转移是否可达（若当前工具/报告支持）；
- 未覆盖属性是因为环境约束、初始化、错误bind、设计不可达还是场景缺失；
- 是否存在过强Assume导致cover无法触发。

具体覆盖率类型、统计口径、命令和报告字段以本机帮助及运行日志为准。不得虚构coverage百分比或把缺少报告解释成 0%。

## 推荐输出表

| Cover/Property | 目标场景 | 是否触发 | 是否完成 | 约束依赖 | 未覆盖原因 | 后续动作 |
|---|---|---|---|---|---|---|

FPV PASS不等于场景覆盖充分；Cover可达也不等于DUT所有行为正确。
