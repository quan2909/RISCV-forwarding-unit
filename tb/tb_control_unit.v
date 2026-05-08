//============================================================================
// Testbench: tb_control_unit
// Description: Testbench cho Control Unit - test tất cả loại lệnh RV32I
//              Tạo waveform hiển thị trên ModelSim
//============================================================================
`timescale 1ns/1ps

module tb_control_unit;

    // Inputs (tên viết hoa match waveform)
    reg  [6:0] opcode;
    reg  [2:0] funct3;
    reg  [6:0] funct7;
    reg        BrEq;
    reg        BrLT;

    // Outputs
    wire       PCSel;
    wire [2:0] ImmSel;
    wire       RegWEn;
    wire       BrUn;
    wire       ASel;
    wire       BSel;
    wire [3:0] ALUSel;
    wire       MemRW;
    wire [1:0] WBSel;

    // Instantiate Control Unit
    control_unit uut (
        .opcode  (opcode),
        .funct3  (funct3),
        .funct7  (funct7),
        .br_eq   (BrEq),
        .br_lt   (BrLT),
        .pc_sel  (PCSel),
        .imm_sel (ImmSel),
        .reg_wen (RegWEn),
        .br_un   (BrUn),
        .a_sel   (ASel),
        .b_sel   (BSel),
        .alu_sel (ALUSel),
        .mem_rw  (MemRW),
        .wb_sel  (WBSel)
    );

    // Thời gian giữa các test case
    localparam T = 10;  // 10 ns

    initial begin
        // Khởi tạo
        opcode = 7'h00;
        funct3 = 3'h0;
        funct7 = 7'h00;
        BrEq   = 1'b0;
        BrLT   = 1'b0;

        #(T);

        //================================================================
        // Test 1: R-type (add x1, x2, x3)
        // opcode = 0110011 = 7'h33
        //================================================================
        opcode = 7'h33;  funct3 = 3'h0;  funct7 = 7'h00;
        #(T);
        $display("R-type ADD:  PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 2: I-type ALU (addi x1, x2, imm)
        // opcode = 0010011 = 7'h13
        //================================================================
        opcode = 7'h13;  funct3 = 3'h0;  funct7 = 7'h00;
        #(T);
        $display("I-type ADDI: PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 3: Load (lw x1, offset(x2))
        // opcode = 0000011 = 7'h03
        //================================================================
        opcode = 7'h03;  funct3 = 3'h2;  funct7 = 7'h00;
        #(T);
        $display("LOAD LW:     PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 4: Store (sw x1, offset(x2))
        // opcode = 0100011 = 7'h23
        //================================================================
        opcode = 7'h23;  funct3 = 3'h2;  funct7 = 7'h00;
        #(T);
        $display("STORE SW:    PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 5: Branch (beq x1, x2, offset) - NOT taken
        // opcode = 1100011 = 7'h63
        //================================================================
        opcode = 7'h63;  funct3 = 3'h0;  funct7 = 7'h00;
        BrEq = 1'b0;  BrLT = 1'b0;
        #(T);
        $display("BEQ (no):    PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 6: Branch (beq x1, x2, offset) - TAKEN
        //================================================================
        opcode = 7'h63;  funct3 = 3'h0;
        BrEq = 1'b1;  BrLT = 1'b0;
        #(T);
        $display("BEQ (yes):   PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        BrEq = 1'b0;  BrLT = 1'b0;

        //================================================================
        // Test 7: JAL (jal x1, offset)
        // opcode = 1101111 = 7'h6F
        //================================================================
        opcode = 7'h6F;  funct3 = 3'h0;  funct7 = 7'h00;
        #(T);
        $display("JAL:         PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 8: JALR (jalr x1, x2, offset)
        // opcode = 1100111 = 7'h67
        //================================================================
        opcode = 7'h67;  funct3 = 3'h0;  funct7 = 7'h00;
        #(T);
        $display("JALR:        PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 9: LUI (lui x1, imm)
        // opcode = 0110111 = 7'h37
        //================================================================
        opcode = 7'h37;  funct3 = 3'h0;  funct7 = 7'h00;
        #(T);
        $display("LUI:         PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 10: AUIPC (auipc x1, imm)
        // opcode = 0010111 = 7'h17
        //================================================================
        opcode = 7'h17;  funct3 = 3'h0;  funct7 = 7'h00;
        #(T);
        $display("AUIPC:       PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 11: R-type SUB (sub x1, x2, x3)
        //================================================================
        opcode = 7'h33;  funct3 = 3'h0;  funct7 = 7'h20;
        #(T);
        $display("R-type SUB:  PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        //================================================================
        // Test 12: R-type AND
        //================================================================
        opcode = 7'h33;  funct3 = 3'h7;  funct7 = 7'h00;
        #(T);
        $display("R-type AND:  PCSel=%b ImmSel=%d RegWEn=%b BrUn=%b ASel=%b BSel=%b ALUSel=%h MemRW=%b WBSel=%d",
                 PCSel, ImmSel, RegWEn, BrUn, ASel, BSel, ALUSel, MemRW, WBSel);

        #(T * 2);
        $display("");
        $display("============================================================");
        $display("  Control Unit Test Complete!");
        $display("============================================================");
        $finish;
    end

    // Generate VCD waveform
    initial begin
        $dumpfile("control_unit.vcd");
        $dumpvars(0, tb_control_unit);
    end

endmodule
