//============================================================================
// Module: pipe_reg_mem_wb
// Description: Pipeline Register between MEM and WB stages
//              Latches memory read data and ALU result for write-back
//============================================================================
module pipe_reg_mem_wb (
    input  wire        clk,
    input  wire        rst_n,
    // Data inputs from MEM stage
    input  wire [31:0] pc_plus4_in,
    input  wire [31:0] alu_result_in,
    input  wire [31:0] mem_data_in,
    input  wire [4:0]  rd_addr_in,
    // Control inputs
    input  wire        reg_wen_in,
    input  wire [1:0]  wb_sel_in,
    // Data outputs to WB stage
    output reg  [31:0] pc_plus4_out,
    output reg  [31:0] alu_result_out,
    output reg  [31:0] mem_data_out,
    output reg  [4:0]  rd_addr_out,
    // Control outputs
    output reg         reg_wen_out,
    output reg  [1:0]  wb_sel_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_plus4_out   <= 32'b0;
            alu_result_out <= 32'b0;
            mem_data_out   <= 32'b0;
            rd_addr_out    <= 5'b0;
            reg_wen_out    <= 1'b0;
            wb_sel_out     <= 2'b0;
        end else begin
            pc_plus4_out   <= pc_plus4_in;
            alu_result_out <= alu_result_in;
            mem_data_out   <= mem_data_in;
            rd_addr_out    <= rd_addr_in;
            reg_wen_out    <= reg_wen_in;
            wb_sel_out     <= wb_sel_in;
        end
    end

endmodule
