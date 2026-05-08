//============================================================================
// Module: control_unit
// Description: Main Control Unit for RISC-V RV32I
//              Decodes opcode and generates all control signals
//============================================================================
module control_unit (
    input  wire [6:0]  opcode,     // inst[6:0]
    input  wire [2:0]  funct3,     // inst[14:12]
    input  wire [6:0]  funct7,     // inst[31:25]
    input  wire        br_eq,      // From branch comparator
    input  wire        br_lt,      // From branch comparator
    output reg         pc_sel,     // PCSel: 0=PC+4, 1=ALU (branch/jump target)
    output reg  [2:0]  imm_sel,    // ImmSel
    output reg         reg_wen,    // RegWEn
    output reg         br_un,      // BrUn
    output reg         a_sel,      // ASel: 0=rs1, 1=PC
    output reg         b_sel,      // BSel: 0=rs2, 1=imm
    output reg  [3:0]  alu_sel,    // ALUSel
    output reg         mem_rw,     // MemRW: 0=read, 1=write
    output reg  [1:0]  wb_sel      // WBSel: 00=mem, 01=ALU, 10=PC+4
);

    // Opcode definitions (from RISC-V spec)
    localparam OP_R_TYPE  = 7'b0110011;  // R-type (add, sub, and, or, etc.)
    localparam OP_I_TYPE  = 7'b0010011;  // I-type ALU (addi, andi, etc.)
    localparam OP_LOAD    = 7'b0000011;  // Load (lw, lb, lh, etc.)
    localparam OP_STORE   = 7'b0100011;  // Store (sw, sb, sh)
    localparam OP_BRANCH  = 7'b1100011;  // Branch (beq, bne, blt, bge)
    localparam OP_JAL     = 7'b1101111;  // JAL
    localparam OP_JALR    = 7'b1100111;  // JALR
    localparam OP_LUI     = 7'b0110111;  // LUI
    localparam OP_AUIPC   = 7'b0010111;  // AUIPC

    // Immediate type encoding
    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    // Branch taken logic
    reg branch_taken;

    always @(*) begin
        // Determine if branch is taken
        case (funct3)
            3'b000: branch_taken = br_eq;          // BEQ
            3'b001: branch_taken = ~br_eq;         // BNE
            3'b100: branch_taken = br_lt;          // BLT
            3'b101: branch_taken = ~br_lt;         // BGE
            3'b110: branch_taken = br_lt;          // BLTU
            3'b111: branch_taken = ~br_lt;         // BGEU
            default: branch_taken = 1'b0;
        endcase
    end

    always @(*) begin
        // Default values
        pc_sel  = 1'b0;      // PC + 4
        imm_sel = IMM_I;
        reg_wen = 1'b0;
        br_un   = 1'b0;
        a_sel   = 1'b0;      // rs1
        b_sel   = 1'b0;      // rs2
        alu_sel = 4'b0000;   // ADD
        mem_rw  = 1'b0;      // Read
        wb_sel  = 2'b01;     // ALU result

        case (opcode)
            OP_R_TYPE: begin
                reg_wen = 1'b1;
                a_sel   = 1'b0;     // rs1
                b_sel   = 1'b0;     // rs2
                alu_sel = {funct7[5], funct3};
                wb_sel  = 2'b01;    // ALU result
            end

            OP_I_TYPE: begin
                reg_wen = 1'b1;
                a_sel   = 1'b0;     // rs1
                b_sel   = 1'b1;     // immediate
                imm_sel = IMM_I;
                // For SRAI vs SRLI, use funct7[5]
                alu_sel = (funct3 == 3'b101) ? {funct7[5], funct3} : {1'b0, funct3};
                wb_sel  = 2'b01;    // ALU result
            end

            OP_LOAD: begin
                reg_wen = 1'b1;
                a_sel   = 1'b0;     // rs1
                b_sel   = 1'b1;     // immediate
                imm_sel = IMM_I;
                alu_sel = 4'b0000;  // ADD (address calc)
                mem_rw  = 1'b0;     // Read
                wb_sel  = 2'b00;    // Memory data
            end

            OP_STORE: begin
                reg_wen = 1'b0;
                a_sel   = 1'b0;     // rs1
                b_sel   = 1'b1;     // immediate
                imm_sel = IMM_S;
                alu_sel = 4'b0000;  // ADD (address calc)
                mem_rw  = 1'b1;     // Write
            end

            OP_BRANCH: begin
                reg_wen = 1'b0;
                a_sel   = 1'b1;     // PC
                b_sel   = 1'b1;     // immediate
                imm_sel = IMM_B;
                alu_sel = 4'b0000;  // ADD (PC + offset)
                br_un   = (funct3[1] == 1'b1);  // BLTU, BGEU
                pc_sel  = branch_taken;
            end

            OP_JAL: begin
                reg_wen = 1'b1;
                a_sel   = 1'b1;     // PC
                b_sel   = 1'b1;     // immediate
                imm_sel = IMM_J;
                alu_sel = 4'b0000;  // ADD (PC + offset)
                pc_sel  = 1'b1;     // Jump
                wb_sel  = 2'b10;    // PC + 4
            end

            OP_JALR: begin
                reg_wen = 1'b1;
                a_sel   = 1'b0;     // rs1
                b_sel   = 1'b1;     // immediate
                imm_sel = IMM_I;
                alu_sel = 4'b0000;  // ADD
                pc_sel  = 1'b1;     // Jump
                wb_sel  = 2'b10;    // PC + 4
            end

            OP_LUI: begin
                reg_wen = 1'b1;
                b_sel   = 1'b1;     // immediate
                imm_sel = IMM_U;
                alu_sel = 4'b0000;  // Pass through (A=0 + imm)
                a_sel   = 1'b0;     // Will use 0 via special handling
                wb_sel  = 2'b01;    // ALU result
            end

            OP_AUIPC: begin
                reg_wen = 1'b1;
                a_sel   = 1'b1;     // PC
                b_sel   = 1'b1;     // immediate
                imm_sel = IMM_U;
                alu_sel = 4'b0000;  // ADD (PC + imm<<12)
                wb_sel  = 2'b01;    // ALU result
            end

            default: begin
                // NOP - all signals at default
            end
        endcase
    end

endmodule
