
module mux2_1 (
    input  logic [31:0] input0,
    input  logic [31:0] input1,
    input  logic        select,
    output logic [31:0] output_data
);

    always_comb begin
        if (select)
            output_data = input1;
        else
            output_data = input0;
    end

endmodule
