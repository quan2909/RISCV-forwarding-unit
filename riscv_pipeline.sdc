# ============================================================================
# Timing Constraints for RISC-V Pipeline Processor
# File: riscv_pipeline.sdc
# Target: Cyclone V (5CGXFC7C7F23C8)
# ============================================================================

# Create 50MHz clock on clk input (20ns period)
create_clock -name clk -period 20.000 [get_ports clk]

# Set input/output delays
set_input_delay -clock clk -max 2.0 [get_ports rst_n]
set_input_delay -clock clk -min 0.5 [get_ports rst_n]

set_output_delay -clock clk -max 2.0 [all_outputs]
set_output_delay -clock clk -min 0.5 [all_outputs]
