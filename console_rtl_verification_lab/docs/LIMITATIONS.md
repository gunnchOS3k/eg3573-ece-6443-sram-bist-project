# Limitations — Console RTL Verification Lab

Explicit boundaries for this educational / research prototype lab.

## RTL limitations

| Topic | Limitation |
|-------|------------|
| SRAM model | Inferred array, not vendor macro; read timing is idealized |
| BIST patterns | Subset only (blanket 0/1, checkerboard) — not full March C-/A from root coursework |
| Address space | 64-entry default depth — not representative of production framebuffer size |
| Bus fabric | Direct register pins — no AXI/APB/Wishbone adapter |
| Clock domains | Single `clk` — no CDC |
| Reset | Async assert style in TB; RTL uses synchronous deassert semantics |

## Verification limitations

| Topic | Limitation |
|-------|------------|
| UVM | Not implemented — [UVM_ROADMAP.md](UVM_ROADMAP.md) only |
| Coverage | `results/coverage_summary.md` is planned, not measured |
| Simulation log | `results/simulation_log.txt` is a labeled **expected** sample |
| Negative testing | Minimal — failure injection not in smoke TB |
| Formal | No formal property suite |

## Tooling limitations

- Scripts target optional **Icarus Verilog**; other simulators need manual file lists
- Concurrent assertions require SV-capable simulator (not plain Verilog-2001)
- No synthesis constraints, SDC, or FPGA project files in this lab

## Repository boundaries

- **Does not modify** root academic `bist_*.sv` / `tb_bist*.sv` files
- **Does not implement** display PHY, DMA, or GPU
- **Does not claim** sign-off for [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design) silicon

## Software stack limitations

- Register map is a teaching contract — [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os) may use different addresses in production prototypes
- No driver code, device tree, or mode-manager integration in this directory
- IRQ model is a single status bit — not a full interrupt controller

## Educational intent

This lab bridges ECE-6443-style SRAM BIST coursework with console product narrative. It prioritizes **clarity and runnable smoke tests** over production verification depth.

## Safe use

Suitable for:

- Classroom simulation exercises
- Portfolio demonstration of verification planning
- Starting point before UVM investment

Not suitable for:

- Tape-out sign-off
- Safety-critical memory qualification
- Replacing vendor RAM BIST IP
