# Coverage Summary (PLAN ONLY — NOT MEASURED)

> **Label:** `coverage_plan_summary`  
> **Status:** Planning artifact — no simulator coverage database was merged into this file.  
> **See also:** [docs/COVERAGE_PLAN.md](../docs/COVERAGE_PLAN.md)

## Functional coverage (planned bins)

| Block | Covergroup | Planned bin hit (smoke) | Planned bin hit (full plan) |
|-------|------------|-------------------------|-----------------------------|
| gunnchos_sram_bist | `pattern` | zero, one, checkerboard | + illegal restart |
| gunnchos_sram_bist | `state` | write, read, finish | + all FSM states |
| gunnchos_framebuffer_regblock | `reg_addr` | ctrl, width, height, format | + illegal addr |
| gunnchos_framebuffer_regblock | `fb_swap_req` | 1 | 0 and 1 |

## Assertion coverage (planned)

| Assertion file | Properties | Smoke exercised |
|----------------|------------|-----------------|
| `sram_bist_properties.sv` | 4 asserts | start idle, done pulse |
| `framebuffer_regblock_properties.sv` | 2 asserts, 2 covers | swap ack, reset width |

## Code coverage (targets — not measured)

| File | Line target | Branch target | Smoke alone |
|------|-------------|---------------|-------------|
| `gunnchos_sram_bist.sv` | 90% | 85% | ~70% estimated |
| `gunnchos_framebuffer_regblock.sv` | 100% decode | 100% | ~80% estimated |

## Next measurement steps

1. Run `./scripts/run_sim_smoke.sh` with `iverilog` installed
2. Add directed negative tests (BIST fault injection, illegal MMIO)
3. Export tool report and replace this file with dated measured summary

## External alignment

Coverage bins for resolution and format should be reviewed against:

- [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os)
- [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design)
