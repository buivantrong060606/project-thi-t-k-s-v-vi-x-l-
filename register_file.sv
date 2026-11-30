
module register_file (
    input  logic        clk,
    input  logic        reset,

    input  logic [3:0]  read_addr1,
    input  logic [3:0]  read_addr2,
    output logic [31:0] read_data1,
    output logic [31:0] read_data2,

    input  logic [3:0]  write_addr,
    input  logic [31:0] write_data,
    input  logic        reg_write
);

    logic [31:0] registers [0:15];

    integer i;

    // Synchronous reset and register write
    always_ff @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1)
                registers[i] <= 32'b0;
        end
        else if (reg_write) begin
            registers[write_addr] <= write_data;
        end
    end

    // Two asynchronous read ports
    assign read_data1 = registers[read_addr1];
    assign read_data2 = registers[read_addr2];

endmodule
