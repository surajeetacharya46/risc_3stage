module risctop(
    input clk,
    input reset
);

     wire [31:0]instruction;
     wire [31:0]read_data;
     wire [31:0]pc;
     wire [31:0]write_data;
     wire [31:0]addres;
     wire mem_write_out;
     wire mem_read_out;
     wire [2:0] func3_out;

    RISCVCORE core(
        .clk(clk),
        .reset(reset),
        .instruction(instruction),
        .read_data(read_data),
        .pc(pc),
        .write_data(write_data),
        .addres(addres),
        .mem_write_out(mem_write_out),
        .mem_read_out(mem_read_out),
        .func3_out(func3_out)
    );

  dm DM(
        .clk(clk),
        .mem_write(mem_write_out),
        .mem_read(mem_read_out),
        .addres(addres),
        .write_data(write_data),
        .read_data(read_data),
        .func3(func3_out)
    );

  imm_mem IM(
        .addres(pc),
        .instruction(instruction)
    );

endmodule
