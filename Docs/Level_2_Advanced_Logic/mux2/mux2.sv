module mux2 (
    input logic A,
    input logic B,
    input logic sel,
    output logic S
);
    assign S = sel ? B : A;
endmodule