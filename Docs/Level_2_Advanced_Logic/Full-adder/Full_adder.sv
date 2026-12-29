module full_adder (
    input logic A,
    input logic B,
    input logic cin,
    output logic S,
    output logic cout

);
    assign S = A ^ B ^ cin;
    assign cout = (A & B) | (A & cin) | (B & cin);
endmodule