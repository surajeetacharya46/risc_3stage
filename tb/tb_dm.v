module tb_dm;

reg clk;
reg [31:0] addres;
reg [31:0] write_data;
reg mem_write;
reg mem_read;
reg [2:0] func3;

wire [31:0] read_data;

dm dut (
    .clk(clk),
    .addres(addres),
    .write_data(write_data),
    .mem_write(mem_write),
    .mem_read(mem_read),
    .read_data(read_data),
    .func3(func3)
);

always #5 clk = ~clk;

initial begin

    $dumpfile("tb_dm.vcd");
    $dumpvars(0,tb_dm);

    clk = 0;
    addres = 0;
    write_data = 0;
    mem_write = 0;
    mem_read = 0;
    func3 = 0;

    // SW
    #10;
    addres = 32'd0;
    write_data = 32'h12345678;
    func3 = 3'b010;
    mem_write = 1;
    #10;
    mem_write = 0;

    // LW
    #10;
    addres = 32'd0;
    func3 = 3'b010;
    mem_read = 1;
    #10;
    mem_read = 0;

    // SB
    #10;
    addres = 32'd4;
    write_data = 32'h000000AB;
    func3 = 3'b000;
    mem_write = 1;
    #10;
    mem_write = 0;

    // LB
    #10;
    addres = 32'd4;
    func3 = 3'b000;
    mem_read = 1;
    #10;
    mem_read = 0;

    // LBU
    #10;
    addres = 32'd4;
    func3 = 3'b100;
    mem_read = 1;
    #10;
    mem_read = 0;

    // SH
    #10;
    addres = 32'd8;
    write_data = 32'h0000ABCD;
    func3 = 3'b001;
    mem_write = 1;
    #10;
    mem_write = 0;

    // LH
    #10;
    addres = 32'd8;
    func3 = 3'b001;
    mem_read = 1;
    #10;
    mem_read = 0;

    // LHU
    #10;
    addres = 32'd8;
    func3 = 3'b101;
    mem_read = 1;
    #10;
    mem_read = 0;

    $finish;
end

initial begin
    $monitor("T=%0t | addr=%h | write=%h | read=%h | memW=%b | memR=%b | func3=%b",
             $time, addres, write_data, read_data,
             mem_write, mem_read, func3);
end

endmodule