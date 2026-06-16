// sram_bist_properties.sv
// Lightweight concurrent assertions for gunnchos_sram_bist smoke runs.

module sram_bist_properties #(
    parameter int ADDR_WIDTH = 6,
    parameter int DATA_WIDTH = 8,
    parameter int DEPTH      = 64
) (
    input logic                  clk,
    input logic                  rst_n,
    input logic                  start,
    input logic                  busy,
    input logic                  done,
    input logic                  pass,
    input logic [ADDR_WIDTH-1:0] diag_addr,
    input logic [DATA_WIDTH-1:0] diag_expected,
    input logic [DATA_WIDTH-1:0] diag_readback
);

    // Start should only be accepted when idle.
    property p_start_only_when_idle;
        @(posedge clk) disable iff (!rst_n)
            start |-> !busy;
    endproperty
    assert property (p_start_only_when_idle)
        else $error("[SVA_SRAM_BIST] start asserted while busy");

    // done is a one-cycle pulse in this teaching FSM.
    property p_done_is_pulse;
        @(posedge clk) disable iff (!rst_n)
            done |=> !done;
    endproperty
    assert property (p_done_is_pulse)
        else $error("[SVA_SRAM_BIST] done stayed high for more than one cycle");

    // pass must be stable when done is asserted.
    property p_pass_stable_at_done;
        @(posedge clk) disable iff (!rst_n)
            done |-> pass inside {1'b0, 1'b1};
    endproperty
    assert property (p_pass_stable_at_done)
        else $error("[SVA_SRAM_BIST] pass undefined when done asserted");

    // Diagnostic outputs are only meaningful after a failure.
    property p_diag_only_on_fail;
        @(posedge clk) disable iff (!rst_n)
            (diag_readback !== diag_expected) |-> !pass;
    endproperty
    assert property (p_diag_only_on_fail)
        else $error("[SVA_SRAM_BIST] pass high while diag mismatch present");

endmodule
