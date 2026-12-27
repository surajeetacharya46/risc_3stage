module tb_pc;

reg clk;
reg pc_reset;
reg [31:0] pc_next;
wire [31:0] pc;

PC dut (
    .clk(clk),
    .pc_reset(pc_reset),
    .pc_next(pc_next),
    .pc(pc)
);

always #5 clk = ~clk;

initial begin

    $dumpfile("tb_pc.vcd");
    $dumpvars(0,tb_pc);

    clk = 0;
    pc_reset = 1;
    pc_next = 32'd0;

    // reset
    #10;
    pc_reset = 0;

    // normal PC + 4
    pc_next = 32'd4;
    #10;

    pc_next = 32'd8;
    #10;

    pc_next = 32'd12;
    #10;

    pc_next = 32'd16;
    #10;

    // jump
    pc_next = 32'd100;
    #10;

    // another jump
    pc_next = 32'd200;
    #10;

    $finish;
end

initial begin
    $monitor("T=%0t | reset=%b | pc_next=%h | pc=%h",
             $time, pc_reset, pc_next, pc);
end

endmodule