# ============================================================================
# Makefile for simulation with Icarus Verilog (iverilog)
# Alternative to ModelSim for local testing
# ============================================================================

# Source files
RTL_DIR = rtl
TB_DIR  = tb
SIM_DIR = sim

RTL_SRCS = $(wildcard $(RTL_DIR)/*.v)

# Targets
.PHONY: all forwarding pipeline clean

all: forwarding

# Test Forwarding Unit only
forwarding:
	@echo "============================================"
	@echo "  Compiling Forwarding Unit Testbench"
	@echo "============================================"
	iverilog -o $(SIM_DIR)/forwarding_tb \
		$(RTL_DIR)/forwarding_unit.v \
		$(TB_DIR)/tb_forwarding_unit.v
	@echo "  Running simulation..."
	cd $(SIM_DIR) && vvp forwarding_tb
	@echo "  Waveform saved to $(SIM_DIR)/forwarding_unit.vcd"

# Test Full Pipeline
pipeline:
	@echo "============================================"
	@echo "  Compiling Full Pipeline Testbench"
	@echo "============================================"
	cp $(TB_DIR)/test_program.mem $(SIM_DIR)/
	iverilog -o $(SIM_DIR)/pipeline_tb \
		$(RTL_SRCS) \
		$(TB_DIR)/tb_top_pipeline.v
	@echo "  Running simulation..."
	cd $(SIM_DIR) && vvp pipeline_tb
	@echo "  Waveform saved to $(SIM_DIR)/top_pipeline.vcd"

# Clean generated files
clean:
	rm -f $(SIM_DIR)/*.vcd $(SIM_DIR)/*_tb $(SIM_DIR)/test_program.mem
	rm -rf $(SIM_DIR)/work
