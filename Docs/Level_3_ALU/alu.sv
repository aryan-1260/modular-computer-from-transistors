module ALU (
    input logic [31:0] A,
    input logic [31:0] B,
    input logic [3:0]ALU_Control,
    output logic [31:0] result,
    output logic cout,
    output logic N,
    output logic Z,
    output logic V
);
logic is_sub;
assign is_sub = (ALU_Control == 4'b1000) || (ALU_Control == 4'b0010) || (ALU_Control == 4'b0011);
logic [31:0]adder_out;
logic [31:0]shifter_out;
signed_adder adder (
    .A(A),
    .B(B),
    .sign(is_sub),
    .cout(cout),
    .N(N),
    .V(V),
    .Z(Z),
    .S(adder_out);
);

barrel_shifter shifter (
    .A(A),
    .B(B[4:0]),
    .srl(ALU_Control==4'b0101),
    .sra(ALU_Control==4'b1101),
    .S(shifter_out)
);
always_comb begin : ALU_Operation
case (ALU_Control)
    4'b0000,4'b1000:result=adder_out;   //ADD,SUB

    4'b0001,4'b0101,
    4'b1101         :result=shifter_out; //SLL,SRL,SRA

    4'b0010: result = {31'b0,(N^V)}    ;  //SLT

    4'b0011: result = {31'b0,(~cout)};  //SLTU

    4'b0100: result = A ^ B; //XOR

    4'b0110:          result = A | B;              // OR
    4'b0111:          result = A & B;              // AND
    default:          result = 32'b0;              // Prevents latches
     
endcase
end

endmodule