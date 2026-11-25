// ============================================================================
// File: control_unit.v
// Module: control_unit
// Description: Main Control Unit & ALU Decoder for RV32I Processor.
//              Decodes 7-bit opcode, 3-bit funct3, and 7-bit funct7
//              into core microarchitectural control signals.
// ============================================================================

`timescale 1ns / 1ps

module control_unit (
    input  wire [6:0] opcode,      // Instruction opcode [6:0]
    input  wire [2:0] funct3,      // Instruction funct3 [14:12]
    input  wire [6:0] funct7,      // Instruction funct7 [31:25]
    
    output reg        reg_write,   // Register file write enable
    output reg        mem_to_reg,  // Write-back source: 0=ALU, 1=Data Memory
    output reg        mem_read,    // Data Memory read enable
    output reg        mem_write,   // Data Memory write enable
    output reg        alu_src,     // ALU 2nd operand: 0=rs2, 1=Immediate
    output reg        branch,      // Asserted on conditional branch (BEQ, BNE)
    output reg        jump,        // Asserted on unconditional jump (JAL)
    output reg  [3:0] alu_ctrl     // Decoded 4-bit ALU operation
);

    // RV32I Base Opcodes
    localparam OPC_R_TYPE   = 7'b0110011; // ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU
    localparam OPC_I_TYPE   = 7'b0010011; // ADDI, ANDI, ORI, XORI, SLTI, SLLI, SRLI, SRAI
    localparam OPC_LOAD     = 7'b0000011; // LW
    localparam OPC_STORE    = 7'b0100011; // SW
    localparam OPC_BRANCH   = 7'b1100011; // BEQ, BNE
    localparam OPC_JAL      = 7'b1101111; // JAL
    localparam OPC_LUI      = 7'b0110111; // LUI

    // ALU Control Operations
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

    always @(*) begin
        // Default values to prevent unwanted latches
        reg_write  = 1'b0;
        mem_to_reg = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        alu_src    = 1'b0;
        branch     = 1'b0;
        jump       = 1'b0;
        alu_ctrl   = ALU_ADD;

        case (opcode)
            // R-type instructions (Register-Register operations)
            OPC_R_TYPE: begin
                reg_write  = 1'b1;
                mem_to_reg = 1'b0;
                alu_src    = 1'b0; // 2nd operand is rs2
                case (funct3)
                    3'b000: alu_ctrl = (funct7[5] == 1'b1) ? ALU_SUB : ALU_ADD;
                    3'b001: alu_ctrl = ALU_SLL;
                    3'b010: alu_ctrl = ALU_SLT;
                    3'b011: alu_ctrl = ALU_SLTU;
                    3'b100: alu_ctrl = ALU_XOR;
                    3'b101: alu_ctrl = (funct7[5] == 1'b1) ? ALU_SRA : ALU_SRL;
                    3'b110: alu_ctrl = ALU_OR;
                    3'b111: alu_ctrl = ALU_AND;
                    default: alu_ctrl = ALU_ADD;
                endcase
            end

            // I-type ALU instructions (e.g., ADDI, ANDI, ORI)
            OPC_I_TYPE: begin
                reg_write  = 1'b1;
                mem_to_reg = 1'b0;
                alu_src    = 1'b1; // 2nd operand is immediate
                case (funct3)
                    3'b000: alu_ctrl = ALU_ADD; // ADDI
                    3'b001: alu_ctrl = ALU_SLL; // SLLI
                    3'b010: alu_ctrl = ALU_SLT; // SLTI
                    3'b011: alu_ctrl = ALU_SLTU;// SLTIU
                    3'b100: alu_ctrl = ALU_XOR; // XORI
                    3'b101: alu_ctrl = (funct7[5] == 1'b1) ? ALU_SRA : ALU_SRL; // SRAI / SRLI
                    3'b110: alu_ctrl = ALU_OR;  // ORI
                    3'b111: alu_ctrl = ALU_AND; // ANDI
                    default: alu_ctrl = ALU_ADD;
                endcase
            end

            // Load instructions (LW)
            OPC_LOAD: begin
                reg_write  = 1'b1;
                mem_to_reg = 1'b1; // Read data comes from memory
                mem_read   = 1'b1;
                alu_src    = 1'b1; // Address = rs1 + imm
                alu_ctrl   = ALU_ADD;
            end

            // Store instructions (SW)
            OPC_STORE: begin
                mem_write  = 1'b1;
                alu_src    = 1'b1; // Address = rs1 + imm
                alu_ctrl   = ALU_ADD;
            end

            // Branch instructions (BEQ, BNE)
            OPC_BRANCH: begin
                branch     = 1'b1;
                alu_src    = 1'b0;
                alu_ctrl   = ALU_SUB; // Compare via subtraction
            end

            // Jump and Link (JAL)
            OPC_JAL: begin
                reg_write  = 1'b1;
                jump       = 1'b1;
            end

            default: begin
                // All zeros on default
            end
        endcase
    end

endmodule
