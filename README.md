# RISC-V Single-Cycle Processor (RV32I) - ASIC Design & Verification

Designed for Meta Silicon / ASIC Hardware Engineering portfolio.

## 1. Architecture Overview
This project implements a single-cycle RISC-V processor executing the RV32I base integer instruction set.

### Implemented Hardware Modules:
- **`program_counter.v`**: 32-bit register with asynchronous active-low reset.
- **`alu.v`**: 32-bit Arithmetic Logic Unit supporting:
  - Arithmetic: `ADD`, `SUB`
  - Bitwise Logic: `AND`, `OR`, `XOR`
  - Shifts: `SLL` (Logical Left), `SRL` (Logical Right), `SRA` (Arithmetic Right)
  - Comparisons: `SLT` (Signed), `SLTU` (Unsigned)
  - Branch Flag: `zero` output
- **`register_file.v`**: 32x32-bit Dual-read, Single-write register file. Hardwired `x0 = 0` constraint strictly maintained.
- **`control_unit.v`**: Microarchitectural decoder translating 7-bit opcode, `funct3`, and `funct7` into control lines (`RegWrite`, `MemToReg`, `ALUSrc`, `Branch`, `Jump`, `ALUCtrl`).
- **`imm_gen.v`**: Sign-extension unit for `I`, `S`, `B`, `U`, and `J` immediate instruction types.
- **`riscv_core.v`**: Top-level processor datapath connecting all modules to memory buses.

---

## 2. Directory Structure
```
riscv-single-cycle/
├── rtl/                   # Synthesizable Verilog Hardware Modules
│   ├── alu.v
│   ├── register_file.v
│   ├── imm_gen.v
│   ├── control_unit.v
│   ├── program_counter.v
│   └── riscv_core.v
├── tb/                    # Self-checking Testbenches
│   ├── alu_tb.v
│   ├── register_file_tb.v
│   ├── riscv_soc_tb.v
│   └── py_model.py        # Python golden verification model
├── synth/                 # Logic synthesis scripts
│   └── synth.ys           # Yosys synthesis script
└── docs/                  # Architecture documentation & diagrams
```

---

## 3. How to Run Simulations & Verification

### Option A: Using Icarus Verilog (`iverilog`) & GTKWave

1. **Verify the ALU:**
   ```bash
   cd riscv-single-cycle/tb
   iverilog -o alu_sim.vvp alu_tb.v ../rtl/alu.v
   vvp alu_sim.vvp
   gtkwave alu_tb.vcd
   ```

2. **Verify the Register File:**
   ```bash
   iverilog -o regfile_sim.vvp register_file_tb.v ../rtl/register_file.v
   vvp regfile_sim.vvp
   gtkwave register_file_tb.vcd
   ```

3. **Verify Full Processor SoC:**
   ```bash
   iverilog -o soc_sim.vvp riscv_soc_tb.v ../rtl/alu.v ../rtl/register_file.v ../rtl/imm_gen.v ../rtl/control_unit.v ../rtl/program_counter.v ../rtl/riscv_core.v
   vvp soc_sim.vvp
   gtkwave riscv_soc_tb.vcd
   ```

---

## 4. How to Run Synthesis (Yosys)

To synthesize the complete core and obtain gate-level cell counts and area metrics:
```bash
cd riscv-single-cycle/synth
yosys -s synth.ys
```
This generates `riscv_core_netlist.v` and outputs standard cell metrics (flip-flops, multiplexers, logic gates).

---

## 5. Meta Interview Defense: Key Concepts to Know

When interviewing for ASIC / RTL roles at Meta, be ready to answer:
1. **Critical Path in Single-Cycle Core:**
   `PC -> Instruction Memory -> Register File Read -> ALU -> Data Memory -> Write-back Mux -> Register File Setup Time`. This is the longest timing path and limits maximum clock frequency ($F_{max}$).
2. **Why Register `x0` is Hardwired:**
   RISC-V mandates `x0 = 0`. Our register file enforces this both on combinational read (`rs == 0 ? 0 : registers[rs]`) and by masking writes to address 0.
3. **Difference between Logical & Arithmetic Shifts:**
   `SRL` zeroes in the high bits, while `SRA` preserves and extends the sign bit for signed 2's complement numbers.
