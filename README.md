# 3-Stage Pipelined RISC-V (RV32I) Core

This repository contains my Verilog implementation of a 3-stage pipelined 32-bit RISC-V (RV32I) processor. It is an evolution of my earlier single-cycle RV32I design, restructured to explore pipelining, hazard handling, automated trace verification, and RTL-to-GDSII synthesis using the SkyWater 130nm PDK.

## Architecture Overview

The processor splits execution into three main stages:
1. **Fetch (IF):** Fetches instructions from instruction memory and updates the Program Counter (PC) based on sequential flow, branches, or jumps.
2. **Decode (ID):** Decodes instructions, reads the register file, generates sign-extended immediates, and produces control signals.
3. **Execute / Memory / Writeback (EX/MEM/WB):** Performs ALU operations, resolves branch targets, handles data memory loads/stores, and writes results back to the register file.

Pipeline registers (`ifex` and `exmem`) isolate the stages, and a dedicated hazard unit handles data dependencies and control hazards.

## Repository Structure

```text
.
├── rtl/          # Verilog RTL modules (core, datapath, controller, ALU, etc.)
├── tb/           # Testbench files
├── sw/           # RISC-V assembly test programs (program.s) and hex memory files (program.mem)
├── scripts/      # Automation script (run.sh) and Python golden reference model (gen_and_golden.py)
├── docs/         # Architecture diagrams and waveforms (to be added)
└── config.json   # OpenLane / LibreLane configuration for Sky130 synthesis
