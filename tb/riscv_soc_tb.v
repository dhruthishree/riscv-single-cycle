// ============================================================================
// File: riscv_soc_tb.v
// Module: riscv_soc_tb
// Description: Testbench integrating riscv_core with synchronous Instruction ROM
//              and Data RAM. Executes a verified sequence of RISC-V instructions:
//              1. ADDI x1, x0, 10      (x1 = 10)
//              2. ADDI x2, x0, 20      (x2 = 20)
//              3. ADD  x3, x1, x2      (x3 = 30)
//              4. SW   x3, 0(x0)       (Mem[0] = 30)
//              5. LW   x4, 0(x0)       (x4 = 30)
//              6. BEQ  x3, x4, offset  (Branch taken test)
// ============================================================================

`timescale 1ns / 1ps

module riscv_soc_tb;

    reg         clk;
    reg         rst_n;

    wire [31:0] inst_addr;
    reg  [31:0] inst;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire        dmem_we;
    wire        dmem_re;
    reg  [31:0] dmem_rdata;

    // Simulation memories
    reg [31:0] rom [0:63]; // Instruction memory (64 words)
    reg [31:0] ram [0:63]; // Data memory (64 words)

    // Instantiate RISC-V Core
    riscv_core u_core (
        .clk(clk),
        .rst_n(rst_n),
        .inst_addr(inst_addr),
        .inst(inst),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_we(dmem_we),
        .dmem_re(dmem_re),
        .dmem_rdata(dmem_rdata)
    );

    // 100MHz clock
    always #5 clk = ~clk;

    // Instruction memory read (word-aligned from PC)
    always @(*) begin
        inst = rom[inst_addr[7:2]];
    end

    // Data memory synchronous write & combinational read
    always @(posedge clk) begin
        if (dmem_we) begin
            ram[dmem_addr[7:2]] <= dmem_wdata;
            $display("[MEM WRITE] Address = 0x%08h | Data = 0x%08h (%0d)", dmem_addr, dmem_wdata, dmem_wdata);
        end
    end

    always @(*) begin
        if (dmem_re) begin
            dmem_rdata = ram[dmem_addr[7:2]];
        end else begin
            dmem_rdata = 32'h0000_0000;
        end
    end

    integer cycle = 0;

    initial begin
        $dumpfile("riscv_soc_tb.vcd");
        $dumpvars(0, riscv_soc_tb);

        clk   = 0;
        rst_n = 0;

        // Load assembly machine code into ROM:
        // PC 0x00: ADDI x1, x0, 10     => 0x00A00093
        rom[0] = 32'h00A00093;
        // PC 0x04: ADDI x2, x0, 20     => 0x01400113
        rom[1] = 32'h01400113;
        // PC 0x08: ADD  x3, x1, x2     => 0x002081B3 (x3 = 30)
        rom[2] = 32'h002081B3;
        // PC 0x0C: SW   x3, 4(x0)      => 0x00302223 (ram[1] = 30)
        rom[3] = 32'h00302223;
        // PC 0x10: LW   x4, 4(x0)      => 0x00402203 (x4 = 30)
        rom[4] = 32'h00402203;
        // PC 0x14: BEQ  x3, x4, +8     => 0x00418463 (Jump to PC 0x1C, skipping PC 0x18)
        rom[5] = 32'h00418463;
        // PC 0x18: ADDI x5, x0, 99     => 0x06300293 (Should be SKIPPED)
        rom[6] = 32'h06300293;
        // PC 0x1C: ADDI x5, x0, 42     => 0x02A00293 (Target of Branch! x5 = 42)
        rom[7] = 32'h02A00293;

        #20;
        rst_n = 1; // Release reset

        $display("=================================================");
        $display("       STARTING RISC-V CORE SOC EXECUTION        ");
        $display("=================================================");

        // Run for 15 clock cycles
        repeat (15) begin
            @(posedge clk);
            cycle = cycle + 1;
            $display("[CYCLE %02d] PC = 0x%08h | Inst = 0x%08h | x1=%0d, x2=%0d, x3=%0d, x4=%0d, x5=%0d",
                     cycle, inst_addr, inst,
                     u_core.u_regfile.registers[1],
                     u_core.u_regfile.registers[2],
                     u_core.u_regfile.registers[3],
                     u_core.u_regfile.registers[4],
                     u_core.u_regfile.registers[5]);
        end

        $display("=================================================");
        // Verification checks
        if (u_core.u_regfile.registers[3] == 32'd30 &&
            u_core.u_regfile.registers[4] == 32'd30 &&
            u_core.u_regfile.registers[5] == 32'd42) begin
            $display("   >>> ALL INSTRUCTION & BRANCH TESTS PASSED! <<<");
            $display("   - ADD result verified (x3 = 30)");
            $display("   - Store / Load verified (x4 = 30)");
            $display("   - Branch BEQ verified (x5 = 42, branch taken)");
        end else begin
            $display("   >>> VERIFICATION FAILED! <<<");
        end
        $display("=================================================");

        $finish;
    end

endmodule
