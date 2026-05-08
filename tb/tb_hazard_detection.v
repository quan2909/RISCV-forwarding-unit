//============================================================================
// Testbench: tb_hazard_detection
// Description: Test Hazard Detection Unit - phat hien Load-Use Hazard
//============================================================================
`timescale 1ns/1ps

module tb_hazard_detection;

    // Inputs
    reg  [4:0] id_ex_rd;
    reg  [1:0] id_ex_wb_sel;
    reg        id_ex_reg_wen;
    reg  [4:0] if_id_rs1;
    reg  [4:0] if_id_rs2;

    // Outputs
    wire       stall;
    wire       flush_id_ex;

    hazard_detection uut (
        .id_ex_rd      (id_ex_rd),
        .id_ex_wb_sel  (id_ex_wb_sel),
        .id_ex_reg_wen (id_ex_reg_wen),
        .if_id_rs1     (if_id_rs1),
        .if_id_rs2     (if_id_rs2),
        .stall         (stall),
        .flush_id_ex   (flush_id_ex)
    );

    integer pass_count, fail_count;

    task check;
        input exp_stall;
        input [8*50-1:0] test_name;
    begin
        #1;
        if (stall === exp_stall && flush_id_ex === exp_stall) begin
            $display("  PASS: %-45s | stall=%b flush=%b", test_name, stall, flush_id_ex);
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL: %-45s | stall=%b flush=%b (expected %b)", test_name, stall, flush_id_ex, exp_stall);
            fail_count = fail_count + 1;
        end
    end
    endtask

    initial begin
        pass_count = 0;
        fail_count = 0;

        $display("");
        $display("============================================================");
        $display("        HAZARD DETECTION UNIT TESTBENCH");
        $display("============================================================");
        $display("");

        //================================================================
        // Test 1: No hazard - ALU instruction in EX (wb_sel=01)
        // add x3, x1, x2 (EX) | add x5, x3, x4 (ID)
        // wb_sel=01 (ALU) → NOT a load → no stall
        //================================================================
        id_ex_rd=5'd3; id_ex_wb_sel=2'b01; id_ex_reg_wen=1;
        if_id_rs1=5'd3; if_id_rs2=5'd4;
        check(0, "ALU in EX, dependency on rs1 → no stall");

        //================================================================
        // Test 2: Load-Use Hazard on rs1
        // lw x3, 0(x1) (EX) | add x5, x3, x4 (ID)
        // wb_sel=00 (MEM) → IS a load → STALL!
        //================================================================
        id_ex_rd=5'd3; id_ex_wb_sel=2'b00; id_ex_reg_wen=1;
        if_id_rs1=5'd3; if_id_rs2=5'd4;
        check(1, "LOAD-USE on rs1: lw x3 → add x5,x3,x4");

        //================================================================
        // Test 3: Load-Use Hazard on rs2
        // lw x4, 0(x1) (EX) | add x5, x3, x4 (ID)
        //================================================================
        id_ex_rd=5'd4; id_ex_wb_sel=2'b00; id_ex_reg_wen=1;
        if_id_rs1=5'd3; if_id_rs2=5'd4;
        check(1, "LOAD-USE on rs2: lw x4 → add x5,x3,x4");

        //================================================================
        // Test 4: Load-Use on both rs1 and rs2
        // lw x3, 0(x1) (EX) | add x5, x3, x3 (ID)
        //================================================================
        id_ex_rd=5'd3; id_ex_wb_sel=2'b00; id_ex_reg_wen=1;
        if_id_rs1=5'd3; if_id_rs2=5'd3;
        check(1, "LOAD-USE on both: lw x3 → add x5,x3,x3");

        //================================================================
        // Test 5: Load to x0 → no stall (x0 is always 0)
        //================================================================
        id_ex_rd=5'd0; id_ex_wb_sel=2'b00; id_ex_reg_wen=1;
        if_id_rs1=5'd0; if_id_rs2=5'd4;
        check(0, "Load to x0 → no stall (x0 hardwired)");

        //================================================================
        // Test 6: Load but RegWrite disabled → no stall
        //================================================================
        id_ex_rd=5'd3; id_ex_wb_sel=2'b00; id_ex_reg_wen=0;
        if_id_rs1=5'd3; if_id_rs2=5'd4;
        check(0, "Load but RegWEn=0 → no stall");

        //================================================================
        // Test 7: No dependency (different registers)
        //================================================================
        id_ex_rd=5'd3; id_ex_wb_sel=2'b00; id_ex_reg_wen=1;
        if_id_rs1=5'd5; if_id_rs2=5'd6;
        check(0, "Load x3 but ID uses x5,x6 → no stall");

        //================================================================
        // Test 8: Store after Load (sw x3, 0(x1))
        // lw x3, 0(x2) (EX) | sw x3, 0(x1) (ID)
        // rs2 of store matches → stall!
        //================================================================
        id_ex_rd=5'd3; id_ex_wb_sel=2'b00; id_ex_reg_wen=1;
        if_id_rs1=5'd1; if_id_rs2=5'd3;
        check(1, "LOAD-USE: lw x3 → sw x3,0(x1) via rs2");

        //================================================================
        // Test 9: WB_sel=10 (PC+4, JAL) → not a load → no stall
        //================================================================
        id_ex_rd=5'd3; id_ex_wb_sel=2'b10; id_ex_reg_wen=1;
        if_id_rs1=5'd3; if_id_rs2=5'd4;
        check(0, "JAL (wb_sel=10) → not load → no stall");

        // Summary
        $display("");
        $display("============================================================");
        $display("  RESULTS: %0d/%0d tests passed", pass_count, pass_count + fail_count);
        if (fail_count == 0)
            $display("  *** ALL TESTS PASSED ***");
        else
            $display("  !!! %0d TESTS FAILED !!!", fail_count);
        $display("============================================================");

        $finish;
    end

    initial begin
        $dumpfile("hazard_detection.vcd");
        $dumpvars(0, tb_hazard_detection);
    end

endmodule
