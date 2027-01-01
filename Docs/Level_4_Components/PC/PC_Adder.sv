module PCAdder(

    input logic [31:0] PCOut,
    output logic [31:0]PCPlus4

);
carry_ripple_adder adder(
    .A(PCOut),
    .B(32'd4),
    .cin(1'b0),
    .S(PCPlus4)
);

endmodule