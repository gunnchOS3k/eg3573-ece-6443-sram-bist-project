#!/usr/bin/env bash
# run_sim_smoke.sh — optional Icarus Verilog smoke runner (vendor-neutral file lists).
set -euo pipefail

LAB_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${LAB_ROOT}/build"
LOG_FILE="${LAB_ROOT}/results/simulation_log.txt"

mkdir -p "${BUILD_DIR}" "${LAB_ROOT}/results"

echo "Console RTL Verification Lab — smoke simulation"
echo "Lab root: ${LAB_ROOT}"

if ! command -v iverilog >/dev/null 2>&1; then
    echo "iverilog not found. Install Icarus Verilog or compile manually:"
    echo ""
    echo "  # SRAM BIST smoke"
    echo "  iverilog -g2012 -o build/tb_sram_bist \\"
    echo "    rtl/gunnchos_sram_bist.sv \\"
    echo "    sva/sram_bist_properties.sv \\"
    echo "    tb/tb_gunnchos_sram_bist.sv"
    echo "  vvp build/tb_sram_bist"
    echo ""
    echo "  # Framebuffer regblock smoke"
    echo "  iverilog -g2012 -o build/tb_fb_reg \\"
    echo "    rtl/gunnchos_framebuffer_regblock.sv \\"
    echo "    sva/framebuffer_regblock_properties.sv \\"
    echo "    tb/tb_gunnchos_framebuffer_regblock.sv"
    echo "  vvp build/tb_fb_reg"
    exit 0
fi

run_one() {
    local name="$1"
    shift
    echo "=== Building ${name} ==="
    iverilog -g2012 -o "${BUILD_DIR}/${name}" "$@"
    echo "=== Running ${name} ==="
    vvp "${BUILD_DIR}/${name}"
}

{
    echo "# SAMPLE RUN — $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# This file is overwritten when run_sim_smoke.sh executes with iverilog present."
    echo ""
    run_one tb_sram_bist \
        "${LAB_ROOT}/rtl/gunnchos_sram_bist.sv" \
        "${LAB_ROOT}/sva/sram_bist_properties.sv" \
        "${LAB_ROOT}/tb/tb_gunnchos_sram_bist.sv"
    echo ""
    run_one tb_fb_reg \
        "${LAB_ROOT}/rtl/gunnchos_framebuffer_regblock.sv" \
        "${LAB_ROOT}/sva/framebuffer_regblock_properties.sv" \
        "${LAB_ROOT}/tb/tb_gunnchos_framebuffer_regblock.sv"
} 2>&1 | tee "${LOG_FILE}"

echo "Log written to ${LOG_FILE}"
