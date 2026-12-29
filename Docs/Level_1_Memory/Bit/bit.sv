

module bit_cell (
    input logic D,
    input logic Clk,
    input logic load,
    output logic Q
);

logic DFF_in;

assign DFF_in = load ? D : Q;

DFF instance1 (
    .D(DFF_in),
    .Clk(Clk),
    .Q(Q)
);

endmodule
