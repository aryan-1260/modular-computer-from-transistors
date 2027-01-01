`timescale 1ns/1ps

module tb_ALU;
    logic [31:0] A, B;
    logic [3:0]  ALU_Control;
    logic [31:0] result;
    logic        cout, N, Z, V;

    int errors = 0;

    // Instantiate DUT
    ALU dut (
        .A           (A),
        .B           (B),
        .ALU_Control (ALU_Control),
        .result      (result),
        .cout        (cout),
        .N           (N),
        .Z           (Z),
        .V           (V)
    );

    // Helper task to check result (and optionally flags)
    task automatic check_alu(
        input logic [3:0]  op,
        input logic [31:0] in_a,
        input logic [31:0] in_b,
        input logic [31:0] exp_res,
        input string       label
    );
        ALU_Control = op;
        A           = in_a;
        B           = in_b;
        #1; // let combinational logic settle
        if (result !== exp_res) begin
            $display("FAIL [%s]: op=%b A=%h B=%h -> got %h (exp %h) [N=%b Z=%b V=%b C=%b]",
                     label, op, in_a, in_b, result, exp_res, N, Z, V, cout);
            errors++;
        end else begin
            $display("PASS [%s]: result=%h [N=%b Z=%b V=%b C=%b]",
                     label, result, N, Z, V, cout);
        end
    endtask

    initial begin
        $dumpfile("tb_ALU.vcd");
        $dumpvars(0, tb_ALU);

        // ADD (4'b0000)
        check_alu(4'b0000, 32'd15,        32'd27,        32'd42,        "ADD basic");
        check_alu(4'b0000, 32'h7FFF_FFFF, 32'd1,         32'h8000_0000, "ADD signed overflow");
        check_alu(4'b0000, 32'hFFFF_FFFF, 32'd1,         32'd0,         "ADD wrap to zero");

        // SUB (4'b1000)
        check_alu(4'b1000, 32'd50,        32'd20,        32'd30,        "SUB basic");
        check_alu(4'b1000, 32'd20,        32'd20,        32'd0,         "SUB zero");
        check_alu(4'b1000, 32'd10,        32'd25,        -32'd15,       "SUB negative");

        // SLL (4'b0001)
        check_alu(4'b0001, 32'h0000_0001, 32'd4,         32'h0000_0010, "SLL by 4");
        check_alu(4'b0001, 32'h1234_5678, 32'd0,         32'h1234_5678, "SLL by 0");
        check_alu(4'b0001, 32'h0000_0001, 32'd31,        32'h8000_0000, "SLL by 31");

        // SRL (4'b0101)
        check_alu(4'b0101, 32'h8000_0000, 32'd4,         32'h0800_0000, "SRL logical");
        check_alu(4'b0101, 32'hF000_0000, 32'd31,        32'h0000_0001, "SRL by 31");

        // SRA (4'b1101)
        check_alu(4'b1101, 32'h8000_0000, 32'd4,         32'hF800_0000, "SRA negative");
        check_alu(4'b1101, 32'h4000_0000, 32'd4,         32'h0400_0000, "SRA positive");

        // SLT (4'b0010) - signed comparison
        check_alu(4'b0010, -32'd5,        32'd3,         32'd1,         "SLT -5 < 3");
        check_alu(4'b0010, 32'd10,        -32'd2,        32'd0,         "SLT 10 < -2");
        check_alu(4'b0010, 32'h8000_0000, 32'd1,         32'd1,         "SLT overflow edge");

        // SLTU (4'b0011) - unsigned comparison
        check_alu(4'b0011, 32'd5,         32'hFFFF_FFFF, 32'd1,         "SLTU 5 < max");
        check_alu(4'b0011, 32'hFFFF_FFFF, 32'd5,         32'd0,         "SLTU max < 5");

        // XOR (4'b0100), OR (4'b0110), AND (4'b0111)
        check_alu(4'b0100, 32'hAAAA_5555, 32'hFFFF_0000, 32'h5555_5555, "XOR");
        check_alu(4'b0110, 32'hF0F0_0000, 32'h0F0F_00FF, 32'hFFFF_00FF, "OR");
        check_alu(4'b0111, 32'hF0F0_AAAA, 32'h0FFF_00FF, 32'h00F0_00AA, "AND");

        // Summary
        if (errors == 0)
            $display("\nALL ALU TESTS PASSED!");
        else
            $display("\nFINISHED WITH %0d ERROR(S).", errors);

        $finish;
    end
endmodule