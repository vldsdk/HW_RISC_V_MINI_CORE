module riscv_mini_core_tb;
    import riscv_mini_pkg::*;

    // 1. Sigals
    logic clk;
    logic rst_n;
    logic [31:0] pc_debug;
    logic [31:0] alu_result;

    // 2. DUT
    riscv_mini_core dut (
        .clk          (clk),
        .rst_n        (rst_n),
        .pc_debug     (pc_debug),
        .alu_result_debug (alu_result)
    );

    // 3. Clock Generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // 4. Test Sequence
    initial begin

        $dumpfile("core_test.vcd");
        $dumpvars(0, riscv_mini_core_tb);

        // Reset
        rst_n = 0;
        #20;
        rst_n = 1;

        $display("--- Start Simulation ---");

        // 1: Fetch ADDI x1, 10
        wait_cycles(1);
        check_reg(1, 10);

        // 2: Fetch ADDI x2, 5
        wait_cycles(1);
        check_reg(2, 5);

        // Takt 3: Fetch ADD x3, x1, x2
        wait_cycles(1);
        check_reg(3, 15);

        // Takt 4: Fetch SUB x4, x1, x2
        wait_cycles(1);
        check_reg(4, 5);

        $display("--- Test Passed! All instructions executed correctly. ---");
        $finish;
    end

    // wait
    task automatic wait_cycles(int n);
        repeat(n) @(posedge clk);
    endtask

    // eval (Backdoor access)
    task automatic check_reg(input int addr, input int expected);

        logic [31:0] actual;
        actual = dut.u_regfile.regs[addr];

        if (actual === expected) begin
            $display("[PASS] Time:%0t | x%0d = %0d (Expected: %0d)",$time, addr, actual, expected);
        end else begin
            $display("[FAIL] Time:%0t | x%0d = %0d (Expected: %0d)",$time, addr, actual, expected);
            $stop;
        end
    endtask

endmodule
