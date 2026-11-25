# Windows Simulation Helper (PowerShell)
# Run this script if Icarus Verilog is installed on your Windows machine

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Running RISC-V Hardware Verification  " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. ALU Test
Write-Host "`n[1/3] Testing Arithmetic Logic Unit (ALU)..." -ForegroundColor Yellow
iverilog -o sim/alu_sim.vvp tb/alu_tb.v rtl/alu.v
vvp sim/alu_sim.vvp

# 2. Register File Test
Write-Host "`n[2/3] Testing Register File..." -ForegroundColor Yellow
iverilog -o sim/regfile_sim.vvp tb/register_file_tb.v rtl/register_file.v
vvp sim/regfile_sim.vvp

# 3. Full SoC Test
Write-Host "`n[3/3] Testing Full RISC-V Core SoC..." -ForegroundColor Yellow
iverilog -o sim/soc_sim.vvp tb/riscv_soc_tb.v rtl/alu.v rtl/register_file.v rtl/imm_gen.v rtl/control_unit.v rtl/program_counter.v rtl/riscv_core.v
vvp sim/soc_sim.vvp

Write-Host "`nSimulation completed! Waveforms saved in *.vcd files." -ForegroundColor Green
Write-Host "Open GTKWave to inspect: gtkwave riscv_soc_tb.vcd" -ForegroundColor Green
