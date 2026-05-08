# ============================================================================
# ModelSim/QuestaSim Simulation Script
# File: run_sim.do
# Usage in vsim:
#   do run_sim.do forwarding    (chạy test forwarding unit)
#   do run_sim.do pipeline      (chạy test full pipeline)
# ============================================================================

# Get test type from argument (default: forwarding)
if {$argc > 0} {
    set test_type [lindex $argv 0]
} else {
    set test_type "forwarding"
}

# Clean previous compilation
if {[file exists work]} {
    vdel -all -lib work
}

# Create work library
vlib work
vmap work work

# Compile all RTL files
vlog -work work ../rtl/mux2.v
vlog -work work ../rtl/mux4.v
vlog -work work ../rtl/pc.v
vlog -work work ../rtl/imem.v
vlog -work work ../rtl/dmem.v
vlog -work work ../rtl/reg_file.v
vlog -work work ../rtl/alu.v
vlog -work work ../rtl/imm_gen.v
vlog -work work ../rtl/branch_comp.v
vlog -work work ../rtl/control_unit.v
vlog -work work ../rtl/forwarding_unit.v
vlog -work work ../rtl/hazard_detection.v
vlog -work work ../rtl/pipe_reg_if_id.v
vlog -work work ../rtl/pipe_reg_id_ex.v
vlog -work work ../rtl/pipe_reg_ex_mem.v
vlog -work work ../rtl/pipe_reg_mem_wb.v
vlog -work work ../rtl/top_pipeline.v

if {$test_type == "forwarding"} {
    puts "============================================"
    puts "  Running Forwarding Unit Testbench"
    puts "============================================"
    vlog -work work ../tb/tb_forwarding_unit.v
    vsim -novopt work.tb_forwarding_unit
    
    # Add waves for forwarding unit
    add wave -divider "Inputs"
    add wave -radix unsigned /tb_forwarding_unit/id_ex_rs1
    add wave -radix unsigned /tb_forwarding_unit/id_ex_rs2
    add wave -radix unsigned /tb_forwarding_unit/ex_mem_rd
    add wave /tb_forwarding_unit/ex_mem_reg_wen
    add wave -radix unsigned /tb_forwarding_unit/mem_wb_rd
    add wave /tb_forwarding_unit/mem_wb_reg_wen
    add wave -divider "Outputs"
    add wave -radix binary /tb_forwarding_unit/forward_a
    add wave -radix binary /tb_forwarding_unit/forward_b

} elseif {$test_type == "pipeline"} {
    puts "============================================"
    puts "  Running Full Pipeline Testbench"
    puts "============================================"
    vlog -work work ../tb/tb_top_pipeline.v

    # Copy test program to sim directory
    file copy -force ../tb/test_program.mem ./test_program.mem

    vsim -novopt work.tb_top_pipeline
    
    # Add waves for full pipeline
    add wave -divider "Clock & Reset"
    add wave /tb_top_pipeline/clk
    add wave /tb_top_pipeline/rst_n
    
    add wave -divider "IF Stage"
    add wave -radix hex /tb_top_pipeline/uut/pc_current
    add wave -radix hex /tb_top_pipeline/uut/if_inst
    
    add wave -divider "ID Stage"
    add wave -radix hex /tb_top_pipeline/uut/id_inst
    add wave -radix unsigned /tb_top_pipeline/uut/id_rs1_addr
    add wave -radix unsigned /tb_top_pipeline/uut/id_rs2_addr
    add wave -radix unsigned /tb_top_pipeline/uut/id_rd_addr
    
    add wave -divider "EX Stage"
    add wave -radix unsigned /tb_top_pipeline/uut/ex_rs1_addr
    add wave -radix unsigned /tb_top_pipeline/uut/ex_rs2_addr
    add wave -radix unsigned /tb_top_pipeline/uut/ex_rd_addr
    add wave -radix hex /tb_top_pipeline/uut/ex_alu_result
    
    add wave -divider "★ FORWARDING ★"
    add wave -radix binary /tb_top_pipeline/uut/forward_a
    add wave -radix binary /tb_top_pipeline/uut/forward_b
    add wave -radix hex /tb_top_pipeline/uut/ex_fwd_a_data
    add wave -radix hex /tb_top_pipeline/uut/ex_fwd_b_data
    
    add wave -divider "Hazard Detection"
    add wave /tb_top_pipeline/uut/stall
    add wave /tb_top_pipeline/uut/flush_if_id
    add wave /tb_top_pipeline/uut/flush_id_ex
    
    add wave -divider "MEM Stage"
    add wave -radix unsigned /tb_top_pipeline/uut/mem_rd_addr
    add wave /tb_top_pipeline/uut/mem_mem_rw
    add wave -radix hex /tb_top_pipeline/uut/mem_alu_result
    
    add wave -divider "WB Stage"
    add wave -radix unsigned /tb_top_pipeline/uut/wb_rd_addr
    add wave /tb_top_pipeline/uut/wb_reg_wen
    add wave -radix hex /tb_top_pipeline/uut/wb_data
    
    add wave -divider "Register File"
    add wave -radix decimal /tb_top_pipeline/uut/u_reg_file/regs
}

# Run simulation
run -all

# Zoom to fit
wave zoom full
