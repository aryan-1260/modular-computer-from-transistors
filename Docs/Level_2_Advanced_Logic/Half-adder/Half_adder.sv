module half_adder (
    input logic A,
    input logic B,
    output logic S,
    output logic cout
);
    assign S = A ^ B;
    assign cout = A & B;

    
endmodule