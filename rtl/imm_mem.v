module imm_mem(
     input [31:0]addres,
    output wire [31:0] instruction
);
reg [31:0] MEM [0:255];
initial begin
    $readmemh("program.mem", MEM);
end
assign instruction =MEM[addres[9:2]];
endmodule