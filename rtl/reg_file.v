//============================================================================
// Module: reg_file
// Description: Register File - 32 registers x 32 bits
//              2 read ports (rs1, rs2), 1 write port (rd)
//              x0 is hardwired to 0
//              Write on falling edge, Read on rising edge (or combinational)
//============================================================================
module reg_file (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        wen,        // RegWEn - Write enable
    input  wire [4:0]  addr_a,     // AddrA - Read address 1 (rs1)
    input  wire [4:0]  addr_b,     // AddrB - Read address 2 (rs2)
    input  wire [4:0]  addr_d,     // AddrD - Write address (rd)
    input  wire [31:0] data_d,     // DataD - Write data
    output wire [31:0] data_a,     // DataA - Read data 1
    output wire [31:0] data_b      // DataB - Read data 2
);

    // 32 registers
    reg [31:0] regs [0:31];

    // Combinational read (with write-through for same-cycle read-after-write)
    assign data_a = (addr_a == 5'b0) ? 32'b0 : regs[addr_a];
    assign data_b = (addr_b == 5'b0) ? 32'b0 : regs[addr_b];

    // Synchronous write (on positive edge)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            regs[0]  <= 32'b0; regs[1]  <= 32'b0; regs[2]  <= 32'b0; regs[3]  <= 32'b0;
            regs[4]  <= 32'b0; regs[5]  <= 32'b0; regs[6]  <= 32'b0; regs[7]  <= 32'b0;
            regs[8]  <= 32'b0; regs[9]  <= 32'b0; regs[10] <= 32'b0; regs[11] <= 32'b0;
            regs[12] <= 32'b0; regs[13] <= 32'b0; regs[14] <= 32'b0; regs[15] <= 32'b0;
            regs[16] <= 32'b0; regs[17] <= 32'b0; regs[18] <= 32'b0; regs[19] <= 32'b0;
            regs[20] <= 32'b0; regs[21] <= 32'b0; regs[22] <= 32'b0; regs[23] <= 32'b0;
            regs[24] <= 32'b0; regs[25] <= 32'b0; regs[26] <= 32'b0; regs[27] <= 32'b0;
            regs[28] <= 32'b0; regs[29] <= 32'b0; regs[30] <= 32'b0; regs[31] <= 32'b0;
        end else if (wen && (addr_d != 5'b0)) begin
            // x0 is always 0, never written
            regs[addr_d] <= data_d;
        end
    end

endmodule
