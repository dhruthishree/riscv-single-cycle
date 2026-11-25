// ============================================================================
// File: imm_gen.v
// Module: imm_gen
// Description: Immediate Generator for RV32I instruction formats:
//              - I-type (immediate ALU, loads, JALR)
//              - S-type (stores)
//              - B-type (conditional branches)
//              - U-type (LUI, AUIPC)
//              - J-type (unconditional jump JAL)
// ============================================================================

`timescale 1ns / 1ps

module imm_gen (
    input  wire [31:0] inst,
    output reg  [31:0] imm_out
);

    wire [6:0] opcode = inst[6:0];

    localparam OPC_I_TYPE = 7'b0010011;
    localparam OPC_LOAD   = 7'b0000011;
    localparam OPC_JALR   = 7'b1100111;
    localparam OPC_STORE  = 7'b0100011;
    localparam OPC_BRANCH = 7'b1100011;
    localparam OPC_LUI    = 7'b0110111;
    localparam OPC_AUIPC  = 7'b0010111;
    localparam OPC_JAL    = 7'b1101111;

    always @(*) begin
        case (opcode)
            // I-type: sign-extend inst[31:20]
            OPC_I_TYPE, OPC_LOAD, OPC_JALR: begin
                imm_out = {{20{inst[31]}}, inst[31:20]};
            end

            // S-type: sign-extend {inst[31:25], inst[11:7]}
            OPC_STORE: begin
                imm_out = {{20{inst[31]}}, inst[31:25], inst[11:7]};
            end

            // B-type: sign-extend {inst[31], inst[7], inst[30:25], inst[11:8], 1'b0}
            OPC_BRANCH: begin
                imm_out = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};
            end

            // U-type: {inst[31:12], 12'b0}
            OPC_LUI, OPC_AUIPC: begin
                imm_out = {inst[31:12], 12'b0};
            end

            // J-type: sign-extend {inst[31], inst[19:12], inst[20], inst[30:21], 1'b0}
            OPC_JAL: begin
                imm_out = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};
            end

            default: begin
                imm_out = 32'h0000_0000;
            end
        endcase
    end

endmodule
