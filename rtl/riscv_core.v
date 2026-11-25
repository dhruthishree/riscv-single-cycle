// ============================================================================
// File: riscv_core.v
// Module: riscv_core
// Description: Complete Single-Cycle RISC-V RV32I Processor Top Module.
//              Integrates PC, ALU, Register File, ImmGen, Control Unit,
//              and connects to memory interfaces.
// ============================================================================

`timescale 1ns / 1ps

module riscv_core (
    input  wire        clk,
    input  wire        rst_n,
    
    // Instruction Memory Interface
    output wire [31:0] inst_addr,    // Connects to PC
    input  wire [31:0] inst,         // 32-bit instruction read from ROM
    
    // Data Memory Interface
    output wire [31:0] dmem_addr,    // ALU result (memory address)
    output wire [31:0] dmem_wdata,   // rs2 data to write to memory
    output wire        dmem_we,      // Memory write enable
    output wire        dmem_re,      // Memory read enable
    input  wire [31:0] dmem_rdata    // Data read from memory
);

    // Internal Control Signals
    wire        reg_write;
    wire        mem_to_reg;
    wire        alu_src;
    wire        branch;
    wire        jump;
    wire [3:0]  alu_ctrl;

    // Datapath Buses
    wire [31:0] pc_current;
    wire [31:0] pc_plus_4;
    wire [31:0] pc_branch_target;
    wire [31:0] pc_next;
    wire [31:0] imm_ext;
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] alu_in_b;
    wire [31:0] alu_result;
    wire        alu_zero;
    wire [31:0] reg_write_data;

    // 1. Program Counter Logic
    assign pc_plus_4        = pc_current + 32'd4;
    assign pc_branch_target = pc_current + imm_ext;

    // Branch condition: branch is taken if instruction is branch and ALU Zero is asserted (e.g. BEQ)
    // Or if unconditional jump (JAL)
    wire pc_sel = (branch && alu_zero) || jump;
    assign pc_next = (pc_sel) ? pc_branch_target : pc_plus_4;

    program_counter u_pc (
        .clk(clk),
        .rst_n(rst_n),
        .pc_next(pc_next),
        .pc(pc_current)
    );

    assign inst_addr = pc_current;

    // 2. Control Unit
    control_unit u_control (
        .opcode(inst[6:0]),
        .funct3(inst[14:12]),
        .funct7(inst[31:25]),
        .reg_write(reg_write),
        .mem_to_reg(mem_to_reg),
        .mem_read(dmem_re),
        .mem_write(dmem_we),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .alu_ctrl(alu_ctrl)
    );

    // 3. Immediate Generator
    imm_gen u_imm_gen (
        .inst(inst),
        .imm_out(imm_ext)
    );

    // 4. Register File
    // Write-back Mux: If JAL, save return address (PC+4); otherwise memory or ALU result
    assign reg_write_data = (jump) ? pc_plus_4 :
                            (mem_to_reg) ? dmem_rdata : alu_result;

    register_file u_regfile (
        .clk(clk),
        .rst_n(rst_n),
        .reg_write(reg_write),
        .rs1_addr(inst[19:15]),
        .rs2_addr(inst[24:20]),
        .rd_addr(inst[11:7]),
        .wr_data(reg_write_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // 5. ALU & Operand Mux
    assign alu_in_b   = (alu_src) ? imm_ext : rs2_data;
    assign dmem_addr  = alu_result;
    assign dmem_wdata = rs2_data;

    alu u_alu (
        .a(rs1_data),
        .b(alu_in_b),
        .alu_ctrl(alu_ctrl),
        .result(alu_result),
        .zero(alu_zero)
    );

endmodule
