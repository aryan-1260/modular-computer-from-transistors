module shift_register (
    input logic A,
    input logic rst,
    input logic load,
    input logic Clk,
    //B is a register and I'm restricted to transmitting one input at a time

    output logic [7:0] B
);



always_ff @(posedge Clk or posedge rst) begin

    if (rst) begin 
        B <= 8'b0;
    end else if (load) begin
            //shift left
        for(int i = 0;i<7;i++) begin
            
            B[i+1]<=B[i];

        end

        B[0]<=A;
    end
    
end

    
endmodule