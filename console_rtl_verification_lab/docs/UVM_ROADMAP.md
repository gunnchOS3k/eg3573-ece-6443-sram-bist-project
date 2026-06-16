# UVM Roadmap — Console RTL Verification Lab

**Status: roadmap only — no UVM code in this repository.**

This lab intentionally uses plain SystemVerilog testbenches and `bind`-based SVA so students can run simulations without commercial VIP or UVM licenses.

## Why UVM later

| Current gap | UVM benefit |
|-------------|-------------|
| Directed smoke only | Constrained-random register sequences |
| Manual pass/fail prints | `uvm_report_server` and structured logging |
| No reusable agents | Bus-functional models for AXI/APB-like fabrics |
| No regression Makefile | `uvm_config_db` + test registry |

## Proposed phases

### Phase 0 — Present lab (complete)

- `tb_gunnchos_sram_bist.sv`
- `tb_gunnchos_framebuffer_regblock.sv`
- `sva/*.sv` bound into DUTs

### Phase 1 — Interface extraction

- Define `gunnchos_mmio_if` with `clocking` block for register traffic
- Define `gunnchos_bist_if` for `start` / `busy` / `done` / `pass`
- Keep RTL unchanged; wrap pins in virtual interfaces

### Phase 2 — Agents and sequences

| Agent | Role |
|-------|------|
| `mmio_agent` | Drives register read/write sequences |
| `bist_agent` | Starts BIST, waits for completion |
| `irq_monitor` | Passive observe on `fb_swap_ack` / `irq_status` |

Sequences:

- `fb_mode_program_seq` — width/height/format/enable
- `bist_smoke_seq` — single `start` pulse
- `bist_stress_seq` — repeated runs after reset (future)

### Phase 3 — Scoreboard and predictor

- Reference model: shadow register file for framebuffer
- Compare DUT `reg_rdata` and exported `fb_*` signals
- On BIST failure, compare `diag_*` against software log format used by [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os) boot diagnostics

### Phase 4 — Environment and tests

```
gunnchos_console_mem_env
├── mmio_agent
├── bist_agent
├── irq_monitor
├── reg_predictor
├── bist_scoreboard
└── coverage subscriber (functional + assertion)
```

Tests:

- `console_mem_smoke_test` — parity with current TBs
- `console_mem_reg_random_test` — constrained-random MMIO
- `console_mem_bist_negative_test` — inject RAM fault via plusarg hook

### Phase 5 — Regression integration

- Add `scripts/run_uvm_regression.sh` (not created yet)
- Publish merged coverage into `results/coverage_summary.md`
- Gate merges on smoke + assertion clean runs

## Dependencies (when implemented)

- SystemVerilog simulator with UVM 1.2+ (or IEEE 1800.2 UVM)
- Optional: Verilator with UVM support (project-specific)
- Still **no** vendor SRAM macro models — keep inferred arrays for teaching

## Non-goals

- Replacing academic root `bist_*.sv` coursework
- Emulating full SoC fabric or DMA engines
- Production sign-off for [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design) silicon

## Entry criteria for Phase 1

- Smoke TBs stable on at least one simulator
- `tests/test_required_files.py` green in CI
- Coverage plan bins reviewed against [COVERAGE_PLAN.md](COVERAGE_PLAN.md)
