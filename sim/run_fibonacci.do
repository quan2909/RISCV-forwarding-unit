# ============================================================
# Fibonacci Testbench - ModelSim Script
# Cach dung: do /home/quan/.gemini/antigravity/scratch/riscv_pipeline/sim/run_fibonacci.do
# ============================================================

quit -sim

# Copy fibonacci program to working directory
file copy -force /home/quan/.gemini/antigravity/scratch/riscv_pipeline/tb/fibonacci.mem ./test_program.mem

# Compile all RTL
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/forwarding_unit.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/hazard_detection.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/alu.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/control_unit.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/imm_gen.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/branch_comp.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/reg_file.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/mux2.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/mux4.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/pc.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/imem.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/dmem.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/pipe_reg_if_id.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/pipe_reg_id_ex.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/pipe_reg_ex_mem.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/pipe_reg_mem_wb.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/top_pipeline.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/tb/tb_fibonacci.v

# Load simulation
vsim work.tb_fibonacci -voptargs="+acc"

# Log signals
log -r /*

# Add waves
add wave -divider "=== CLOCK & RESET ==="
add wave /tb_fibonacci/clk
add wave /tb_fibonacci/rst_n

add wave -divider "=== PIPELINE ==="
add wave -label "PC"       -radix hex /tb_fibonacci/debug_pc
add wave -label "Inst"     -radix hex /tb_fibonacci/debug_inst
add wave -label "ALU_Out"  -radix dec /tb_fibonacci/debug_alu_result

add wave -divider "=== WRITE BACK ==="
add wave -label "WB_Data"  -radix dec /tb_fibonacci/debug_wb_data
add wave -label "WB_Rd"    -radix unsigned /tb_fibonacci/debug_wb_rd
add wave -label "WB_WEn"   /tb_fibonacci/debug_wb_wen

add wave -divider "=== FORWARDING ==="
add wave -label "Forward_A" -radix binary /tb_fibonacci/debug_forward_a
add wave -label "Forward_B" -radix binary /tb_fibonacci/debug_forward_b
add wave -label "Stall"     /tb_fibonacci/debug_stall

# Run
run -all
wave zoom full
