// gunnchos_sram_bist.sv
// Educational, parameterized SRAM BIST wrapper for console memory bring-up labs.
// Vendor-neutral SystemVerilog — no synthesis or simulation library dependencies.
//
// Algorithm (smoke scope): blanket-0, blanket-1, then checkerboard write/read.
// This is a teaching model aligned with the academic bist_* modules at repo root.

module gunnchos_sram_bist #(
    parameter int ADDR_WIDTH = 6,
    parameter int DATA_WIDTH = 8,
    parameter int DEPTH      = 64
) (
    input  logic                  clk,
    input  logic                  rst_n,
    input  logic                  start,
    output logic                  busy,
    output logic                  done,
    output logic                  pass,
    output logic [ADDR_WIDTH-1:0] diag_addr,
    output logic [DATA_WIDTH-1:0] diag_expected,
    output logic [DATA_WIDTH-1:0] diag_readback
);

    localparam int ADDR_MAX = DEPTH - 1;

    typedef enum logic [2:0] {
        ST_IDLE   = 3'd0,
        ST_WRITE  = 3'd1,
        ST_READ   = 3'd2,
        ST_NEXT   = 3'd3,
        ST_FINISH = 3'd4
    } state_e;

    typedef enum logic [1:0] {
        PAT_ZERO         = 2'd0,
        PAT_ONE          = 2'd1,
        PAT_CHECKERBOARD = 2'd2
    } pattern_e;

    state_e   state;
    pattern_e pattern;
    logic [ADDR_WIDTH-1:0] addr;
    logic                  we;
    logic [DATA_WIDTH-1:0] wdata;
    logic [DATA_WIDTH-1:0] rdata;
    logic                  fail_latched;

    // Inferred SRAM array — same teaching style as bist_sram.sv at repo root.
    logic [DATA_WIDTH-1:0] mem [DEPTH];
    logic [ADDR_WIDTH-1:0] read_addr_q;

    function automatic logic [DATA_WIDTH-1:0] pattern_value(
        input pattern_e pat,
        input logic [ADDR_WIDTH-1:0] index
    );
        logic [DATA_WIDTH-1:0] value;
        begin
            unique case (pat)
                PAT_ZERO:         value = '0;
                PAT_ONE:          value = {DATA_WIDTH{1'b1}};
                PAT_CHECKERBOARD: value = index[0] ? {DATA_WIDTH{1'b1}} : '0;
                default:          value = 'x;
            endcase
            pattern_value = value;
        end
    endfunction

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state          <= ST_IDLE;
            pattern        <= PAT_ZERO;
            addr           <= '0;
            we             <= 1'b0;
            wdata          <= '0;
            read_addr_q    <= '0;
            busy           <= 1'b0;
            done           <= 1'b0;
            pass           <= 1'b1;
            fail_latched   <= 1'b0;
            diag_addr      <= '0;
            diag_expected  <= '0;
            diag_readback  <= '0;
        end else begin
            done <= 1'b0;

            unique case (state)
                ST_IDLE: begin
                    busy <= 1'b0;
                    if (start) begin
                        busy         <= 1'b1;
                        pattern      <= PAT_ZERO;
                        addr         <= '0;
                        we           <= 1'b1;
                        wdata        <= pattern_value(PAT_ZERO, '0);
                        fail_latched <= 1'b0;
                        pass         <= 1'b1;
                        state        <= ST_WRITE;
                    end
                end

                ST_WRITE: begin
                    mem[addr] <= wdata;
                    if (addr == ADDR_MAX[ADDR_WIDTH-1:0]) begin
                        addr  <= '0;
                        we    <= 1'b0;
                        state <= ST_READ;
                    end else begin
                        addr  <= addr + 1'b1;
                        wdata <= pattern_value(pattern, addr + 1'b1);
                    end
                end

                ST_READ: begin
                    read_addr_q <= addr;
                    if (rdata !== pattern_value(pattern, addr)) begin
                        fail_latched  <= 1'b1;
                        pass          <= 1'b0;
                        diag_addr     <= addr;
                        diag_expected <= pattern_value(pattern, addr);
                        diag_readback  <= rdata;
                    end

                    if (addr == ADDR_MAX[ADDR_WIDTH-1:0]) begin
                        state <= ST_NEXT;
                    end else begin
                        addr <= addr + 1'b1;
                    end
                end

                ST_NEXT: begin
                    if (pattern == PAT_CHECKERBOARD) begin
                        state <= ST_FINISH;
                    end else begin
                        pattern <= pattern_e'(pattern + 1'b1);
                        addr    <= '0;
                        we      <= 1'b1;
                        wdata   <= pattern_value(pattern_e'(pattern + 1'b1), '0);
                        state   <= ST_WRITE;
                    end
                end

                ST_FINISH: begin
                    busy <= 1'b0;
                    done <= 1'b1;
                    pass <= !fail_latched;
                    state <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end

    assign rdata = mem[read_addr_q];

endmodule
