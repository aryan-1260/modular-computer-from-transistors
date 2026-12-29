module signed_adder (
    input logic [31:0] A,
    input logic [31:0] B,
    input logic sign,
    output logic cout,
    output logic Z,
    output logic N,
    output logic V,
    output logic [31:0] S
);

logic [31:0] B_final;
assign B_final =  B ^ {32{sign}};
logic carry_overflow;
carry_ripple_adder fa (
    .A(A),
    .B(B_final),
    .cin(sign),
    .cout(cout),
    .carry_overflow(carry_overflow),
    .S(S)
);

assign V = cout ^ carry_overflow;
assign N =S[31];
assign Z = ~(|S);





    
endmodule