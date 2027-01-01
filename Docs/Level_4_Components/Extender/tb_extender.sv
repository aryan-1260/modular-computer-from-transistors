`timescale 1ns/1ps

module tb_extender;
    logic [31:0] instr;
    logic [2:0]  immsrc;
    logic [31:0] ImmExt;

    int errors = 0;

    // Instantiate DUT
    extender dut (
        .instr  (instr),
        .immsrc (immsrc),
        .ImmExt (ImmExt)
    );

    task automatic check_ext(
        input logic [2:0]  sel,
        input logic [31:0] instruction,
        input logic [31:0] expected,
        input string       label
    );
        immsrc = sel;
        instr  = instruction;
        #1; // let combinational logic settle
        if (ImmExt !== expected) begin
            $display("FAIL [%s]: sel=%b instr=%h -> got %h (exp %h)",
                     label, sel, instruction, ImmExt, expected);
            errors++;
        end else begin
            $display("PASS [%s]: ImmExt=%h", label, ImmExt);
        end
    endtask

    initial begin
        $dumpfile("tb_extender.vcd");
        $dumpvars(0, tb_extender);

        // I-Type (3'b000): instr[31:20] sign-extended
        // +5 -> 0x005 in [31:20]
        check_ext(3'b000, 32'h0050_0093, 32'h0000_0005, "I-type positive (+5)");
        // -1 -> 0xFFF in [31:20]
        check_ext(3'b000, 32'hFFF0_0093, 32'hFFFF_FFFF, "I-type negative (-1)");

        // S-Type (3'b001): {instr[31:25], instr[11:7]} sign-extended
        // +12 (0x00C) -> imm[11:5]=0, imm[4:0]=0x0C
        check_ext(3'b001, 32'h0000_2623, 32'h0000_000C, "S-type positive (+12)");
        // -4 (0xFFC) -> imm[11:5]=7'b1111111, imm[4:0]=5'b11100
        check_ext(3'b001, 32'hFE00_2E23, 32'hFFFF_FFFC, "S-type negative (-4)");

        // B-Type (3'b010): {instr[31], instr[7], instr[30:25], instr[11:8], 1'b0}
        // +8 (0x008) -> imm[12]=0, imm[11]=0, imm[10:5]=0, imm[4:1]=4'b0100
        check_ext(3'b010, 32'h0000_0463, 32'h0000_0008, "B-type positive (+8)");
        // -4 (0xFFFF_FFFC) -> imm[12]=1, imm[11]=1, imm[10:5]=6'h3F, imm[4:1]=4'hE
        check_ext(3'b010, 32'hFE00_0EE3, 32'hFFFF_FFFC, "B-type negative (-4)");

        // J-Type (3'b011): {instr[31], instr[19:12], instr[20], instr[30:21], 1'b0}
        // +16 (0x0010) -> imm[20]=0, imm[19:12]=0, imm[11]=0, imm[10:1]=10'd8
        check_ext(3'b011, 32'h0100_006F, 32'h0000_0010, "J-type positive (+16)");
        // -4 (0xFFFF_FFFC) -> all imm bits 1 except bit 1 (and implicit bit 0)
        check_ext(3'b011, 32'hFFDF_F06F, 32'hFFFF_FFFC, "J-type negative (-4)");

        // U-Type (3'b100): {instr[31:12], 12'b0}
        check_ext(3'b100, 32'h1234_5037, 32'h1234_5000, "U-type upper imm");
        check_ext(3'b100, 32'hABCD_E037, 32'hABCD_E000, "U-type MSB set");

        // Default case (unused immsrc)
        check_ext(3'b111, 32'hFFFF_FFFF, 32'h0000_0000, "default case -> 0");

        // Summary
        if (errors == 0)
            $display("\nALL EXTENDER TESTS PASSED!");
        else
            $display("\nFINISHED WITH %0d ERROR(S).", errors);

        $finish;
    end
endmodule