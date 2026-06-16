# Console RTL Verification Lab

Educational SystemVerilog lab that extends the academic SRAM BIST coursework at the repository root with console-oriented memory bring-up models. This directory is **additive** — root-level `bist_*.sv` and `tb_bist*.sv` files are unchanged.

## Purpose

- Practice parameterized SRAM BIST in a vendor-neutral style
- Model a minimal framebuffer register block that software on [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os) could program
- Document how verification plans align with [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design) prototype constraints

**UVM is not implemented here.** See [docs/UVM_ROADMAP.md](docs/UVM_ROADMAP.md) for a future migration path.

## Layout

```
console_rtl_verification_lab/
├── README.md
├── rtl/
│   ├── gunnchos_sram_bist.sv
│   └── gunnchos_framebuffer_regblock.sv
├── tb/
│   ├── tb_gunnchos_sram_bist.sv
│   └── tb_gunnchos_framebuffer_regblock.sv
├── sva/
│   ├── sram_bist_properties.sv
│   └── framebuffer_regblock_properties.sv
├── docs/
│   ├── VERIFICATION_PLAN.md
│   ├── COVERAGE_PLAN.md
│   ├── UVM_ROADMAP.md
│   ├── MEMORY_SYSTEM_ARCHITECTURE.md
│   ├── CONSOLE_HARDWARE_ALIGNMENT.md
│   └── LIMITATIONS.md
├── scripts/
│   ├── run_sim_smoke.sh
│   └── check_required_files.py
├── results/
│   ├── simulation_log.txt      # labeled sample expected log
│   └── coverage_summary.md     # plan summary, not measured
└── tests/
    └── test_required_files.py
```

## Quick start

```bash
cd console_rtl_verification_lab
python3 scripts/check_required_files.py
./scripts/run_sim_smoke.sh   # requires iverilog (optional)
```

If `iverilog` is not installed, use any SystemVerilog-capable simulator with the file lists printed by `run_sim_smoke.sh`.

## Relationship to coursework

| Root (academic) | Lab (console extension) |
|-----------------|-------------------------|
| `bist_sram.sv` | `rtl/gunnchos_sram_bist.sv` — parameterized FSM + embedded array |
| `bist_controller.sv` | Simplified pattern set for smoke runs |
| — | `rtl/gunnchos_framebuffer_regblock.sv` — MMIO control surface |

## External references

- Hardware prototype: [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design)
- Device OS / modes: [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os)

## Status

Research / education prototype — not tape-out or production verification collateral.
