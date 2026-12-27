#!/bin/bash
set -e

# 1. Assemble program.s -> program.mem
riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -nostdlib -Ttext=0x0 program.s -o program.elf
riscv64-unknown-elf-objcopy -O binary program.elf program.bin

python3 -c "
data = open('program.bin', 'rb').read()
with open('program.mem', 'w') as f:
    for i in range(0, len(data), 4):
        w = int.from_bytes(data[i:i+4], 'little')
        f.write(f'{w:08x}\n')
"

# 2. Compile only the 3-stage core RTL + testbench
iverilog -o sim_out tb/tb_3s_RV32.v \
    rtl/risctop.v rtl/RISCVCORE.v rtl/controller.v rtl/datapath.v rtl/alu.v rtl/alu_con.v rtl/cu.v rtl/dm.v \
    rtl/hazard.v rtl/imm_mem.v rtl/pc.v rtl/pc_adder.v \
    rtl/register.v rtl/signext.v

# 3. Run simulation
vvp sim_out