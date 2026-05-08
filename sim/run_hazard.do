# ============================================================
# Hazard Detection Testbench - ModelSim Script
# do /home/quan/.gemini/antigravity/scratch/riscv_pipeline/sim/run_hazard.do
# ============================================================
quit -sim
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/hazard_detection.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/tb/tb_hazard_detection.v
vsim work.tb_hazard_detection -voptargs="+acc"
log -r /*
add wave -divider "=== INPUTS ==="
add wave -label "ID_EX_Rd"     -radix unsigned /tb_hazard_detection/id_ex_rd
add wave -label "ID_EX_WBSel"  -radix binary   /tb_hazard_detection/id_ex_wb_sel
add wave -label "ID_EX_RegWEn"                  /tb_hazard_detection/id_ex_reg_wen
add wave -label "IF_ID_Rs1"    -radix unsigned /tb_hazard_detection/if_id_rs1
add wave -label "IF_ID_Rs2"    -radix unsigned /tb_hazard_detection/if_id_rs2
add wave -divider "=== OUTPUTS ==="
add wave -label "Stall"                         /tb_hazard_detection/stall
add wave -label "Flush_ID_EX"                   /tb_hazard_detection/flush_id_ex
run -all
wave zoom full
