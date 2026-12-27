`timescale 1ns/1ps

module tb_pc_adder;

    reg  [31:0] pc;
    wire [31:0] pc_plus4;

    pc_adder dut (
        .pc       (pc),
        .pc_plus4 (pc_plus4)
    );

    initial begin
        $dumpfile("./pc_add.vcd");
        $dumpvars(0,tb_pc_adder);

        pc = 32'd0;
        #10;

        pc = 32'd4;
        #10;

        pc = 32'd8;
        #10;

        pc = 32'd12;
        #10;

        pc = 32'd100;
        #10;

        $finish;
    end

endmodule