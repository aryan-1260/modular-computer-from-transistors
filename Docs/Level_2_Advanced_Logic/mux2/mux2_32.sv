module mux2_32 (
    input logic [31:0] A,B,
    input logic sel,
    output logic [31:0]S
);
    assign S = sel ? B : A;
endmodule