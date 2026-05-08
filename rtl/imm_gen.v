//============================================================================
// Module: imm_gen
// Description: Immediate Generator
//              Generates 32-bit sign-extended immediate from instruction
//              Supports all RISC-V immediate formats: I, S, B, U, J
//============================================================================
module imm_gen (
    input  wire [31:0] inst,       // Full 32-bit instruction
    input  wire [2:0]  imm_sel,    // ImmSel - Immediate type select
    output reg  [31:0] imm        // Generated 32-bit immediate
);

    // Immediate type encoding
    localparam IMM_I = 3'b000;     // I-type: addi, lw, jalr, etc.
    localparam IMM_S = 3'b001;     // S-type: sw, sb, sh
    localparam IMM_B = 3'b010;     // B-type: beq, bne, blt, bge
    localparam IMM_U = 3'b011;     // U-type: lui, auipc
    localparam IMM_J = 3'b100;     // J-type: jal

    always @(*) begin
        case (imm_sel)
            // I-type: inst[31:20]
            IMM_I: imm = {{20{inst[31]}}, inst[31:20]};

            // S-type: inst[31:25] | inst[11:7]
            IMM_S: imm = {{20{inst[31]}}, inst[31:25], inst[11:7]};

            // B-type: inst[31] | inst[7] | inst[30:25] | inst[11:8] | 0
            IMM_B: imm = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};

            // U-type: inst[31:12] | 0[11:0]
            IMM_U: imm = {inst[31:12], 12'b0};

            // J-type: inst[31] | inst[19:12] | inst[20] | inst[30:21] | 0
            IMM_J: imm = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};

            default: imm = 32'b0;
        endcase
    end

endmodule
