
module instruction_decoder (
    input  logic [31:0] instruction,

    output logic [3:0]  opcode,
    output logic [3:0]  read_addr1,
    output logic [3:0]  read_addr2,
    output logic [3:0]  write_addr,
    output logic [15:0] immediate
);

    assign opcode = instruction[31:28];

    always_comb begin
        read_addr1 = 4'b0000;
        read_addr2 = 4'b0000;
        write_addr = 4'b0000;
        immediate  = instruction[19:4];

        case (opcode)

            // ADD, SUB, AND, OR
            4'b0000,
            4'b0001,
            4'b0010,
            4'b0011: begin
                write_addr = instruction[27:24];
                read_addr1 = instruction[23:20];
                read_addr2 = instruction[19:16];
            end

            // LD
            4'b0100: begin
                write_addr = instruction[27:24];
                read_addr1 = instruction[23:20];
            end

            // ST
            4'b0101: begin
                read_addr1 = instruction[23:20];
                read_addr2 = instruction[27:24];
            end

            // BEQ
            4'b0110: begin
                read_addr1 = instruction[27:24];
                read_addr2 = instruction[23:20];
            end

            default: begin
                read_addr1 = 4'b0000;
                read_addr2 = 4'b0000;
                write_addr = 4'b0000;
            end

        endcase
    end

endmodule
