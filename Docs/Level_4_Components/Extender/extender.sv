module extender(
    input logic [31:0] instr,
    input logic [2:0]immsrc,
    output logic [31:0]ImmExt

);

always_comb begin : IMMExtender

    case(immsrc)
        //I-Type
        3'b000 : ImmExt = {{20{instr[31]}},instr[31:20]};
        //S-type
        3'b001 : ImmExt = {{20{instr[31]}},instr[31:25],instr[11:7]};
        //B-type
        3'b010 : ImmExt = {{20{instr[31]}},instr[7],instr[30:25],instr[11:8],1'b0};
        //J-type
        3'b011 : ImmExt = {{12{instr[31]}},instr[19:12],instr[20],instr[30:21],1'b0};
        //U-type
        3'b100 : ImmExt = {instr[31:12],12'b0};
        default:ImmExt = 32'd0;
    endcase
end

endmodule