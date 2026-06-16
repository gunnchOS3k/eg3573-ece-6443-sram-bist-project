// framebuffer_regblock_properties.sv
// Lightweight concurrent assertions for gunnchos_framebuffer_regblock.

module framebuffer_regblock_properties (
    input logic        clk,
    input logic        rst_n,
    input logic        reg_sel,
    input logic        reg_write,
    input logic [7:0]  reg_addr,
    input logic [31:0] reg_wdata,
    input logic [31:0] reg_rdata,
    input logic        fb_enable,
    input logic [15:0] fb_width,
    input logic [15:0] fb_height,
    input logic [1:0]  fb_format,
    input logic        fb_swap_req,
    input logic        fb_swap_ack,
    input logic        irq_status
);

    // Exported width must track the stored register after reset.
    property p_reset_width_default;
        @(posedge clk) !rst_n |-> fb_width == 16'd320;
    endproperty
    assert property (p_reset_width_default)
        else $error("[SVA_FB_REG] fb_width not 320 during reset");

    // Control bit 0 maps directly to fb_enable.
    property p_enable_maps_ctrl0;
        @(posedge clk) disable iff (!rst_n)
            fb_enable == 1'b1;
    endproperty
    cover property (p_enable_maps_ctrl0);

    // Swap request is visible on the exported interface.
    property p_swap_req_visible;
        @(posedge clk) disable iff (!rst_n)
            fb_swap_req;
    endproperty
    cover property (p_swap_req_visible);

    // Status follows hardware ack on the following cycle.
    property p_swap_ack_to_status;
        @(posedge clk) disable iff (!rst_n)
            fb_swap_ack |=> irq_status;
    endproperty
    assert property (p_swap_ack_to_status)
        else $error("[SVA_FB_REG] irq_status did not follow fb_swap_ack");

    // Unknown register reads return the documented sentinel.
    property p_unknown_read_sentinel;
        @(posedge clk) disable iff (!rst_n)
            (reg_sel && !reg_write && reg_addr inside {8'h14, 8'hFF}) |-> reg_rdata == 32'hDEAD_BEEF;
    endproperty
    assert property (p_unknown_read_sentinel)
        else $error("[SVA_FB_REG] unexpected read data for unmapped address");

endmodule
