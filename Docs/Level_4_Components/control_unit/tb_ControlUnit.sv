`timescale 1ns/1ps

module tb_Control_Unit;
    logic [31:0] instr;
    logic        Zero;
    logic        PCSrc;
    logic [1:0]  ResultSrc;
    logic        MEMWrite;
    logic [3:0]  ALUControls;
    logic        ALUSrc;
    logic [2:0]  ImmSrc;
    logic        RegWrite;

    int errors = 0;

    // Instantiate DUT
    Control_Unit dut (
        .instr       (instr),
        .Zero        (Zero),
        .PCSrc       (PCSrc),
        .ResultSrc   (ResultSrc),
        .MEMWrite    (MEMWrite),
        .ALUControls (ALUControls),
        .ALUSrc      (ALUSrc),
        .ImmSrc      (ImmSrc),
        .RegWrite    (RegWrite)
    );

    task automatic check_ctrl(
        input logic [31:0] instruction,
        input logic        z_flag,
        input logic        exp_PCSrc,
        input logic [1:0]  exp_ResultSrc,
        input logic        exp_MEMWrite,
        input logic [3:0]  exp_ALUControls,
        input logic        exp_ALUSrc,
        input logic [2:0]  exp_ImmSrc,
        input logic        exp_RegWrite,
        input string       label
    );
        instr = instruction;
        Zero  = z_flag;
        #1; // let combinational logic settle

        if (PCSrc       !== exp_PCSrc       ||
            ResultSrc   !== exp_ResultSrc   ||
            MEMWrite    !== exp_MEMWrite    ||
            ALUControls !== exp_ALUControls ||
            ALUSrc      !== exp_ALUSrc      ||
            ImmSrc      !== exp_ImmSrc      ||
            RegWrite    !== exp_RegWrite) begin
            $display("FAIL [%s]: instr=%h Z=%b", label, instruction, z_flag);
            $display("  got: PCSrc=%b ResSrc=%b MemW=%b ALUCtrl=%b ALUSrc=%b ImmSrc=%b RegW=%b",
                     PCSrc, ResultSrc, MEMWrite, ALUControls, ALUSrc, ImmSrc, RegWrite);
            $display("  exp: PCSrc=%b ResSrc=%b MemW=%b ALUCtrl=%b ALUSrc=%b ImmSrc=%b RegW=%b",
                     exp_PCSrc, exp_ResultSrc, exp_MEMWrite, exp_ALUControls, exp_ALUSrc, exp_ImmSrc, exp_RegWrite);
            errors++;
        end else begin
            $display("PASS [%s]", label);
        end
    endtask

    initial begin
        $dumpfile("tb_Control_Unit.vcd");
        $dumpvars(0, tb_Control_Unit);

        // ------------------------------------------------------------------
        // R-type (op = 7'b0110011): PCSrc=0, ResSrc=00, MemW=0, ALUSrc=0, ImmSrc=000, RegW=1
        // ------------------------------------------------------------------
        check_ctrl(32'h0000_0033, 0, 0, 2'b00, 0, 4'b0000, 0, 3'b000, 1, "R-type ADD");
        check_ctrl(32'h4000_0033, 0, 0, 2'b00, 0, 4'b1000, 0, 3'b000, 1, "R-type SUB");
        check_ctrl(32'h0000_1033, 0, 0, 2'b00, 0, 4'b0001, 0, 3'b000, 1, "R-type SLL");
        check_ctrl(32'h0000_2033, 0, 0, 2'b00, 0, 4'b0010, 0, 3'b000, 1, "R-type SLT");
        check_ctrl(32'h0000_3033, 0, 0, 2'b00, 0, 4'b0011, 0, 3'b000, 1, "R-type SLTU");
        check_ctrl(32'h0000_4033, 0, 0, 2'b00, 0, 4'b0100, 0, 3'b000, 1, "R-type XOR");
        check_ctrl(32'h0000_5033, 0, 0, 2'b00, 0, 4'b0101, 0, 3'b000, 1, "R-type SRL");
        check_ctrl(32'h4000_5033, 0, 0, 2'b00, 0, 4'b1101, 0, 3'b000, 1, "R-type SRA");
        check_ctrl(32'h0000_6033, 0, 0, 2'b00, 0, 4'b0110, 0, 3'b000, 1, "R-type OR");
        check_ctrl(32'h0000_7033, 0, 0, 2'b00, 0, 4'b0111, 0, 3'b000, 1, "R-type AND");

        // ------------------------------------------------------------------
        // I-type ALU (op = 7'b0010011): PCSrc=0, ResSrc=00, MemW=0, ALUSrc=1, ImmSrc=000, RegW=1
        // ------------------------------------------------------------------
        check_ctrl(32'h0050_0093, 0, 0, 2'b00, 0, 4'b0000, 1, 3'b000, 1, "I-type ADDI (+5)");
        // Edge case: negative immediate sets instr[30]=1, must still be ADD (not SUB)
        check_ctrl(32'hFFF0_0093, 0, 0, 2'b00, 0, 4'b0000, 1, 3'b000, 1, "I-type ADDI (-1, instr[30]=1)");
        check_ctrl(32'h0000_1093, 0, 0, 2'b00, 0, 4'b0001, 1, 3'b000, 1, "I-type SLLI");
        check_ctrl(32'h0000_5093, 0, 0, 2'b00, 0, 4'b0101, 1, 3'b000, 1, "I-type SRLI");
        check_ctrl(32'h4000_5093, 0, 0, 2'b00, 0, 4'b1101, 1, 3'b000, 1, "I-type SRAI");
        check_ctrl(32'h0000_7093, 0, 0, 2'b00, 0, 4'b0111, 1, 3'b000, 1, "I-type ANDI");

        // ------------------------------------------------------------------
        // Memory, Branch, Jump, LUI
        // ------------------------------------------------------------------
        // lw (op = 7'b0000011)
        check_ctrl(32'h0000_2003, 0, 0, 2'b01, 0, 4'b0000, 1, 3'b000, 1, "lw");
        // sw (op = 7'b0100011)
        check_ctrl(32'h0000_2023, 0, 0, 2'b00, 1, 4'b0000, 1, 3'b001, 0, "sw");
        // beq (op = 7'b1100011) - not taken (Z=0) vs taken (Z=1)
        check_ctrl(32'h0000_0063, 0, 0, 2'b00, 0, 4'b1000, 0, 3'b010, 0, "beq (Z=0, not taken)");
        check_ctrl(32'h0000_0063, 1, 1, 2'b00, 0, 4'b1000, 0, 3'b010, 0, "beq (Z=1, taken)");
        // jal (op = 7'b1101111)
        check_ctrl(32'h0000_006F, 0, 1, 2'b10, 0, 4'b0000, 0, 3'b011, 1, "jal");
        // lui (op = 7'b0110111)
        check_ctrl(32'h1234_5037, 0, 0, 2'b00, 0, 4'b0000, 1, 3'b100, 1, "lui");

        // ------------------------------------------------------------------
        // Invalid opcode (default case)
        // ------------------------------------------------------------------
        check_ctrl(32'h0000_007F, 1, 0, 2'b00, 0, 4'b0000, 0, 3'b000, 0, "default (invalid opcode)");

        if (errors == 0)
            $display("\nALL CONTROL UNIT TESTS PASSED!");
        else
            $display("\nFINISHED WITH %0d ERROR(S).", errors);

        $finish;
    end
endmodule