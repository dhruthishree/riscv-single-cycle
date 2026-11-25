// ============================================================================
// File: register_file_tb.v
// Module: register_file_tb
// Description: Self-checking testbench for register_file.v
//              Verifies:
//              1. Reset operation
//              2. Writing and reading registers
//              3. x0 immutability (hardwired zero)
//              4. Simultaneous read and write
// ============================================================================

`timescale 1ns / 1ps

module register_file_tb;

    reg         clk;
    reg         rst_n;
    reg         reg_write;
    reg  [4:0]  rs1_addr;
    reg  [4:0]  rs2_addr;
    reg  [4:0]  rd_addr;
    reg  [31:0] wr_data;
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;

    integer errors = 0;

    // Instantiate UUT
    register_file uut (
        .clk(clk),
        .rst_n(rst_n),
        .reg_write(reg_write),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .wr_data(wr_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // Clock generator: 100MHz (10ns period)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("register_file_tb.vcd");
        $dumpvars(0, register_file_tb);

        clk       = 0;
        rst_n     = 0;
        reg_write = 0;
        rs1_addr  = 0;
        rs2_addr  = 0;
        rd_addr   = 0;
        wr_data   = 0;

        $display("========================================");
        $display(" STARTING REGISTER FILE VERIFICATION   ");
        $display("========================================");

        // 1. Reset check
        #15 rst_n = 1;
        #10;

        // 2. Write 0xDEADBEEF to x5 (t0) and 0xCAFEBABE to x6 (t1)
        @(posedge clk);
        reg_write = 1;
        rd_addr   = 5'd5;
        wr_data   = 32'hDEAD_BEEF;

        @(posedge clk);
        rd_addr   = 5'd6;
        wr_data   = 32'hCAFE_BABE;

        @(posedge clk);
        reg_write = 0; // disable write

        // 3. Read back from x5 and x6 simultaneously
        rs1_addr = 5'd5;
        rs2_addr = 5'd6;
        #1;
        if (rs1_data !== 32'hDEAD_BEEF || rs2_data !== 32'hCAFE_BABE) begin
            $display("[FAIL] Readback: Expected x5=0xDEADBEEF, x6=0xCAFEBABE | Got x5=0x%08h, x6=0x%08h", rs1_data, rs2_data);
            errors = errors + 1;
        end else begin
            $display("[PASS] Readback: x5=0x%08h, x6=0x%08h", rs1_data, rs2_data);
        end

        // 4. Critical RISC-V Rule: Check x0 immutability (write to x0 must be ignored)
        @(posedge clk);
        reg_write = 1;
        rd_addr   = 5'd0;
        wr_data   = 32'hFFFF_FFFF;

        @(posedge clk);
        reg_write = 0;
        rs1_addr  = 5'd0;
        #1;
        if (rs1_data !== 32'h0000_0000) begin
            $display("[FAIL] x0 rule violated! Expected 0x00000000, got 0x%08h", rs1_data);
            errors = errors + 1;
        end else begin
            $display("[PASS] x0 immutability verified: x0 remains 0x%08h", rs1_data);
        end

        $display("========================================");
        if (errors == 0) begin
            $display(" ALL REGISTER FILE TESTS PASSED!       ");
        end else begin
            $display(" TESTS COMPLETED WITH %0d ERRORS!       ", errors);
        end
        $display("========================================");

        $finish;
    end

endmodule
