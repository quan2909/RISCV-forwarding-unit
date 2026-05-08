//============================================================================
// Module: branch_comp
// Description: Branch Comparator
//              Compares two registers for branch instructions
//              Supports both signed and unsigned comparison
//============================================================================
module branch_comp (
    input  wire [31:0] rs1_data,   // Register rs1 data
    input  wire [31:0] rs2_data,   // Register rs2 data
    input  wire        br_un,      // BrUn: 1 = unsigned comparison
    output wire        br_eq,      // Branch Equal
    output wire        br_lt       // Branch Less Than
);

    // Equal comparison (same for signed/unsigned)
    assign br_eq = (rs1_data == rs2_data);

    // Less-than comparison
    assign br_lt = br_un ? (rs1_data < rs2_data) 
                         : ($signed(rs1_data) < $signed(rs2_data));

endmodule
