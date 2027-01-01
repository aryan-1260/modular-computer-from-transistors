module singleCycle (
    input logic reset ,
    input logic clk,
    //outputs for testing purposes
    output logic [31:0] writeData,
    output logic [31:0] dataAdr,
    output logic MEMWrite
);

logic [31:0] PCNext,PC,instr,ImmExt,PCTarget,PCplus4,SrcA,SrcB,ALUResult, ReadData,WriteData,Result;
logic PCSrc, ALUSrc, RegWrite,Zero;
logic [1:0] ResultSrc;
logic [2:0] ImmSrc;
logic [3:0] ALUControls;

//MUX for selecting where instruction address comes from
mux2_32 mux1(
    .A(PCplus4),
    .B(PCTarget),
    .sel(PCSrc),
    .S(PCNext)
);

//PC register
PCReg pcreg(
    .clk(clk),
    .rst(reset),
    .PCNext(PCNext),
    .PCOut(PC)
);

//Instruction Memory
imem im(
    .a(PC),
    .rd(instr)
);

PCAdder pcplus4(
    .PCOut(PC),
    .PCPlus4(PCplus4)
);

//Register file
RegisterFile regfile(
    .clk(clk),
    .A1(instr[19:15]),
    .A2(instr[24:20]),
    .A3(instr[11:7]),
    .WD3(Result),
    .WE3(RegWrite),
    .RD1(SrcA),
    .RD2(WriteData)
);

//Control Unit
Control_Unit cu (
    .instr       (instr),
    .Zero        (Zero),
    .ResultSrc   (ResultSrc),
    .MEMWrite    (MEMWrite),
    .PCSrc       (PCSrc),
    .ALUSrc      (ALUSrc),
    .RegWrite    (RegWrite),
    .ImmSrc      (ImmSrc),
    .ALUControls (ALUControls)
);

//Immediate extender
extender ext(
    .instr(instr),
    .immsrc(ImmSrc),
    .ImmExt(ImmExt)
);

mux2_32 mux_2(
    .A(WriteData),
    .B(ImmExt),
    .sel(ALUSrc),
    .S(SrcB)
);

//PC Target for jumps and immediates
carry_ripple_adder cra1 (
    .A(ImmExt),
    .B(PC),
    .cin(1'b0),
    .cout(),
    .carry_overflow(),
    .S(PCTarget)
);

//ALU

ALU alu_unit (
    .A           (SrcA),
    .B           (SrcB),
    .ALU_Control (ALUControls),
    .result      (ALUResult),
    .cout        (),
    .N           (),
    .Z           (Zero),
    .V           ()
);

dmem dmem_unit (
    .clk (clk),
    .we  (MEMWrite),
    .a   (ALUResult),
    .wd  (WriteData),
    .rd  (ReadData)
);

mux2_32 mux3(
    .A(ALUResult),
    .B(ReadData),
    .sel(ResultSrc[0]),
    .S(Result)
);

assign writeData = WriteData;
assign dataAdr = ALUResult;

endmodule