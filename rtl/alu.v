//============================================================================
// Module: alu
// Description: Arithmetic Logic Unit - 32-bit
//              Supports all RV32I arithmetic/logic operations
//============================================================================
module alu (
    input  wire [31:0] a,          // Operand A
    input  wire [31:0] b,          // Operand B
    input  wire [3:0]  alu_sel,    // ALUSel - Operation select
    output reg  [31:0] result      // ALU result
);

    // ALU Operation Encoding (based on funct3 + funct7[5])
    localparam ALU_ADD  = 4'b0000;  // Addition
    localparam ALU_SUB  = 4'b1000;  // Subtraction
    localparam ALU_SLL  = 4'b0001;  // Shift Left Logical
    localparam ALU_SLT  = 4'b0010;  // Set Less Than (signed)
    localparam ALU_SLTU = 4'b0011;  // Set Less Than (unsigned)
    localparam ALU_XOR  = 4'b0100;  // XOR
    localparam ALU_SRL  = 4'b0101;  // Shift Right Logical
    localparam ALU_SRA  = 4'b1101;  // Shift Right Arithmetic
    localparam ALU_OR   = 4'b0110;  // OR
    localparam ALU_AND  = 4'b0111;  // AND

    always @(*) begin
        case (alu_sel)
            ALU_ADD:  result = a + b;
            ALU_SUB:  result = a - b;
            ALU_SLL:  result = a << b[4:0];
            ALU_SLT:  result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            ALU_SLTU: result = (a < b) ? 32'd1 : 32'd0;
            ALU_XOR:  result = a ^ b;
            ALU_SRL:  result = a >> b[4:0];
            ALU_SRA:  result = $signed(a) >>> b[4:0];
            ALU_OR:   result = a | b;
            ALU_AND:  result = a & b;
            default:  result = 32'b0;
        endcase
    end

endmodule
