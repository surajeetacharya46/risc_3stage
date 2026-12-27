# RV32I Single-Cycle RISC-V Processor

A **32-bit RISC-V RV32I single-cycle processor** designed in Verilog, simulated using Icarus Verilog, synthesized using Yosys/Vivado, and implemented on the **Digilent Nexys 4 DDR FPGA**.

## Architecture

| Component           | Function                          |
| ------------------- | --------------------------------- |
| Program Counter     | Instruction address generation    |
| Instruction Memory  | Instruction fetch                 |
| Control Unit        | Control signal generation         |
| Register File       | 32 × 32-bit registers             |
| Immediate Generator | Immediate generation              |
| ALU Control         | ALU operation selection           |
| ALU                 | Arithmetic and logic operations   |
| Data Memory         | Load/store operations             |
| PC Logic            | PC+4, branch and jump calculation |

### Datapath

```text
                 ┌──────────────┐
                 │     PC       │
                 └──────┬───────┘
                        ↓
              ┌──────────────────┐
              │ Instruction Mem  │
              └────────┬─────────┘
                       ↓
              ┌──────────────────┐
              │ Instruction     │
              │ Decode / CU     │
              └───────┬──────────┘
                      │
              ┌───────┴────────┐
              ↓                ↓
       ┌─────────────┐   ┌─────────────┐
       │ Register    │   │ Immediate   │
       │ File        │   │ Generator   │
       └──────┬──────┘   └──────┬──────┘
              └────────┬─────────┘
                       ↓
                  ┌─────────┐
                  │   ALU   │
                  └────┬────┘
                       ↓
              ┌────────┴────────┐
              ↓                 ↓
       ┌─────────────┐   ┌─────────────┐
       │ Data Memory │   │ Write Back  │
       └─────────────┘   └──────┬──────┘
                                ↓
                         Register File
```

## Supported Instructions

| Type            | Instructions                                     |
| --------------- | ------------------------------------------------ |
| R-Type          | ADD, SUB, AND, OR, XOR, SLT, SLTU, SLL, SRL, SRA |
| I-Type          | Immediate ALU operations                         |
| Load            | LW                                               |
| Store           | SW                                               |
| Branch          | Branch operations                                |
| Jump            | JAL, JALR                                        |
| Upper Immediate | LUI, AUIPC                                       |

## Main Control Signals

| Signal       | Function                        |
| ------------ | ------------------------------- |
| `reg_write`  | Register write enable           |
| `mem_read`   | Memory read enable              |
| `mem_write`  | Memory write enable             |
| `mem_to_reg` | Memory/ALU write-back selection |
| `alu_src1`   | PC / rs1 selection              |
| `alu_src2`   | Immediate / rs2 selection       |
| `is_branch`  | Branch control                  |
| `jump`       | Jump control                    |
| `jalr`       | JALR control                    |
| `lui`        | LUI control                     |
| `auipc`      | AUIPC control                   |

## ALU Operations

| Operation | Control |
| --------- | ------- |
| ADD       | `0000`  |
| SUB       | `0001`  |
| AND       | `0010`  |
| OR        | `0011`  |
| XOR       | `0100`  |
| SLT       | `0101`  |
| SLTU      | `0110`  |
| SLL       | `0111`  |
| SRL       | `1000`  |
| SRA       | `1001`  |

# Verification

| Stage             | Tool           |
| ----------------- | -------------- |
| RTL Design        | Verilog        |
| RTL Simulation    | Icarus Verilog |
| Waveform Analysis | GTKWave        |
| RTL Synthesis     | Yosys          |
| FPGA Synthesis    | Xilinx Vivado  |
| Hardware Debug    | Vivado ILA     |
| FPGA              | Nexys 4 DDR    |

### Simulation Flow

```text
Verilog RTL
     ↓
Testbench
     ↓
Icarus Verilog
     ↓
VCD
     ↓
GTKWave
```

### Simulation Waveform


![RV32I Simulation Waveform](docs/rv32i_simulation_out.png)


# FPGA Implementation

**FPGA:** Digilent Nexys 4 DDR
**Tool:** Xilinx Vivado

---

# Timing Analysis

| Parameter                  | Result    |
| -------------------------- | -----:    |
| Worst Negative Slack (WNS) |  5.175 ns |
| Total Negative Slack (TNS) |  0.00  ns |
| Worst Hold Slack (WHS)     |  0.55  ns |
| Total Hold Slack (THS)     |  0.00  ns |
| Clock Period               |  10    ns |


# FPGA Hardware Debugging

Internal processor signals were monitored using **Vivado Integrated Logic Analyzer (ILA)**.

| ILA Signal           | Description              |
| -------------------- | ------------------------ |
| `debug_pc`           | Current PC               |
| `debug_instruction`  | Current instruction      |
| `debug_aluresult`    | ALU result               |
| `debug_readdata1`    | rs1 data                 |
| `debug_readdata2`    | rs2 data                 |
| `debug_pcnext`       | Next PC                  |
| `debug_write_data`   | Register write-back data |
| `debug_rd`           | Destination register     |
| `debug_reg_write`    | Register write enable    |
| `debug_mem_write`    | Memory write enable      |
| `debug_mem_read`     | Memory read enable       |
| `debug_branch_taken` | Branch decision          |

## ILA Waveform

![ILA Waveform](docs/ila_waveform.png)

The ILA was used to observe **instruction execution, PC progression, ALU activity, register data, memory control, and branch decisions** on the FPGA.

---

# Hardware Verification

| Test                | Result |
| ------------------- | ------ |
| Clock / Reset       | ✅      |
| Instruction Fetch   | ✅      |
| Register Operations | ✅      |
| ALU Operations      | ✅      |
| Load / Store        | ✅      |
| Branch              | ✅      |
| Jump                | ✅      |
| FPGA Debug          | ✅      |


---

# Repository Structure

```text
riscv32/
│
├── rtl/
│   ├── RV32I.v
│   ├── alu.v
│   ├── alu_con.v
│   ├── cu.v
│   ├── dm.v
│   ├── imm_mem.v
│   ├── pc.v
│   ├── pc_adder.v
│   ├── register.v
│   └── signext.v
│
├── tb/
│   ├── tb_alu.v
│   ├── tb_alu_con.v
│   ├── tb_cu.v
│   ├── tb_dm.v
│   ├── tb_imm.v
│   ├── tb_pc.v
│   ├── tb_pc_adder.v
│   ├── tb_reg.v
│   └── tb_rv32i.v
│
├── docs/
│   ├── ila_waveform.png
│   ├── rv32i_simulation_out.png
│   └── rv32i.drawio.png
│
├── program.mem
├── README.md
└── .gitignore
```
# Tools

| Category        | Tool           |
| --------------- | -------------- |
| HDL             | Verilog        |
| Simulation      | Icarus Verilog |
| Waveform        | GTKWave        |
| Synthesis       | Yosys          |
| FPGA Design     | Xilinx Vivado  |
| Debug           | Vivado ILA     |
| Hardware        | Nexys 4 DDR    |
| Version Control | Git / GitHub   |


## License

This project is licensed under the **MIT License**. See the [LICENSE](LICENSE) file for details.