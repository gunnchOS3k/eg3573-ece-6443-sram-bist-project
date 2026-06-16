# Console Hardware Alignment — Console RTL Verification Lab

How lab RTL maps to the gunnchos console hardware/software stack.

## Repository links

| Layer | Repository | Relevance to this lab |
|-------|------------|----------------------|
| Industrial design / BOM | [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design) | Display size, power, prototype limits |
| Device OS / modes | [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os) | MMIO programming model, boot diagnostics |

## Register map (lab)

| Offset | Name | Access | Field usage | Software owner |
|--------|------|--------|-------------|----------------|
| `0x00` | CTRL | RW | `[0]` enable, `[1]` swap req | Framebuffer driver |
| `0x04` | STATUS | RO/W1C-style lab behavior | `[0]` swap complete / irq | ISR or polled boot |
| `0x08` | WIDTH | RW | pixels horizontal | Mode manager |
| `0x0C` | HEIGHT | RW | pixels vertical | Mode manager |
| `0x10` | FORMAT | RW | `[1:0]` pixel format enum | Graphics stack |

Unmapped addresses read `0xDEAD_BEEF` — intentional sentinel for bring-up debug.

## BIST alignment

| Signal | Hardware intent | Software intent |
|--------|-----------------|-----------------|
| `start` | Test button, JTAG hook, or boot ROM pulse | Diagnostic CLI command |
| `busy` | LED or status register bit | Block mode transitions |
| `done` | Single-cycle completion strobe | Wake waiting thread |
| `pass` | Green/red boot indicator | Log entry for field kit |
| `diag_*` | Scope / UART dump on failure | Bug report attachment |

Academic coursework at repo root (`bist_controller.sv`, etc.) uses a richer march pattern set. The lab block uses a **subset** for faster smoke runs while preserving the teaching narrative.

## Mode integration (conceptual)

Per [gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os) architecture:

1. **School / Developer** — BIST may run verbosely; framebuffer defaults conservative (320×240)
2. **Play** — Higher resolutions subject to [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design) thermal/display limits
3. **Research Measurement** — Diagnostic bus exported for logging

This lab does not implement mode policy — it only provides RTL hooks.

## Physical prototype constraints

From the hardware industrial design prototype stage:

- Phone-first form factor — small default framebuffer
- Research prototype, not shipping product — register map may change
- Accessibility and low-cost goals favor simple MMIO over complex DMA for teaching

## Verification implications

| Alignment check | Lab artifact |
|-----------------|--------------|
| Reset defaults match safe mode | `tb_gunnchos_framebuffer_regblock.sv` |
| BIST does not accept re-start while busy | `sram_bist_properties.sv` |
| Swap ack visible to software | `framebuffer_regblock_properties.sv` |

## Future hardware revisions

When PCB display or SRAM instances change:

1. Update parameters in RTL (not root coursework files)
2. Revise bins in [COVERAGE_PLAN.md](COVERAGE_PLAN.md)
3. Cross-check [gunnchos-hardware-industrial-design/docs/PROTOTYPE_STAGE_LIMITATIONS.md](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design/blob/main/docs/PROTOTYPE_STAGE_LIMITATIONS.md)
