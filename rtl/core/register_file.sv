module register_file (
    input  logic        clk,
    input  logic        rst_n,      // Asynchrónny reset (active low)

    // Read Port 1
    input  logic [4:0]  rs1_addr,
    output logic [31:0] rs1_data,

    // Read Port 2
    input  logic [4:0]  rs2_addr,
    output logic [31:0] rs2_data,

    // Write Port
    input  logic [4:0]  rd_addr,
    input  logic [31:0] rd_data,
    input  logic        rd_wr_en
);

    parameter integer REG_COUNT = 32;

    // 32 x 32bits registers
    logic [31:0] regs [REG_COUNT];

    logic [31:0] x1_ra;
    logic [31:0] x2_sp;
    logic [31:0] x3_gp;
    logic [31:0] x4_tp;

    assign x1_ra = regs[1];
    assign x2_sp = regs[2];
    assign x3_gp = regs[3];
    assign x4_tp = regs[4];

    // --- Write Logic (Synchronous) ---
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // Clear on reset
            for (int i = 0; i < REG_COUNT; i++) begin
                regs[i] <= 32'b0;
            end
        end else begin
            // Write Enable
            if (rd_wr_en && (rd_addr != 5'd0)) begin
                regs[rd_addr] <= rd_data;
            end
        end
    end

    // --- Read Logic (Asynchronous / Combinational) ---

    // Reading from Reg0 has to return 0
    assign rs1_data = (rs1_addr == 5'd0) ? 32'b0 : regs[rs1_addr];
    assign rs2_data = (rs2_addr == 5'd0) ? 32'b0 : regs[rs2_addr];

endmodule
