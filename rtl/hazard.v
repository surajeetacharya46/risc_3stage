
module hazard (
    // Fetched instruction source registers
    input  wire [4:0] rs1,
    input  wire [4:0] rs2,

    // Instruction in Execute stage
    input  wire [4:0] ifex_rs1,
    input  wire [4:0] ifex_rs2,
    input  wire [4:0] ifex_rd,
    input  wire       ifex_mem_read,

    // Instruction in Memory + Writeback stage
    input  wire [4:0] exmem_rd,
    input  wire       exmem_reg_write,

    // Instruction source usage
    input  wire       uses_rs1,
    input  wire       uses_rs2,
    input  wire       uses_rs1E,
    input  wire       uses_rs2E,

    // Branch and jump control
    input  wire       branch_taken,
    input  wire       ifex_jump,
    input  wire       ifex_jalr,

    // Forwarding outputs
    output wire       forward_a,
    output wire       forward_b,

    // Stall and flush outputs
    output wire       StallF,
    output wire       FlushE
);

    wire lwStall;
    wire PCSrcE;


    // 1. FORWARDING

    assign forward_a =
        exmem_reg_write &&
        (exmem_rd != 5'd0) &&
        uses_rs1E &&
        (ifex_rs1 == exmem_rd);

    assign forward_b =
        exmem_reg_write &&
        (exmem_rd != 5'd0) &&
        uses_rs2E &&
        (ifex_rs2 == exmem_rd);


    // 2. LOAD-USE HAZARD

    assign lwStall =
        ifex_mem_read &&
        (ifex_rd != 5'd0) &&
        ((uses_rs1 && (rs1 == ifex_rd)) ||
         (uses_rs2 && (rs2 == ifex_rd)));

    // 3. BRANCH / JUMP REDIRECT

    assign PCSrcE =
        branch_taken || ifex_jump || ifex_jalr;

    // 4. STALL AND FLUSH

    assign StallF = lwStall && !PCSrcE;

    assign FlushE = lwStall || PCSrcE;

endmodule
