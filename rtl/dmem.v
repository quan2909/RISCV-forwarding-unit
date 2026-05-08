//============================================================================
// Module: dmem
// Description: Data Memory (Read/Write)
//              256 words x 32 bits = 1KB
//              Synchronous write, Asynchronous read
//============================================================================
module dmem #(parameter MEM_SIZE = 256) (
    input  wire        clk,
    input  wire        wen,        // Write enable (MemRW)
    input  wire [31:0] addr,       // Address
    input  wire [31:0] data_w,     // Write data (DataW)
    output wire [31:0] data_r      // Read data (DataR)
);

    // Memory array
    reg [31:0] mem [0:MEM_SIZE-1];

    // Asynchronous read
    assign data_r = mem[addr[31:2]];

    // Synchronous write
    always @(posedge clk) begin
        if (wen) begin
            mem[addr[31:2]] <= data_w;
        end
    end

    // Initialize memory to 0
    integer i;
    initial begin
        for (i = 0; i < MEM_SIZE; i = i + 1)
            mem[i] = 32'h0;
    end

endmodule
