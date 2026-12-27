import random

NUM_INSTRS = 20
TEST_SUBWORD = False  # Set to True if your dm.v supports lb/lh/lbu/lhu/sb/sh

SEED = random.randint(0, 999999)  # Hardcode a seed number here to replay a failure
random.seed(SEED)
print(f"Using SEED = {SEED}")

def u32(x):
    return x & 0xFFFFFFFF

def s32(x):
    x &= 0xFFFFFFFF
    return x - 0x100000000 if (x & 0x80000000) else x

def s8(x):
    x &= 0xFF
    return x - 0x100 if (x & 0x80) else x

def s16(x):
    x &= 0xFFFF
    return x - 0x10000 if (x & 0x8000) else x

program = []

# Initialize x1..x15 to small known values
for r in range(1, 16):
    program.append(("addi", r, 0, random.randint(-20, 20)))

ops = [
    "add", "sub", "and", "or", "xor", "slt", "sltu", "sll", "srl", "sra",
    "addi", "andi", "ori", "xori", "slli", "srli", "srai",
    "lui", "auipc", "lw", "sw",
    "beq", "bne", "blt", "bge", "bltu", "bgeu",
    "jal", "jalr"
]

if TEST_SUBWORD:
    ops += ["lb", "lh", "lbu", "lhu", "sb", "sh"]

base_len = len(program)

for i in range(NUM_INSTRS):
    op = random.choice(ops)
    rd = random.randint(0, 15)
    rs1 = random.randint(0, 15)
    rs2 = random.randint(0, 15)
    idx = base_len + i
    remaining = NUM_INSTRS - i

    if op in ("add", "sub", "and", "or", "xor", "slt", "sltu", "sll", "srl", "sra"):
        program.append((op, rd, rs1, rs2))
    elif op in ("addi", "andi", "ori", "xori"):
        program.append((op, rd, rs1, random.randint(-100, 100)))
    elif op in ("slli", "srli", "srai"):
        program.append((op, rd, rs1, random.randint(0, 15)))
    elif op in ("lui", "auipc"):
        program.append((op, rd, random.randint(0, 1023)))
    elif op == "lw":
        program.append(("lw", rd, 0, random.randrange(0, 256, 4)))
    elif op == "sw":
        program.append(("sw", rs2, 0, random.randrange(0, 256, 4)))
    elif op in ("lh", "lhu"):
        program.append((op, rd, 0, random.randrange(0, 256, 2)))
    elif op == "sh":
        program.append(("sh", rs2, 0, random.randrange(0, 256, 2)))
    elif op in ("lb", "lbu"):
        program.append((op, rd, 0, random.randrange(0, 256, 1)))
    elif op == "sb":
        program.append(("sb", rs2, 0, random.randrange(0, 256, 1)))
    elif op in ("beq", "bne", "blt", "bge", "bltu", "bgeu"):
        if remaining > 3:
            program.append((op, rs1, rs2, random.randint(1, 3)))
        else:
            program.append(("addi", rd, rs1, random.randint(-10, 10)))
    elif op in ("jal", "jalr"):
        if remaining > 3:
            skip = random.randint(1, 3)
            program.append((op, rd, skip))
        else:
            program.append(("addi", rd, rs1, random.randint(-10, 10)))

# End marker: x31 = 99
program.append(("addi", 31, 0, 99))

# 2. Write program.s
with open("program.s", "w") as f:
    f.write(".section .text\n.globl _start\n_start:\n")
    for idx, ins in enumerate(program):
        f.write(f"L{idx}:\n")
        op = ins[0]
        if op in ("add", "sub", "and", "or", "xor", "slt", "sltu", "sll", "srl", "sra"):
            f.write(f"    {op} x{ins[1]}, x{ins[2]}, x{ins[3]}\n")
        elif op in ("addi", "andi", "ori", "xori", "slli", "srli", "srai"):
            f.write(f"    {op} x{ins[1]}, x{ins[2]}, {ins[3]}\n")
        elif op in ("lui", "auipc"):
            f.write(f"    {op} x{ins[1]}, {ins[2]}\n")
        elif op in ("lw", "lh", "lhu", "lb", "lbu", "sw", "sh", "sb"):
            f.write(f"    {op} x{ins[1]}, {ins[3]}(x{ins[2]})\n")
        elif op in ("beq", "bne", "blt", "bge", "bltu", "bgeu"):
            f.write(f"    {op} x{ins[1]}, x{ins[2]}, L{idx + ins[3]}\n")
        elif op == "jal":
            f.write(f"    jal x{ins[1]}, L{idx + ins[2]}\n")
        elif op == "jalr":
            target_byte_addr = (idx + ins[2]) * 4
            f.write(f"    jalr x{ins[1]}, {target_byte_addr}(x0)\n")
    f.write("halt:\n    beq x0, x0, halt\n")

# 3. Golden Reference Model (byte-addressable little-endian memory)
regs = [0] * 32
mem = bytearray(256)
pc = 0

with open("golden_trace.txt", "w") as trace:
    while pc < len(program):
        ins = program[pc]
        op = ins[0]
        next_pc = pc + 1

        def write_reg(rd, val):
            val = u32(val)
            if rd != 0:
                regs[rd] = val
                trace.write(f"REG x{rd} = {val:08x}\n")

        if op == "add":    write_reg(ins[1], regs[ins[2]] + regs[ins[3]])
        elif op == "sub":  write_reg(ins[1], regs[ins[2]] - regs[ins[3]])
        elif op == "and":  write_reg(ins[1], regs[ins[2]] & regs[ins[3]])
        elif op == "or":   write_reg(ins[1], regs[ins[2]] | regs[ins[3]])
        elif op == "xor":  write_reg(ins[1], regs[ins[2]] ^ regs[ins[3]])
        elif op == "slt":  write_reg(ins[1], 1 if s32(regs[ins[2]]) < s32(regs[ins[3]]) else 0)
        elif op == "sltu": write_reg(ins[1], 1 if u32(regs[ins[2]]) < u32(regs[ins[3]]) else 0)
        elif op == "sll":  write_reg(ins[1], regs[ins[2]] << (regs[ins[3]] & 0x1F))
        elif op == "srl":  write_reg(ins[1], u32(regs[ins[2]]) >> (regs[ins[3]] & 0x1F))
        elif op == "sra":  write_reg(ins[1], s32(regs[ins[2]]) >> (regs[ins[3]] & 0x1F))
        elif op == "addi": write_reg(ins[1], regs[ins[2]] + ins[3])
        elif op == "andi": write_reg(ins[1], regs[ins[2]] & u32(ins[3]))
        elif op == "ori":  write_reg(ins[1], regs[ins[2]] | u32(ins[3]))
        elif op == "xori": write_reg(ins[1], regs[ins[2]] ^ u32(ins[3]))
        elif op == "slli": write_reg(ins[1], regs[ins[2]] << (ins[3] & 0x1F))
        elif op == "srli": write_reg(ins[1], u32(regs[ins[2]]) >> (ins[3] & 0x1F))
        elif op == "srai": write_reg(ins[1], s32(regs[ins[2]]) >> (ins[3] & 0x1F))
        elif op == "lui":  write_reg(ins[1], ins[2] << 12)
        elif op == "auipc": write_reg(ins[1], (pc * 4) + (ins[2] << 12))
        elif op == "lw":
            a = u32(regs[ins[2]] + ins[3])
            val = int.from_bytes(mem[a:a+4], "little")
            write_reg(ins[1], val)
        elif op == "lh":
            a = u32(regs[ins[2]] + ins[3])
            write_reg(ins[1], s16(int.from_bytes(mem[a:a+2], "little")))
        elif op == "lhu":
            a = u32(regs[ins[2]] + ins[3])
            write_reg(ins[1], int.from_bytes(mem[a:a+2], "little"))
        elif op == "lb":
            a = u32(regs[ins[2]] + ins[3])
            write_reg(ins[1], s8(mem[a]))
        elif op == "lbu":
            a = u32(regs[ins[2]] + ins[3])
            write_reg(ins[1], mem[a])
        elif op == "sw":
            a = u32(regs[ins[2]] + ins[3])
            val = u32(regs[ins[1]])
            mem[a:a+4] = val.to_bytes(4, "little")
            trace.write(f"MEM {a:08x} = {val:08x}\n")
        elif op == "sh":
            a = u32(regs[ins[2]] + ins[3])
            val = u32(regs[ins[1]])
            mem[a:a+2] = (val & 0xFFFF).to_bytes(2, "little")
            trace.write(f"MEM {a:08x} = {val:08x}\n")
        elif op == "sb":
            a = u32(regs[ins[2]] + ins[3])
            val = u32(regs[ins[1]])
            mem[a] = val & 0xFF
            trace.write(f"MEM {a:08x} = {val:08x}\n")
        elif op == "beq":
            if regs[ins[1]] == regs[ins[2]]: next_pc = pc + ins[3]
        elif op == "bne":
            if regs[ins[1]] != regs[ins[2]]: next_pc = pc + ins[3]
        elif op == "blt":
            if s32(regs[ins[1]]) < s32(regs[ins[2]]): next_pc = pc + ins[3]
        elif op == "bge":
            if s32(regs[ins[1]]) >= s32(regs[ins[2]]): next_pc = pc + ins[3]
        elif op == "bltu":
            if u32(regs[ins[1]]) < u32(regs[ins[2]]): next_pc = pc + ins[3]
        elif op == "bgeu":
            if u32(regs[ins[1]]) >= u32(regs[ins[2]]): next_pc = pc + ins[3]
        elif op in ("jal", "jalr"):
            write_reg(ins[1], (pc + 1) * 4)
            next_pc = pc + ins[2]

        pc = next_pc