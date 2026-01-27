# 1. Open working LIB
vlib work
vmap work work

# 2. Compile Package
vlog -sv -work work ../rtl/includes/riscv_mini_pkg.sv

# 3. Compile ALU
vlog -sv -work work ../rtl/core/alu.sv

# 4. Test bench
# vsim -voptargs=+acc work.alu

# DONE
echo "DONE!"