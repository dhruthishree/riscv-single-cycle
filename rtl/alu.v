// ============================================================================
// File: alu.v
// Module: alu
// Description: 32-bit Arithmetic Logic Unit (ALU) for RV32I RISC-V Processor.
//              Supports arithmetic, logical, comparison, and shift operations.
// ============================================================================

`timescale 1ns / 1ps

module alu (
    input  wire [31:0] a,           // Operand A (typically rs1 data)
    input  wire [31:0] b,           // Operand B (typically rs2 data or immediate)
    input  wire [3:0]  alu_ctrl,    // 4-bit ALU control selection code
    output reg  [31:0] result,      // 32-bit ALU computation result
    output wire        zero         // Active high when result is zero (for branch tests)
);

    // ALU Control Operations encoding (standard RV32I mapping)
    localparam ALU_AND  = 4'b0000; // Bitwise AND
    localparam ALU_OR   = 4'b0001; // Bitwise OR
    localparam ALU_ADD  = 4'b0010; // Signed/Unsigned Addition
    localparam ALU_SUB  = 4'b0110; // Signed/Unsigned Subtraction
    localparam ALU_SLT  = 4'b0111; // Set Less Than (Signed)
    localparam ALU_XOR  = 4'b0100; // Bitwise XOR
    localparam ALU_SRL  = 4'b0101; // Shift Right Logical
    localparam ALU_SLL  = 4'b0011; // Shift Left Logical
    localparam ALU_SRA  = 4'b1000; // Shift Right Arithmetic (Sign-extended)
    localparam ALU_SLTU = 4'b1001; // Set Less Than Unsigned

    // Zero flag: asserted when result == 0
    assign zero = (result == 32'b0);

    always @(*) begin
        case (alu_ctrl)
            ALU_AND:  result = a & b;
            ALU_OR:   result = a | b;
            ALU_ADD:  result = a + b;
            ALU_SUB:  result = a - b;
            ALU_XOR:  result = a ^ b;
            ALU_SLL:  result = a << b[4:0];                          // Shift amount is lower 5 bits
            ALU_SRL:  result = a >> b[4:0];                          // Logical shift right
            ALU_SRA:  result = $signed(a) >>> b[4:0];                 // Arithmetic shift right
            ALU_SLT:  result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;  // Signed comparison
            ALU_SLTU: result = (a < b) ? 32'd1 : 32'd0;              // Unsigned comparison
            default:  result = 32'h0000_0000;
        endcase
    end

endmodule
