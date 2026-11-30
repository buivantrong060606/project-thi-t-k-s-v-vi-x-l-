
`timescale 1ns/1ps

module tb_top;

    logic clk;
    logic reset;

    logic [31:0] PC_out;
    logic [31:0] instruction_out;
    logic valid_out;

    integer pass_count;

    // =====================================
    // CPU INSTANCE
    // =====================================

    arm_single_cycle dut (
        .clk(clk),
        .reset(reset),
        .PC_out(PC_out),
        .instruction_out(instruction_out),
        .valid_out(valid_out)
    );

    // =====================================
    // CLOCK GENERATION
    // =====================================

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // =====================================
    // INSTRUCTION ENCODERS
    // =====================================

    function automatic [31:0] enc_rr(
        input logic [3:0] op,
        input logic [3:0] rd,
        input logic [3:0] rn,
        input logic [3:0] rm
    );
        enc_rr = {op, rd, rn, rm, 16'b0};
    endfunction

    function automatic [31:0] enc_mem(
        input logic [3:0] op,
        input logic [3:0] rt,
        input logic [3:0] rn,
        input logic [15:0] imm
    );
        enc_mem = {op, rt, rn, imm, 4'b0};
    endfunction

    function automatic [31:0] enc_beq(
        input logic [3:0] rs1,
        input logic [3:0] rs2,
        input logic [15:0] offset
    );
        enc_beq = {4'b0110, rs1, rs2, offset, 4'b0};
    endfunction

    // =====================================
    // EXECUTE ONE INSTRUCTION
    // =====================================

    task automatic step;
        logic [31:0] old_pc;
        logic [31:0] old_instruction;

        begin
            old_pc = dut.PC;
            old_instruction = dut.instruction;

            @(posedge clk);
            #1;

            $display(
                "PC=%h INS=%h NEXT_PC=%h R1=%0d R2=%0d R3=%0d R0=%0d",
                old_pc,
                old_instruction,
                dut.PC,
                dut.REG_FILE.registers[1],
                dut.REG_FILE.registers[2],
                dut.REG_FILE.registers[3],
                dut.REG_FILE.registers[0]
            );
        end
    endtask

    // =====================================
    // CHECK REGISTER
    // =====================================

    task automatic check_reg(
        input logic [3:0] addr,
        input logic [31:0] expected,
        input string test_name
    );
        begin
            if (dut.REG_FILE.registers[addr] !== expected) begin
                $display("FAIL: %s", test_name);
                $display("Expected = %0d", expected);
                $display("Actual   = %0d",
                         dut.REG_FILE.registers[addr]);
                $fatal(1);
            end
            else begin
                $display("PASS: %s", test_name);
                pass_count = pass_count + 1;
            end
        end
    endtask

    // =====================================
    // MAIN TEST
    // =====================================

    initial begin

        reset = 1'b1;
        pass_count = 0;

        // Wait for memory initialization
        #1;

        // ---------------------------------
        // PROGRAM
        // ---------------------------------

        // 0: LD R1, [R0, #0]
        dut.IMEM.memory[0] =
            enc_mem(4'b0100, 4'd1, 4'd0, 16'd0);

        // 1: LD R2, [R0, #4]
        dut.IMEM.memory[1] =
            enc_mem(4'b0100, 4'd2, 4'd0, 16'd4);

        // 2: ADD R3, R1, R2
        dut.IMEM.memory[2] =
            enc_rr(4'b0000, 4'd3, 4'd1, 4'd2);

        // 3: SUB R4, R2, R1
        dut.IMEM.memory[3] =
            enc_rr(4'b0001, 4'd4, 4'd2, 4'd1);

        // 4: AND R5, R1, R2
        dut.IMEM.memory[4] =
            enc_rr(4'b0010, 4'd5, 4'd1, 4'd2);

        // 5: OR R6, R1, R2
        dut.IMEM.memory[5] =
            enc_rr(4'b0011, 4'd6, 4'd1, 4'd2);

        // 6: ST R3, [R0, #8]
        dut.IMEM.memory[6] =
            enc_mem(4'b0101, 4'd3, 4'd0, 16'd8);

        // 7: BEQ R3, R6, #1
        // R3 = R6 = 30, branch taken
        dut.IMEM.memory[7] =
            enc_beq(4'd3, 4'd6, 16'd1);

        // 8: This instruction must be skipped
        // ADD R8, R3, R3
        dut.IMEM.memory[8] =
            enc_rr(4'b0000, 4'd8, 4'd3, 4'd3);

        // 9: BEQ R1, R2, #1
        // 10 != 20, branch not taken
        dut.IMEM.memory[9] =
            enc_beq(4'd1, 4'd2, 16'd1);

        // 10: ADD R7, R1, R1
        dut.IMEM.memory[10] =
            enc_rr(4'b0000, 4'd7, 4'd1, 4'd1);


        // ---------------------------------
        // RESET
        // ---------------------------------

        repeat (2) @(posedge clk);

        @(negedge clk);
        reset = 1'b0;

        #1;

        $display("");
        $display("========== START CPU TEST ==========");


        // ---------------------------------
        // EXECUTE PROGRAM
        // ---------------------------------

        step();
        check_reg(4'd1, 32'd10, "LD R1");

        step();
        check_reg(4'd2, 32'd20, "LD R2");

        step();
        check_reg(4'd3, 32'd30, "ADD");

        step();
        check_reg(4'd4, 32'd10, "SUB");

        step();
        check_reg(4'd5, 32'd0, "AND");

        step();
        check_reg(4'd6, 32'd30, "OR");

        step();

        if (dut.DMEM.memory[2] !== 32'd30)
            $fatal(1, "FAIL: ST");
        else begin
            $display("PASS: ST");
            pass_count = pass_count + 1;
        end

        // BEQ taken
        step();

        if (dut.PC !== 32'd36)
            $fatal(1, "FAIL: BEQ taken - wrong target");
        else begin
            $display("PASS: BEQ taken");
            pass_count = pass_count + 1;
        end

        // BEQ not taken
        step();

        if (dut.PC !== 32'd40)
            $fatal(1, "FAIL: BEQ not taken");
        else begin
            $display("PASS: BEQ not taken");
            pass_count = pass_count + 1;
        end

        // ADD R7
        step();
        check_reg(4'd7, 32'd20, "ADD after BEQ");

        // Verify skipped instruction
        check_reg(4'd8, 32'd0, "BEQ skip instruction");


        // ---------------------------------
        // FINAL RESULT
        // ---------------------------------

        $display("");
        $display("====================================");
        $display("VERIFICATION FINISHED");
        $display("PASS COUNT = %0d", pass_count);
        $display("====================================");

        if (pass_count == 11)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule
