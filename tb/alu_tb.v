// ============================================================================
// File: alu_tb.v
// Module: alu_tb
// Description: Self-checking testbench for 32-bit RV32I ALU module.
//              Tests all operations and checks output results automatically.
// ============================================================================

`timescale 1ns / 1ps

module alu_tb;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    integer errors = 0;

    // Instantiate Unit Under Test (UUT)
    alu uut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    // ALU Operation Codes
    localparam ALU_AND  = 4'b0000;
    localparam ALU_OR   = 4'b0001;
    localparam ALU_ADD  = 4'b0010;
    localparam ALU_SUB  = 4'b0110;
    localparam ALU_SLT  = 4'b0111;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SRL  = 4'b0101;
    localparam ALU_SLL  = 4'b0011;
    localparam ALU_SRA  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    task check_result;
        input [31:0] expected_res;
        input        expected_zero;
        input [127:0] op_name;
        begin
            #1; // Wait 1ns for combinational logic to settle
            if (result !== expected_res || zero !== expected_zero) begin
                $display("[FAIL] %0s: a = 0x%08h, b = 0x%08h | Expected result = 0x%08h, got 0x%08h | Expected zero = %0b, got %0b",
                         op_name, a, b, expected_res, result, expected_zero, zero);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s: a = 0x%08h, b = 0x%08h => result = 0x%08h, zero = %0b",
                         op_name, a, b, result, zero);
            end
        end
    endtask

    initial begin
        // Dump waveform for GTKWave visualization
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);

        $display("========================================");
        $display("   STARTING RISC-V ALU VERIFICATION    ");
        $display("========================================");

        // 1. ADD test: 15 + 27 = 42
        a = 32'd15; b = 32'd27; alu_ctrl = ALU_ADD;
        #5 check_result(32'd42, 1'b0, "ADD");

        // 2. SUB test: 50 - 50 = 0 (Check Zero flag assertion)
        a = 32'd50; b = 32'd50; alu_ctrl = ALU_SUB;
        #5 check_result(32'd0, 1'b1, "SUB (zero)");

        // 3. AND test: 0xF0F0_AAAA & 0x0F0F_AAAA = 0x0000_AAAA
        a = 32'hF0F0_AAAA; b = 32'h0F0F_AAAA; alu_ctrl = ALU_AND;
        #5 check_result(32'h0000_AAAA, 1'b0, "AND");

        // 4. OR test: 0x1200_0000 | 0x0034_0000 = 0x1234_0000
        a = 32'h1200_0000; b = 32'h0034_0000; alu_ctrl = ALU_OR;
        #5 check_result(32'h1234_0000, 1'b0, "OR");

        // 5. XOR test: 0xAAAA_5555 ^ 0xFFFF_FFFF = 0x5555_AAAA
        a = 32'hAAAA_5555; b = 32'hFFFF_FFFF; alu_ctrl = ALU_XOR;
        #5 check_result(32'h5555_AAAA, 1'b0, "XOR");

        // 6. SLL (Shift Left Logical): 1 << 4 = 16
        a = 32'd1; b = 32'd4; alu_ctrl = ALU_SLL;
        #5 check_result(32'd16, 1'b0, "SLL");

        // 7. SRL (Shift Right Logical): 32 >> 2 = 8
        a = 32'd32; b = 32'd2; alu_ctrl = ALU_SRL;
        #5 check_result(32'd8, 1'b0, "SRL");

        // 8. SRA (Shift Right Arithmetic on negative number): sign extension check
        // -16 (0xFFFF_FFF0) >>> 2 = -4 (0xFFFF_FFFC)
        a = -32'd16; b = 32'd2; alu_ctrl = ALU_SRA;
        #5 check_result(32'hFFFF_FFFC, 1'b0, "SRA");

        // 9. SLT (Signed comparison): -5 < 2 -> should be 1
        a = -32'd5; b = 32'd2; alu_ctrl = ALU_SLT;
        #5 check_result(32'd1, 1'b0, "SLT (neg < pos)");

        // 10. SLTU (Unsigned comparison): -5 as unsigned is 0xFFFF_FFFB > 2 -> should be 0
        a = -32'd5; b = 32'd2; alu_ctrl = ALU_SLTU;
        #5 check_result(32'd0, 1'b1, "SLTU (unsigned)");

        $display("========================================");
        if (errors == 0) begin
            $display("   ALL ALU TESTS PASSED SUCCESSFULLY!   ");
        end else begin
            $display("   TESTS COMPLETED WITH %0d ERRORS!     ", errors);
        end
        $display("========================================");

        $finish;
    end

endmodule
