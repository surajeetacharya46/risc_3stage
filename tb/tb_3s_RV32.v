`timescale 1ns/1ps

module tb_3s_RV32;
    reg clk = 0;
    reg reset = 1;
    integer fd;
    integer cycle;

    risctop dut (
        .clk(clk),
        .reset(reset)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("rv32.vcd");
        $dumpvars(0, tb_3s_RV32);

        fd = $fopen("rtl_trace.txt", "w");
        #20 reset = 0;

        for (cycle = 0; cycle < 5000; cycle = cycle + 1) begin
            @(posedge clk);

            // Catch X in PC immediately
            if (^dut.pc === 1'bx) begin
    $display("FAIL: PC became X at cycle %0d", cycle);
    $display("  ifex_pc=%h | a1=%h a2=%h | br_taken=%b jump=%b jalr=%b | imm=%h",
             dut.core.dt.ifex_pc,
             dut.core.dt.a1,
             dut.core.dt.a2,
             dut.core.dt.branch_taken,
             dut.core.dt.ifex_jump,
             dut.core.dt.ifex_jalr,
             dut.core.dt.ifex_imm_out);
    $fclose(fd);
    $finish;
end

        @(negedge clk);
if (^dut.core.dt.pc_next === 1'bx) begin
    $display("CAUGHT IN CYCLE %0d BEFORE POSEDGE:", cycle);
    $display("  ifex_pc=%h | a1=%h a2=%h | br_taken=%b jump=%b jalr=%b | imm=%h",
             dut.core.dt.ifex_pc,
             dut.core.dt.a1,
             dut.core.dt.a2,
             dut.core.dt.branch_taken,
             dut.core.dt.ifex_jump,
             dut.core.dt.ifex_jalr,
             dut.core.dt.ifex_imm_out);
end

            // Log register commit
            if (dut.core.dt.exmem_reg_write && (dut.core.dt.exmem_rd != 5'd0)) begin
                $fwrite(fd, "REG x%0d = %08x\n",
                        dut.core.dt.exmem_rd,
                        dut.core.dt.wb_data);

                // Stop cleanly on the final x31 = 99 marker
                if (dut.core.dt.exmem_rd == 5'd31 && dut.core.dt.wb_data == 32'd99) begin
                    $display("SIM DONE in %0d cycles -> rtl_trace.txt written.", cycle);
                    $fclose(fd);
                    $finish;
                end
            end

            // Log memory write commit
            if (dut.mem_write_out) begin
                $fwrite(fd, "MEM %08x = %08x\n",
                        dut.addres,
                        dut.write_data);
            end
        end

        $display("FAIL: Watchdog timeout after 5000 cycles (PC=%h)", dut.pc);
        $fclose(fd);
        $finish;
    end
endmodule