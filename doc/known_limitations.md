# 工程限制和待本机确认项

1. 厂商Checker映射待核实目标服务器上的Synopsys安装文件后补充。
2. VC Formal的Tcl命令尚待在目标服务器核实和执行。FPV/FTA模板会在填入经核实的命令前主动停止。
3. 在配置了VCS和许可证的目标服务器上运行`sim/run_sim.sh`，以实际日志确认Demo的编译和仿真结果。
4. 公共Checker只覆盖常见基础规则，不是完整AXI/APB VIP，也提供了简化Shadow FIFO数据顺序Checker，但尚未覆盖完整多端口scoreboard、事务ID匹配、复杂公平性和任意仲裁策略的starvation上界。
5. FIFO的同时读写、满时读写、空时bypass行为因实现而异，当前demo的检查契约是简化模型。
6. FSM通用Checker检查编码合法性和无使能保持；具体状态转移表需要在目标模块专用属性中实现。
7. X/Z检查通过`SVA_ENABLE_4STATE_X_CHECK`可选启用，不应与二态Formal结果直接等价。
8. Formal Top的时钟/复位约束需按本机工具和实际DUT建立；不能仅凭顶层端口存在就认为时钟和复位已正确建模。
