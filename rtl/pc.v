//============================================================================
// Module: pc
// Description: Program Counter with synchronous reset
//              Supports stall (hold current value) for hazard handling
//============================================================================
module pc (
    input  wire        clk,
    input  wire        rst_n,      // Active-low reset
    input  wire        stall,      // Stall signal from hazard detection
    input  wire [31:0] pc_next,    // Next PC value
    output reg  [31:0] pc_out      // Current PC value
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out <= 32'h0000_0000;
        end else if (!stall) begin
            pc_out <= pc_next;
        end
        // If stall, hold current value (no update)
    end

endmodule
