
module sign_extend (
    input  logic [15:0] immediate,
    output logic [31:0] extended
);

    assign extended = {{16{immediate[15]}}, immediate};

endmodule
