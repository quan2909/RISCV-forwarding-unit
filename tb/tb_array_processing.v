//============================================================================
// Testbench: tb_array_processing
// Description: Bai toan thuc te - Xu ly mang so nguyen
//   - Khoi tao mang A[5] = {10, 25, 30, 15, 20}
//   - Luu vao memory, doc lai (load-use hazards)
//   - Tinh tong, hieu, gap doi
//   - Kiem tra ket qua tu dong
//
// Day la testbench kiem tra forwarding + hazard detection
// trong tinh huong thuc te voi nhieu load → use lien tiep
//============================================================================
`timescale 1ns/1ps

module tb_array_processing;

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

    integer cycle_count, errors;
    integer fwd_a_count, fwd_b_count, stall_count;

    // Count forwarding/stall events
    always @(posedge clk) begin
        if (rst_n) begin
            cycle_count = cycle_count + 1;
            if (debug_forward_a != 2'b00) fwd_a_count = fwd_a_count + 1;
            if (debug_forward_b != 2'b00) fwd_b_count = fwd_b_count + 1;
            if (debug_stall) stall_count = stall_count + 1;

            if (debug_wb_wen && debug_wb_rd != 0)
                $display("  [Cycle %3d] WB: x%-2d = %-5d | FwdA=%b FwdB=%b %s%s",
                    cycle_count, debug_wb_rd, debug_wb_data,
                    debug_forward_a, debug_forward_b,
                    (debug_forward_a != 0 || debug_forward_b != 0) ? "<< FORWARD" : "",
                    debug_stall ? " << STALL" : "");
        end
    end

    // Verification task
    task verify_reg;
        input [4:0]  reg_num;
        input [31:0] expected;
        input [8*30-1:0] description;
    begin
        if (uut.u_reg_file.regs[reg_num] == expected) begin
            $display("  PASS: x%-2d = %-5d  %s", reg_num, uut.u_reg_file.regs[reg_num], description);
        end else begin
            $display("  FAIL: x%-2d = %-5d  %s (expected %0d)", reg_num, uut.u_reg_file.regs[reg_num], description, expected);
            errors = errors + 1;
        end
    end
    endtask

    task verify_mem;
        input [31:0] addr_word;
        input [31:0] expected;
        input [8*30-1:0] description;
    begin
        if (uut.u_dmem.mem[addr_word] == expected) begin
            $display("  PASS: MEM[%2d] = %-5d  %s", addr_word, uut.u_dmem.mem[addr_word], description);
        end else begin
            $display("  FAIL: MEM[%2d] = %-5d  %s (expected %0d)", addr_word, uut.u_dmem.mem[addr_word], description, expected);
            errors = errors + 1;
        end
    end
    endtask

    // Main test
    initial begin
        $display("");
        $display("================================================================");
        $display("  ARRAY PROCESSING - REALISTIC PIPELINE TEST");
        $display("================================================================");
        $display("  Program: Initialize array A[5] = {10, 25, 30, 15, 20}");
        $display("           Store to memory, load back, compute sum/diff/double");
        $display("           Tests: load-use hazards, EX/MEM + MEM/WB forwarding");
        $display("================================================================");
        $display("");

        // Init
        cycle_count = 0; errors = 0;
        fwd_a_count = 0; fwd_b_count = 0; stall_count = 0;

        // Reset
        rst_n = 0;
        #(CLK_PERIOD * 3);
        rst_n = 1;

        // Run program
        #(CLK_PERIOD * 45);

        // ============================================================
        // VERIFY ARRAY IN MEMORY
        // ============================================================
        $display("");
        $display("================================================================");
        $display("  1. ARRAY IN MEMORY");
        $display("================================================================");
        verify_mem(0,  10, "A[0] = 10");
        verify_mem(1,  25, "A[1] = 25");
        verify_mem(2,  30, "A[2] = 30");
        verify_mem(3,  15, "A[3] = 15");
        verify_mem(4,  20, "A[4] = 20");

        // ============================================================
        // VERIFY COMPUTED RESULTS (REGISTERS)
        // ============================================================
        $display("");
        $display("================================================================");
        $display("  2. COMPUTED RESULTS (Registers)");
        $display("================================================================");
        verify_reg(20, 100, "sum = 10+25+30+15+20");
        verify_reg(21,  20, "diff = A[2]-A[0] = 30-10");
        verify_reg(22, 200, "double = sum*2 = 200");

        // ============================================================
        // VERIFY RESULTS IN MEMORY
        // ============================================================
        $display("");
        $display("================================================================");
        $display("  3. RESULTS STORED IN MEMORY");
        $display("================================================================");
        verify_mem(5, 100, "sum stored");
        verify_mem(6,  20, "diff stored");
        verify_mem(7, 200, "double stored");

        // ============================================================
        // VERIFY LOAD-BACK VALUES
        // ============================================================
        $display("");
        $display("================================================================");
        $display("  4. LOAD-BACK VERIFICATION");
        $display("================================================================");
        verify_reg(25, 100, "loaded sum from MEM");
        verify_reg(26,  20, "loaded diff from MEM");
        verify_reg(27, 200, "loaded double from MEM");
        verify_reg(28, 120, "sum + diff = 100+20");

        // ============================================================
        // PIPELINE STATISTICS
        // ============================================================
        $display("");
        $display("================================================================");
        $display("  5. PIPELINE PERFORMANCE");
        $display("================================================================");
        $display("  Total cycles executed:   %0d", cycle_count);
        $display("  Forward-A activations:   %0d", fwd_a_count);
        $display("  Forward-B activations:   %0d", fwd_b_count);
        $display("  Stall cycles (load-use): %0d", stall_count);
        $display("  Instructions executed:    28 (+ 4 NOP)");
        $display("  Cycles saved by fwd:     ~%0d (without forwarding would need NOPs)", fwd_a_count + fwd_b_count);

        // ============================================================
        // FINAL VERDICT
        // ============================================================
        $display("");
        $display("================================================================");
        if (errors == 0) begin
            $display("  RESULT: ALL %0d CHECKS PASSED!", 5+3+3+4);
            $display("  Forwarding Unit va Hazard Detection hoat dong chinh xac!");
        end else begin
            $display("  RESULT: %0d/%0d CHECKS FAILED!", errors, 5+3+3+4);
        end
        $display("================================================================");
        $display("");

        $finish;
    end

    initial begin
        $dumpfile("array_processing.vcd");
        $dumpvars(0, tb_array_processing);
    end

endmodule
