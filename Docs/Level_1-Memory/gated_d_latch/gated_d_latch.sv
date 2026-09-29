module gated_d_latch(

  input logic D,

  input logic C,

  output logic Q

);

  logic S,R,temp;

  assign S = D & C;

  assign R = (~D) & C;

  

  assign Q = ~(R | temp);

  assign temp = ~(S | Q);

endmodule