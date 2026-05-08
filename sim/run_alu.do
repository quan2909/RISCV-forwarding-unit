# ============================================================
# ALU Testbench - ModelSim Script
# do /home/quan/.gemini/antigravity/scratch/riscv_pipeline/sim/run_alu.do
# ============================================================
quit -sim
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/alu.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/tb/tb_alu.v
vsim work.tb_alu -voptargs="+acc"
log -r /*
add wave -divider "=== INPUTS ==="
add wave -label "A"       -radix hex /tb_alu/a
add wave -label "B"       -radix hex /tb_alu/b
add wave -label "ALU_Sel" -radix binary /tb_alu/alu_sel
add wave -divider "=== OUTPUT ==="
add wave -label "Result"  -radix hex /tb_alu/result
run -all
wave zoom full
