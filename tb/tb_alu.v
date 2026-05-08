//============================================================================
// Testbench: tb_alu
// Description: Test ALU - tat ca phep toan RV32I
//============================================================================
`timescale 1ns/1ps

module tb_alu;

    reg  [31:0] a, b;
    reg  [3:0]  alu_sel;
    wire [31:0] result;

    // ALU operation codes
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b1000;
    localparam ALU_SLL  = 4'b0001;
    localparam ALU_SLT  = 4'b0010;
    localparam ALU_SLTU = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SRL  = 4'b0101;
    localparam ALU_SRA  = 4'b1101;
    localparam ALU_OR   = 4'b0110;
    localparam ALU_AND  = 4'b0111;

    alu uut (.a(a), .b(b), .alu_sel(alu_sel), .result(result));

    integer pass_count, fail_count;

    task check;
        input [31:0] expected;
        input [8*20-1:0] test_name;
    begin
        #1;
        if (result === expected) begin
            $display("  PASS: %-12s | a=%h, b=%h -> result=%h", test_name, a, b, result);
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL: %-12s | a=%h, b=%h -> result=%h (expected %h)", test_name, a, b, result, expected);
            fail_count = fail_count + 1;
        end
    end
    endtask

    initial begin
        pass_count = 0;
        fail_count = 0;

        $display("");
        $display("============================================================");
        $display("              ALU TESTBENCH - RV32I Operations");
        $display("============================================================");

        // ---- ADD ----
        $display("--- ADD ---");
        a=32'd10;     b=32'd20;     alu_sel=ALU_ADD; check(32'd30,     "ADD basic");
        a=32'd0;      b=32'd0;      alu_sel=ALU_ADD; check(32'd0,      "ADD zero");
        a=32'hFFFFFFFF;b=32'd1;     alu_sel=ALU_ADD; check(32'd0,      "ADD overflow");
        a=32'h7FFFFFFF;b=32'd1;     alu_sel=ALU_ADD; check(32'h80000000,"ADD sign flip");

        // ---- SUB ----
        $display("--- SUB ---");
        a=32'd30;     b=32'd10;     alu_sel=ALU_SUB; check(32'd20,     "SUB basic");
        a=32'd10;     b=32'd30;     alu_sel=ALU_SUB; check(32'hFFFFFFEC,"SUB negative");
        a=32'd5;      b=32'd5;      alu_sel=ALU_SUB; check(32'd0,      "SUB equal");

        // ---- SLL ----
        $display("--- SLL ---");
        a=32'd1;      b=32'd4;      alu_sel=ALU_SLL; check(32'd16,     "SLL by 4");
        a=32'hFF;     b=32'd8;      alu_sel=ALU_SLL; check(32'hFF00,   "SLL by 8");

        // ---- SLT (signed) ----
        $display("--- SLT ---");
        a=32'd5;      b=32'd10;     alu_sel=ALU_SLT; check(32'd1,      "SLT true");
        a=32'd10;     b=32'd5;      alu_sel=ALU_SLT; check(32'd0,      "SLT false");
        a=32'hFFFFFFFF;b=32'd1;     alu_sel=ALU_SLT; check(32'd1,      "SLT neg<pos");
        a=32'd1;      b=32'hFFFFFFFF;alu_sel=ALU_SLT; check(32'd0,     "SLT pos>neg");

        // ---- SLTU (unsigned) ----
        $display("--- SLTU ---");
        a=32'd5;      b=32'd10;     alu_sel=ALU_SLTU; check(32'd1,     "SLTU true");
        a=32'hFFFFFFFF;b=32'd1;     alu_sel=ALU_SLTU; check(32'd0,     "SLTU big>1");

        // ---- XOR ----
        $display("--- XOR ---");
        a=32'hFF00FF00;b=32'h0F0F0F0F; alu_sel=ALU_XOR; check(32'hF00FF00F,"XOR");
        a=32'hAAAAAAAA;b=32'hAAAAAAAA; alu_sel=ALU_XOR; check(32'd0,       "XOR same=0");

        // ---- SRL ----
        $display("--- SRL ---");
        a=32'd256;    b=32'd4;      alu_sel=ALU_SRL; check(32'd16,     "SRL by 4");
        a=32'h80000000;b=32'd1;     alu_sel=ALU_SRL; check(32'h40000000,"SRL no sign");

        // ---- SRA ----
        $display("--- SRA ---");
        a=32'h80000000;b=32'd1;     alu_sel=ALU_SRA; check(32'hC0000000,"SRA sign ext");
        a=32'd256;    b=32'd4;      alu_sel=ALU_SRA; check(32'd16,     "SRA positive");

        // ---- OR ----
        $display("--- OR ---");
        a=32'hFF000000;b=32'h00FF0000; alu_sel=ALU_OR; check(32'hFFFF0000,"OR");
        a=32'd0;      b=32'd0;      alu_sel=ALU_OR;  check(32'd0,      "OR zeros");

        // ---- AND ----
        $display("--- AND ---");
        a=32'hFF00FF00;b=32'hFFFF0000; alu_sel=ALU_AND; check(32'hFF000000,"AND");
        a=32'hFFFFFFFF;b=32'h12345678; alu_sel=ALU_AND; check(32'h12345678,"AND mask");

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
        $dumpfile("alu.vcd");
        $dumpvars(0, tb_alu);
    end

endmodule
