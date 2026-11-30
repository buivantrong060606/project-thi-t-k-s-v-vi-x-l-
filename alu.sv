
module alu (
    input  logic [31:0] A,
    input  logic [31:0] B,
    input  logic [1:0]  ALUControl,

    output logic [31:0] ALUResult,
    output logic        Zero
);

    always_comb begin
        case (ALUControl)
            2'b00: ALUResult = A + B;
            2'b01: ALUResult = A - B;
            2'b10: ALUResult = A & B;
            2'b11: ALUResult = A | B;

            default: ALUResult = 32'b0;
        endcase
    end

    assign Zero = (ALUResult == 32'b0);

endmodule
