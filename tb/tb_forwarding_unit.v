//============================================================================
// Testbench: tb_forwarding_unit
// Description: Kiểm tra chi tiết Forwarding Unit
//              Test tất cả các trường hợp forwarding
//============================================================================
`timescale 1ns/1ps

module tb_forwarding_unit;

    // Inputs
    reg  [4:0] id_ex_rs1;
    reg  [4:0] id_ex_rs2;
    reg  [4:0] ex_mem_rd;
    reg        ex_mem_reg_wen;
    reg  [4:0] mem_wb_rd;
    reg        mem_wb_reg_wen;

    // Outputs
    wire [1:0] forward_a;
    wire [1:0] forward_b;

    // Test counter
    integer test_num = 0;
    integer pass_count = 0;
    integer fail_count = 0;

    // Instantiate Forwarding Unit
    forwarding_unit uut (
        .id_ex_rs1      (id_ex_rs1),
        .id_ex_rs2      (id_ex_rs2),
        .ex_mem_rd      (ex_mem_rd),
        .ex_mem_reg_wen (ex_mem_reg_wen),
        .mem_wb_rd      (mem_wb_rd),
        .mem_wb_reg_wen (mem_wb_reg_wen),
        .forward_a      (forward_a),
        .forward_b      (forward_b)
    );

    // Task to check results
    task check_result;
        input [1:0] expected_fwd_a;
        input [1:0] expected_fwd_b;
        input [255:0] test_name;
    begin
        test_num = test_num + 1;
        #1; // Wait for combinational logic to settle

        if (forward_a === expected_fwd_a && forward_b === expected_fwd_b) begin
            $display("TEST %0d PASS: %0s | forward_a=%b, forward_b=%b",
                     test_num, test_name, forward_a, forward_b);
            pass_count = pass_count + 1;
        end else begin
            $display("TEST %0d FAIL: %0s", test_num, test_name);
            $display("  Expected: forward_a=%b, forward_b=%b",
                     expected_fwd_a, expected_fwd_b);
            $display("  Got:      forward_a=%b, forward_b=%b",
                     forward_a, forward_b);
            fail_count = fail_count + 1;
        end
    end
    endtask

    initial begin
        $display("============================================================");
        $display("       FORWARDING UNIT TESTBENCH");
        $display("============================================================");
        $display("");

        //--------------------------------------------------------------------
        // Test 1: No hazard - No forwarding needed
        // Pipeline:
        //   add x3, x4, x5   (MEM stage, rd=x3)
        //   add x6, x7, x8   (WB stage, rd=x6)
        //   add x10, x1, x2  (EX stage, rs1=x1, rs2=x2)  ← No match
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd1;
        id_ex_rs2      = 5'd2;
        ex_mem_rd      = 5'd3;
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd6;
        mem_wb_reg_wen = 1'b1;
        check_result(2'b00, 2'b00, "No hazard - no forwarding");

        //--------------------------------------------------------------------
        // Test 2: EX/MEM Hazard on rs1 (ForwardA = 10)
        // Pipeline:
        //   add x1, x2, x3   (MEM stage, rd=x1, RegWEn=1)
        //   sub x4, x1, x5   (EX stage, rs1=x1)
        //   → Forward ALU result from MEM stage to ALU input A
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd1;   // rs1 = x1
        id_ex_rs2      = 5'd5;   // rs2 = x5
        ex_mem_rd      = 5'd1;   // MEM stage writes x1
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd0;
        mem_wb_reg_wen = 1'b0;
        check_result(2'b10, 2'b00, "EX/MEM hazard on rs1");

        //--------------------------------------------------------------------
        // Test 3: EX/MEM Hazard on rs2 (ForwardB = 10)
        // Pipeline:
        //   add x2, x3, x4   (MEM stage, rd=x2, RegWEn=1)
        //   sub x5, x6, x2   (EX stage, rs2=x2)
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd6;
        id_ex_rs2      = 5'd2;   // rs2 = x2
        ex_mem_rd      = 5'd2;   // MEM writes x2
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd0;
        mem_wb_reg_wen = 1'b0;
        check_result(2'b00, 2'b10, "EX/MEM hazard on rs2");

        //--------------------------------------------------------------------
        // Test 4: EX/MEM Hazard on BOTH rs1 and rs2
        // Pipeline:
        //   add x1, x2, x3   (MEM stage, rd=x1)
        //   sub x4, x1, x1   (EX stage, rs1=x1, rs2=x1)
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd1;
        id_ex_rs2      = 5'd1;
        ex_mem_rd      = 5'd1;
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd0;
        mem_wb_reg_wen = 1'b0;
        check_result(2'b10, 2'b10, "EX/MEM hazard on both rs1 and rs2");

        //--------------------------------------------------------------------
        // Test 5: MEM/WB Hazard on rs1 (ForwardA = 01)
        // Pipeline:
        //   add x1, x2, x3   (WB stage, rd=x1, RegWEn=1)
        //   nop               (MEM stage, no write to x1)
        //   sub x4, x1, x5   (EX stage, rs1=x1)
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd1;
        id_ex_rs2      = 5'd5;
        ex_mem_rd      = 5'd7;   // MEM writes x7, not x1
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd1;   // WB writes x1
        mem_wb_reg_wen = 1'b1;
        check_result(2'b01, 2'b00, "MEM/WB hazard on rs1");

        //--------------------------------------------------------------------
        // Test 6: MEM/WB Hazard on rs2 (ForwardB = 01)
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd6;
        id_ex_rs2      = 5'd2;
        ex_mem_rd      = 5'd7;
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd2;   // WB writes x2
        mem_wb_reg_wen = 1'b1;
        check_result(2'b00, 2'b01, "MEM/WB hazard on rs2");

        //--------------------------------------------------------------------
        // Test 7: Double hazard - EX/MEM has PRIORITY over MEM/WB
        // Pipeline:
        //   add x1, x2, x3   (WB stage, rd=x1) ← Old value
        //   add x1, x4, x5   (MEM stage, rd=x1) ← New value ★
        //   sub x6, x1, x7   (EX stage, rs1=x1)
        //   → Should forward from EX/MEM (newer value)
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd1;
        id_ex_rs2      = 5'd7;
        ex_mem_rd      = 5'd1;   // MEM writes x1 (newer)
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd1;   // WB also writes x1 (older)
        mem_wb_reg_wen = 1'b1;
        check_result(2'b10, 2'b00, "Double hazard - EX/MEM priority on rs1");

        //--------------------------------------------------------------------
        // Test 8: x0 destination - Should NOT forward (x0 always = 0)
        // Pipeline:
        //   add x0, x2, x3   (MEM stage, rd=x0)
        //   sub x4, x0, x5   (EX stage, rs1=x0)
        //   → x0 is always 0, no forwarding needed
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd0;
        id_ex_rs2      = 5'd5;
        ex_mem_rd      = 5'd0;   // Writing to x0
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd0;
        mem_wb_reg_wen = 1'b1;
        check_result(2'b00, 2'b00, "x0 destination - no forward");

        //--------------------------------------------------------------------
        // Test 9: RegWrite disabled - Should NOT forward
        // Pipeline:
        //   sw x1, 0(x2)     (MEM stage, RegWEn=0, store doesn't write reg)
        //   sub x4, x1, x5   (EX stage, rs1=x1)
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd1;
        id_ex_rs2      = 5'd5;
        ex_mem_rd      = 5'd1;
        ex_mem_reg_wen = 1'b0;   // RegWrite disabled (store instruction)
        mem_wb_rd      = 5'd0;
        mem_wb_reg_wen = 1'b0;
        check_result(2'b00, 2'b00, "RegWrite disabled - no forward");

        //--------------------------------------------------------------------
        // Test 10: Complex - EX/MEM forward on rs1, MEM/WB forward on rs2
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd3;
        id_ex_rs2      = 5'd4;
        ex_mem_rd      = 5'd3;   // MEM writes x3
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd4;   // WB writes x4
        mem_wb_reg_wen = 1'b1;
        check_result(2'b10, 2'b01, "EX/MEM on rs1, MEM/WB on rs2");

        //--------------------------------------------------------------------
        // Test 11: MEM/WB on BOTH rs1 and rs2
        //--------------------------------------------------------------------
        id_ex_rs1      = 5'd8;
        id_ex_rs2      = 5'd9;
        ex_mem_rd      = 5'd15;  // MEM writes x15 (no match)
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd8;   // WB writes x8 (matches rs1)
        mem_wb_reg_wen = 1'b1;
        check_result(2'b01, 2'b00, "MEM/WB on rs1 only");

        id_ex_rs1      = 5'd8;
        id_ex_rs2      = 5'd8;
        ex_mem_rd      = 5'd15;
        ex_mem_reg_wen = 1'b1;
        mem_wb_rd      = 5'd8;
        mem_wb_reg_wen = 1'b1;
        check_result(2'b01, 2'b01, "MEM/WB on both rs1 and rs2");

        //--------------------------------------------------------------------
        // Summary
        //--------------------------------------------------------------------
        $display("");
        $display("============================================================");
        $display("  RESULTS: %0d/%0d tests passed", pass_count, pass_count + fail_count);
        if (fail_count == 0)
            $display("  ★★★ ALL TESTS PASSED ★★★");
        else
            $display("  ✗ %0d tests FAILED", fail_count);
        $display("============================================================");

        $finish;
    end

    // Generate VCD waveform file for viewing
    initial begin
        $dumpfile("forwarding_unit.vcd");
        $dumpvars(0, tb_forwarding_unit);
    end

endmodule
