# 公共Checker参考

| Checker | 文件 | 检查目标 | 主要属性 | 注意事项 |
|---|---|---|---|---|
| Reset | `common/sva_reset_checker.sv` | 复位期间输出值、可选释放首周期值 | Reset value、release check | 当前是时钟采样模型；异步断言响应需单独验证 |
| Handshake | `common/sva_handshake_checker.sv` | VALID/READY、反压期间VALID/DATA稳定 | Hold、bounded req/ack、Cover | req/ack是有界响应检查，不包含多事务ID匹配scoreboard |
| FIFO | `common/sva_fifo_checker.sv`、`common/sva_fifo_data_checker.sv` | Overflow/Underflow、Full/Empty、计数/指针范围、数据顺序 | No overflow、no underflow、shadow-memory compare | 当前数据Checker假设无empty-bypass；读数据延迟需按规格调整 |
| FSM | `common/sva_fsm_checker.sv`、`common/sva_fsm_transition_checker.sv` | One-hot/One-cold、合法状态、无使能保持和Demo转移表 | `$onehot`、`$onehot(~state)`、状态转移 | 转移Checker是三态Demo模板，目标FSM需重写状态表 |
| Arbitration | `common/sva_arb_checker.sv` | Grant互斥、Grant对应Request，可选固定优先级/有界服务 | `$onehot0`、grant subset req、optional bounded grant | 公平性/Starvation属性必须有明确仲裁策略和最大等待规格 |
| Register | `common/sva_register_checker.sv` | Reset、RO/RW写行为、读回、保留位和可选地址范围 | Reset value、write/read check、reserved mask | 地址译码、byte enable、写掩码和读延迟需扩展 |
| Data | `common/sva_data_checker.sv` | 数据范围、无效周期稳定、可选X/Z | Range、stable、`$isunknown` | X/Z检查只在四态仿真宏开启 |
| APB | `common/sva_apb_checker.sv` | Setup/Access、Wait State控制稳定 | Setup-to-access、wait hold | APB版本和可选信号需按实际接口调整 |

## Synopsys库映射

当前`config/vendor_checker_map.json`有意保持为空。用户提出的MUTEX、ONE_HOT、ONE_COLD、RANGE、STABLE、KNOWN、DRIVEN、GRAY_CODE、REQUEST/GRANT、FIFO、HANDSHAKE、Sequential/Combinational Property只是检索方向，不代表当前安装版本必然存在同名宏。

扫描器能列出宏和声明，但不能自动证明宏语义。必须打开实际源文件并追踪宏展开后，才可以建立映射表。
