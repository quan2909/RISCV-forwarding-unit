//============================================================================
// Module: imem
// Description: Instruction Memory (Read-only)
//              256 words x 32 bits = 1KB
//              Byte-addressable, word-aligned access
//============================================================================
module imem #(parameter MEM_SIZE = 256) (
    input  wire [31:0] addr,
    output wire [31:0] inst
);

    // Memory array: word-addressable
    reg [31:0] mem [0:MEM_SIZE-1];

    // Word-aligned read: addr[31:2] gives word index
    assign inst = mem[addr[31:2]];

    // Initialize memory
    // Quartus looks for the file relative to the project root directory.
    // For simulation (ModelSim), the file must be in the simulation working directory.
    // Place test_program.mem in both the project root and sim/ folder.
    integer i;
    initial begin
        for (i = 0; i < MEM_SIZE; i = i + 1)
            mem[i] = 32'h00000013;  // Default: NOP (addi x0, x0, 0)
        $readmemh("test_program.mem", mem);
    end

endmodule
