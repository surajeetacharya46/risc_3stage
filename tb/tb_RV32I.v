`timescale 1ns/1ps

module tb_RV32I;

    reg clk;
    reg reset;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;

    rv32i_cpu DUT (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction)
    );

    // clock
    always #5 clk = ~clk;

    // test
    initial begin

        clk = 1'b0;
        reset = 1'b1;

        $dumpfile("rv32i_cpu.vcd");
        $dumpvars(0, tb_RV32I);

        // Reset
        #20;

        // Start CPU
        reset = 1'b0;

        // Run program
        #500;

        $finish;
    end

    // output check
    always @(posedge clk) begin

        $display("----------------------------------------------");

        $display(
            "TIME=%0t  PC=%h  INSTRUCTION=%h",
            $time,
            debug_pc,
            debug_instruction
        );

        $display(
            "RS1=%h  RS2=%h  IMM=%h",
            DUT.read_data1,
            DUT.read_data2,
            DUT.imm_out
        );

        $display(
            "ALU_IN1=%h  ALU_IN2=%h  ALU_OUT=%h",
            DUT.alu_in1,
            DUT.alu_in2,
            DUT.result
        );

        $display(
            "REG_WRITE=%b  BRANCH=%b  JUMP=%b  PC_NEXT=%h",
            DUT.reg_write,
            DUT.is_branch,
            DUT.jump,
            DUT.pc_next
        );

    end

endmodule