// Linter directives
//`include "../includes/riscv_mini_pkg.sv"
//`include "riscv_mini_pkg.sv"

module alu
  import riscv_mini_pkg::*;
(
  input  logic [31:0]    op_a,
  input  logic [31:0]    op_b,
  input  alu_op_t        alu_op,
  output logic [31:0]    result,
  output logic           zero
);

  always_comb begin
    result = '0;

    case (alu_op)
      ALU_ADD:  result = op_a + op_b;
      ALU_SUB:  result = op_a - op_b;
      ALU_AND:  result = op_a & op_b;
      ALU_OR:   result = op_a | op_b;
      ALU_XOR:  result = op_a ^ op_b;
      ALU_SLL:  result = op_a << op_b[4:0];  // Shift Left Logical
      ALU_SRL:  result = op_a >> op_b[4:0];  // Shift Right Logical
      ALU_SRA:  result = $signed(op_a) >>> op_b[4:0]; // Arithmetic
      ALU_SLT:  result = ($signed(op_a) < $signed(op_b)) ? 32'd1 : 32'd0;
      ALU_SLTU: result = (op_a < op_b) ? 32'd1 : 32'd0;
      default:  result = '0;
    endcase
  end

  assign zero = (result == 32'd0);

endmodule
