`timescale 1ns/1ps

module tb_mips;

    reg clk;
    reg reset;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;



    mips_cpu DUT (

        .clk(clk),
        .reset(reset),

        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction)

    );

//clk

    always #5 clk = ~clk;


     //tset
    initial begin

        clk = 1'b0;
        reset = 1'b1;

        $dumpfile("mips_cpu.vcd");
        $dumpvars(0, tb_mips);

        // Reset
        #20;

        // Start CPU
        reset = 1'b0;

        // Run program
        #500;

        $finish;

    end


    //output check
    always @(posedge clk) begin

        $display(
            "------------------------------------------------------------"
        );

        $display(
            "TIME=%0t  PC=%h  INSTRUCTION=%h",
            $time,
            DUT.pc,
            DUT.instruction
        );

    
        $display(
            "ALU_B=%h  ALU_OUT=%h",
            DUT.alu_b,
            DUT.alu_out
        );

        $display(
            "REG_WRITE=%b  BRANCH_TAKEN=%b  PC_NEXT=%h",
            DUT.reg_write,
            DUT.branch_taken,
            DUT.pc_next
        );

        $display(
            "HALT=%b",
            DUT.halt
        );

    end

endmodule