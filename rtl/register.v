module register(
    input clk,
    input reg_write,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input [31:0] write_data,
    output[31:0] read_d1,
    output[31:0] read_d2
);
reg [31:0] Reg [0:31];
//combinational block
// in register.v (read ports)
assign read_d1 = (rs1 == 0) ? 32'd0 :
                 (reg_write && rd == rs1) ? write_data : Reg[rs1];
assign read_d2 = (rs2 == 0) ? 32'd0 :
                 (reg_write && rd == rs2) ? write_data : Reg[rs2];

always @(posedge clk) begin
    if(reg_write && (rd != 5'b0))begin
    Reg[rd] <= write_data;
  end
end
endmodule
