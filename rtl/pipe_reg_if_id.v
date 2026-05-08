//============================================================================
// Module: pipe_reg_if_id
// Description: Pipeline Register between IF and ID stages
//              Latches instruction and PC from IF stage
//              Supports flush (for branch misprediction) and stall
//============================================================================
module pipe_reg_if_id (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,      // Stall from hazard detection
    input  wire        flush,      // Flush on branch taken
    // IF stage inputs
    input  wire [31:0] pc_in,
    input  wire [31:0] pc_plus4_in,
    input  wire [31:0] inst_in,
    // ID stage outputs
    output reg  [31:0] pc_out,
    output reg  [31:0] pc_plus4_out,
    output reg  [31:0] inst_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out       <= 32'b0;
            pc_plus4_out <= 32'b0;
            inst_out     <= 32'h00000013;  // NOP (addi x0, x0, 0)
        end else if (flush) begin
            pc_out       <= 32'b0;
            pc_plus4_out <= 32'b0;
            inst_out     <= 32'h00000013;  // NOP
        end else if (!stall) begin
            pc_out       <= pc_in;
            pc_plus4_out <= pc_plus4_in;
            inst_out     <= inst_in;
        end
        // If stall, hold current values
    end

endmodule
