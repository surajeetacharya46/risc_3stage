module tb_register;

reg clk;
reg [4:0] rs1, rs2, rd;
reg [31:0] mem_to_reg;
reg reg_write;

wire [31:0] read_d1, read_d2;

register dut (
    .clk(clk),
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .mem_to_reg(mem_to_reg),
    .reg_write(reg_write),
    .read_d1(read_d1),
    .read_d2(read_d2)
);

always #5 clk = ~clk;

initial begin
    $dumpfile("tb_register.vcd");
    $dumpvars(0,tb_register);

    clk = 0;
    reg_write = 0;
    rs1 = 0;
    rs2 = 0;
    rd = 0;
    mem_to_reg = 0;

    // x1 = 10
    #10;
    rd = 5'd1;
    mem_to_reg = 32'd10;
    reg_write = 1;
    #10;

    // x2 = 20
    rd = 5'd2;
    mem_to_reg = 32'd20;
    #10;

    // Read x1, x2
    reg_write = 0;
    rs1 = 5'd1;
    rs2 = 5'd2;
    #10;

    // x5 = 100
    rd = 5'd5;
    mem_to_reg = 32'd100;
    reg_write = 1;
    #10;

    // Read x5
    reg_write = 0;
    rs1 = 5'd5;
    #10;

    // x0 must remain 0
    rs1 = 5'd0;
    rs2 = 5'd0;
    #10;

    $finish;
end

initial begin
    $monitor("T=%0t | rs1=%d rs2=%d rd=%d | write=%h | regW=%b | read1=%h read2=%h",
             $time, rs1, rs2, rd, mem_to_reg, reg_write,
             read_d1, read_d2);
end

endmodule