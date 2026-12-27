
`define ALU_ADD  4'b0000
`define ALU_SUB  4'b0001
`define ALU_AND  4'b0010
`define ALU_OR   4'b0011
`define ALU_XOR  4'b0100
`define ALU_SLT  4'b0101
`define ALU_SLTU 4'b0110
`define ALU_SLL  4'b0111
`define ALU_SRL  4'b1000
`define ALU_SRA  4'b1001
`define ALU_X    4'b1111


module alu_con (

    input wire [1:0] alu_op,
    input wire [6:0] func7,
    input wire [2:0] func3,

    output reg [3:0] alu_control

);

always @(*) begin

    // Default
    alu_control = `ALU_X;

    case (alu_op)

       

        2'b00: begin
             alu_control = `ALU_ADD;      // lw sw jalr auipc
        end

        2'b10: begin 
            case (func3)
                3'b000: // BEQ
                    alu_control = `ALU_SUB;

                // BNE
                3'b001:
                    alu_control = `ALU_SUB;

                // BLT
                3'b100:
                    alu_control = `ALU_SLT;

                // BGE
                3'b101:
                    alu_control = `ALU_SLT;

                // BLTU
                3'b110:
                    alu_control = `ALU_SLTU;

                // BGEU
                3'b111:
                    alu_control = `ALU_SLTU;

                default:
                    alu_control = `ALU_X;

            endcase
        end

       //   R type
        2'b01: begin
            case(func3)
             
             // ADD / SUB
                3'b000:
                begin

                    if (func7 == 7'b0100000)

                        alu_control = `ALU_SUB;

                    else

                        alu_control = `ALU_ADD;

                end

                3'b001:
                alu_control = `ALU_SLL;  //SLL

                3'b010:
                alu_control = `ALU_SLT; //SLT

                // SLTU
                3'b011:
                    alu_control = `ALU_SLTU;

                // XOR
                3'b100:
                    alu_control = `ALU_XOR;

                // SRL / SRA
                3'b101:
                begin
                    if (func7 == 7'b0100000)

                        alu_control = `ALU_SRA;

                    else

                        alu_control = `ALU_SRL;

                end

                // OR
                3'b110:
                    alu_control = `ALU_OR;

                // AND
                3'b111:
                    alu_control = `ALU_AND;

                default:
                    alu_control = `ALU_X;

            endcase

        end
   
     // I TYPE
        2'b11:  begin
            case(func3)

                3'b000:
                
                alu_control = `ALU_ADD;

                3'b001:
                alu_control = `ALU_SLL;  //SLL

                3'b010:
                alu_control = `ALU_SLT; //SLT

                // SLTU
                3'b011:
                    alu_control = `ALU_SLTU;

                // XOR
                3'b100:
                    alu_control = `ALU_XOR;

                // SRL / SRA
                3'b101:
                begin
                    if (func7 == 7'b0100000)

                        alu_control = `ALU_SRA;

                    else

                        alu_control = `ALU_SRL;

                end

                // OR
                3'b110:
                    alu_control = `ALU_OR;

                // AND
                3'b111:
                    alu_control = `ALU_AND;

                default:
                    alu_control = `ALU_X;

            endcase

        end

        // Don't care / unused
    

        default:
            alu_control = `ALU_X;

    endcase

end

endmodule