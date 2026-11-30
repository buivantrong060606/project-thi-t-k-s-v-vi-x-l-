
module control_unit (
    input  logic [3:0] opcode,

    output logic       RegWrite,
    output logic       MemWrite,
    output logic       MemToReg,
    output logic       ALUSrc,
    output logic       Branch,
    output logic       valid,
    output logic [1:0] ALUControl
);

    always_comb begin
        RegWrite  = 1'b0;
        MemWrite  = 1'b0;
        MemToReg  = 1'b0;
        ALUSrc    = 1'b0;
        Branch    = 1'b0;
        ALUControl = 2'b00;
        valid     = 1'b1;

        case (opcode)

            4'b0000: begin
                // ADD
                RegWrite   = 1'b1;
                ALUControl = 2'b00;
            end

            4'b0001: begin
                // SUB
                RegWrite   = 1'b1;
                ALUControl = 2'b01;
            end

            4'b0010: begin
                // AND
                RegWrite   = 1'b1;
                ALUControl = 2'b10;
            end

            4'b0011: begin
                // OR
                RegWrite   = 1'b1;
                ALUControl = 2'b11;
            end

            4'b0100: begin
                // LD
                RegWrite   = 1'b1;
                MemToReg   = 1'b1;
                ALUSrc     = 1'b1;
                ALUControl = 2'b00;
            end

            4'b0101: begin
                // ST
                MemWrite   = 1'b1;
                ALUSrc     = 1'b1;
                ALUControl = 2'b00;
            end

            4'b0110: begin
                // BEQ
                Branch     = 1'b1;
                ALUControl = 2'b01;
            end

            default: begin
                valid = 1'b0;
            end

        endcase
    end

endmodule
