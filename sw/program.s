.section .text
.globl _start
_start:
L0:
    addi x1, x0, 6
L1:
    addi x2, x0, 7
L2:
    addi x3, x0, 12
L3:
    addi x4, x0, 10
L4:
    addi x5, x0, 2
L5:
    addi x6, x0, -15
L6:
    addi x7, x0, -17
L7:
    addi x8, x0, 10
L8:
    addi x9, x0, -11
L9:
    addi x10, x0, 1
L10:
    addi x11, x0, -20
L11:
    addi x12, x0, 10
L12:
    addi x13, x0, 15
L13:
    addi x14, x0, -10
L14:
    addi x15, x0, 17
L15:
    lui x11, 1012
L16:
    xori x5, x13, 87
L17:
    sw x13, 148(x0)
L18:
    xori x4, x1, -49
L19:
    xori x6, x3, -45
L20:
    xor x10, x10, x5
L21:
    sub x15, x5, x2
L22:
    ori x12, x0, 98
L23:
    slt x14, x9, x3
L24:
    auipc x12, 788
L25:
    xori x9, x9, -13
L26:
    addi x3, x11, -55
L27:
    xor x11, x12, x3
L28:
    slli x1, x10, 12
L29:
    add x12, x3, x9
L30:
    sub x6, x5, x7
L31:
    ori x14, x4, -79
L32:
    slli x10, x8, 3
L33:
    addi x15, x9, 10
L34:
    slli x2, x13, 10
L35:
    addi x31, x0, 99
halt:
    beq x0, x0, halt
