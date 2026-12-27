module RISCVCORE(
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] instruction,
    input wire [31:0]read_data,
    output wire [31:0]pc,
    output wire [31:0]write_data,
    output wire [31:0]addres,
    output wire mem_write_out,
    output wire mem_read_out,
    output wire [2:0] func3_out
    );
    wire       reg_write;
    wire       mem_to_reg;
    wire       alu_src1;
    wire       alu_src2;

    wire       is_branch;
    wire       jump;

    wire       pc_src;
    wire       jalr;

    wire       lui;


    wire [3:0] alu_control;
    wire zero;
    wire mem_read;
    wire mem_write;
    
  controller con(
   .instruction(instruction),
   .zero(zero),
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
    .alu_control(alu_control)
);

datapath dt(
   .clk(clk),
    .reset(reset),
    .instruction(instruction),
    .read_data(read_data),
    .reg_write(reg_write),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .mem_to_reg(mem_to_reg),

    // ALU Source MUXes
    .alu_src1(alu_src1),
    .alu_src2(alu_src2),

    // Branch / Jump
    .is_branch(is_branch),
    .jump(jump),

    // PC source
    .pc_src(pc_src),

    // JALR
    .jalr(jalr),

    // LUI / AUIPC
    .lui(lui),
    .alu_control(alu_control),
    .pc(pc),
    .write_data(write_data),
    .addres(addres),
    .zero(zero),
    .mem_write_out(mem_write_out),
    .mem_read_out(mem_read_out),
    .func3_out(func3_out)
    );


endmodule