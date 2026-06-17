# 计算机设计实验：RISC-V CPU 验收代码

本仓库整理了 RISC-V 单周期 CPU 与流水线 CPU 的验收代码，包含仿真源码、测试数据、复现命令和 diff 报告。

姓名：侯宣宇  
学号：2024302181051  
仓库地址：https://github.com/mortis-27/Computer-Design-Lab

## 目录结构

```text
.
├── src/
│   ├── single-cycle/      # 单周期 CPU 仿真工程
│   └── pipeline/          # 流水线 CPU 仿真工程
├── scripts/
│   └── run_acceptance.ps1 # 四个验收测试的 PowerShell 运行脚本
└── docs/
    └── diff-report/       # 与老师标准 demo 对比生成的 diff 报告
```

仓库中只保留源码、测试数据、脚本和说明文件。`.out`、`.vcd`、`work/`、`transcript`、`.wlf` 等仿真输出和临时文件不作为提交内容。

## 工程说明

### `src/single-cycle`

单周期 CPU 工程，用于以下两个验收测试：

- 测试 1：运行 `Test_30_Instr.dat`
- 测试 3：运行 `riscv_sidascsorting_sim.dat`

主要文件：

- `SCCPU.v`
- `sccomp.v`
- `sccomp_tb.v`
- `ctrl.v`
- `alu.v`
- `NPC.v`
- `dm.v`
- `im.v`

### `src/pipeline`

流水线 CPU 工程，用于以下两个验收测试：

- 测试 2：运行 `Test_30_Instr.dat`
- 测试 4：运行 `riscv_sidascsorting_sim.dat`

主要文件：

- `PLCPU.v`
- `plcomp.v`
- `plcomp_tb.v`
- `hazard_handler.v`
- `pl_reg.v`
- `ctrl.v`
- `alu.v`
- `NPC.v`

## 复现环境

需要安装 Icarus Verilog，并保证命令行中可以直接使用：

```powershell
iverilog
vvp
```

在 Windows PowerShell 中，如果 `iverilog` 没有加入环境变量，需要先把 Icarus Verilog 的 `bin` 目录加入 `Path`。

## 一键运行四个验收测试

在仓库根目录执行：

```powershell
.\scripts\run_acceptance.ps1
```

该脚本会依次运行：

1. 单周期 CPU 的 30 条指令测试
2. 流水线 CPU 的 30 条指令测试
3. 单周期 CPU 的学号排序测试
4. 流水线 CPU 的学号排序测试

## 手动运行命令

### 测试 1：单周期 CPU，30 条指令测试

```powershell
cd .\src\single-cycle
iverilog -g2012 -o sccpu.out *.v
vvp sccpu.out +PROGRAM=Test_30_Instr.dat +PROGRAM_WORDS=56 +MAX_CYCLES=60 +DETAIL
```

### 测试 2：流水线 CPU，30 条指令测试

```powershell
cd .\src\pipeline
iverilog -g2012 -o plcpu.out *.v
vvp plcpu.out +PROGRAM=Test_30_Instr.dat +PROGRAM_WORDS=56 +MAX_CYCLES=80 +DETAIL
```

### 测试 3：单周期 CPU，学号排序测试

```powershell
cd .\src\single-cycle
iverilog -g2012 -o sccpu_sort.out *.v
vvp sccpu_sort.out +PROGRAM=riscv_sidascsorting_sim.dat +PROGRAM_WORDS=55 +MAX_CYCLES=600 +DETAIL
```

### 测试 4：流水线 CPU，学号排序测试

```powershell
cd .\src\pipeline
iverilog -g2012 -o plcpu_sort.out *.v
vvp plcpu_sort.out +PROGRAM=riscv_sidascsorting_sim.dat +PROGRAM_WORDS=55 +MAX_CYCLES=800 +DETAIL
```

## 输出说明

testbench 支持 `+DETAIL` 参数。加入该参数后，仿真会按周期输出表格，每一行对应一个观察周期。

单周期 CPU 的输出包含：

- `PC`
- `instr`
- 寄存器写使能、目的寄存器和写回数据
- 数据存储器写使能、地址、写入数据和读出数据

流水线 CPU 的输出额外包含：

- `stall`
- `flush`
- `ForwardA`
- `ForwardB`
- MEM 阶段的数据存储器访问
- WB 阶段的寄存器写回

`MAX_CYCLES` 表示 testbench 的观察窗口，不表示程序的指令条数。`Test_30_Instr.dat` 文件中实际包含 56 行机器码，因此命令中使用 `+PROGRAM_WORDS=56`。学号排序程序包含循环，所以需要更长的观察窗口。

## 学号排序结果

排序测试的目标是将原始学号：

```text
54873530
```

按数字升序排列为：

```text
03345578
```

在 `+DETAIL` 输出中，可以重点观察数据存储器地址 `0x184` 附近的写入。排序结果 `03345578` 会写入该地址。

## diff 报告

`docs/diff-report/report.html` 是相对老师标准 demo 生成的 diff 报告，比较关系为：

```text
demo/sccpu_sim/source -> src/single-cycle
demo/plcpu_sim/source -> src/pipeline
```

diff 报告只统计 `.v` 源码文件，忽略仿真输出和临时文件。报告顶部展示了修改文件数量以及增删行统计，后续部分可以展开查看每个文件的具体差异。

