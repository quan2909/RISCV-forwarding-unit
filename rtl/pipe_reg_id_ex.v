//============================================================================
// Module: pipe_reg_id_ex
// Description: Pipeline Register between ID and EX stages
//              Latches decoded data and control signals
//              Supports flush (insert bubble/NOP)
//============================================================================
module pipe_reg_id_ex (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        flush,      // Insert NOP bubble
    // Data inputs from ID stage
    input  wire [31:0] pc_in,
    input  wire [31:0] pc_plus4_in,
    input  wire [31:0] rs1_data_in,
    input  wire [31:0] rs2_data_in,
    input  wire [31:0] imm_in,
    input  wire [4:0]  rs1_addr_in,
    input  wire [4:0]  rs2_addr_in,
    input  wire [4:0]  rd_addr_in,
    input  wire [2:0]  funct3_in,
    // Control inputs from ID stage
    input  wire        reg_wen_in,
    input  wire        a_sel_in,
    input  wire        b_sel_in,
    input  wire [3:0]  alu_sel_in,
    input  wire        mem_rw_in,
    input  wire [1:0]  wb_sel_in,
    input  wire        pc_sel_in,
    // Data outputs to EX stage
    output reg  [31:0] pc_out,
    output reg  [31:0] pc_plus4_out,
    output reg  [31:0] rs1_data_out,
    output reg  [31:0] rs2_data_out,
    output reg  [31:0] imm_out,
    output reg  [4:0]  rs1_addr_out,
    output reg  [4:0]  rs2_addr_out,
    output reg  [4:0]  rd_addr_out,
    output reg  [2:0]  funct3_out,
    // Control outputs to EX stage
    output reg         reg_wen_out,
    output reg         a_sel_out,
    output reg         b_sel_out,
    output reg  [3:0]  alu_sel_out,
    output reg         mem_rw_out,
    output reg  [1:0]  wb_sel_out,
    output reg         pc_sel_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out       <= 32'b0;
            pc_plus4_out <= 32'b0;
            rs1_data_out <= 32'b0;
            rs2_data_out <= 32'b0;
            imm_out      <= 32'b0;
            rs1_addr_out <= 5'b0;
            rs2_addr_out <= 5'b0;
            rd_addr_out  <= 5'b0;
            funct3_out   <= 3'b0;
            reg_wen_out  <= 1'b0;
            a_sel_out    <= 1'b0;
            b_sel_out    <= 1'b0;
            alu_sel_out  <= 4'b0;
            mem_rw_out   <= 1'b0;
            wb_sel_out   <= 2'b0;
            pc_sel_out   <= 1'b0;
        end else if (flush) begin
            pc_out       <= 32'b0;
            pc_plus4_out <= 32'b0;
            rs1_data_out <= 32'b0;
            rs2_data_out <= 32'b0;
            imm_out      <= 32'b0;
            rs1_addr_out <= 5'b0;
            rs2_addr_out <= 5'b0;
            rd_addr_out  <= 5'b0;
            funct3_out   <= 3'b0;
            // Clear all control signals (NOP bubble)
            reg_wen_out  <= 1'b0;
            a_sel_out    <= 1'b0;
            b_sel_out    <= 1'b0;
            alu_sel_out  <= 4'b0;
            mem_rw_out   <= 1'b0;
            wb_sel_out   <= 2'b0;
            pc_sel_out   <= 1'b0;
        end else begin
            pc_out       <= pc_in;
            pc_plus4_out <= pc_plus4_in;
            rs1_data_out <= rs1_data_in;
            rs2_data_out <= rs2_data_in;
            imm_out      <= imm_in;
            rs1_addr_out <= rs1_addr_in;
            rs2_addr_out <= rs2_addr_in;
            rd_addr_out  <= rd_addr_in;
            funct3_out   <= funct3_in;
            reg_wen_out  <= reg_wen_in;
            a_sel_out    <= a_sel_in;
            b_sel_out    <= b_sel_in;
            alu_sel_out  <= alu_sel_in;
            mem_rw_out   <= mem_rw_in;
            wb_sel_out   <= wb_sel_in;
            pc_sel_out   <= pc_sel_in;
        end
    end

endmodule
