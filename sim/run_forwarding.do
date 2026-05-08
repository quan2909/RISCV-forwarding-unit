# ============================================================
# Script chay Forwarding Unit Testbench
# Cach dung: Trong ModelSim, go: do /home/quan/.gemini/antigravity/scratch/riscv_pipeline/sim/run_forwarding.do
# ============================================================

# Quit any existing simulation
quit -sim

# Compile RTL + Testbench
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/rtl/forwarding_unit.v
vlog -vlog01compat -work work /home/quan/.gemini/antigravity/scratch/riscv_pipeline/tb/tb_forwarding_unit.v

# Load simulation
vsim work.tb_forwarding_unit -voptargs="+acc"

# Log all signals to WLF file
log -r /*

# Configure wave display
configure wave -namecolwidth 250
configure wave -valuecolwidth 100
configure wave -signalnamewidth 1
configure wave -timelineunits ns

# Add waves with proper formatting
add wave -divider "===== INPUTS ====="
add wave -label "ID_EX_Rs1" -radix unsigned /tb_forwarding_unit/id_ex_rs1
add wave -label "ID_EX_Rs2" -radix unsigned /tb_forwarding_unit/id_ex_rs2
add wave -label "EX_MEM_Rd" -radix unsigned /tb_forwarding_unit/ex_mem_rd
add wave -label "EX_MEM_RegWEn"             /tb_forwarding_unit/ex_mem_reg_wen
add wave -label "MEM_WB_Rd" -radix unsigned /tb_forwarding_unit/mem_wb_rd
add wave -label "MEM_WB_RegWEn"             /tb_forwarding_unit/mem_wb_reg_wen
add wave -divider "===== OUTPUTS ====="
add wave -label "Forward_A" -radix binary   /tb_forwarding_unit/forward_a
add wave -label "Forward_B" -radix binary   /tb_forwarding_unit/forward_b

# Run simulation
run -all

# Set zoom to show all waveforms
WaveRestoreZoom {0 ps} {13 ns}

# Force wave window update
update
