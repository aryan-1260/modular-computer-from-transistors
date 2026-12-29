module barrel_shifter (
    input logic [31:0] A,
    input logic [4:0] B,
    input logic srl,
    input logic sra,
    output logic [31:0] S
);

logic [31:0] stage[0:5];
logic [31:0] A_rev,stage_5_rev;
logic bit_in;
assign bit_in = sra && A[31];
genvar k;
generate 
    for(k=0;k<32;k++) begin: reversal
       assign A_rev[k] = A[31-k];
    end

endgenerate

assign stage[0] = (srl || sra) ? A_rev : A;


genvar i,j;
generate 
    for (i=0;i<5;i++) begin:gen_shifters

        for(j=0;j<32;j++) begin:shift_cell
            if (j<(2**i)) begin: fill_bit
            mux2 u_mux(
                .A(stage[i][j]),
                .B(bit_in),
                .sel(B[i]),
                .S(stage[i+1][j])
            );
            end
            else begin:shift_bit
                mux2 u_mux(
                    .A(stage[i][j]),
                    .B(stage[i][j-(2**i)]),
                    .sel(B[i]),
                    .S(stage[i+1][j])
                );
            end
        end
    end
endgenerate


generate 
    for(k=0;k<32;k++) begin: reversal_2
        assign stage_5_rev[k] = stage[5][31-k];
    end

endgenerate

assign S = (srl || sra) ? stage_5_rev : stage[5];

endmodule