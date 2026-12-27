module tb_imm_mem;

reg  [31:0] address;
wire [31:0] instruction;

imm_mem dut (
    .address(address),
    .instruction(instruction)
);

initial begin

    $dumpfile("tb_imm_mem.vcd");
    $dumpvars(0,tb_imm_mem);

    // Address 0
    address = 32'd0;
    #10;

    // Address 4
    address = 32'd4;
    #10;

    // Address 8
    address = 32'd8;
    #10;

    // Address 12
    address = 32'd12;
    #10;

    // Address 16
    address = 32'd16;
    #10;

    // Address 20
    address = 32'd20;
    #10;

    // Address 24
    address = 32'd24;
    #10;

    // Address 28
    address = 32'd28;
    #10;

    $finish;
end

initial begin
    $monitor("T=%0t | address=%h | instruction=%h",
             $time, address, instruction);
end

endmodule