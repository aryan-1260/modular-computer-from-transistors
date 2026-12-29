



module DFF (
    input logic D,
    input logic Clk,
    output logic Q
);
    logic Q_m, Not_Clk;

    assign Not_Clk = ~Clk;

    gated_d_latch master(

        .D(D),
        .C(Not_Clk),
        .Q(Q_m)
    );
    gated_d_latch slave(
            .D(Q_m),
            .C(Clk),
            .Q(Q)
    );
endmodule