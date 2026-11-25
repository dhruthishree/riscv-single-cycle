// ============================================================================
// File: program_counter.v
// Module: program_counter
// Description: 32-bit Program Counter register with asynchronous active-low reset.
// ============================================================================

`timescale 1ns / 1ps

module program_counter (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] pc_next,
    output reg  [31:0] pc
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 32'h0000_0000; // Reset address
        end else begin
            pc <= pc_next;
        end
    end

endmodule
