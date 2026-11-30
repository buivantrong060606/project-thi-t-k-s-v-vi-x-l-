
module instruction_memory (
    input  logic [31:0] address,
    output logic [31:0] instruction
);

    logic [31:0] memory [0:255];

    initial begin
        // Initialize instruction memory
        memory[0] = 32'b0;
        memory[1] = 32'b0;
        memory[2] = 32'b0;
        memory[3] = 32'b0;
        memory[4] = 32'b0;
        memory[5] = 32'b0;
        memory[6] = 32'b0;
        memory[7] = 32'b0;

        // Remaining memory initialized to zero
        for (integer i = 8; i < 256; i = i + 1)
            memory[i] = 32'b0;
    end

    always_comb begin
        if (address[31:2] < 256)
            instruction = memory[address[9:2]];
        else
            instruction = 32'b0;
    end

endmodule
