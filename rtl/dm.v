module dm(
    input  wire        clk,
    input  wire        mem_write,
    input  wire        mem_read,
    input  wire [31:0] addres,
    input  wire [2:0]  func3,
    input  wire [31:0] write_data,
    output reg  [31:0] read_data
);
    reg [7:0] mem [0:255];
    wire [7:0] addr = addres[7:0];

    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 8'd0;
    end

    always @(*) begin
        read_data = 32'd0;
        if (mem_read) begin
            case (func3)
                3'b000: read_data = {{24{mem[addr][7]}}, mem[addr]};                           // LB
                3'b001: read_data = {{16{mem[addr + 1][7]}}, mem[addr + 1], mem[addr]};        // LH
                3'b010: read_data = {mem[addr + 3], mem[addr + 2], mem[addr + 1], mem[addr]};  // LW (little-endian)
                3'b100: read_data = {24'd0, mem[addr]};                                        // LBU
                3'b101: read_data = {16'd0, mem[addr + 1], mem[addr]};                         // LHU
                default: read_data = 32'd0;
            endcase
        end
    end

    always @(posedge clk) begin
        if (mem_write) begin
            case (func3)
                3'b000: begin                                                                  // SB
                    mem[addr]     <= write_data[7:0];
                end
                3'b001: begin                                                                  // SH
                    mem[addr]     <= write_data[7:0];
                    mem[addr + 1] <= write_data[15:8];
                end
                3'b010: begin                                                                  // SW
                    mem[addr]     <= write_data[7:0];
                    mem[addr + 1] <= write_data[15:8];
                    mem[addr + 2] <= write_data[23:16];
                    mem[addr + 3] <= write_data[31:24];
                end
                default: ;
            endcase
        end
    end
endmodule