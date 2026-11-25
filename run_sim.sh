#!/bin/bash
# Linux / WSL2 Simulation & Verification Script
set -e

echo "========================================"
echo "  Running RISC-V Hardware Verification  "
echo "========================================"

mkdir -p sim

# 1. ALU Test
echo -e "\n[1/3] Testing Arithmetic Logic Unit (ALU)..."
iverilog -o sim/alu_sim.vvp tb/alu_tb.v rtl/alu.v
vvp sim/alu_sim.vvp

# 2. Register File Test
echo -e "\n[2/3] Testing Register File..."
iverilog -o sim/regfile_sim.vvp tb/register_file_tb.v rtl/register_file.v
vvp sim/regfile_sim.vvp

# 3. Full SoC Test
echo -e "\n[3/3] Testing Full RISC-V Core SoC..."
iverilog -o sim/soc_sim.vvp tb/riscv_soc_tb.v rtl/alu.v rtl/register_file.v rtl/imm_gen.v rtl/control_unit.v rtl/program_counter.v rtl/riscv_core.v
vvp sim/soc_sim.vvp

echo -e "\nAll simulations passed successfully!"
