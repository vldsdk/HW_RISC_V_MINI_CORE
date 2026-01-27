module riscv_mini_core
  import riscv_mini_pkg::*;
(
    input  logic        clk,
    input  logic        rst_n,

    // Debug Outputs
    output logic [31:0] pc_debug,
    output logic [31:0] alu_result_debug
);

    // =========================================================================
    // 1. SIGNALS (WIRES)
    // =========================================================================

    // --- IF (Instruction Fetch) Signals ---
    logic [31:0] if_pc;
    logic [31:0] if_instr;
    logic [31:0] if_pc_plus_4;

    // --- ID (Instruction Decode) Signals ---
    logic [4:0]  id_rs1_addr, id_rs2_addr, id_rd_addr;
    logic [31:0] id_imm;
    logic        id_reg_write, id_mem_write, id_mem_read;
    alu_op_t     id_alu_op;
    logic        id_op_a_sel, id_op_b_sel;

    logic [31:0] rf_rdata1, rf_rdata2; // Outputs from Register File

    // --- EX (Execute) Signals ---
    logic [31:0] ex_op_a, ex_op_b;
    logic [31:0] ex_alu_result;
    logic        ex_zero;

    // --- MEM (Memory) Signals ---
    logic [31:0] mem_rdata;

    // --- WB (Writeback) Signals ---
    logic [31:0] wb_data;

    // =========================================================================
    // 2. INSTANTIATION OF MODULES
    // =========================================================================

    // --- FETCH STAGE ---
    fetch u_fetch (
        .clk       (clk),
        .rst_n     (rst_n),
        // Zatiaľ jednoduché skoky: Ak je Zero=1 a Branch inštrukcia (nie je tu zatiaľ branch logika)
        // Toto doriešime neskôr, zatiaľ hardwire na 0
        .pc_src    (1'b0),
        .pc_target (ex_alu_result), // Skok sa počíta v ALU (PC + Imm)
        .stall     (1'b0),
        .imem_addr (if_pc),
        .pc_out    (pc_debug),
        .pc_plus_4 (if_pc_plus_4)
    );

    // --- MEMORY (UNIFIED INSTRUCTION & DATA) ---
    dual_port_memory #(
        .DEPTH(1024),
        .INIT_FILE("c:/Users/vldse/GIT-Projects/HW_RISC_V_MINI_CORE/firmware.hex")
    ) u_mem (
        .clk     (clk),
        .rst_n   (rst_n),

        // Port A: Instruction Fetch
        .req_a   (1'b1),
        .addr_a  (if_pc),
        .rdata_a (if_instr),

        // Port B: Data Access (Load / Store)
        .req_b   (id_mem_read | id_mem_write),
        .we_b    (id_mem_write),
        .be_b    (4'b1111),        // Option - full word access
        .addr_b  (ex_alu_result),  // Addess from ALU
        .wdata_b (rf_rdata2),      // Data from RS2
        .rdata_b (mem_rdata)
    );

    // --- DECODE STAGE ---
    decode u_decode (
        .instr       (if_instr),
        .pc          (if_pc),

        .rs1_addr    (id_rs1_addr),
        .rs2_addr    (id_rs2_addr),
        .rd_addr     (id_rd_addr),
        .imm         (id_imm),

        .reg_write   (id_reg_write),
        .mem_write   (id_mem_write),
        .mem_read    (id_mem_read),
        .alu_op      (id_alu_op),
        .op_a_sel    (id_op_a_sel),
        .op_b_sel    (id_op_b_sel)
    );

    // --- REGISTER FILE ---
    register_file u_regfile (
        .clk      (clk),
        .rst_n    (rst_n),

        .rs1_addr (id_rs1_addr),
        .rs1_data (rf_rdata1),

        .rs2_addr (id_rs2_addr),
        .rs2_data (rf_rdata2),

        .rd_addr  (id_rd_addr),
        .rd_data  (wb_data),    // Data from Writeback stage
        .rd_wr_en (id_reg_write)
    );

    // --- EXECUTE STAGE ---

    // Mux for Operand A (RS1 vs PC)
    assign ex_op_a = (id_op_a_sel == 1'b0) ? rf_rdata1 : if_pc;

    // Mux for Operand B (RS2 vs Immediate)
    assign ex_op_b = (id_op_b_sel == 1'b0) ? rf_rdata2 : id_imm;

    alu u_alu (
        .op_a     (ex_op_a),
        .op_b     (ex_op_b),
        .alu_op   (id_alu_op),
        .result   (ex_alu_result),
        .zero     (ex_zero)
    );

    assign alu_result_debug = ex_alu_result;

    // --- WRITEBACK STAGE ---

    // Mux pre Writeback data
    // If Load instruction, write data from memory, else from ALU
    assign wb_data = (id_mem_read) ? mem_rdata : ex_alu_result;

endmodule
