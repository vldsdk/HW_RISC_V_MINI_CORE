module decode
  import riscv_mini_pkg::*;
(
    // Outputs from Fetch Stage
    input  logic [31:0] instr,
    input  logic [31:0] pc,

    // Outputs to Register File (Read Addresses)
    output logic [4:0]  rs1_addr,
    output logic [4:0]  rs2_addr,

    // Outputs to Execute Stage & Writeback
    output logic [4:0]  rd_addr,     // Destination Address
    output logic [31:0] imm,         // Extended constant (Immediate)
    output logic        reg_write,   // Write Enable for Register File
    output logic        mem_write,   // Write Enable for Data Memory
    output logic        mem_read,    // Read Enable for Data Memory
    // ALU Control
    output alu_op_t     alu_op,      // Operation (ADD, SUB, XOR...)
    output logic        op_a_sel,    // 0 = RS1, 1 = PC
    output logic        op_b_sel     // 0 = RS2, 1 = Immediate
);

    opcode_t opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    // Slicing
    assign opcode   = opcode_t'(instr[6:0]);
    assign rd_addr  = instr[11:7];
    assign funct3   = instr[14:12];
    assign rs1_addr = instr[19:15];
    assign rs2_addr = instr[24:20];
    assign funct7   = instr[31:25];

    // --- Immediate Generator ---
    always_comb begin
        case (opcode)
            OP_LUI, OP_AUIPC: // U-Type
                imm = {instr[31:12], 12'b0};

            OP_JAL: // J-Type
                imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

            OP_BRANCH: // B-Type
                imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};

            OP_STORE: // S-Type
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            default: // I-Type (Default)
                imm = {{20{instr[31]}}, instr[31:20]};
        endcase
    end

    // --- Control Unit (Decoder) ---
    always_comb begin
        // Default values (Safe state)
        reg_write = 1'b0;
        mem_write = 1'b0;
        mem_read  = 1'b0;
        alu_op    = ALU_ADD;
        op_a_sel  = 1'b0; // Default RS1
        op_b_sel  = 1'b0; // Default RS2

        case (opcode)
            OP_REG: begin // R-Type
                reg_write = 1'b1;
                op_b_sel  = 1'b0; // RS2

                case (funct3)
                    3'b000: alu_op = (funct7[5]) ? ALU_SUB : ALU_ADD;
                    3'b001: alu_op = ALU_SLL;
                    3'b010: alu_op = ALU_SLT;
                    3'b011: alu_op = ALU_SLTU;
                    3'b100: alu_op = ALU_XOR;
                    3'b101: alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    3'b110: alu_op = ALU_OR;
                    3'b111: alu_op = ALU_AND;
                    default: alu_op = ALU_ADD;
                endcase
            end

            OP_IMM: begin // I-Type
                reg_write = 1'b1;
                op_b_sel  = 1'b1; // Immediate

                case (funct3)
                    3'b000: alu_op = ALU_ADD;
                    3'b010: alu_op = ALU_SLT;
                    3'b011: alu_op = ALU_SLTU;
                    3'b100: alu_op = ALU_XOR;
                    3'b110: alu_op = ALU_OR;
                    3'b111: alu_op = ALU_AND;
                    3'b001: alu_op = ALU_SLL;
                    3'b101: alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    default: alu_op = ALU_ADD;
                endcase
            end

            OP_LOAD: begin
                reg_write = 1'b1;
                mem_read  = 1'b1;
                op_b_sel  = 1'b1; // Addr = RS1 + Imm
                alu_op    = ALU_ADD;
            end

            OP_STORE: begin
                mem_write = 1'b1;
                op_b_sel  = 1'b1; // Addr = RS1 + Imm
                alu_op    = ALU_ADD;
            end

            OP_LUI: begin
                reg_write = 1'b1;
                op_b_sel  = 1'b1; // Imm
                // Poznámka: LUI vyžaduje, aby op_a bola 0.
                // Zatiaľ to necháme takto, vyriešime v ALU Muxoch.
                alu_op    = ALU_ADD;
            end

            OP_AUIPC: begin
                reg_write = 1'b1;
                op_a_sel  = 1'b1; // PC
                op_b_sel  = 1'b1; // Imm
                alu_op    = ALU_ADD;
            end

            OP_BRANCH: begin
                op_b_sel = 1'b0; // RS1 vs RS2
                alu_op   = ALU_SUB; // Compare
                // Branch decision sa rieši vo Fetch unit
            end

            OP_JAL: begin
                reg_write = 1'b1;
                op_a_sel  = 1'b1; // PC
                // Skok sa rieši vo Fetch unit, tu len pripravujeme návratovú adresu
            end

            OP_JALR: begin
                reg_write = 1'b1;
                op_a_sel  = 1'b1; // PC
                // Podobne ako JAL
            end

            default: begin
                // Invalid opcode - keep default safe state
            end
        endcase
    end

endmodule
