# 3-Stage Pipelined RISC-V (RV32I) Core

A Verilog implementation of a 3-stage pipelined 32-bit RISC-V (RV32I) processor. This project started as an evolution of my single-cycle RV32I core to explore pipelining, hazard handling, automated golden-model verification, and RTL-to-GDSII physical design using the SkyWater 130nm PDK.

## Architecture Overview

Execution is divided into three pipeline stages separated by `ifex` and `exmem` pipeline registers:

1. **Fetch (IF):** Reads instructions from instruction memory and updates the Program Counter (PC) for sequential flow, branches, and jumps.
2. **Decode (ID):** Decodes opcodes, reads the register file, generates sign-extended immediates, and produces control signals (`cu` and `alu_con`).
3. **Execute / Memory / Writeback (EX/MEM/WB):** Executes ALU operations, resolves branch targets, performs data memory loads/stores, and writes results back to the register file.

A dedicated hazard unit handles data dependencies and control hazards across the pipeline.

## Supported Instructions (RV32I)

The core implements the base 32-bit integer instruction set (`FENCE`, `ECALL`, and `EBREAK` are currently decoded as no-ops).

| Category | Opcode | Supported Instructions |
| :--- | :--- | :--- |
| **R-Type (ALU)** | `0110011` | `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND` |
| **I-Type (ALU)** | `0010011` | `ADDI`, `SLLI`, `SLTI`, `SLTIU`, `XORI`, `SRLI`, `SRAI`, `ORI`, `ANDI` |
| **Load** | `0000011` | `LW` *(byte/halfword variants depend on data-memory masking)* |
| **Store** | `0100011` | `SW` *(byte/halfword variants depend on data-memory masking)* |
| **Branch** | `1100011` | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` |
| **Jump** | `1101111`, `1100111` | `JAL`, `JALR` |
| **Upper Immediate** | `0110111`, `0010111` | `LUI`, `AUIPC` |

## Repository Structure

```text
.
├── rtl/          # Verilog RTL modules (core, datapath, controller, ALU, etc.)
├── tb/           # Self-checking testbench (tb_3s_RV32)
├── sw/           # RISC-V assembly test programs (program.s) and hex memory (program.mem)
├── scripts/      # Regression runner (run.sh) and Python golden model (gen_and_golden.py)
├── docs/         # Architecture diagrams and waveforms
└── config.json   # OpenLane / LibreLane configuration for Sky130 synthesis
```

## Verification & Simulation

Verification is automated using a Python golden reference model (`scripts/gen_and_golden.py`). During simulation, `tb_3s_RV32` checks every register write (`REG`) and memory store (`MEM`) live against `golden_trace.txt` and immediately flags any mismatch or `X` propagation on the PC.

### Running the Regression

Requires `iverilog`, `vvp`, and `python3` (tested on Ubuntu/WSL):

```bash
chmod +x scripts/run.sh
./scripts/run.sh
```

`scripts/run.sh` compiles the RTL once and runs a 20-iteration regression loop, regenerating the test program and golden trace on each run.

### Sample Run Output

```text
VCD info: dumpfile rv32.vcd opened for output.
[PASS] Cyc    1 | #1  | REG x1  = 00000006
[PASS] Cyc    2 | #2  | REG x2  = 00000007
[PASS] Cyc    3 | #3  | REG x3  = 0000000c
[PASS] Cyc    4 | #4  | REG x4  = 0000000a
[PASS] Cyc    5 | #5  | REG x5  = 00000002
[PASS] Cyc    6 | #6  | REG x6  = fffffff1
[PASS] Cyc    7 | #7  | REG x7  = ffffffef
[PASS] Cyc    8 | #8  | REG x8  = 0000000a
[PASS] Cyc    9 | #9  | REG x9  = fffffff5
[PASS] Cyc   10 | #10 | REG x10 = 00000001
[PASS] Cyc   11 | #11 | REG x11 = ffffffec
[PASS] Cyc   12 | #12 | REG x12 = 0000000a
[PASS] Cyc   13 | #13 | REG x13 = 0000000f
[PASS] Cyc   14 | #14 | REG x14 = fffffff6
[PASS] Cyc   15 | #15 | REG x15 = 00000011
[PASS] Cyc   16 | #16 | REG x11 = 003f4000
[PASS] Cyc   17 | #17 | REG x5  = 00000058
[PASS] Cyc   18 | #18 | MEM 00000094 = 0000000f
[PASS] Cyc   19 | #19 | REG x4  = ffffffc9
[PASS] Cyc   20 | #20 | REG x6  = ffffffdf
[PASS] Cyc   21 | #21 | REG x10 = 00000059
[PASS] Cyc   22 | #22 | REG x15 = 00000051
[PASS] Cyc   23 | #23 | REG x12 = 00000062
[PASS] Cyc   24 | #24 | REG x14 = 00000001
[PASS] Cyc   25 | #25 | REG x12 = 00314060
```

## What I Learned Building This

* **Pipelining is mostly control alignment:** Adding pipeline registers is straightforward; the real challenge is keeping control signals (`alu_control`, memory enables, and register write enables) aligned with their instructions across cycles.
* **Separating `wb_data` and `write_data`:** Keeping internal register-file writeback data distinct from store data going to memory prevented subtle datapath bugs during back-to-back load/store instructions.
* **Debugging `X` propagation:** Tracking down `X` states on `pc_next` and `ifex_pc` reinforced the importance of clean reset states, avoiding undriven signals (which Yosys flags immediately), and verifying J-type immediate decoding.
* **Self-checking testbenches scale better than waveforms:** Live cycle-by-cycle comparison against a Python golden model caught edge cases far faster than manually inspecting GTKWave.
* **3-stage timing trade-offs:** Combining Execute, Memory, and Writeback simplifies control logic, but creates a long combinational critical path in slow-corner STA—showing firsthand why splitting into 5 stages is necessary to hit higher clock frequencies.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
