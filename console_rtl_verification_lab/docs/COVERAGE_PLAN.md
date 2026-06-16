# Coverage Plan — Console RTL Verification Lab

> **Note:** `results/coverage_summary.md` is a **planning summary**, not measured coverage from a tool run.

## Goals

Define what “good enough” means for an educational smoke lab before investing in UVM or vendor coverage databases.

## Functional coverage (planned)

### gunnchos_sram_bist

| Coverpoint | Bins | Rationale |
|------------|------|-----------|
| `pattern` | zero, one, checkerboard | Each teaching pattern exercised |
| `state` | idle, write, read, next, finish | FSM traversal |
| `pass` | pass, fail | Both outcomes observable in extended tests |
| `start` | legal (idle), illegal (busy) | Protocol checking |

### gunnchos_framebuffer_regblock

| Coverpoint | Bins | Rationale |
|------------|------|-----------|
| `reg_addr` | ctrl, status, width, height, format, illegal | Map completeness |
| `fb_format` | 0, 1, 2, 3 | Mode encoding headroom |
| `fb_swap_req` | 0, 1 | Double-buffer handshake |
| `fb_swap_ack` | 0, 1 | IRQ path |

## Assertion coverage (planned)

| Module | Property | Intent |
|--------|----------|--------|
| `sram_bist_properties` | `p_start_only_when_idle` | Bus protocol |
| `sram_bist_properties` | `p_done_is_pulse` | FSM contract |
| `sram_bist_properties` | `p_diag_only_on_fail` | Debug visibility |
| `framebuffer_regblock_properties` | `p_swap_ack_to_status` | Software-visible status |
| `framebuffer_regblock_properties` | `p_unknown_read_sentinel` | Defensive reads |

Cover properties (`cover property`) in the regblock SVA file mark swap/enable visibility for future tool merge.

## Code coverage (aspirational)

When a simulator with line/branch coverage is available:

- Target **≥ 90%** line coverage on FSM `unique case` branches in `gunnchos_sram_bist.sv`
- Target **100%** register decode branches in `gunnchos_framebuffer_regblock.sv`

Smoke tests alone will not hit illegal-address reads or BIST failure paths — add directed negative tests before claiming high coverage.

## Exclusions

- Synthesis attributes and vendor RAM models
- Root-level academic `bist_*.sv` modules (separate coursework scope)
- UVM TLM ports (not present)

## Measurement workflow (future)

1. Run smoke + directed negative tests
2. Collect functional covergroups (manual tallies or simulator support)
3. Export summary into `results/coverage_summary.md` with date and tool version
4. Compare against thresholds in this document

## Cross-repo alignment

Framebuffer format and resolution bins should stay consistent with mode contracts documented in [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os). Physical display limits belong in [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design).
