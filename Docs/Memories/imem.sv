module imem (
    input  logic [31:0] a,   
    output logic [31:0] rd   
);
    // 64 words x 32 bits holds up to 64 instructions 
    logic [31:0] RAM [0:63];

    initial begin
        $readmemh("Docs/program.hex", RAM);
    end

    
    assign rd = RAM[a[31:2]];
endmodule