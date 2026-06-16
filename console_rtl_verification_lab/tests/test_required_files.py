"""pytest entry point for lab file contract checks."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

LAB_ROOT = Path(__file__).resolve().parents[1]
CHECK_SCRIPT = LAB_ROOT / "scripts" / "check_required_files.py"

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


def test_all_required_files_exist() -> None:
    missing = [rel for rel in REQUIRED_FILES if not (LAB_ROOT / rel).is_file()]
    assert not missing, f"Missing lab files: {missing}"


def test_check_required_files_script_passes() -> None:
    result = subprocess.run(
        [sys.executable, str(CHECK_SCRIPT)],
        cwd=LAB_ROOT,
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr


def test_root_academic_files_untouched() -> None:
    """Lab is additive — academic BIST sources remain at repo root."""
    repo_root = LAB_ROOT.parent
    for name in [
        "bist.sv",
        "bist_sram.sv",
        "bist_controller.sv",
        "tb_bist.sv",
    ]:
        assert (repo_root / name).is_file(), f"Expected academic file preserved: {name}"
