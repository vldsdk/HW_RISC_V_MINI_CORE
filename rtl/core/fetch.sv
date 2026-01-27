module fetch
  import riscv_mini_pkg::*;
(
    input  logic        clk,
    input  logic        rst_n,

    // --- Control Signals ---
    input  logic        pc_src,      // 0 = PC+4, 1 = Jump to pc_target (Branch/Jal Taken)
    input  logic [31:0] pc_target,   // Destination address for Branch/Jump
    input  logic        stall,       // 1 = Pause PC (Hazard / Wait for Mem)

    // --- Memory Interface ---
    output logic [31:0] imem_addr,   // Address to send to instruction memory
    // --- Pipeline Interface (To Decode) ---
    output logic [31:0] pc_out,      // Current PC (passed to next stage)
    output logic [31:0] pc_plus_4    // PC + 4 (return address for JAL/JALR)
);

    logic [31:0] pc_reg;
    logic [31:0] pc_next;

    // 1. Next PC Logic (Multiplexor)
    always_comb begin
        if (stall) begin
            pc_next = pc_reg;
        end else if (pc_src) begin
            pc_next = pc_target;
        end else begin
            pc_next = pc_reg + 32'd4;
        end
    end

    // 2. PC Register (Sequential Logic)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_reg <= 32'b0;
        end else begin
            pc_reg <= pc_next;
        end
    end

    // 3. Outputs
    assign imem_addr = pc_reg;
    assign pc_out    = pc_reg;
    assign pc_plus_4 = pc_reg + 32'd4; // PC + 4,

endmodule
