# SVA Agent架构

## 1. 分层结构

```text
               SVA Verification Flow
                         |
            Project Rules and Workflows
                         |
          Requirement / RTL / Log Intake
                         |
               Checker Planning Layer
                         |
       +-----------------+------------------+
       |                 |                  |
 VC Static Adapter   VCS Adapter       IEEE SVA Common
       |                 |                  |
       +-----------------+------------------+
                         |
               bind / Formal Top
                         |
           +-------------+-------------+
           |             |             |
          AEP           FPV       FTA / Coverage
```

## 2. 公共属性层

`common/`只包含工具无关、符合IEEE SystemVerilog Assertions的属性模板。每个Checker显式声明时钟、复位、信号和参数，避免隐式层次引用。多时钟设计应按Clock Domain拆分Checker。

## 3. 后端层

- `vc_static/`：只负责接入经过本机源文件审计的VC Static宏/Checker。当前适配器为空，不预设宏名。
- `vcs/`：负责VCS仿真入口和未来经本机核实的VCS专用Checker Wrapper。公共SVA可以直接用于VCS仿真。
- `common/`：作为可移植的语义基线。不要因后端差异而悄悄改变属性含义。

## 4. Formal分层

- Assume：只描述DUT外部环境的合法行为。
- Assert：检查DUT的输出、状态机、FIFO、仲裁和数据路径行为。
- Cover：检查关键场景可达和属性前件触发。

AEP、FPV、FTA和Formal Coverage分别分析属性来源/提取、属性证明、测试台/属性触发相关问题和场景覆盖。每个App的具体能力和命令必须按本机版本帮助确认。

## 5. 扩展方式

新增Checker时，先写规格映射，再检查Synopsys库，最后决定复用或自定义。新增vendor wrapper时，在`config/vendor_checker_map.json`记录源文件、行号、宏参数、语义、时钟/复位和版本证据。
