# SVA（SystemVerilog Assertions）笔记

> 核心原则：**优先写简单、明确、有界、可解释、可调试的断言。**\
> "少用"不等于语法错误或工具不支持；复杂语法在规格确实需要时可以使用，但应说明语义并重点
> Review。
>
> 仅用于个人实验。使用前按设计规格核对时钟、复位、握手和环境假设，生产签核须使用经人工审查的验证计划和实际工具结果。

------------------------------------------------------------------------

## 1. SVA的基本类型与职责

  ----------------------------------------------------------------------------
  类型                    主要用途                   典型写法
  ----------------------- -------------------------- -------------------------
  `assert property`       检查DUT是否满足设计规格    `assert property (...)`

  `assume property`       描述环境必须满足的约束     `assume property (...)`

  `cover property`        检查某种场景是否能够发生   `cover property (...)`
  ----------------------------------------------------------------------------

### 使用原则

-   **Assert：** DUT必须满足的行为。
-   **Assume：** DUT外部环境真实且必要的约束，不能为了让证明PASS
    而随意增加。
-   **Cover：**
    检查重要场景是否可达，辅助发现断言没有触发、约束过强等问题。
-   不要把DUT自身应该保证的行为写成`assume`，否则可能把DUT的Bug
    排除在证明范围之外。

------------------------------------------------------------------------

## 2. 建议优先掌握的语法

  --------------------------------------------------------------------------------------------
  语法                     含义                         示例/说明
  ------------------------ ---------------------------- --------------------------------------
  `@(posedge clk)`         时钟采样事件                 最常见的时钟触发方式

  `disable iff (!rst_n)`   复位有效时中止当前属性检查   注意它具有异步中止语义

  `##N`                    延迟N个采样周期              `req |-> ##1 ack`

  `##[M:N]`                在M到N个周期内发生           `req |-> ##[1:8] ack`

  `|->`                    Overlapped implication       后件从前件结束的同一采样周期开始

  `|=>`                    Non-overlapped implication   后件从前件结束后的下一个采样周期开始

  `[*N]`                   连续重复N次                  `valid[*3]`

  `[*M:N]`                 连续重复M到N次               `valid[*2:5]`

  --------------------------------------------------------------------------------------------

### 2.1 常用函数记忆表

采样函数以属性的采样时钟为参照，例如在`@(posedge clk)`的并发断言中比较相邻的时钟上升沿采样值。

| 函数 | 怎么记 | 常见用法与边界 |
|---|---|---|
| `$isunknown(x)` | 任意一位是X或Z就返回真 | 要求数据已知时写`!$isunknown(data)`。可用`!$isunknown({valid, ready})`一起检查控制信号。 |
| `$past(x, N)` | 取前第N次采样的值，省略N时取上一拍 | `data == $past(data)`比较相邻两拍。复位后至少积累N个有效历史采样再使用。 |
| `$stable(x)` | 整个表达式与上一拍相同 | 用于总线保持。连续两拍都是X也可以是稳定状态，已知性单独检查。 |
| `$changed(x)` | 整个表达式与上一拍不同 | 用于寻找采样值变化。两个采样点之间发生又恢复的毛刺需要另行检查。 |
| `$rose(x)` | 最低位从0、X或Z变成1 | 用于`$rose(req)`等单bit信号。检查总线某一位时写`$rose(bus[i])`。 |
| `$fell(x)` | 最低位从1、X或Z变成0 | 用于`$fell(valid)`等单bit信号。需要严格的0到1或1到0时，可显式比较当前和有效历史采样。 |
| `$sampled(x)` | 取当前断言看到的采样值 | 在并发断言的失败动作中打印`$sampled(data)`，便于对照失败当拍。 |
| `$onehot(x)` | 恰好一个bit为1 | 用于必须有且仅有一个有效位的FSM编码。四态仿真中如需排除X/Z，配合`!$isunknown(x)`。 |
| `$onehot0(x)` | 零个或一个bit为1 | 用于允许空闲的互斥授权，例如`$onehot0(grant)`。四态仿真中如需排除X/Z，同样配合已知性检查。 |
| `$countones(x)` | 数有多少个bit为1 | `$countones(req) <= 2`检查并发请求数上界。X和Z均不计入1的数量。 |
| `$countbits(x, ...)` | 数有多少个bit等于指定值之一 | `$countbits(bus, 1'bx, 1'bz)`统计未知或高阻位数量。只关心是否存在X/Z时用`$isunknown`。 |

`$rose(bus)`与`$fell(bus)`只看LSB。`$rose(| bus)`检查归约后的单bit结果是否变为1。在总线各位都已知时，这表示总线从全零变为非零。`$changed(bus)`比较的是整个总线，任意一位的采样值变化都能被检测到。

### 2.2 `|->` 与 `|=>` 的区别

``` systemverilog
// req被采样为 1 的同一周期，检查ack
assert property (@(posedge clk)
    req |-> ack
);

// req被采样为 1 后的下一个周期，检查ack
assert property (@(posedge clk)
    req |=> ack
);

// req后一个周期必须出现ack
assert property (@(posedge clk)
    req |-> ##1 ack
);
```

注意：`|=>` 与 `|-> ##1`
在常见的单周期序列场景下可以表达相同的周期关系，但不要忽略复杂序列结束周期的语义。

------------------------------------------------------------------------

## 3. 建议少用或谨慎使用的语法

这些语法并非禁止使用。只有在规格确实需要时才使用，并要求代码注释解释其意图。

  ----------------------------------------------------------------------------------------------------------
  语法                    建议                    主要风险/注意事项
  ----------------------- ----------------------- ----------------------------------------------------------
  `##[0:$]`               尽量避免无必要使用      无界等待可能增加Formal
                                                  证明难度；也可能产生长期未完成的仿真线程

  `[*0:$]`                尽量避免无必要使用      无界且允许零次重复，可能造成匹配范围复杂

  `[=N]`                  谨慎使用                非连续重复，匹配语义不如连续重复直观

  `[->N]`                 谨慎使用                Goto repetition，需明确事件发生与序列结束的关系

  `first_match()`         谨慎使用                只保留最早匹配；若规格要求检查其他匹配，可能改变检查含义

  `throughout`            谨慎使用                需要准确理解一个序列在另一个序列匹配期间持续成立的含义

  `within`                谨慎使用                子序列包含关系不直观，容易误读

  `intersect`             谨慎使用                两个序列必须在相同的匹配周期范围内结束

  `until` / `until_with`  谨慎使用                涉及持续条件、终止条件及弱/强语义

  多时钟属性              谨慎使用                时钟切换、采样事件和跨时钟关系更复杂

  复杂局部变量            谨慎使用                增加调试、维护及工具兼容性成本

  多层嵌套                尽量简化                可读性差，失败定位困难
  sequence/property
  ----------------------------------------------------------------------------------------------------------

### 关于无界时序

不推荐在没有明确需求时写：

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    req |-> ##[0:$] ack
);
```

如果规格要求ACK在限定时间内返回，建议写成有界检查：

``` systemverilog
parameter int MAX_ACK_LAT = 16;

assert property (@(posedge clk) disable iff (!rst_n)
    req |-> ##[1:MAX_ACK_LAT] ack
);
```

如果规格确实要求"最终一定响应"，不能擅自把它改成有界响应；应明确采用适合的
Liveness验证策略，并确认Formal工具对该属性及证明配置的支持。

------------------------------------------------------------------------

## 4. 高频陷阱与正确写法

### 4.1 `$rose()`用于多bit总线

需要记住：对多bit表达式使用`$rose(expr)`
时，边沿判断针对表达式的最低有效位（LSB），不是"总线任意bit从 0 变成
1"。

``` systemverilog
logic [7:0] data_bus;

// 只检查data_bus[0] 的上升沿
assert property (@(posedge clk)
    $rose(data_bus) |-> valid
);

// 检查总线从全 0 变为非 0
assert property (@(posedge clk)
    $rose(|data_bus) |-> valid
);

// 检查整个总线是否发生变化
assert property (@(posedge clk)
    $changed(data_bus) |-> valid
);
```

根据规格选择表达式，不要把`$rose(data_bus)`当作"任意一位上升"。

### 4.2 `$past()`的历史有效性

在仿真开始或复位释放后的早期周期，历史采样值可能尚未建立。建议使用历史有效标志保护
`$past()`。

``` systemverilog
logic past_valid;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        past_valid <= 1'b0;
    else
        past_valid <= 1'b1;
end

assert property (@(posedge clk) disable iff (!rst_n)
    past_valid |-> (data == $past(data))
);
```

注意：上例表达的是`data`
连续两个有效采样周期相同。实际工程中应根据复位同步方式、采样时钟和设计要求调整。

### 4.3 `disable iff`不能替代复位检查

``` systemverilog
// 普通功能属性：复位期间中止检查
assert property (@(posedge clk) disable iff (!rst_n)
    req |-> ##1 ack
);

// 独立检查复位行为
assert property (@(posedge clk)
    !rst_n |-> (data_out == '0)
);
```

`disable iff`
会在禁用条件成立时中止正在进行的属性检查。若要验证复位期间或复位释放时的行为，应另写专门的复位属性，并根据异步/同步复位方式选择合适的采样事件。

### 4.4 Vacuous PASS（空成功）

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    req |-> ##1 ack
);
```

如果`req`从未发生，前件没有触发，该断言仍可能PASS。这不代表DUT
的请求响应功能已经得到有效验证。

建议配套覆盖：

``` systemverilog
cover property (@(posedge clk) disable iff (!rst_n)
    req
);

cover property (@(posedge clk) disable iff (!rst_n)
    req ##1 ack
);
```

Review时要确认： - 前件是否能够触发？ - 是否有cover证明场景可达？ -
是否存在过强的`assume`把触发场景排除了？ - PASS
是真实满足规格，还是仅仅因为前件没有发生？

### 4.5 `first_match()`不能用于"消除报错"

``` systemverilog
// 只有规格明确要求采用最早出现的ACK时才考虑
assert property (@(posedge clk) disable iff (!rst_n)
    first_match(req ##[1:5] ack) |-> ##1 done
);
```

`first_match`会选择最早匹配的序列匹配。它不是通用的Formal
优化开关，也不能为了减少失败或让断言PASS而随意添加。

### 4.6 位宽与常量

``` systemverilog
logic [7:0] count;

// 推荐：明确常量位宽
assert property (@(posedge clk)
    count <= 8'd100
);
```

算术、比较、移位和拼接表达式要检查： - 操作数位宽； -
有符号/无符号属性； - 常量扩展和截断； - 中间表达式的位宽； -
溢出是否符合设计意图。

------------------------------------------------------------------------

## 5. 常见可复用断言模板

### 5.1 断言写法速查

| 要检查的行为 | 属性表达式示例 | 使用条件 |
|---|---|---|
| 同拍响应 | `req \|-> ack` | 在`req`触发的同一采样拍检查`ack`。 |
| 下一拍保持 | `(valid && !ready) \|=> (valid && $stable(data))` | Ready/Valid协议要求发送端在反压时保持`valid`与数据。 |
| 有界响应 | `req \|-> ##[1:4] ack` | 规格允许请求后第1到第4拍应答。若相邻请求可重叠，按规格检查应答与请求的匹配关系。 |
| 排除X/Z | `valid \|-> !$isunknown(data)` | 四态仿真中检查有效数据。另加`!$isunknown({valid, ready})`可发现控制信号本身的X/Z。 |
| 复位值检查 | `!rst_n \|-> (out == '0)` | 规格要求复位在采样前已生效且输出为零。该属性单独编写，复位期间继续采样。 |
| 覆盖前件 | `cover property (@(posedge clk) disable iff (!rst_n) valid && !ready);` | 检查反压是否发生，帮助识别蕴含属性的空成功。 |
| 覆盖完整事务 | `cover property (@(posedge clk) disable iff (!rst_n) req ##[1:4] ack);` | 检查请求与应答是否真的能在规定窗口内形成完整事务。 |

`|->`让后件从前件结束的同一采样拍开始，`|=>`从下一拍开始。`disable iff (!rst_n)`在低有效复位期间异步中止属性尝试，复位行为应由单独的属性检查。

### 5.2 Request必须在 1～8 个周期内得到ACK

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    req |-> ##[1:8] ack
);
```

### 5.3 Valid拉高后，Ready到来前Valid必须保持

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    valid && !ready |=> valid
);
```

如果协议还要求数据保持稳定：

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    valid && !ready |=> $stable(data)
);
```

### 5.4 FIFO不允许溢出

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    !(wr_en && full)
);
```

### 5.5 FIFO不允许空读

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    !(rd_en && empty)
);
```

### 5.6 One-hot状态机

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    $onehot(state)
);
```

如果允许全 0 状态：

``` systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    $onehot0(state)
);
```

### 5.7 复位后输出必须为 0

下面是时钟采样检查的示意写法，实际使用时要根据同步/异步复位规格确定采样方式：

``` systemverilog
assert property (@(posedge clk)
    !rst_n |-> (data_out == '0)
);
```

### 5.8 标准SVA检查器和bind模板

把下面整段保存为项目根目录的`sva_rv_output_checker.sv`。示例绑定到本项目的`rv_fifo_demo`，检查输出侧在反压后的下一拍是否保持`m_valid`和`m_data`。时钟为`clk`上升沿，复位`rst_n`低有效。用于其他DUT时替换`bind`目标、端口映射和协议条件。

```systemverilog
module sva_rv_output_checker #(
    parameter int DATA_W = 8
) (
    input logic              clk,
    input logic              rst_n,
    input logic              valid,
    input logic              ready,
    input logic [DATA_W-1:0] data
);
    logic past_valid;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            past_valid <= 1'b0;
        else
            past_valid <= 1'b1;
    end

    // 有上一拍的有效历史时，检查反压后的valid和数据保持。
    a_hold_after_stall: assert property (@(posedge clk) disable iff (!rst_n)
        (past_valid && $past(valid && !ready))
        |-> (valid && (data == $past(data))));

    // 分别覆盖前件成立和一次实际握手。
    c_hold_antecedent: cover property (@(posedge clk) disable iff (!rst_n)
        past_valid && $past(valid && !ready));

    c_transfer: cover property (@(posedge clk) disable iff (!rst_n)
        valid && ready);

`ifdef SVA_ENABLE_4STATE_X_CHECK
    a_known_control: assert property (@(posedge clk) disable iff (!rst_n)
        !$isunknown({valid, ready}));

    a_known_payload: assert property (@(posedge clk) disable iff (!rst_n)
        valid |-> !$isunknown(data));
`endif
endmodule

bind rv_fifo_demo sva_rv_output_checker #(.DATA_W(DATA_W))
    u_sva_rv_output_checker (
        .clk   (clk),
        .rst_n (rst_n),
        .valid (m_valid),
        .ready (m_ready),
        .data  (m_data)
    );
```

`past_valid`在复位时清零，经过一次有效采样后才允许比较历史值。如果规格确实要求发送端保持输入，则把对应的上游要求写入环境`assume property`。DUT输出的保持要求由`assert property`检查。

------------------------------------------------------------------------

## 6. Formal验证中特别需要检查的事项

  检查项          Review问题
  --------------- ----------------------------------------------
  断言触发        Antecedent是否真的能够发生？
  Vacuity         是否出现前件永远不触发的空成功？
  Assume合理性    是否错误地约束了DUT本应处理的输入？
  复位            复位期间、复位释放后和历史采样是否处理正确？
  有界性          是否存在不必要的无界延迟或重复？
  并发线程        一次触发是否会产生多个待完成的检查线程？
  位宽            是否存在截断、符号扩展或比较错误？
  X/Z             仿真四态语义与Formal工具建模是否一致？
  可达性          关键状态和关键事务是否能够被cover到？
  可诊断性        失败时能否快速定位到具体协议条件？

### Assert / Assume / Cover的基本分工

``` systemverilog
// 环境约束：示意，只有规格确实要求时才使用
assume property (@(posedge clk)
    !rst_n |-> !req
);

// DUT功能要求
assert property (@(posedge clk) disable iff (!rst_n)
    req |-> ##[1:8] ack
);

// 场景可达性
cover property (@(posedge clk) disable iff (!rst_n)
    req ##[1:8] ack
);
```

注意：示例中的Assume
不是通用复位约束。实际约束必须来自接口协议或验证环境规格。

------------------------------------------------------------------------

## 7. SVA编写与审查规范

编写和审查断言时，逐项核对下列要求。

1.  默认生成有界时序属性；无界时序必须有规格依据和解释。
2.  优先使用简单的`##N`、`##[M:N]`、`|->`、`|=>`。
3.  优先将复杂属性拆成多个小而明确的assertion。
4.  不主动使用
    `throughout`、`within`、`intersect`、`first_match`，除非规格明确需要。
5.  使用`$past()`时检查复位及历史有效性。
6.  使用`$rose()`检查多bit表达式时，明确说明其LSB语义。
7.  每个implication都要评估Vacuous PASS风险，必要时生成配套cover。
8.  `assume`只能表达真实的环境约束，不能用来掩盖DUT缺陷。
9.  检查位宽、有符号性、复位语义和采样时钟。
10. 每条断言都应能追溯到一条明确的设计规格，并给出失败含义。

------------------------------------------------------------------------

## 8. 面试/复习速记

-   **`|->`：** 后件从前件结束的同一采样周期开始检查。
-   **`|=>`：** 后件从前件结束后的下一个采样周期开始检查。
-   **`##[M:N]`：** 有界延迟，表示在指定周期窗口内匹配。
-   **`[*M:N]`：** 连续重复。
-   **`$past`：** 历史采样值；注意初始历史值和复位。
-   **`$rose(bus)`：** 多bit表达式的边沿判断针对LSB。
-   **`disable iff`：**
    条件成立时异步中止属性检查，不等同于复位功能验证。
-   **Vacuous PASS：** 前件没有触发也可能PASS，需要结合cover
    和可达性检查。
-   **Assume：** 约束环境；Assert：检查DUT；Cover：检查场景是否可达。
-   **无界时序：** 不应机械禁止，但需要规格依据，并评估Liveness和
    Formal收敛问题。

> 最重要的工程原则：**断言PASS
> 不等于验证充分。还要检查触发条件、覆盖情况、环境约束和属性本身是否准确表达了设计规格。**

------------------------------------------------------------------------

## 9. VC Formal与VCS使用模板

### 9.1 VC Formal（VCF）使用模板

在项目根目录打开VC Formal的Tcl会话。下面使用项目的[FPV模板](formal/fpv/run_fpv.tcl.template)和Demo文件列表，并载入第5.8节保存的Checker。时钟周期`100`是Demo示例值，按实际设计和时间单位调整。

```tcl
set_fml_appmode FPV
read_file -top formal_top -sva -format sverilog \
    -vcs {-f demo/formal/formal.f ./sva_rv_output_checker.sv}
create_clock clk -period 100
create_reset rst_n -sense low
sim_run -stable
sim_save_reset
check_fv_setup
check_fv -block
report_fv -list
```

| 需要做什么 | 在VC Formal中怎么做 |
|---|---|
| 加载源码中的属性 | 将`assert property`、`assume property`和`cover property`所在文件及其`bind`文件纳入filelist。 |
| 临时添加Tcl属性 | 载入设计并设置时钟和复位后，在`sim_run`前添加`fvassume prop_name -expr {...}`、`fvassert prop_name -expr {...}`或`fvcover prop_name -expr {...}`。完整写法见[README](README.md)和[FPV模板](formal/fpv/run_fpv.tcl.template)。 |
| 确认断言是否实际触发 | 查看`report_fv -list`中的属性结果和对应Cover的可达状态。对于蕴含属性，再结合空成功状态检查时钟、复位和环境约束。 |
| 判断X/Z检查适用性 | 先确认本机FPV的X建模语义。对二态模型，使用复位、初始化和协议属性检查可观察行为，四态X/Z检测放在VCS中。 |

如需载入Synopsys SVA Checker Library，在`read_file`的`-vcs`参数内完整保留`-assert svaext+checker`，并按本机扫描结果设置`+incdir+`。使用全局时钟检查器时，还须按库说明配置`+define+SVA_GLOBAL_CLOCK`和相应的时钟映射。[库载入示例](README.md)

### 9.2 VCS使用模板

本项目的[仿真脚本](sim/run_sim.sh)使用`-full64 -sverilog -assert`编译Demo。要同时载入第5.8节的Checker并启用四态X/Z检查，可在项目根目录执行以下命令。

```bash
mkdir -p build/vcs
vcs -full64 -sverilog -assert +define+SVA_ENABLE_4STATE_X_CHECK \
    -f sim/sva_demo.f ./sva_rv_output_checker.sv -o build/vcs/simv
./build/vcs/simv
```

- `+define+SVA_ENABLE_4STATE_X_CHECK`启用示例中的`a_known_control`和`a_known_payload`。这些检查只对四态信号保留的X/Z有效。
- VCS里的环境输入由测试台驱动。`assume property`不能代替激励生成。要验证反压，测试台应把`ready`拉低，再恢复为1以完成握手。
- 如需演练失败路径，可以在自有测试台中分别制造数据变化、`valid`丢失和有效数据含X，按Checker的属性标签核对日志。项目Demo本身含故障注入实例，运行时也可能看到已有断言失败。

函数语义可参阅《SystemVerilog Assertions and Functional Coverage》第3、7、16章。VC Formal脚本属性和Checker库接入可参阅本机《VC Formal Verification User Guide》的Script Properties和Using SVAs from the SVA Checker Library章节。
