
module program_counter (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] branch_target,
    input  logic        branch_taken,
    output logic [31:0] PC
);

    always_ff @(posedge clk) begin
        if (reset)
            PC <= 32'b0;
        else if (branch_taken)
            PC <= branch_target;
        else
            PC <= PC + 32'd4;
    end

endmodule
