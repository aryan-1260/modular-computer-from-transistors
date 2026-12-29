module multi_func_reg (
    input logic [7:0] A,
    input logic [1:0] oprtn,
    input logic Clk,
    input logic rst,
    output logic [7:0] B

);
    always_ff @(posedge Clk or posedge rst) begin 
        if (rst) begin
            B <= 8'b0;
        end else begin
        
            unique case (oprtn)
                2'b00: begin
                    //maintain current value
                    B <= B;
                end
                2'b01: begin
                    //parallel load new value
                    B<=A;
                end
                2'b10: begin
                    //shift right
                    B<={A[0],B[7:1]};
                end
                2'b11: begin
                    //shift left
                    B<={B[6:0],A[0]};
                end


            endcase

        
        end
    end
endmodule