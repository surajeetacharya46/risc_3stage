module controller(
   input  wire [31:0] instruction,
   input wire zero,
    output wire      reg_write,

    // Data Memory
    output wire       mem_read,
    output wire       mem_write,
    output wire       mem_to_reg,

    // ALU Source MUXes
    output wire       alu_src1,
    output wire       alu_src2,

    // Branch / Jump
    output wire       is_branch,
    output wire       jump,

    // PC source
    output wire       pc_src,

    // JALR
    output wire       jalr,

    // LUI / AUIPC
    output wire       lui,


    output wire [3:0] alu_control
);

wire [6:0] opcode;
wire [4:0] rd;
wire [4:0] rs1;
wire [4:0] rs2;
wire [2:0] func3;
wire [6:0] func7;

assign opcode = instruction[6:0];
assign rd     = instruction[11:7];
assign func3 = instruction[14:12];
assign rs1    = instruction[19:15];
assign rs2    = instruction[24:20];
assign func7 = instruction[31:25];

//cu
  

     cu control_unit(
        .opcode(opcode),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .is_branch(is_branch),
        .alu_src1(alu_src1),
        .alu_src2(alu_src2),
        .reg_write(reg_write),
        .alu_op(alu_op),
        .jump(jump),
        .lui(lui),
        .jalr(jalr)
    );

     wire [1:0] alu_op; 
    alu_con ALU_CON(
    .alu_op(alu_op),
    .func7(func7),
    .func3(func3),
    .alu_control(alu_control)
);

assign pc_src = (is_branch & zero) | jump;
endmodule