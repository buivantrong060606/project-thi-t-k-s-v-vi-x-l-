
module branch_unit (
    input  logic        Branch,
    input  logic [31:0] read_data1,
    input  logic [31:0] read_data2,
    input  logic [31:0] PC,
    input  logic [31:0] branch_offset,
    output logic        branch_taken,
    output logic [31:0] branch_target
);

    always_comb begin
        branch_taken = Branch && (read_data1 == read_data2);

        branch_target = PC + 32'd4 + (branch_offset << 2);
    end

endmodule
