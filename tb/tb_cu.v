module tb_cu;

reg  [6:0] opcode;

wire reg_write;
wire mem_read;
wire mem_write;
wire mem_to_reg;
wire alu_src1;
wire alu_src2;
wire is_branch;
wire jump;
wire pc_src;
wire jalr;
wire lui;
wire auipc;
wire [1:0] alu_op;

cu dut (
    .opcode(opcode),
    .reg_write(reg_write),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .mem_to_reg(mem_to_reg),
    .alu_src1(alu_src1),
    .alu_src2(alu_src2),
    .is_branch(is_branch),
    .jump(jump),
    .pc_src(pc_src),
    .jalr(jalr),
    .lui(lui),
    .auipc(auipc),
    .alu_op(alu_op)
);

initial begin

    $dumpfile("tb_cu.vcd");
    $dumpvars(0,tb_cu);

    // R-type
    opcode = 7'b0110011;
    #10;

    // I-type
    opcode = 7'b0010011;
    #10;

    // LOAD
    opcode = 7'b0000011;
    #10;

    // STORE
    opcode = 7'b0100011;
    #10;

    // BRANCH
    opcode = 7'b1100011;
    #10;

    // JAL
    opcode = 7'b1101111;
    #10;

    // JALR
    opcode = 7'b1100111;
    #10;

    // LUI
    opcode = 7'b0110111;
    #10;

    // AUIPC
    opcode = 7'b0010111;
    #10;

    // FENCE
    opcode = 7'b0001111;
    #10;

    // SYSTEM
    opcode = 7'b1110011;
    #10;

    // Invalid
    opcode = 7'b1111111;
    #10;

    $finish;
end

initial begin
    $monitor("T=%0t | opcode=%b | regW=%b | memR=%b | memW=%b | memToReg=%b | src1=%b | src2=%b | branch=%b | jump=%b | pc_src=%b | jalr=%b | lui=%b | auipc=%b | alu_op=%b",
             $time, opcode, reg_write, mem_read, mem_write,
             mem_to_reg, alu_src1, alu_src2, is_branch, jump,
             pc_src, jalr, lui, auipc, alu_op);
end

endmodule