module Control_Unit(
    input  logic [31:0] instr,
    input  logic        Zero,
    output logic        PCSrc,
    output logic [1:0]  ResultSrc,
    output logic        MEMWrite,
    output logic [3:0]  ALUControls,
    output logic        ALUSrc,
    output logic [2:0]  ImmSrc,
    output logic        RegWrite
);
    logic       branch;
    logic       jump;
    logic [1:0] ALUOp;

    
    always_comb begin : maindecoder
        // {RegWrite, ImmSrc[2:0], ALUSrc, MEMWrite, ResultSrc[1:0], branch, jump, ALUOp[1:0]}
        case (instr[6:0])
            7'b0110011: {RegWrite, ImmSrc, ALUSrc, MEMWrite, ResultSrc, branch, jump, ALUOp} = 12'b1_000_0_0_00_0_0_10; // R-type

            7'b0010011: {RegWrite, ImmSrc, ALUSrc, MEMWrite, ResultSrc, branch, jump, ALUOp} = 12'b1_000_1_0_00_0_0_10; // I-type ALU

            7'b0000011: {RegWrite, ImmSrc, ALUSrc, MEMWrite, ResultSrc, branch, jump, ALUOp} = 12'b1_000_1_0_01_0_0_00; // lw

            7'b0100011: {RegWrite, ImmSrc, ALUSrc, MEMWrite, ResultSrc, branch, jump, ALUOp} = 12'b0_001_1_1_00_0_0_00; // sw

            7'b1100011: {RegWrite, ImmSrc, ALUSrc, MEMWrite, ResultSrc, branch, jump, ALUOp} = 12'b0_010_0_0_00_1_0_01; // beq (B-type)

            7'b1101111: {RegWrite, ImmSrc, ALUSrc, MEMWrite, ResultSrc, branch, jump, ALUOp} = 12'b1_011_0_0_10_0_1_00; // jal

            7'b0110111: {RegWrite, ImmSrc, ALUSrc, MEMWrite, ResultSrc, branch, jump, ALUOp} = 12'b1_100_1_0_00_0_0_00; // lui

            default:    {RegWrite, ImmSrc, ALUSrc, MEMWrite, ResultSrc, branch, jump, ALUOp} = 12'b0_000_0_0_00_0_0_00;
            
        endcase
    end

   -
    // ALU Decoder

    always_comb begin : aludecoder
        case (ALUOp)
            2'b00: ALUControls = 4'b0000; // ADD (lw, sw, lui)
            2'b01: ALUControls = 4'b1000; // SUB (beq / branches)
            2'b10: begin
                case (instr[14:12]) // funct3
                    3'b000: ALUControls = (instr[5] & instr[30]) ? 4'b1000 : 4'b0000; // SUB if R-type & funct7[5]=1, else ADD
                    3'b001: ALUControls = 4'b0001; // SLL / SLLI
                    3'b010: ALUControls = 4'b0010; // SLT / SLTI
                    3'b011: ALUControls = 4'b0011; // SLTU / SLTIU
                    3'b100: ALUControls = 4'b0100; // XOR / XORI
                    3'b101: ALUControls = instr[30] ? 4'b1101 : 4'b0101; // SRA / SRAI vs SRL / SRLI
                    3'b110: ALUControls = 4'b0110; // OR / ORI
                    3'b111: ALUControls = 4'b0111; // AND / ANDI
                    default: ALUControls = 4'b0000;
                endcase
            end
            default: ALUControls = 4'b0000;
        endcase
    end


    assign PCSrc = (branch & Zero) | jump;

endmodule