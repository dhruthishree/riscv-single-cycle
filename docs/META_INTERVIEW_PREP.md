# Meta ASIC & RTL Engineering Interview Prep Guide
**Project:** RISC-V RV32I Single-Cycle Processor Design & Verification  
**Target:** Meta Reality Labs / Custom Silicon / Hardware Engineering

---

## Part 1: Architecture & Datapath Deep Dive

### Q1: Walk me through the critical path of your single-cycle processor.
**Answer:**
In a single-cycle RV32I architecture, the critical path is the longest combinational propagation delay between any two sequential elements (clock-to-clock) that determines the maximum operating frequency ($F_{max} = \frac{1}{T_{clk}}$).
The critical path runs through the **Load Instruction (`LW`)**:
1. **Clock edge:** Program Counter (`PC`) updates.
2. **Instruction Memory Read:** Access delay to fetch instruction word (`$T_{IMEM}$`).
3. **Instruction Decode & Register File Read:** Slicing opcode/registers and reading base address `rs1` (`$T_{REG\_READ}$`).
4. **ALU Address Calculation:** ALU adds base address + sign-extended immediate offset (`$T_{ALU}$`).
5. **Data Memory Access:** Address settles and synchronous/combinational read occurs from Data RAM (`$T_{DMEM}$`).
6. **Write-back Mux & Register Setup Time:** Data propagates through write-back MUX to `rd` input of Register File before clock edge ($T_{setup}$).
$$\text{Critical Path Delay} = T_{clk\_to\_q} + T_{IMEM} + T_{REG\_READ} + T_{ALU} + T_{DMEM} + T_{MUX} + T_{setup}$$

---

### Q2: Why is register `x0` special in RISC-V, and how did you enforce it in RTL?
**Answer:**
RISC-V mandates that register `x0` is hardwired to constant `0` to simplify instruction design (e.g., `NOP` is encoded as `ADDI x0, x0, 0`, register-to-register `MV` is `ADD rd, rs1, x0`).
In our RTL (`register_file.v`):
- **Read Path:** A ternary check ensures reads to address `5'b00000` always return `32'h0000_0000`:
  ```verilog
  assign rs1_data = (rs1_addr == 5'b0) ? 32'h0000_0000 : registers[rs1_addr];
  ```
- **Write Path:** The synchronous write enable explicitly masks address 0:
  ```verilog
  if (reg_write && (rd_addr != 5'b0)) begin
      registers[rd_addr] <= wr_data;
  end
  ```

---

### Q3: What is the difference between blocking (`=`) and non-blocking (`<=`) assignments, and where did you use each?
**Answer:**
- **Blocking (`=`)**: Evaluates and assigns immediately within the active event queue. Used strictly in **combinational logic** (`always @(*)`) in modules like `alu.v`, `control_unit.v`, and `imm_gen.v` to avoid simulation-synthesis mismatches.
- **Non-blocking (`<=`)**: Evaluates all RHS expressions in the active event queue and schedules LHS updates in the NBA (Non-Blocking Assignment) queue. Used strictly in **sequential logic** (`always @(posedge clk)`) in `program_counter.v` and `register_file.v` to prevent race conditions across clock boundaries.

---

### Q4: How do you prevent unintended latch inference in combinational blocks?
**Answer:**
In synthesis, a latch is inferred whenever a combinational `always @(*)` block fails to assign a value to an output under every possible branch/case condition.
To prevent this:
1. Assigned default values at the very top of `always @(*)` blocks before entering `case` statements (seen in `control_unit.v`).
2. Included `default:` clauses in all `case` statements.

---

### Q5: How did you verify branch instructions in your testbench?
**Answer:**
In `riscv_soc_tb.v`, we verified conditional branching (`BEQ`):
1. Setup operands in registers `x3` and `x4` with identical values (30).
2. Placed `BEQ x3, x4, offset (+8)`.
3. Followed immediately with a "poison" instruction (`ADDI x5, x0, 99`) that would execute only if branching failed.
4. Set branch target instruction to `ADDI x5, x0, 42`.
5. Verified during simulation that `x5` became 42 and never 99, confirming branch decision and target address calculation occurred within the same cycle.

---

## Part 2: Synthesis & ASIC Physical Flow Questions

### Q6: What does Yosys do during logic synthesis?
**Answer:**
1. **Elaboration & Hierarchy Flattening:** Parses Verilog modules, creates abstract syntax trees, and resolves the module hierarchy down from `riscv_core`.
2. **Behavioral Optimization:** Replaces redundant arithmetic, dead-code branches, and optimizes multiplexers (`opt`, `proc`).
3. **Technology Mapping:** Translates generic boolean expressions into standard gates (NAND, NOR, Inverters, D-Flip-Flops) matching target ASIC technology libraries (like SkyWater 130nm standard cells).

---

## Part 3: Transitioning to 5-Stage Pipelining (Advanced Follow-Up)

### Q7: If you were to convert this single-cycle processor into a 5-stage pipeline, what hazards would you face and how would you resolve them?
**Answer:**
1. **Structural Hazards:** Concurrent access to memory. Resolved by separating Harvard architecture (separate I-Cache / D-Cache).
2. **Data Hazards (RAW - Read After Write):** An instruction needs a register value still in transit through EX/MEM/WB stages.
   - *Resolution:* **Data Forwarding / Bypassing** from EX/MEM and MEM/WB pipeline registers directly to ALU inputs.
   - *Load-Use Hazard:* Cannot be forwarded immediately; resolved by a **Hazard Detection Unit** inserting 1 stall cycle (bubble) followed by forwarding.
3. **Control Hazards (Branch Misprediction):** Next PC unknown until EX/MEM stage.
   - *Resolution:* Branch prediction (Static: predict not taken; or Dynamic: 2-bit saturating counter branch history table), flushing invalid speculative instructions with pipeline flushes.
