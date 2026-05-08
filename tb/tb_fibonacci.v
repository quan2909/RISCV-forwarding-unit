//============================================================================
// Testbench: tb_fibonacci
// Description: Tính dãy Fibonacci F(0)..F(9) trên pipeline processor
//              Demo Forwarding Unit hoạt động với chuỗi phụ thuộc dữ liệu
//============================================================================
`timescale 1ns/1ps

module tb_fibonacci;

    reg clk, rst_n;
    localparam CLK_PERIOD = 10;

    // Debug outputs
    wire [31:0] debug_pc, debug_inst, debug_alu_result, debug_wb_data;
    wire [4:0]  debug_wb_rd;
    wire        debug_wb_wen;
    wire [1:0]  debug_forward_a, debug_forward_b;
    wire        debug_stall;

    // Instantiate processor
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

    // Clock
    initial begin clk = 0; forever #(CLK_PERIOD/2) clk = ~clk; end

    // Fibonacci expected values
    integer fib [0:9];
    integer i, errors;

    initial begin
        fib[0]=0; fib[1]=1; fib[2]=1; fib[3]=2; fib[4]=3;
        fib[5]=5; fib[6]=8; fib[7]=13; fib[8]=21; fib[9]=34;
    end

    // Monitor
    integer cycle_count;
    integer fwd_a_count, fwd_b_count, stall_count;

    always @(posedge clk) begin
        if (rst_n) begin
            cycle_count = cycle_count + 1;

            // Count forwarding events
            if (debug_forward_a != 2'b00) fwd_a_count = fwd_a_count + 1;
            if (debug_forward_b != 2'b00) fwd_b_count = fwd_b_count + 1;
            if (debug_stall) stall_count = stall_count + 1;

            // Log write-backs
            if (debug_wb_wen && debug_wb_rd != 0)
                $display("  Cycle %3d: x%-2d <= %0d (0x%h) | FwdA=%b FwdB=%b Stall=%b",
                         cycle_count, debug_wb_rd, debug_wb_data, debug_wb_data,
                         debug_forward_a, debug_forward_b, debug_stall);
        end
    end

    // Main test
    initial begin
        $display("");
        $display("╔══════════════════════════════════════════════════════════╗");
        $display("║     FIBONACCI SEQUENCE - PIPELINE FORWARDING TEST      ║");
        $display("╠══════════════════════════════════════════════════════════╣");
        $display("║  F(0)=0, F(1)=1, F(2)=1, F(3)=2, F(4)=3, F(5)=5     ║");
        $display("║  F(6)=8, F(7)=13, F(8)=21, F(9)=34                   ║");
        $display("╚══════════════════════════════════════════════════════════╝");
        $display("");

        // Init counters
        cycle_count = 0;
        fwd_a_count = 0;
        fwd_b_count = 0;
        stall_count = 0;
        errors = 0;

        // Reset
        rst_n = 0;
        #(CLK_PERIOD * 3);
        rst_n = 1;

        // Run enough cycles for all instructions
        #(CLK_PERIOD * 35);

        // ============================================================
        // Verify Fibonacci results
        // ============================================================
        $display("");
        $display("╔══════════════════════════════════════════════════════════╗");
        $display("║                 FIBONACCI RESULTS                      ║");
        $display("╠══════════════════════════════════════════════════════════╣");

        // Check registers x1..x10 = F(0)..F(9)
        for (i = 0; i < 10; i = i + 1) begin
            if (uut.u_reg_file.regs[i+1] == fib[i])
                $display("║  x%-2d = %3d  (F(%0d) = %3d)  ✓ CORRECT              ║",
                         i+1, uut.u_reg_file.regs[i+1], i, fib[i]);
            else begin
                $display("║  x%-2d = %3d  (F(%0d) = %3d)  ✗ WRONG! Expected %3d  ║",
                         i+1, uut.u_reg_file.regs[i+1], i, fib[i], fib[i]);
                errors = errors + 1;
            end
        end

        // Check x11 = 34 (loaded from memory)
        if (uut.u_reg_file.regs[11] == 34)
            $display("║  x11 = %3d  (LW from MEM)   ✓ CORRECT              ║", uut.u_reg_file.regs[11]);
        else begin
            $display("║  x11 = %3d  (LW from MEM)   ✗ WRONG! Expected 34   ║", uut.u_reg_file.regs[11]);
            errors = errors + 1;
        end

        // Check x12 = 68 (load-use hazard test)
        if (uut.u_reg_file.regs[12] == 68)
            $display("║  x12 = %3d  (Load-Use Test)  ✓ CORRECT              ║", uut.u_reg_file.regs[12]);
        else begin
            $display("║  x12 = %3d  (Load-Use Test)  ✗ WRONG! Expected 68   ║", uut.u_reg_file.regs[12]);
            errors = errors + 1;
        end

        // Check memory (stored Fibonacci values)
        $display("╠══════════════════════════════════════════════════════════╣");
        $display("║               MEMORY CONTENTS                          ║");
        $display("╠══════════════════════════════════════════════════════════╣");
        $display("║  MEM[0]  = %3d  (F(0))                                 ║", uut.u_dmem.mem[0]);
        $display("║  MEM[1]  = %3d  (F(1))                                 ║", uut.u_dmem.mem[1]);
        $display("║  MEM[2]  = %3d  (F(2))                                 ║", uut.u_dmem.mem[2]);
        $display("║  MEM[3]  = %3d  (F(3))                                 ║", uut.u_dmem.mem[3]);
        $display("║  MEM[4]  = %3d  (F(4))                                 ║", uut.u_dmem.mem[4]);
        $display("║  MEM[5]  = %3d  (F(9))                                 ║", uut.u_dmem.mem[5]);

        // Summary
        $display("╠══════════════════════════════════════════════════════════╣");
        $display("║               FORWARDING STATISTICS                    ║");
        $display("╠══════════════════════════════════════════════════════════╣");
        $display("║  Total cycles:          %3d                             ║", cycle_count);
        $display("║  Forward A events:      %3d                             ║", fwd_a_count);
        $display("║  Forward B events:      %3d                             ║", fwd_b_count);
        $display("║  Stall cycles:          %3d                             ║", stall_count);
        $display("╠══════════════════════════════════════════════════════════╣");

        if (errors == 0)
            $display("║  ★★★ ALL FIBONACCI VALUES CORRECT ★★★                ║");
        else
            $display("║  ✗✗✗ %0d ERRORS FOUND ✗✗✗                             ║", errors);

        $display("╚══════════════════════════════════════════════════════════╝");
        $display("");

        $finish;
    end

    // VCD waveform
    initial begin
        $dumpfile("fibonacci.vcd");
        $dumpvars(0, tb_fibonacci);
    end

endmodule
