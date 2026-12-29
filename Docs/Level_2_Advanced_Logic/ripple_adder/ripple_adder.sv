
module carry_ripple_adder (
    input logic [31:0] A,
    input logic [31:0] B,
    input logic cin,
    output logic cout,
    output logic carry_overflow,
    output logic [31:0] S

);

logic [32:0] carry;

assign carry [0] = cin;

genvar i;

generate
    for(i =0;i<32;i++) begin :fa_stage

        full_adder fa (
            .A (A[i]),
            .B (B[i]),
            .cin (carry[i]),
            .cout (carry[i+1]),
            .S (S[i])
        );
   
   
   
    end
endgenerate
assign cout = carry[32];
assign carry_overflow = carry[31];
    
endmodule