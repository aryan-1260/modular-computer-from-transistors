module dmem (
    input  logic        clk,
    input  logic        we,   
    input  logic [31:0] a,    
    input  logic [31:0] wd,   
    output logic [31:0] rd    
);
    // 64 words x 32 bits (256 bytes of RAM)
    logic [31:0] RAM [0:63];

   
    assign rd = RAM[a[31:2]];

  
    always_ff @(posedge clk) begin
        if (we)
            RAM[a[31:2]] <= wd;
    end
endmodule