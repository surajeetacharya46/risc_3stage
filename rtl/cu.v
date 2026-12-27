
// RISC-V RV32I OPCODES

`define OP_RTYPE   7'b0110011   // ADD, SUB, AND, OR, XOR, ...
`define OP_ITYPE   7'b0010011   // ADDI, SLTI, ANDI, ORI, ...
`define OP_LOAD    7'b0000011   // LB, LH, LW, LBU, LHU
`define OP_STORE   7'b0100011   // SB, SH, SW
`define OP_BRANCH  7'b1100011   // BEQ, BNE, BLT, BGE, ...
`define OP_JAL     7'b1101111   // JAL
`define OP_JALR    7'b1100111   // JALR
`define OP_LUI     7'b0110111   // LUI
`define OP_AUIPC   7'b0010111   // AUIPC
`define OP_FENCE   7'b0001111   // FENCE
`define OP_SYSTEM  7'b1110011   // ECALL, EBREAK

// ALU OPERATION ENCODING

`define ALU_ADD  4'b0000
`define ALU_SUB  4'b0001
`define ALU_AND  4'b0010
`define ALU_OR   4'b0011
`define ALU_XOR  4'b0100
`define ALU_SLT  4'b0101
`define ALU_SLTU 4'b0110
`define ALU_SLL  4'b0111
`define ALU_SRL  4'b1000
`define ALU_SRA  4'b1001
`define ALU_X    4'b1111

// ALU OP GROUP

`define ALUOP_MEM     2'b00
`define ALUOP_RTYPE   2'b01
`define ALUOP_BRANCH  2'b10
`define ALUOP_ITYPE   2'b11


// CONTROL UNIT

module cu (

    input wire [6:0] opcode,

    // Register File
    output reg       reg_write,

    // Data Memory
    output reg       mem_read,
    output reg       mem_write,
    output reg       mem_to_reg,

    // ALU Source MUXes
    output reg       alu_src1,
    output reg       alu_src2,

    // Branch / Jump
    output reg       is_branch,
    output reg       jump,

    // PC source
    output reg       pc_src,

    // JALR
    output reg       jalr,

    // LUI / AUIPC
    output reg       lui,

    // ALU operation group
    output reg [1:0] alu_op

);


always @(*) begin

    reg_write  = 1'b0;

    mem_read   = 1'b0;
    mem_write  = 1'b0;
    mem_to_reg = 1'b0;

    alu_src1   = 1'b0;
    alu_src2   = 1'b0;

    is_branch  = 1'b0;
    jump       = 1'b0;

    pc_src     = 1'b0;

    jalr       = 1'b0;

    lui        = 1'b0;

    alu_op     = `ALUOP_MEM;


    // ========================================================
    // OPCODE DECODER
    // ========================================================

    case (opcode)

    `OP_RTYPE: begin
        reg_write = 1'b1;
        alu_src1  = 1'b0;   // rs1
        alu_src2  = 1'b0;   // rs2
        alu_op    = `ALUOP_RTYPE;
    end

    `OP_ITYPE: begin
        reg_write = 1'b1;
        alu_src1  = 1'b0;   // rs1
        alu_src2  = 1'b1;   // immediate
        alu_op    = `ALUOP_ITYPE;
    end

    `OP_LOAD: begin
        reg_write  = 1'b1;
        mem_read   = 1'b1;
        mem_to_reg = 1'b1;

        alu_src1   = 1'b0;  // rs1
        alu_src2   = 1'b1;  // immediate
        alu_op     = `ALUOP_MEM;
    end

    `OP_STORE: begin
        reg_write = 1'b0;
        mem_write = 1'b1;

        alu_src1  = 1'b0;   // rs1
        alu_src2  = 1'b1;   // immediate
        alu_op    = `ALUOP_MEM;
    end

    `OP_BRANCH: begin
        reg_write = 1'b0;
        is_branch = 1'b1;

        alu_src1  = 1'b0;   // rs1
        alu_src2  = 1'b0;   // rs2
        alu_op    = `ALUOP_BRANCH;

        pc_src    = 1'b1;   // PC + branch immediate
    end

    `OP_JAL: begin
        reg_write = 1'b1;
        jump      = 1'b1;

        pc_src    = 1'b1;   // PC + J-immediate

        alu_src1  = 1'b1;   // PC
        alu_src2  = 1'b1;   // immediate
    end

    `OP_JALR: begin
        reg_write = 1'b1;
        jump      = 1'b1;
        jalr      = 1'b1;

        pc_src    = 1'b0;   // rs1 + I-immediate

        alu_src1  = 1'b0;   // rs1
        alu_src2  = 1'b1;   // immediate
    end

    `OP_LUI: begin
        reg_write = 1'b1;
        lui       = 1'b1;
    end

    `OP_AUIPC: begin
        reg_write = 1'b1;

        alu_src1  = 1'b1;   // PC
        alu_src2  = 1'b1;   // immediate
        alu_op    = `ALUOP_MEM;
    end
        // ====================================================
        // AUIPC
        



        //invalide
        default: begin

            reg_write  = 1'b0;
            mem_read   = 1'b0;
            mem_write  = 1'b0;
            mem_to_reg = 1'b0;
            alu_src1   = 1'b0;
            alu_src2   = 1'b0;
            is_branch  = 1'b0;
            jump       = 1'b0;
            pc_src     = 1'b0;
            jalr       = 1'b0;
            lui        = 1'b0;
            alu_op     = `ALUOP_MEM;

        end

    endcase

end

endmodule