module RegisterFile (
    input logic clk,
    input logic [4:0] A1,A2,A3,
    input logic [31:0] WD3,
    input logic WE3,
    output logic [31:0] RD1,RD2
    
);

// 32 words x 32 bits 
logic [31:0] regs [31:0] ;

always_ff @( posedge clk ) begin : regfile

    if (WE3&&(A3!=5'd0)) regs[A3]<= WD3 ;
end

assign RD1 = (A1)? regs[A1]:32'd0;
assign RD2 = (A2)? regs[A2]:32'd0;
endmodule
