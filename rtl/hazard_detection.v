//============================================================================
// Module: hazard_detection
// Description: Hazard Detection Unit
//
// Phát hiện LOAD-USE HAZARD: Khi lệnh LOAD ở tầng EX và lệnh tiếp theo
// ở tầng ID cần đọc register mà LOAD sẽ ghi.
// Forwarding KHÔNG thể giải quyết load-use hazard vì dữ liệu từ memory
// chưa sẵn sàng cho đến cuối tầng MEM.
//
// Giải pháp: Stall pipeline 1 cycle (chèn bubble)
//   - Stall PC (giữ nguyên giá trị PC)
//   - Stall IF/ID register (giữ nguyên instruction)
//   - Flush ID/EX register (chèn NOP)
//
// Ví dụ:
//   lw  x1, 0(x2)     <- Đang ở EX, sẽ load data vào x1
//   add x3, x1, x4    <- Đang ở ID, cần đọc x1
//   → Phải stall 1 cycle, sau đó forward từ MEM/WB
//============================================================================
module hazard_detection (
    // From ID/EX pipeline register (lệnh đang ở EX)
    input  wire [4:0] id_ex_rd,        // Destination register
    input  wire [1:0] id_ex_wb_sel,    // WBSel - check if it's a LOAD (00 = mem)
    input  wire       id_ex_reg_wen,   // RegWrite enable

    // From IF/ID pipeline register (lệnh đang ở ID)
    input  wire [4:0] if_id_rs1,       // Source register 1
    input  wire [4:0] if_id_rs2,       // Source register 2

    // Stall and flush outputs
    output wire       stall,           // Stall PC and IF/ID register
    output wire       flush_id_ex      // Flush ID/EX (insert NOP bubble)
);

    // Detect load-use hazard
    // Load instruction has wb_sel == 2'b00 (write-back from memory)
    wire is_load = id_ex_reg_wen && (id_ex_wb_sel == 2'b00);

    wire hazard = is_load && (id_ex_rd != 5'b0) &&
                  ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2));

    assign stall      = hazard;
    assign flush_id_ex = hazard;

endmodule
