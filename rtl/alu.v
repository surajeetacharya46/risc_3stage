module alu(
input [31:0] a,
input [31:0] b,
input [3:0] alu_type,
output reg [31:0]result,
output zero);
always @(*) begin
    case (alu_type)
    4'd0 :
            result = a + b;   //add

    4'd1 :
            result = a - b;   //sub

    4'd2 :
            result = a & b;   //and

    4'd3 :
            result = a | b;   //or

    4'd4 :
            result = a ^ b;  //xor

    4'd5 :
            result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;   //slt

    4'd6 :
            result = (a < b) ? 32'd1 : 32'd0;   //sltu

    4'd7:
            result = a << b[4:0];      //sll

    4'd8 :
            result = a >> b[4:0];      //srl

    4'd9 :
            result = $signed(a) >>> b[4:0];  //sra 

        default:
            result = 32'd0;

    endcase

end
    assign zero= (result == 32'd0);
endmodule