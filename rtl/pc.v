module PC(
    input  wire        clk,
    input  wire        pc_reset,
    input  wire [31:0] pc_next,
    input wire StallF,
    output reg  [31:0] pc
);

always @(posedge clk ) begin

     if (pc_reset)
        pc <= 32'd0;

    else if (!StallF)
        pc <= pc_next;


end

endmodule