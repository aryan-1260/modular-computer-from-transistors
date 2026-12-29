module PCReg (
    input logic clk,
    input logic rst,
    input logic [31:0]PCNext,
    output logic [31:0]PCOut
);
    always_ff @( posedge clk ) begin : PCregister

        if(rst)
        PCOut<='0;
        else 
        PCOut<=PCNext;

    end
endmodule