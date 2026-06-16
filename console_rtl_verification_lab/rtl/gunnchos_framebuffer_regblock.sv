// gunnchos_framebuffer_regblock.sv
// Minimal memory-mapped register block for console framebuffer bring-up labs.
// Maps a small control surface that software on gunnchos-device-os could drive.

module gunnchos_framebuffer_regblock #(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 8
) (
    input  logic                  clk,
    input  logic                  rst_n,
    input  logic                  reg_sel,
    input  logic                  reg_write,
    input  logic [ADDR_WIDTH-1:0] reg_addr,
    input  logic [DATA_WIDTH-1:0] reg_wdata,
    output logic [DATA_WIDTH-1:0] reg_rdata,
    output logic                  fb_enable,
    output logic [15:0]           fb_width,
    output logic [15:0]           fb_height,
    output logic [1:0]            fb_format,
    output logic                  fb_swap_req,
    input  logic                  fb_swap_ack,
    output logic                  irq_status
);

    localparam logic [ADDR_WIDTH-1:0] REG_CTRL   = 8'h00;
    localparam logic [ADDR_WIDTH-1:0] REG_STATUS = 8'h04;
    localparam logic [ADDR_WIDTH-1:0] REG_WIDTH  = 8'h08;
    localparam logic [ADDR_WIDTH-1:0] REG_HEIGHT = 8'h0C;
    localparam logic [ADDR_WIDTH-1:0] REG_FORMAT = 8'h10;

    logic [DATA_WIDTH-1:0] ctrl_reg;
    logic [DATA_WIDTH-1:0] status_reg;
    logic [DATA_WIDTH-1:0] width_reg;
    logic [DATA_WIDTH-1:0] height_reg;
    logic [DATA_WIDTH-1:0] format_reg;

    assign fb_enable   = ctrl_reg[0];
    assign fb_swap_req = ctrl_reg[1];
    assign fb_width    = width_reg[15:0];
    assign fb_height   = height_reg[15:0];
    assign fb_format   = format_reg[1:0];
    assign irq_status  = status_reg[0];

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            ctrl_reg   <= '0;
            width_reg  <= 32'd320;
            height_reg <= 32'd240;
            format_reg <= 32'd0;
            status_reg <= '0;
        end else begin
            status_reg[0] <= fb_swap_ack;

            if (reg_sel && reg_write) begin
                unique case (reg_addr)
                    REG_CTRL:   ctrl_reg   <= reg_wdata;
                    REG_WIDTH:  width_reg  <= reg_wdata;
                    REG_HEIGHT: height_reg <= reg_wdata;
                    REG_FORMAT: format_reg <= reg_wdata;
                    REG_STATUS: status_reg <= reg_wdata;
                    default:    ;
                endcase
            end
        end
    end

    always_comb begin
        reg_rdata = '0;
        if (reg_sel && !reg_write) begin
            unique case (reg_addr)
                REG_CTRL:   reg_rdata = ctrl_reg;
                REG_STATUS: reg_rdata = status_reg;
                REG_WIDTH:  reg_rdata = width_reg;
                REG_HEIGHT: reg_rdata = height_reg;
                REG_FORMAT: reg_rdata = format_reg;
                default:    reg_rdata = 32'hDEAD_BEEF;
            endcase
        end
    end

endmodule
