//============================================================================
// Module: pipe_reg_ex_mem
// Description: Pipeline Register between EX and MEM stages
//              Latches ALU result and control signals for memory stage
//============================================================================
module pipe_reg_ex_mem (
    input  wire        clk,
    input  wire        rst_n,
    // Data inputs from EX stage
    input  wire [31:0] pc_plus4_in,
    input  wire [31:0] alu_result_in,
    input  wire [31:0] rs2_data_in,   // Store data
    input  wire [4:0]  rd_addr_in,
    input  wire [2:0]  funct3_in,
    // Control inputs
    input  wire        reg_wen_in,
    input  wire        mem_rw_in,
    input  wire [1:0]  wb_sel_in,
    // Data outputs to MEM stage
    output reg  [31:0] pc_plus4_out,
    output reg  [31:0] alu_result_out,
    output reg  [31:0] rs2_data_out,
    output reg  [4:0]  rd_addr_out,
    output reg  [2:0]  funct3_out,
    // Control outputs
    output reg         reg_wen_out,
    output reg         mem_rw_out,
    output reg  [1:0]  wb_sel_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_plus4_out   <= 32'b0;
            alu_result_out <= 32'b0;
            rs2_data_out   <= 32'b0;
            rd_addr_out    <= 5'b0;
            funct3_out     <= 3'b0;
            reg_wen_out    <= 1'b0;
            mem_rw_out     <= 1'b0;
            wb_sel_out     <= 2'b0;
        end else begin
            pc_plus4_out   <= pc_plus4_in;
            alu_result_out <= alu_result_in;
            rs2_data_out   <= rs2_data_in;
            rd_addr_out    <= rd_addr_in;
            funct3_out     <= funct3_in;
            reg_wen_out    <= reg_wen_in;
            mem_rw_out     <= mem_rw_in;
            wb_sel_out     <= wb_sel_in;
        end
    end

endmodule
