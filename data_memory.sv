
module data_memory (
    input  logic        clk,
    input  logic        MemWrite,
    input  logic [31:0] address,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);

    logic [31:0] memory [0:255];

    integer i;

    // Initialize data memory
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'b0;

        memory[0] = 32'd10;
        memory[1] = 32'd20;
        memory[2] = 32'd30;
        memory[3] = 32'd40;
    end

    // Write operation
    always @(posedge clk) begin
        if (MemWrite) begin
            if (address[31:2] < 256)
                memory[address[9:2]] <= write_data;
        end
    end

    // Read operation
    always_comb begin
        if (address[31:2] < 256)
            read_data = memory[address[9:2]];
        else
            read_data = 32'b0;
    end

endmodule
