
`timescale 1ns/1ps

module tb_alu;

    // ------------------------------------------------
    // Testbench signals
    // ------------------------------------------------
    reg  [31:0] a;
    reg  [31:0] b;
    reg  [3:0]  alu_type;

    wire [31:0] result;
    wire        zero;

    // ------------------------------------------------
    // DUT
    // ------------------------------------------------
    alu DUT (
        .a(a),
        .b(b),
        .alu_type(alu_type),
        .result(result),
        .zero(zero)
    );

    // ------------------------------------------------
    // Waveform
    // ------------------------------------------------
    initial begin
        $dumpfile("alu_wave.vcd");
        $dumpvars(0, tb_alu);
    end

    // ------------------------------------------------
    // Test
    // ------------------------------------------------
    initial begin

        $display("====================================");
        $display("        ALU TEST START");
        $display("====================================");

        // --------------------------------------------
        // ADD
        // --------------------------------------------
        a = 32'd10;
        b = 32'd5;
        alu_type = 4'd0;

        #10;

        if (result == 32'd15)
            $display("ADD  : PASS  %d + %d = %d", a, b, result);
        else
            $display("ADD  : FAIL  Expected=15 Got=%d", result);


        // --------------------------------------------
        // SUB
        // --------------------------------------------
        a = 32'd10;
        b = 32'd5;
        alu_type = 4'd1;

        #10;

        if (result == 32'd5)
            $display("SUB  : PASS  %d - %d = %d", a, b, result);
        else
            $display("SUB  : FAIL  Expected=5 Got=%d", result);


        // --------------------------------------------
        // AND
        // --------------------------------------------
        a = 32'hFFFF0000;
        b = 32'h0F0F0F0F;
       alu_type = 4'd2;

        #10;

        if (result == 32'h0F0F0000)
            $display("AND  : PASS");
        else
            $display("AND  : FAIL  Expected=%h Got=%h",
                     32'h0F0F0000, result);


        // --------------------------------------------
        // OR
        // --------------------------------------------
        a = 32'hFFFF0000;
        b = 32'h0000FFFF;
        alu_type = 4'd3;

        #10;

        if (result == 32'hFFFFFFFF)
            $display("OR   : PASS");
        else
            $display("OR   : FAIL  Expected=%h Got=%h",
                     32'hFFFFFFFF, result);


        // --------------------------------------------
        // XOR
        // --------------------------------------------
        a = 32'hFFFF0000;
        b = 32'h0F0F0F0F;
        alu_type = 4'd4;

        #10;

        if (result == 32'hF0F00F0F)
            $display("XOR  : PASS");
        else
            $display("XOR  : FAIL  Expected=%h Got=%h",
                     32'hF0F00F0F, result);


        // --------------------------------------------
        // SLT
        // --------------------------------------------
        a = 32'd5;
        b = 32'd10;
        alu_type = 4'd5;

        #10;

        if (result == 32'd1)
            $display("SLT  : PASS");
        else
            $display("SLT  : FAIL  Expected=1 Got=%d", result);


        // --------------------------------------------
        // SLL
        // --------------------------------------------
        a = 32'd1;
        b = 32'd4;
        alu_type = 4'd7;

        #10;

        if (result == 32'd16)
            $display("SLL  : PASS");
        else
            $display("SLL  : FAIL  Expected=16 Got=%d", result);


        // --------------------------------------------
        // SRL
        // --------------------------------------------
        a = 32'd16;
        b = 32'd2;
        alu_type = 4'd8;

        #10;

        if (result == 32'd4)
            $display("SRL  : PASS");
        else
            $display("SRL  : FAIL  Expected=4 Got=%d", result);


        // --------------------------------------------
        // SRA
        // --------------------------------------------
        a = 32'hFFFFFFF0;
        b = 32'd2;
        alu_type = 4'd9;

        #10;

        if (result == 32'hFFFFFFFC)
            $display("SRA  : PASS");
        else
            $display("SRA  : FAIL  Expected=%h Got=%h",
                     32'hFFFFFFFC, result);


        // --------------------------------------------
        // ZERO FLAG
        // --------------------------------------------
        a = 32'd10;
        b = 32'd10;
        alu_type = 4'd1;       // SUB

        #10;

        if (result == 32'd0 && zero == 1'b1)
            $display("ZERO : PASS");
        else
            $display("ZERO : FAIL  result=%h zero=%b",
                     result, zero);


        $display("====================================");
        $display("        ALU TEST END");
        $display("====================================");

        $finish;
    end

endmodule
