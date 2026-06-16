# Memory System Architecture — Console RTL Verification Lab

Conceptual memory stack for the gunnchos phone-first field console pathway. This document describes how the lab RTL blocks fit into a larger system without implementing that system.

## Layered view

```
┌─────────────────────────────────────────────────────────┐
│  Console apps (Arcade, Scaly Wings, EdgeGesture)        │
│  gunnchos-device-os modes                               │
├─────────────────────────────────────────────────────────┤
│  Framebuffer driver  │  Boot / diagnostics             │
│  (MMIO programming)  │  (SRAM BIST trigger)            │
├─────────────────────────────────────────────────────────┤
│  gunnchos_framebuffer_regblock  │  gunnchos_sram_bist │
├─────────────────────────────────────────────────────────┤
│  Inferred SRAM array (lab)  │  Future: vendor SRAM macro│
├─────────────────────────────────────────────────────────┤
│  gunnchos-hardware-industrial-design (prototype PCB)    │
└─────────────────────────────────────────────────────────┘
```

## Blocks in this lab

### gunnchos_sram_bist

- **Role:** Pre-boot or maintenance memory test wrapper
- **Interface:** `start`, `busy`, `done`, `pass`, diagnostic bus
- **Memory:** Parameterized inferred `mem[DEPTH]` — teaching substitute for on-chip SRAM
- **Patterns:** Blanket zero, blanket one, checkerboard (smoke subset of full academic march suite at repo root)

### gunnchos_framebuffer_regblock

- **Role:** Minimal MMIO control for display geometry and enable
- **Registers:** CTRL, STATUS, WIDTH, HEIGHT, FORMAT (see RTL comments)
- **Handshake:** `fb_swap_req` / `fb_swap_ack` models double-buffer swap signaling

## Data paths (conceptual)

| Path | Source | Sink | Lab model |
|------|--------|------|-----------|
| Pixel store | CPU/DMA | Display PHY | Not implemented — regblock only |
| Mode setup | Device OS | Display controller | `gunnchos_framebuffer_regblock` |
| RAM health | Boot ROM | Diagnostic log | `gunnchos_sram_bist` |

## Parameterization

Default lab parameters target a small framebuffer-friendly geometry:

| Parameter | Default | Notes |
|-----------|---------|-------|
| `ADDR_WIDTH` | 6 | 64-word teaching SRAM |
| `DATA_WIDTH` | 8 | Byte-wide lab array |
| `fb_width` / `fb_height` | 320×240 reset | Overridden by MMIO |

Scale-up for research prototypes should follow display limits documented in [gunnchos-hardware-industrial-design](https://github.com/gunnchOS3k/gunnchos-hardware-industrial-design).

## Software contract

[gunnchos-device-os](https://github.com/gunnchOS3k/gunnchos-device-os) mode manager would:

1. Run or schedule BIST before handing off to graphics modes
2. Program width/height/format via MMIO
3. Poll STATUS or wait on IRQ after buffer swap

See [CONSOLE_HARDWARE_ALIGNMENT.md](CONSOLE_HARDWARE_ALIGNMENT.md) for register-to-software mapping.

## Verification boundary

This lab verifies RTL blocks in isolation. Full-system concerns (bus fabric, clock crossing, PHY timing) are out of scope — see [LIMITATIONS.md](LIMITATIONS.md).

## Academic coursework link

Root-level `bist.sv` and decomposed `bist_*` modules demonstrate march patterns and comparator logic. The lab module compresses that pedagogy into a single parameterized block suitable for console narrative without modifying coursework files.
