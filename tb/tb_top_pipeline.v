//============================================================================
// Testbench: tb_top_pipeline
// Description: Full pipeline processor testbench
//              Tests forwarding with actual RISC-V instructions
//============================================================================
`timescale 1ns/1ps

module tb_top_pipeline;

    // Clock and Reset
    reg clk;
    reg rst_n;

    // Clock period: 10ns (100MHz)
    localparam CLK_PERIOD = 10;

    // Debug output wires
    wire [31:0] debug_pc;
    wire [31:0] debug_inst;
    wire [31:0] debug_alu_result;
    wire [31:0] debug_wb_data;
    wire [4:0]  debug_wb_rd;
    wire        debug_wb_wen;
    wire [1:0]  debug_forward_a;
    wire [1:0]  debug_forward_b;
    wire        debug_stall;

    // Instantiate Top-Level Processor
    riscv_pipeline uut (
        .clk              (clk),
        .rst_n            (rst_n),
        .debug_pc         (debug_pc),
        .debug_inst       (debug_inst),
        .debug_alu_result (debug_alu_result),
        .debug_wb_data    (debug_wb_data),
        .debug_wb_rd      (debug_wb_rd),
        .debug_wb_wen     (debug_wb_wen),
        .debug_forward_a  (debug_forward_a),
        .debug_forward_b  (debug_forward_b),
        .debug_stall      (debug_stall)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // Monitor forwarding signals
    wire [1:0] fwd_a = debug_forward_a;
    wire [1:0] fwd_b = debug_forward_b;

    // Monitor pipeline stages via debug ports and hierarchy access
    wire [31:0] pc      = debug_pc;
    wire [31:0] if_inst = debug_inst;
    wire [4:0]  ex_rs1  = uut.ex_rs1_addr;
    wire [4:0]  ex_rs2  = uut.ex_rs2_addr;
    wire [4:0]  ex_rd   = uut.ex_rd_addr;
    wire [4:0]  mem_rd  = uut.mem_rd_addr;
    wire [4:0]  wb_rd   = debug_wb_rd;
    wire        stall_sig = debug_stall;

    integer cycle_count;

    // Display header
    initial begin
        $display("==========================================================================");
        $display(" RISC-V 5-Stage Pipeline Processor - Full Integration Test");
        $display("==========================================================================");
        $display("");
        $display("Cycle | PC       | IF Inst    | EX(rs1,rs2,rd) | MEM(rd) | WB(rd) | FwdA | FwdB | Stall");
        $display("------+----------+------------+-----------------+---------+--------+------+------+------");
    end

    // Monitor each clock cycle
    always @(posedge clk) begin
        if (rst_n) begin
            cycle_count = cycle_count + 1;
            $display(" %3d  | %h | %h |  (%2d, %2d, %2d)  |  (%2d)   |  (%2d)  |  %b   |  %b   |  %b",
                     cycle_count, pc, if_inst,
                     ex_rs1, ex_rs2, ex_rd,
                     mem_rd, wb_rd,
                     fwd_a, fwd_b, stall_sig);

            // Display forwarding events
            if (fwd_a == 2'b10)
                $display("       >>> FORWARDING: EX/MEM -> ALU Input A (rs1=x%0d from MEM rd=x%0d)", ex_rs1, mem_rd);
            if (fwd_a == 2'b01)
                $display("       >>> FORWARDING: MEM/WB -> ALU Input A (rs1=x%0d from WB rd=x%0d)", ex_rs1, wb_rd);
            if (fwd_b == 2'b10)
                $display("       >>> FORWARDING: EX/MEM -> ALU Input B (rs2=x%0d from MEM rd=x%0d)", ex_rs2, mem_rd);
            if (fwd_b == 2'b01)
                $display("       >>> FORWARDING: MEM/WB -> ALU Input B (rs2=x%0d from WB rd=x%0d)", ex_rs2, wb_rd);
            if (stall_sig)
                $display("       >>> STALL: Load-use hazard detected!");
        end
    end

    // Test sequence
    initial begin
        // Initialize
        cycle_count = 0;
        rst_n = 0;

        // Reset for 2 cycles
        #(CLK_PERIOD * 2);
        rst_n = 1;

        // Run for enough cycles to process all instructions
        #(CLK_PERIOD * 30);

        // Display final register file contents
        $display("");
        $display("==========================================================================");
        $display(" Final Register File Contents:");
        $display("==========================================================================");
        // Access internal register file
        $display("  x0  = %h (should always be 0)", uut.u_reg_file.regs[0]);
        $display("  x1  = %h", uut.u_reg_file.regs[1]);
        $display("  x2  = %h", uut.u_reg_file.regs[2]);
        $display("  x3  = %h", uut.u_reg_file.regs[3]);
        $display("  x4  = %h", uut.u_reg_file.regs[4]);
        $display("  x5  = %h", uut.u_reg_file.regs[5]);
        $display("  x6  = %h", uut.u_reg_file.regs[6]);
        $display("  x7  = %h", uut.u_reg_file.regs[7]);
        $display("  x8  = %h", uut.u_reg_file.regs[8]);
        $display("  x9  = %h", uut.u_reg_file.regs[9]);
        $display("  x10 = %h", uut.u_reg_file.regs[10]);

        $display("");
        $display("==========================================================================");
        $display(" Test Complete!");
        $display("==========================================================================");

        $finish;
    end

    // Generate VCD waveform
    initial begin
        $dumpfile("top_pipeline.vcd");
        $dumpvars(0, tb_top_pipeline);
    end

endmodule
