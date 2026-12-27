module datapath(
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] instruction,
    input wire [31:0]read_data,
    input wire       reg_write,
    input  wire       mem_read,
    input wire       mem_write,
    input wire       mem_to_reg,

    // ALU Source MUXes
    input wire       alu_src1,
    input wire       alu_src2,

    // Branch / Jump
    input wire       is_branch,
    input wire       jump,

    // PC source
    input wire       pc_src,

    // JALR
    input wire       jalr,

    // LUI / AUIPC
    input wire       lui,


    input wire [3:0] alu_control,
    output wire [31:0]pc,
    output wire [31:0]write_data,
    output wire [31:0]addres,
    output wire zero,
    output wire mem_write_out,
    output wire mem_read_out,
    output wire [2:0] func3_out
    );
//diffrent stage reg
//if_ex
reg [31:0] ifex_pc;
  reg [31:0] ifex_pc_plus4;
  reg [31:0] ifex_imm_out;
  reg [2:0]  ifex_func3;
  reg [6:0]  ifex_func7;
  reg [31:0] ifex_read_data1; 
  reg [31:0] ifex_read_data2;
  reg [4:0]  ifex_rs1;
  reg [4:0]  ifex_rs2;
  reg [4:0]  ifex_rd;
  reg [3:0]  ifex_alu_control;



  reg ifex_mem_read;
  reg ifex_mem_write;
  reg ifex_mem_to_reg;
  reg ifex_is_branch;
  reg ifex_alu_src1;
  reg ifex_alu_src2;
  reg ifex_reg_write;
  reg ifex_lui;
  reg ifex_jump;
  reg ifex_jalr;
//exe_mem
  reg [31:0] exmem_result;
    reg [31:0] exmem_read_data2;
    reg [31:0] exmem_pc_plus4;
    reg [31:0] exmem_imm_out;
    reg [4:0]  exmem_rd;
    
    reg [2:0]  exmem_func3;

    reg        exmem_mem_read;
    reg        exmem_mem_write;
    reg        exmem_mem_to_reg;
    reg        exmem_reg_write;

    reg        exmem_lui;
    reg        exmem_jump;


//hazard wire
    wire StallF, FlushE;

    
//imm/pc STAGE
//PC
 wire [31:0]pc_next;
 wire [31:0] pc_plus4;
 assign pc_plus4 = pc + 32'd4;


PC p_c(
    .clk(clk),
    .pc_reset(reset),
    .pc_next(pc_next),
    .pc(pc),
    .StallF(StallF)
    );


//DECODE
 
 
wire [6:0] opcode;
wire [4:0] rd;
wire [4:0] rs1;
wire [4:0] rs2;
wire [2:0] func3;
wire [6:0] func7;

assign opcode = instruction[6:0];
assign rd     = instruction[11:7];
assign func3 = instruction[14:12];
assign rs1    = instruction[19:15];
assign rs2    = instruction[24:20];
assign func7 = instruction[31:25];



//REGESTER
    wire [31:0] wb_data;
    wire[31:0]read_data1;
    wire[31:0]read_data2;
    register REGISTER_FILE (
    .clk(clk),

    .rs1(rs1),
    .rs2(rs2),
    .rd(exmem_rd),

    .write_data(wb_data),

    .reg_write(exmem_reg_write),

    .read_d1(read_data1),
    .read_d2(read_data2)
);

//SIGN EXT
wire [31:0] imm_out;
signext sign_extended(
    .instruction(instruction),
    .imm_out(imm_out)
);


  //ex stage


reg branch_taken;

wire [31:0] a1;
wire [31:0] a2;
wire forward_a;
wire forward_b;

//forwarding
    assign a1 =
    forward_a
     ? wb_data
     : ifex_read_data1;

     assign a2 =
    forward_b
     ? wb_data
     : ifex_read_data2;



    wire [31:0]alu_in1;
    wire [31:0]alu_in2;
    assign alu_in1 = ifex_alu_src1 ? ifex_pc : a1;

    assign alu_in2 = ifex_alu_src2 ? ifex_imm_out : a2;

    wire [31:0]result;
    alu ALU(
    .a(alu_in1),
    .b(alu_in2),
    .alu_type(ifex_alu_control),
    .zero(zero),
    .result(result)
);    


wire [31:0] jalr_target;
    
always @(*) begin

    branch_taken = 1'b0;

    if (ifex_is_branch) begin

    case (ifex_func3)

        3'b000:  // BEQ
            branch_taken = (a1 == a2);

        3'b001:  // BNE
            branch_taken = (a1 != a2);

        3'b100:  // BLT (signed)
            branch_taken = ($signed(a1) < $signed(a2));

        3'b101:  // BGE (signed)
            branch_taken = ($signed(a1) >= $signed(a2));

        3'b110:  // BLTU (unsigned)
            branch_taken = ($unsigned(a1) < $unsigned(a2));

        3'b111:  // BGEU (unsigned)
            branch_taken = ($unsigned(a1) >= $unsigned(a2));

            default:
                branch_taken = 1'b0;

        endcase
    end
end

assign jalr_target = a1+ ifex_imm_out;

assign pc_next =
        ifex_jalr         ? {jalr_target[31:1], 1'b0} :
        ifex_jump         ? ifex_pc + ifex_imm_out :
        branch_taken ? ifex_pc + ifex_imm_out :
                       pc_plus4;

//MEM

//wb
// Outputs to Data Memory (Stage 3)
assign addres    = exmem_result;
assign write_data = exmem_read_data2;

// Internal Writeback to Register File (Stage 3)
wire [31:0] mem_to_reg_1;


assign mem_to_reg_1 = exmem_mem_to_reg ? read_data : exmem_result;
assign wb_data = exmem_jump ? exmem_pc_plus4 :
                 exmem_lui  ? exmem_imm_out  :
                              mem_to_reg_1;



// Add in //wb section:
assign mem_write_out = exmem_mem_write;
assign mem_read_out  = exmem_mem_read;
assign func3_out = exmem_func3;


//hazard unit 
wire uses_rs1;
wire uses_rs2;
reg uses_rs1E;
reg uses_rs2E;

assign uses_rs1 =
    (opcode == 7'b0110011) || // R-type
    (opcode == 7'b0010011) || // I-type ALU
    (opcode == 7'b0000011) || // LOAD
    (opcode == 7'b0100011) || // STORE
    (opcode == 7'b1100011) || // BRANCH
    (opcode == 7'b1100111);   // JALR

assign uses_rs2 =
    (opcode == 7'b0110011) || // R-type
    (opcode == 7'b0100011) || // STORE
    (opcode == 7'b1100011);   // BRANCH
//hazard
    hazard HU (
    .rs1(rs1),
    .rs2(rs2),

    .ifex_rs1(ifex_rs1),
    .ifex_rs2(ifex_rs2),
    .ifex_rd(ifex_rd),
    .ifex_mem_read(ifex_mem_read),

    .exmem_rd(exmem_rd),
    .exmem_reg_write(exmem_reg_write),

    .uses_rs1(uses_rs1),
    .uses_rs2(uses_rs2),
    .uses_rs1E(uses_rs1E),
    .uses_rs2E(uses_rs2E),

    .branch_taken(branch_taken),
    .ifex_jump(ifex_jump),
    .ifex_jalr(ifex_jalr),

    .forward_a(forward_a),
    .forward_b(forward_b),

    .StallF(StallF),
    .FlushE(FlushE)
);

    
//pipeline
always @(posedge clk) begin

        if (reset) begin

        


            // ---------------- IF/EX ----------------
            ifex_pc          <= 32'd0;
            ifex_pc_plus4    <= 32'd0;

            ifex_read_data1  <= 32'd0;
            ifex_read_data2  <= 32'd0;

            ifex_imm_out         <= 32'd0;

            ifex_rs1         <= 5'd0;
            ifex_rs2         <= 5'd0;
            ifex_rd          <= 5'd0;

            ifex_func3       <= 3'd0;
            ifex_func7       <= 7'd0;

            ifex_mem_read    <= 1'b0;
            ifex_mem_write   <= 1'b0;
            ifex_mem_to_reg  <= 1'b0;
            ifex_is_branch   <= 1'b0;


            ifex_alu_src1    <= 1'b0;
            ifex_alu_src2    <= 1'b0;
            ifex_alu_control <= 4'd0;

            ifex_reg_write   <= 1'b0;

            ifex_lui         <= 1'b0;
            ifex_jump        <= 1'b0;
            ifex_jalr        <= 1'b0;
            


            // ---------------- EX/MEM ----------------
            
            exmem_result <= 32'd0;

            exmem_pc_plus4   <= 32'd0;
            exmem_imm_out       <= 32'd0;
            exmem_read_data2 <= 32'd0;

            exmem_rd         <= 5'd0;

            exmem_func3      <= 3'd0;

            exmem_mem_read   <= 1'b0;
            exmem_mem_write  <= 1'b0;
            exmem_mem_to_reg <= 1'b0;
            exmem_reg_write  <= 1'b0;

            exmem_lui        <= 1'b0;
            exmem_jump       <= 1'b0;

            uses_rs1E <= 1'b0;
            uses_rs2E <= 1'b0;

        end

        else begin
         exmem_result <= result;

            exmem_pc_plus4 <= ifex_pc_plus4;

            exmem_read_data2 <= a2;

            exmem_imm_out <= ifex_imm_out;

            exmem_rd <= ifex_rd;

            exmem_func3 <= ifex_func3;

            exmem_mem_read <= ifex_mem_read;

            exmem_mem_write <= ifex_mem_write;

            exmem_mem_to_reg <= ifex_mem_to_reg;

            exmem_reg_write <= ifex_reg_write;

            exmem_lui <= ifex_lui;

            exmem_jump <= ifex_jump;

 if(FlushE) begin
        
            ifex_pc          <= 32'd0;
            ifex_pc_plus4    <= 32'd0;

            ifex_read_data1  <= 32'd0;
            ifex_read_data2  <= 32'd0;
           
            ifex_imm_out         <= 32'd0;

            ifex_rs1         <= 5'd0;
            ifex_rs2         <= 5'd0;
            ifex_rd          <= 5'd0;

            ifex_func3       <= 3'd0;
            ifex_func7       <= 7'd0;

            ifex_mem_read    <= 1'b0;
            ifex_mem_write   <= 1'b0;
            ifex_mem_to_reg  <= 1'b0;
            ifex_is_branch   <= 1'b0;

            ifex_alu_src1    <= 1'b0;
            ifex_alu_src2    <= 1'b0;
            ifex_alu_control <= 4'd0;
            ifex_reg_write   <= 1'b0;

            ifex_lui         <= 1'b0;
            ifex_jump        <= 1'b0;
            ifex_jalr        <= 1'b0;

            uses_rs1E <= 1'b0;
            uses_rs2E <= 1'b0;
        end

        else if (!StallF) begin   

            //if_ex

            ifex_pc <= pc;

            ifex_pc_plus4 <= pc_plus4;

            ifex_read_data1 <= read_data1;

            ifex_read_data2 <= read_data2;

            ifex_imm_out <= imm_out;

            ifex_rs1 <= rs1;

            ifex_rs2 <= rs2;

            ifex_rd <= rd;

            ifex_func3 <= func3;

            ifex_func7 <= func7;


            // Control signals from CU
            ifex_mem_read <= mem_read;

            ifex_mem_write <= mem_write;

            ifex_mem_to_reg <= mem_to_reg;

            ifex_is_branch <= is_branch;


            ifex_alu_src1 <= alu_src1;

            ifex_alu_src2 <= alu_src2;

            ifex_alu_control <= alu_control;

            ifex_reg_write <= reg_write;

            ifex_lui <= lui;

            ifex_jump <= jump;


            ifex_jalr <= jalr;

            uses_rs1E <= uses_rs1;
            uses_rs2E <= uses_rs2;

        


        end 

        end

    end

endmodule                