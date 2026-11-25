// ============================================================================
// File: register_file.v
// Module: register_file
// Description: 32x32-bit Register File for RV32I Processor.
//              - Two combinational read ports (rs1, rs2)
//              - One synchronous write port (rd) on posedge clk
//              - Register x0 is hardwired to constant 0
// ============================================================================

`timescale 1ns / 1ps

module register_file (
    input  wire        clk,         // Clock input
    input  wire        rst_n,       // Active-low asynchronous reset
    input  wire        reg_write,   // Write enable signal from Control Unit
    input  wire [4:0]  rs1_addr,    // Read register 1 address (0 to 31)
    input  wire [4:0]  rs2_addr,    // Read register 2 address (0 to 31)
    input  wire [4:0]  rd_addr,     // Write register address (0 to 31)
    input  wire [31:0] wr_data,     // Data to write into register rd
    output wire [31:0] rs1_data,    // Output data from register rs1
    output wire [31:0] rs2_data     // Output data from register rs2
);

    // 32 registers of 32-bit width
    reg [31:0] registers [31:0];
    integer i;

    // Asynchronous / Combinational Reads
    // In RISC-V, register x0 is always hardwired to 0
    assign rs1_data = (rs1_addr == 5'b0) ? 32'h0000_0000 : registers[rs1_addr];
    assign rs2_data = (rs2_addr == 5'b0) ? 32'h0000_0000 : registers[rs2_addr];

    // Synchronous Writes on positive clock edge
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'h0000_0000;
            end
        end else if (reg_write && (rd_addr != 5'b0)) begin
            // Register x0 cannot be overwritten
            registers[rd_addr] <= wr_data;
        end
    end

endmodule
