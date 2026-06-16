// tb_gunnchos_framebuffer_regblock.sv
// Smoke testbench for gunnchos_framebuffer_regblock.

`timescale 1ns/1ps

module tb_gunnchos_framebuffer_regblock;

    logic clk;
    logic rst_n;
    logic reg_sel;
    logic reg_write;
    logic [7:0] reg_addr;
    logic [31:0] reg_wdata;
    logic [31:0] reg_rdata;
    logic fb_enable;
    logic [15:0] fb_width;
    logic [15:0] fb_height;
    logic [1:0] fb_format;
    logic fb_swap_req;
    logic fb_swap_ack;
    logic irq_status;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n = 1'b0;
        reg_sel = 1'b0;
        reg_write = 1'b0;
        reg_addr = '0;
        reg_wdata = '0;
        fb_swap_ack = 1'b0;
        repeat (3) @(posedge clk);
        rst_n = 1'b1;
    end

    gunnchos_framebuffer_regblock dut (
        .clk(clk),
        .rst_n(rst_n),
        .reg_sel(reg_sel),
        .reg_write(reg_write),
        .reg_addr(reg_addr),
        .reg_wdata(reg_wdata),
        .reg_rdata(reg_rdata),
        .fb_enable(fb_enable),
        .fb_width(fb_width),
        .fb_height(fb_height),
        .fb_format(fb_format),
        .fb_swap_req(fb_swap_req),
        .fb_swap_ack(fb_swap_ack),
        .irq_status(irq_status)
    );

    bind dut framebuffer_regblock_properties props_inst (.*);

    task automatic reg_write_task(input logic [7:0] addr, input logic [31:0] data);
        begin
            @(posedge clk);
            reg_sel = 1'b1;
            reg_write = 1'b1;
            reg_addr = addr;
            reg_wdata = data;
            @(posedge clk);
            reg_sel = 1'b0;
            reg_write = 1'b0;
        end
    endtask

    task automatic reg_read_task(input logic [7:0] addr, output logic [31:0] data);
        begin
            @(posedge clk);
            reg_sel = 1'b1;
            reg_write = 1'b0;
            reg_addr = addr;
            @(posedge clk);
            data = reg_rdata;
            reg_sel = 1'b0;
        end
    endtask

    initial begin
        logic [31:0] readback;

        @(posedge rst_n);
        repeat (2) @(posedge clk);

        $display("[TB_FB_REG] Reset defaults width=%0d height=%0d", fb_width, fb_height);

        reg_write_task(8'h08, 32'd640);
        reg_write_task(8'h0C, 32'd480);
        reg_write_task(8'h10, 32'd2);
        reg_write_task(8'h00, 32'h0000_0003);

        reg_read_task(8'h08, readback);
        if (readback == 32'd640 && fb_width == 16'd640) begin
            $display("[TB_FB_REG] PASS — width programmed and observable");
        end else begin
            $display("[TB_FB_REG] FAIL — width mismatch readback=%0d fb_width=%0d", readback, fb_width);
        end

        fb_swap_ack = 1'b1;
        @(posedge clk);
        if (irq_status) begin
            $display("[TB_FB_REG] PASS — swap ack reflected in status");
        end else begin
            $display("[TB_FB_REG] FAIL — irq_status not set after swap ack");
        end

        $finish;
    end

endmodule
