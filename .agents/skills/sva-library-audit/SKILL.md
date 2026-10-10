---
name: sva-library-audit
description: 审计用户本机安装的Synopsys VC Static SVAcheckerLib和VCS SVA库，核实宏与检查器接口并准备后端适配。适用于检查库内容、宏定义、文件依赖、检查器复用和本机工具兼容性的任务。
---

# Synopsys SVA库审计

1. 先阅读`reports/library_inventory.md`、`reports/library_inventory.json`和`reports/scan_environment.txt`。
2. 核对本机的实际安装根目录和工具版本。
3. 优先检查VC Static库中实际存在的`sva_lib.h`、`sva_lib_core.h`和`sva_lib_imp.h`，再检查它们引用的头文件和声明。
4. 对每个宏记录准确名称、形参列表、源码行号、包含文件依赖、宏展开结果、底层检查器或属性、时钟/复位/使能语义，以及形式验证和仿真的支持情况。
5. 区分文档明确给出的行为与基于源码的推断。遇到嵌套宏时逐层展开，直至确认底层SVA结构。
6. 单独检查`$VCS_HOME/packages/sva/`。按实际源码记录文件名、模块/接口/检查器声明、参数、端口及实例化示例。
7. 以本机证据确认用户列出的互斥、独热码和FIFO等检查类别是否确实存在。
8. 只将核实后的条目写入`config/vendor_checker_map.json`。厂商源码保留在原安装目录。
9. 报告和生成结果只引用本地分析所需的最少接口签名。

## 报告格式

逐个记录已发现的检查器，包括准确名称、源码路径与行号、参数及端口、语义摘要、复位和时钟模型、环境假设/断言/覆盖角色、适用于形式验证和VCS的证据、已知限制及适配映射。
