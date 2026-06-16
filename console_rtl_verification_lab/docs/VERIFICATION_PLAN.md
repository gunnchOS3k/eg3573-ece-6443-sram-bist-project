# Verification Plan — Console RTL Verification Lab

## Scope

Verify two teaching blocks under `console_rtl_verification_lab/`:

1. **gunnchos_sram_bist** — parameterized embedded-SRAM BIST FSM
2. **gunnchos_framebuffer_regblock** — memory-mapped framebuffer control registers

Out of scope for this lab: UVM environments, gate-level timing, FPGA vendor IP, and production sign-off.

## Objectives

| ID | Objective | Method |
|----|-----------|--------|
| V1 | BIST completes all three smoke patterns without mismatch | Directed smoke TB + `pass` check |
| V2 | BIST FSM respects idle/busy protocol | SVA `sram_bist_properties.sv` |
| V3 | Register block programs width/height/enable | Directed MMIO tasks in TB |
| V4 | Swap-ack handshake visible in status | SVA + TB stimulus |
| V5 | Lab file completeness for CI/education | `tests/test_required_files.py` |

## Test layers

### Layer 0 — Structural

- `scripts/check_required_files.py` confirms directory contract
- No vendor EDA dependencies required

### Layer 1 — Smoke simulation

- `tb/tb_gunnchos_sram_bist.sv` — one full BIST run
- `tb/tb_gunnchos_framebuffer_regblock.sv` — program + readback + swap ack

### Layer 2 — Assertions

- Bind `sva/sram_bist_properties.sv` into BIST DUT
- Bind `sva/framebuffer_regblock_properties.sv` into regblock DUT

### Layer 3 — Future (not implemented)

- Constrained-random register traffic
- UVM scoreboard comparing BIST diag bus to software logs
- See [UVM_ROADMAP.md](UVM_ROADMAP.md)

## Pass / fail criteria

**Pass (smoke):**

- Both testbenches call `$finish` without assertion failures
- BIST `pass` is high at `done`
- Framebuffer width readback matches programmed value

**Fail:**

- Any `$error` from SVA bind instances
- BIST `pass` low at completion
- Missing required lab files

## Traceability

| Console need | RTL block | Verification artifact |
|--------------|-----------|------------------------|
| Memory health at boot | `gunnchos_sram_bist` | `tb_gunnchos_sram_bist.sv` |
| Display mode setup | `gunnchos_framebuffer_regblock` | `tb_gunnchos_framebuffer_regblock.sv` |
| Software contract | Register map in RTL comments | [CONSOLE_HARDWARE_ALIGNMENT.md](CONSOLE_HARDWARE_ALIGNMENT.md) |

## Tooling assumptions

- IEEE 1800-2012 subset: `logic`, `always_ff`, `always_comb`, `bind`, concurrent assertions
- Optional open-source driver: Icarus Verilog (`iverilog` + `vvp`)
- No Synopsys/Cadence/Mentor libraries

## Related repositories

- [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design) — physical console constraints
- [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os) — software modes that would own MMIO programming

## Deliverables

| Artifact | Location |
|----------|----------|
| Smoke simulation log (sample) | `results/simulation_log.txt` |
| Coverage plan summary | `results/coverage_summary.md`, [COVERAGE_PLAN.md](COVERAGE_PLAN.md) |
| Limitations | [LIMITATIONS.md](LIMITATIONS.md) |
