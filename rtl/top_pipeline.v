//============================================================================
// Module: riscv_pipeline
// Description: Top-Level 5-Stage Pipelined RISC-V RV32I Processor
//              with Data Forwarding and Hazard Detection
//
// Pipeline Stages:
//   IF  → Fetch instruction from IMEM
//   ID  → Decode instruction, read registers, generate immediate
//   EX  → Execute ALU operation (with forwarding)
//   MEM → Access data memory (load/store)
//   WB  → Write result back to register file
//============================================================================
module riscv_pipeline (
    input  wire        clk,
    input  wire        rst_n,
    // Debug/Observation outputs (prevent Quartus from optimizing away logic)
    output wire [31:0] debug_pc,          // Current PC value
    output wire [31:0] debug_inst,        // Current instruction in IF
    output wire [31:0] debug_alu_result,  // ALU result from EX stage
    output wire [31:0] debug_wb_data,     // Write-back data
    output wire [4:0]  debug_wb_rd,       // Write-back destination register
    output wire        debug_wb_wen,      // Write-back enable
    output wire [1:0]  debug_forward_a,   // Forwarding control A
    output wire [1:0]  debug_forward_b,   // Forwarding control B
    output wire        debug_stall        // Stall signal
);

    //========================================================================
    // Internal Wires Declaration
    //========================================================================

    // ----- IF Stage Wires -----
    wire [31:0] pc_current;         // Current PC
    wire [31:0] pc_plus4;           // PC + 4
    wire [31:0] pc_next;            // Next PC (from MUX)
    wire [31:0] if_inst;            // Fetched instruction

    // ----- IF/ID Pipeline Register Outputs -----
    wire [31:0] id_pc;
    wire [31:0] id_pc_plus4;
    wire [31:0] id_inst;

    // ----- ID Stage Wires -----
    wire [4:0]  id_rs1_addr  = id_inst[19:15];
    wire [4:0]  id_rs2_addr  = id_inst[24:20];
    wire [4:0]  id_rd_addr   = id_inst[11:7];
    wire [6:0]  id_opcode    = id_inst[6:0];
    wire [2:0]  id_funct3    = id_inst[14:12];
    wire [6:0]  id_funct7    = id_inst[31:25];
    wire [31:0] id_rs1_data;
    wire [31:0] id_rs2_data;
    wire [31:0] id_imm;

    // ID Control Signals
    wire        id_pc_sel;
    wire [2:0]  id_imm_sel;
    wire        id_reg_wen;
    wire        id_br_un;
    wire        id_a_sel;
    wire        id_b_sel;
    wire [3:0]  id_alu_sel;
    wire        id_mem_rw;
    wire [1:0]  id_wb_sel;
    wire        id_br_eq;
    wire        id_br_lt;

    // ----- ID/EX Pipeline Register Outputs -----
    wire [31:0] ex_pc;
    wire [31:0] ex_pc_plus4;
    wire [31:0] ex_rs1_data;
    wire [31:0] ex_rs2_data;
    wire [31:0] ex_imm;
    wire [4:0]  ex_rs1_addr;
    wire [4:0]  ex_rs2_addr;
    wire [4:0]  ex_rd_addr;
    wire [2:0]  ex_funct3;
    wire        ex_reg_wen;
    wire        ex_a_sel;
    wire        ex_b_sel;
    wire [3:0]  ex_alu_sel;
    wire        ex_mem_rw;
    wire [1:0]  ex_wb_sel;
    wire        ex_pc_sel;

    // ----- EX Stage Wires -----
    wire [31:0] ex_alu_a;           // ALU input A (after forwarding + ASel MUX)
    wire [31:0] ex_alu_b;           // ALU input B (after forwarding + BSel MUX)
    wire [31:0] ex_alu_result;      // ALU output
    wire [31:0] ex_fwd_a_data;      // Forwarded data for rs1
    wire [31:0] ex_fwd_b_data;      // Forwarded data for rs2
    wire [1:0]  forward_a;          // Forwarding MUX select A
    wire [1:0]  forward_b;          // Forwarding MUX select B

    // ----- EX/MEM Pipeline Register Outputs -----
    wire [31:0] mem_pc_plus4;
    wire [31:0] mem_alu_result;
    wire [31:0] mem_rs2_data;
    wire [4:0]  mem_rd_addr;
    wire [2:0]  mem_funct3;
    wire        mem_reg_wen;
    wire        mem_mem_rw;
    wire [1:0]  mem_wb_sel;

    // ----- MEM Stage Wires -----
    wire [31:0] mem_read_data;

    // ----- MEM/WB Pipeline Register Outputs -----
    wire [31:0] wb_pc_plus4;
    wire [31:0] wb_alu_result;
    wire [31:0] wb_mem_data;
    wire [4:0]  wb_rd_addr;
    wire        wb_reg_wen;
    wire [1:0]  wb_wb_sel;

    // ----- WB Stage Wires -----
    wire [31:0] wb_data;            // Write-back data (to register file)

    // ----- Hazard Detection Wires -----
    wire        stall;
    wire        flush_id_ex;
    wire        flush_if_id;

    //========================================================================
    // ██╗███████╗    ███████╗████████╗ █████╗  ██████╗ ███████╗
    // ██║██╔════╝    ██╔════╝╚══██╔══╝██╔══██╗██╔════╝ ██╔════╝
    // ██║█████╗      ███████╗   ██║   ███████║██║  ███╗█████╗
    // ██║██╔══╝      ╚════██║   ██║   ██╔══██║██║   ██║██╔══╝
    // ██║██║         ███████║   ██║   ██║  ██║╚██████╔╝███████╗
    // ╚═╝╚═╝         ╚══════╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚══════╝
    //========================================================================

    // Program Counter
    pc u_pc (
        .clk     (clk),
        .rst_n   (rst_n),
        .stall   (stall),
        .pc_next (pc_next),
        .pc_out  (pc_current)
    );

    // PC + 4
    assign pc_plus4 = pc_current + 32'd4;

    // PC MUX: Select between PC+4 and branch/jump target
    // Branch target comes from EX stage (ALU result)
    // Using id_pc_sel for now (simplified - in full implementation,
    // branch resolution could be moved earlier)
    mux2 u_pc_mux (
        .in0 (pc_plus4),
        .in1 (ex_alu_result),    // Branch/jump target from ALU
        .sel (ex_pc_sel),
        .out (pc_next)
    );

    // Instruction Memory
    imem u_imem (
        .addr (pc_current),
        .inst (if_inst)
    );

    // Flush IF/ID on branch taken
    assign flush_if_id = ex_pc_sel;  // Branch taken → flush

    //========================================================================
    // IF/ID Pipeline Register
    //========================================================================
    pipe_reg_if_id u_if_id (
        .clk          (clk),
        .rst_n        (rst_n),
        .stall        (stall),
        .flush        (flush_if_id),
        .pc_in        (pc_current),
        .pc_plus4_in  (pc_plus4),
        .inst_in      (if_inst),
        .pc_out       (id_pc),
        .pc_plus4_out (id_pc_plus4),
        .inst_out     (id_inst)
    );

    //========================================================================
    // ██╗██████╗     ███████╗████████╗ █████╗  ██████╗ ███████╗
    // ██║██╔══██╗    ██╔════╝╚══██╔══╝██╔══██╗██╔════╝ ██╔════╝
    // ██║██║  ██║    ███████╗   ██║   ███████║██║  ███╗█████╗
    // ██║██║  ██║    ╚════██║   ██║   ██╔══██║██║   ██║██╔══╝
    // ██║██████╔╝    ███████║   ██║   ██║  ██║╚██████╔╝███████╗
    // ╚═╝╚═════╝     ╚══════╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚══════╝
    //========================================================================

    // Register File
    reg_file u_reg_file (
        .clk    (clk),
        .rst_n  (rst_n),
        .wen    (wb_reg_wen),       // Write enable from WB stage
        .addr_a (id_rs1_addr),      // Read addr 1 from ID stage
        .addr_b (id_rs2_addr),      // Read addr 2 from ID stage
        .addr_d (wb_rd_addr),       // Write addr from WB stage
        .data_d (wb_data),          // Write data from WB stage
        .data_a (id_rs1_data),
        .data_b (id_rs2_data)
    );

    // Immediate Generator
    imm_gen u_imm_gen (
        .inst    (id_inst),
        .imm_sel (id_imm_sel),
        .imm     (id_imm)
    );

    // Branch Comparator
    branch_comp u_branch_comp (
        .rs1_data (id_rs1_data),
        .rs2_data (id_rs2_data),
        .br_un    (id_br_un),
        .br_eq    (id_br_eq),
        .br_lt    (id_br_lt)
    );

    // Control Unit
    control_unit u_ctrl (
        .opcode  (id_opcode),
        .funct3  (id_funct3),
        .funct7  (id_funct7),
        .br_eq   (id_br_eq),
        .br_lt   (id_br_lt),
        .pc_sel  (id_pc_sel),
        .imm_sel (id_imm_sel),
        .reg_wen (id_reg_wen),
        .br_un   (id_br_un),
        .a_sel   (id_a_sel),
        .b_sel   (id_b_sel),
        .alu_sel (id_alu_sel),
        .mem_rw  (id_mem_rw),
        .wb_sel  (id_wb_sel)
    );

    // Hazard Detection Unit
    hazard_detection u_hazard (
        .id_ex_rd      (ex_rd_addr),
        .id_ex_wb_sel  (ex_wb_sel),
        .id_ex_reg_wen (ex_reg_wen),
        .if_id_rs1     (id_rs1_addr),
        .if_id_rs2     (id_rs2_addr),
        .stall         (stall),
        .flush_id_ex   (flush_id_ex)
    );

    //========================================================================
    // ID/EX Pipeline Register
    //========================================================================
    pipe_reg_id_ex u_id_ex (
        .clk           (clk),
        .rst_n         (rst_n),
        .flush         (flush_id_ex || flush_if_id),
        // Data
        .pc_in         (id_pc),
        .pc_plus4_in   (id_pc_plus4),
        .rs1_data_in   (id_rs1_data),
        .rs2_data_in   (id_rs2_data),
        .imm_in        (id_imm),
        .rs1_addr_in   (id_rs1_addr),
        .rs2_addr_in   (id_rs2_addr),
        .rd_addr_in    (id_rd_addr),
        .funct3_in     (id_funct3),
        // Control
        .reg_wen_in    (stall ? 1'b0 : id_reg_wen),
        .a_sel_in      (id_a_sel),
        .b_sel_in      (id_b_sel),
        .alu_sel_in    (id_alu_sel),
        .mem_rw_in     (stall ? 1'b0 : id_mem_rw),
        .wb_sel_in     (id_wb_sel),
        .pc_sel_in     (id_pc_sel),
        // Outputs
        .pc_out        (ex_pc),
        .pc_plus4_out  (ex_pc_plus4),
        .rs1_data_out  (ex_rs1_data),
        .rs2_data_out  (ex_rs2_data),
        .imm_out       (ex_imm),
        .rs1_addr_out  (ex_rs1_addr),
        .rs2_addr_out  (ex_rs2_addr),
        .rd_addr_out   (ex_rd_addr),
        .funct3_out    (ex_funct3),
        .reg_wen_out   (ex_reg_wen),
        .a_sel_out     (ex_a_sel),
        .b_sel_out     (ex_b_sel),
        .alu_sel_out   (ex_alu_sel),
        .mem_rw_out    (ex_mem_rw),
        .wb_sel_out    (ex_wb_sel),
        .pc_sel_out    (ex_pc_sel)
    );

    //========================================================================
    // ███████╗██╗  ██╗    ███████╗████████╗ █████╗  ██████╗ ███████╗
    // ██╔════╝╚██╗██╔╝    ██╔════╝╚══██╔══╝██╔══██╗██╔════╝ ██╔════╝
    // █████╗   ╚███╔╝     ███████╗   ██║   ███████║██║  ███╗█████╗
    // ██╔══╝   ██╔██╗     ╚════██║   ██║   ██╔══██║██║   ██║██╔══╝
    // ███████╗██╔╝ ██╗    ███████║   ██║   ██║  ██║╚██████╔╝███████╗
    // ╚══════╝╚═╝  ╚═╝    ╚══════╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚══════╝
    //========================================================================

    //------------------------------------------------------------------------
    // ★★★ FORWARDING UNIT ★★★
    // Đây là module trọng tâm của bài tập
    //------------------------------------------------------------------------
    forwarding_unit u_forwarding (
        .id_ex_rs1      (ex_rs1_addr),
        .id_ex_rs2      (ex_rs2_addr),
        .ex_mem_rd      (mem_rd_addr),
        .ex_mem_reg_wen (mem_reg_wen),
        .mem_wb_rd      (wb_rd_addr),
        .mem_wb_reg_wen (wb_reg_wen),
        .forward_a      (forward_a),
        .forward_b      (forward_b)
    );

    //------------------------------------------------------------------------
    // Forwarding MUX A: Select data source for ALU input A
    //   00 → rs1 data from ID/EX (no forwarding)
    //   01 → write-back data from MEM/WB stage
    //   10 → ALU result from EX/MEM stage
    //------------------------------------------------------------------------
    mux4 u_fwd_mux_a (
        .in0 (ex_rs1_data),        // 00: Normal - from register file
        .in1 (wb_data),            // 01: Forward from WB stage
        .in2 (mem_alu_result),     // 10: Forward from MEM stage
        .in3 (32'b0),             // 11: Unused
        .sel (forward_a),
        .out (ex_fwd_a_data)
    );

    //------------------------------------------------------------------------
    // Forwarding MUX B: Select data source for ALU input B
    //------------------------------------------------------------------------
    mux4 u_fwd_mux_b (
        .in0 (ex_rs2_data),        // 00: Normal - from register file
        .in1 (wb_data),            // 01: Forward from WB stage
        .in2 (mem_alu_result),     // 10: Forward from MEM stage
        .in3 (32'b0),             // 11: Unused
        .sel (forward_b),
        .out (ex_fwd_b_data)
    );

    //------------------------------------------------------------------------
    // ASel MUX: Select between forwarded rs1 data and PC
    //------------------------------------------------------------------------
    mux2 u_a_sel_mux (
        .in0 (ex_fwd_a_data),      // 0: rs1 (possibly forwarded)
        .in1 (ex_pc),              // 1: PC (for AUIPC, branches, JAL)
        .sel (ex_a_sel),
        .out (ex_alu_a)
    );

    //------------------------------------------------------------------------
    // BSel MUX: Select between forwarded rs2 data and Immediate
    //------------------------------------------------------------------------
    mux2 u_b_sel_mux (
        .in0 (ex_fwd_b_data),      // 0: rs2 (possibly forwarded)
        .in1 (ex_imm),            // 1: Immediate
        .sel (ex_b_sel),
        .out (ex_alu_b)
    );

    // ALU
    alu u_alu (
        .a       (ex_alu_a),
        .b       (ex_alu_b),
        .alu_sel (ex_alu_sel),
        .result  (ex_alu_result)
    );

    //========================================================================
    // EX/MEM Pipeline Register
    //========================================================================
    pipe_reg_ex_mem u_ex_mem (
        .clk            (clk),
        .rst_n          (rst_n),
        .pc_plus4_in    (ex_pc_plus4),
        .alu_result_in  (ex_alu_result),
        .rs2_data_in    (ex_fwd_b_data),   // Forwarded rs2 for store
        .rd_addr_in     (ex_rd_addr),
        .funct3_in      (ex_funct3),
        .reg_wen_in     (ex_reg_wen),
        .mem_rw_in      (ex_mem_rw),
        .wb_sel_in      (ex_wb_sel),
        .pc_plus4_out   (mem_pc_plus4),
        .alu_result_out (mem_alu_result),
        .rs2_data_out   (mem_rs2_data),
        .rd_addr_out    (mem_rd_addr),
        .funct3_out     (mem_funct3),
        .reg_wen_out    (mem_reg_wen),
        .mem_rw_out     (mem_mem_rw),
        .wb_sel_out     (mem_wb_sel)
    );

    //========================================================================
    // ███╗   ███╗███████╗███╗   ███╗    ███████╗████████╗ █████╗  ██████╗ ███████╗
    // ████╗ ████║██╔════╝████╗ ████║    ██╔════╝╚══██╔══╝██╔══██╗██╔════╝ ██╔════╝
    // ██╔████╔██║█████╗  ██╔████╔██║    ███████╗   ██║   ███████║██║  ███╗█████╗
    // ██║╚██╔╝██║██╔══╝  ██║╚██╔╝██║    ╚════██║   ██║   ██╔══██║██║   ██║██╔══╝
    // ██║ ╚═╝ ██║███████╗██║ ╚═╝ ██║    ███████║   ██║   ██║  ██║╚██████╔╝███████╗
    // ╚═╝     ╚═╝╚══════╝╚═╝     ╚═╝    ╚══════╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚══════╝
    //========================================================================

    // Data Memory
    dmem u_dmem (
        .clk    (clk),
        .wen    (mem_mem_rw),
        .addr   (mem_alu_result),
        .data_w (mem_rs2_data),
        .data_r (mem_read_data)
    );

    //========================================================================
    // MEM/WB Pipeline Register
    //========================================================================
    pipe_reg_mem_wb u_mem_wb (
        .clk            (clk),
        .rst_n          (rst_n),
        .pc_plus4_in    (mem_pc_plus4),
        .alu_result_in  (mem_alu_result),
        .mem_data_in    (mem_read_data),
        .rd_addr_in     (mem_rd_addr),
        .reg_wen_in     (mem_reg_wen),
        .wb_sel_in      (mem_wb_sel),
        .pc_plus4_out   (wb_pc_plus4),
        .alu_result_out (wb_alu_result),
        .mem_data_out   (wb_mem_data),
        .rd_addr_out    (wb_rd_addr),
        .reg_wen_out    (wb_reg_wen),
        .wb_sel_out     (wb_wb_sel)
    );

    //========================================================================
    // ██╗    ██╗██████╗     ███████╗████████╗ █████╗  ██████╗ ███████╗
    // ██║    ██║██╔══██╗    ██╔════╝╚══██╔══╝██╔══██╗██╔════╝ ██╔════╝
    // ██║ █╗ ██║██████╔╝    ███████╗   ██║   ███████║██║  ███╗█████╗
    // ██║███╗██║██╔══██╗    ╚════██║   ██║   ██╔══██║██║   ██║██╔══╝
    // ╚███╔███╔╝██████╔╝    ███████║   ██║   ██║  ██║╚██████╔╝███████╗
    //  ╚══╝╚══╝ ╚═════╝     ╚══════╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚══════╝
    //========================================================================

    // Write-Back MUX: Select data to write back to register file
    //   00 → Memory data (from DMEM)
    //   01 → ALU result
    //   10 → PC + 4 (for JAL, JALR)
    mux4 u_wb_mux (
        .in0 (wb_mem_data),        // 00: Memory read data
        .in1 (wb_alu_result),      // 01: ALU result
        .in2 (wb_pc_plus4),        // 10: PC + 4
        .in3 (32'b0),             // 11: Unused
        .sel (wb_wb_sel),
        .out (wb_data)
    );

    //========================================================================
    // Debug Output Assignments
    //========================================================================
    assign debug_pc         = pc_current;
    assign debug_inst       = if_inst;
    assign debug_alu_result = ex_alu_result;
    assign debug_wb_data    = wb_data;
    assign debug_wb_rd      = wb_rd_addr;
    assign debug_wb_wen     = wb_reg_wen;
    assign debug_forward_a  = forward_a;
    assign debug_forward_b  = forward_b;
    assign debug_stall      = stall;

endmodule
