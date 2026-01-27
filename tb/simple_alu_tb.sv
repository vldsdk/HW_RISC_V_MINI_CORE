module simple_alu_tb;
  // Dôležité: ŽIADNY `include, iba import!
  // Icarus Verilog nájde balíček vďaka nastaveniu v teroshdl.yaml
  import riscv_mini_pkg::*;

  logic [31:0] a, b;
  alu_op_t     op;
  logic [31:0] res;
  logic        zero;

  // Inštancia ALU (DUT - Design Under Test)
  alu dut (
    .op_a_i   (a),
    .op_b_i   (b),
    .alu_op_i (op),
    .result_o (res),
    .zero_o   (zero)
  );

  initial begin
    // Nastavenie pre GTKWave
    $dumpfile("alu_test.vcd");
    $dumpvars(0, simple_alu_tb);

    $display("--- Start ALU Test ---");

    // 1. Test: ADD (10 + 5)
    a = 32'd10;
    b = 32'd5;
    op = ALU_ADD;
    #10; // Počkáme 10 časových jednotiek
    $display("ADD: %0d + %0d = %0d (Zero: %b)", a, b, res, zero);

    // 2. Test: SUB (20 - 5)
    a = 32'd20;
    b = 32'd5;
    op = ALU_SUB;
    #10;
    $display("SUB: %0d - %0d = %0d (Zero: %b)", a, b, res, zero);

    // 3. Test: SLT (Set Less Than) - 10 < 20 ? (Mal by byť 1)
    a = 32'd10;
    b = 32'd20;
    op = ALU_SLT;
    #10;
    $display("SLT: %0d < %0d = %0d", a, b, res);

    // 4. Test: ZERO flag (5 - 5)
    a = 32'd5;
    b = 32'd5;
    op = ALU_SUB;
    #10;
    $display("ZERO CHECK: %0d - %0d = %0d (Zero: %b)", a, b, res, zero);

    $display("--- End ALU Test ---");
    $finish;
  end

endmodule
