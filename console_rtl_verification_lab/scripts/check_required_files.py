#!/usr/bin/env python3
"""Verify console_rtl_verification_lab directory contract."""

from __future__ import annotations

import sys
from pathlib import Path

LAB_ROOT = Path(__file__).resolve().parents[1]

REQUIRED_FILES = [
    "README.md",
    "rtl/gunnchos_sram_bist.sv",
    "rtl/gunnchos_framebuffer_regblock.sv",
    "tb/tb_gunnchos_sram_bist.sv",
    "tb/tb_gunnchos_framebuffer_regblock.sv",
    "sva/sram_bist_properties.sv",
    "sva/framebuffer_regblock_properties.sv",
    "docs/VERIFICATION_PLAN.md",
    "docs/COVERAGE_PLAN.md",
    "docs/UVM_ROADMAP.md",
    "docs/MEMORY_SYSTEM_ARCHITECTURE.md",
    "docs/CONSOLE_HARDWARE_ALIGNMENT.md",
    "docs/LIMITATIONS.md",
    "scripts/run_sim_smoke.sh",
    "scripts/check_required_files.py",
    "results/simulation_log.txt",
    "results/coverage_summary.md",
    "tests/test_required_files.py",
]


def main() -> int:
    missing = [rel for rel in REQUIRED_FILES if not (LAB_ROOT / rel).is_file()]
    if missing:
        print("Missing required lab files:")
        for rel in missing:
            print(f"  - {rel}")
        return 1

    print(f"OK — all {len(REQUIRED_FILES)} required files present under {LAB_ROOT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
