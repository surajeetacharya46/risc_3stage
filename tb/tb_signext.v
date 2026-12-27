module tb_signext;

reg [31:0] instruction;
wire [31:0] imm_out;

signext dut (
    .instruction(instruction),
    .imm_out(imm_out)
);

initial begin
    $dumpfile("tb_signext.vcd");
    $dumpvars(0, tb_signext);

    // I-type: ADDI x1,x2,10
    instruction = 32'h00A10093;
    #10;

    // I-type: ADDI x1,x2,-1
    instruction = 32'hFFF10093;
    #10;

    // S-type: SW x1,16(x2)
    instruction = 32'h00112823;
    #10;

    // B-type: BEQ x1,x2,16
    instruction = 32'h00208863;
    #10;

    // U-type: LUI x1,0x12345
    instruction = 32'h123450B7;
    #10;

    // J-type: JAL x1,2048
    instruction = 32'h001000EF;
    #10;

    $finish;
end

initial begin
    $monitor("T=%0t | instruction=%h | imm_out=%h",
             $time, instruction, imm_out);
end

endmodule