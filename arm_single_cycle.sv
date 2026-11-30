
module arm_single_cycle (
    input  logic        clk,
    input  logic        reset,

    output logic [31:0] PC_out,
    output logic [31:0] instruction_out,
    output logic        valid_out
);

    // =========================================
    // 1. Internal signals
    // =========================================

    logic [31:0] PC;
    logic [31:0] instruction;

    logic [3:0] opcode;
    logic [3:0] read_addr1;
    logic [3:0] read_addr2;
    logic [3:0] write_addr;

    logic [15:0] immediate;
    logic [31:0] extended_immediate;

    logic RegWrite;
    logic MemWrite;
    logic MemToReg;
    logic ALUSrc;
    logic Branch;
    logic [1:0] ALUControl;

    logic [31:0] read_data1;
    logic [31:0] read_data2;
    logic [31:0] write_data;

    logic [31:0] ALU_input_B;
    logic [31:0] ALU_result;
    logic ALU_zero;

    logic [31:0] memory_data;

    logic branch_taken;
    logic [31:0] branch_target;


    // =========================================
    // 2. Program Counter
    // =========================================

    program_counter PC_UNIT (
        .clk(clk),
        .reset(reset),
        .branch_target(branch_target),
        .branch_taken(branch_taken),
        .PC(PC)
    );


    // =========================================
    // 3. Instruction Memory
    // =========================================

    instruction_memory IMEM (
        .address(PC),
        .instruction(instruction)
    );


    // =========================================
    // 4. Instruction Decoder
    // =========================================

    instruction_decoder DECODER (
        .instruction(instruction),
        .opcode(opcode),
        .read_addr1(read_addr1),
        .read_addr2(read_addr2),
        .write_addr(write_addr),
        .immediate(immediate)
    );


    // =========================================
    // 5. Control Unit
    // =========================================

    control_unit CONTROL (
        .opcode(opcode),
        .RegWrite(RegWrite),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .ALUSrc(ALUSrc),
        .Branch(Branch),
        .valid(valid_out),
        .ALUControl(ALUControl)
    );


    // =========================================
    // 6. Register File
    // =========================================

    register_file REG_FILE (
        .clk(clk),
        .reset(reset),
        .read_addr1(read_addr1),
        .read_addr2(read_addr2),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .write_addr(write_addr),
        .write_data(write_data),
        .reg_write(RegWrite)
    );


    // =========================================
    // 7. Sign Extend
    // =========================================

    sign_extend SIGN_EXT (
        .immediate(immediate),
        .extended(extended_immediate)
    );


    // =========================================
    // 8. ALU Input MUX
    // =========================================

    mux2_1 ALU_MUX (
        .input0(read_data2),
        .input1(extended_immediate),
        .select(ALUSrc),
        .output_data(ALU_input_B)
    );


    // =========================================
    // 9. ALU
    // =========================================

    alu ALU_UNIT (
        .A(read_data1),
        .B(ALU_input_B),
        .ALUControl(ALUControl),
        .ALUResult(ALU_result),
        .Zero(ALU_zero)
    );


    // =========================================
    // 10. Data Memory
    // =========================================

    data_memory DMEM (
        .clk(clk),
        .MemWrite(MemWrite),
        .address(ALU_result),
        .write_data(read_data2),
        .read_data(memory_data)
    );


    // =========================================
    // 11. Write Back MUX
    // =========================================

    mux2_1 WRITEBACK_MUX (
        .input0(ALU_result),
        .input1(memory_data),
        .select(MemToReg),
        .output_data(write_data)
    );


    // =========================================
    // 12. Branch Unit
    // =========================================

    branch_unit BRANCH (
        .Branch(Branch),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .PC(PC),
        .branch_offset(extended_immediate),
        .branch_taken(branch_taken),
        .branch_target(branch_target)
    );


    // =========================================
    // 13. CPU Outputs
    // =========================================

    assign PC_out = PC;
    assign instruction_out = instruction;

endmodule
