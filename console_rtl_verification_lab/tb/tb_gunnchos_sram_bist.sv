// tb_gunnchos_sram_bist.sv
// Smoke testbench for gunnchos_sram_bist — no UVM, no vendor libraries.

`timescale 1ns/1ps

module tb_gunnchos_sram_bist;

    localparam int ADDR_WIDTH = 6;
    localparam int DATA_WIDTH = 8;
    localparam int DEPTH      = 64;

    logic clk;
    logic rst_n;
    logic start;
    logic busy;
    logic done;
    logic pass;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n = 1'b0;
        start = 1'b0;
        repeat (3) @(posedge clk);
        rst_n = 1'b1;
    end

    gunnchos_sram_bist #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .busy(busy),
        .done(done),
        .pass(pass),
        .diag_addr(),
        .diag_expected(),
        .diag_readback()
    );

    bind dut sram_bist_properties #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) props_inst (.*);

    initial begin
        @(posedge rst_n);
        repeat (2) @(posedge clk);

        $display("[TB_SRAM_BIST] Starting smoke BIST run");
        start = 1'b1;
        @(posedge clk);
        start = 1'b0;

        wait (done);
        @(posedge clk);

        if (pass) begin
            $display("[TB_SRAM_BIST] PASS — all blanket/checkerboard patterns succeeded");
        end else begin
            $display("[TB_SRAM_BIST] FAIL — mismatch latched, see diag_* outputs");
        end

        $finish;
    end

endmodule
