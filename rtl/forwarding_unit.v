//============================================================================
// Module: forwarding_unit
// Description: Data Forwarding (Bypassing) Unit
//
// Giải quyết DATA HAZARDS trong pipeline bằng cách detect khi một lệnh
// ở tầng EX cần dữ liệu từ lệnh đang ở tầng MEM hoặc WB, và forward
// dữ liệu trực tiếp thay vì chờ write-back vào register file.
//
// Outputs:
//   forward_a[1:0] - MUX select cho ALU input A (rs1)
//     2'b00: No forwarding    - Dùng giá trị từ register file (ID/EX)
//     2'b01: MEM/WB forwarding - Forward từ tầng WB (write-back data)
//     2'b10: EX/MEM forwarding - Forward từ tầng MEM (ALU result)
//
//   forward_b[1:0] - MUX select cho ALU input B (rs2)
//     2'b00: No forwarding
//     2'b01: MEM/WB forwarding
//     2'b10: EX/MEM forwarding
//
// Priority: EX/MEM hazard có ưu tiên cao hơn MEM/WB hazard
//           (vì EX/MEM chứa dữ liệu mới hơn)
//============================================================================
module forwarding_unit (
    // Source register addresses from ID/EX pipeline register (current EX instruction)
    input  wire [4:0] id_ex_rs1,       // Rs1 address of instruction in EX stage
    input  wire [4:0] id_ex_rs2,       // Rs2 address of instruction in EX stage

    // Destination register and write enable from EX/MEM pipeline register
    input  wire [4:0] ex_mem_rd,       // Rd address of instruction in MEM stage
    input  wire       ex_mem_reg_wen,  // RegWrite of instruction in MEM stage

    // Destination register and write enable from MEM/WB pipeline register
    input  wire [4:0] mem_wb_rd,       // Rd address of instruction in WB stage
    input  wire       mem_wb_reg_wen,  // RegWrite of instruction in WB stage

    // Forwarding control outputs
    output reg  [1:0] forward_a,       // Forwarding MUX select for ALU input A
    output reg  [1:0] forward_b        // Forwarding MUX select for ALU input B
);

    //------------------------------------------------------------------------
    // Forward A Logic (cho rs1 / ALU input A)
    //------------------------------------------------------------------------
    always @(*) begin
        // Mặc định: không forward, dùng giá trị từ register file
        forward_a = 2'b00;

        //--------------------------------------------------------------------
        // EX Hazard (Priority 1 - Highest)
        // Điều kiện: Lệnh ở tầng MEM (vừa qua EX) ghi vào register
        //            VÀ register đích KHÔNG phải x0
        //            VÀ register đích trùng với rs1 của lệnh đang ở EX
        //
        // Ví dụ:
        //   add x1, x2, x3    <- Đang ở MEM, vừa tính xong x1
        //   sub x4, x1, x5    <- Đang ở EX, cần đọc x1
        //   → Forward ALU result từ EX/MEM về ALU input A
        //--------------------------------------------------------------------
        if (ex_mem_reg_wen 
            && (ex_mem_rd != 5'b00000) 
            && (ex_mem_rd == id_ex_rs1)) begin
            forward_a = 2'b10;  // Forward từ EX/MEM (ALU result)
        end

        //--------------------------------------------------------------------
        // MEM Hazard (Priority 2 - Lower)
        // Điều kiện: Lệnh ở tầng WB ghi vào register
        //            VÀ register đích KHÔNG phải x0
        //            VÀ KHÔNG có EX hazard cho cùng register
        //            VÀ register đích trùng với rs1 của lệnh đang ở EX
        //
        // Ví dụ:
        //   add x1, x2, x3    <- Đang ở WB
        //   nop                <- Đang ở MEM (không ghi x1)
        //   sub x4, x1, x5    <- Đang ở EX, cần đọc x1
        //   → Forward write-back data từ MEM/WB về ALU input A
        //
        // Lưu ý: Điều kiện "không có EX hazard" đảm bảo rằng nếu
        //         cả EX/MEM và MEM/WB đều ghi cùng register, ta forward
        //         giá trị MỚI HƠN (từ EX/MEM)
        //--------------------------------------------------------------------
        else if (mem_wb_reg_wen 
                 && (mem_wb_rd != 5'b00000)
                 && !(ex_mem_reg_wen && (ex_mem_rd != 5'b00000) 
                      && (ex_mem_rd == id_ex_rs1))
                 && (mem_wb_rd == id_ex_rs1)) begin
            forward_a = 2'b01;  // Forward từ MEM/WB (write-back data)
        end
    end

    //------------------------------------------------------------------------
    // Forward B Logic (cho rs2 / ALU input B)
    // Logic tương tự Forward A nhưng cho rs2
    //------------------------------------------------------------------------
    always @(*) begin
        forward_b = 2'b00;

        // EX Hazard cho rs2
        if (ex_mem_reg_wen 
            && (ex_mem_rd != 5'b00000) 
            && (ex_mem_rd == id_ex_rs2)) begin
            forward_b = 2'b10;
        end

        // MEM Hazard cho rs2
        else if (mem_wb_reg_wen 
                 && (mem_wb_rd != 5'b00000)
                 && !(ex_mem_reg_wen && (ex_mem_rd != 5'b00000) 
                      && (ex_mem_rd == id_ex_rs2))
                 && (mem_wb_rd == id_ex_rs2)) begin
            forward_b = 2'b01;
        end
    end

endmodule
