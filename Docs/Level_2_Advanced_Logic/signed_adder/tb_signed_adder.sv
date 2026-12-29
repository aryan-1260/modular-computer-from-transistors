`timescale 1ns / 1ps

module signed_adder_tb;

    // Inputs
    logic [31:0] A;
    logic [31:0] B;
    logic        sign;

    // Outputs
    logic        cout;
    logic        Z;
    logic        N;
    logic        V;
    logic [31:0] S;

    // Derived comparison flags (matching your upcoming ALU logic)
    logic slt_flag;
    logic sltu_flag;
    assign slt_flag  = N ^ V;
    assign sltu_flag = ~cout;

    // Instantiate Device Under Test (DUT)
    signed_adder dut (
        .A(A),
        .B(B),
        .sign(sign),
        .cout(cout),
        .Z(Z),
        .N(N),
        .V(V),
        .S(S)
    );

    // Helper task to apply stimulus and verify all outputs
    task check_case(
        input string       name,
        input logic [31:0] in_a,
        input logic [31:0] in_b,
        input logic        in_sign,
        input logic [31:0] exp_s,
        input logic        exp_cout,
        input logic        exp_z,
        input logic        exp_n,
        input logic        exp_v
    );
        begin
            A    = in_a;
            B    = in_b;
            sign = in_sign;
            #10; // Wait for combinational propagation

            if (S !== exp_s || cout !== exp_cout || Z !== exp_z || N !== exp_n || V !== exp_v) begin
                $display("[FAIL] %s", name);
                $display("       Inputs  : A=0x%08h, B=0x%08h, sign=%b", A, B, sign);
                $display("       Got     : S=0x%08h | cout=%b Z=%b N=%b V=%b", S, cout, Z, N, V);
                $display("       Expected: S=0x%08h | cout=%b Z=%b N=%b V=%b", exp_s, exp_cout, exp_z, exp_n, exp_v);
            end else begin
                $display("[PASS] %s -> S=0x%08h (Z=%b N=%b V=%b cout=%b | SLT=%b SLTU=%b)",
                         name, S, Z, N, V, cout, slt_flag, sltu_flag);
            end
        end
    endtask

    initial begin
        // Dump waveforms for WaveTrace
        $dumpfile("signed_adder_tb.vcd");
        $dumpvars(0, signed_adder_tb);

        $display("=== Starting signed_adder Verification ===");

        // 1. Basic Addition
        check_case("ADD: 15 + 27 = 42",
            32'd15, 32'd27, 1'b0,
            32'd42, 1'b0, 1'b0, 1'b0, 1'b0);

        // 2. Zero Result via Addition (-5 + 5 = 0)
        check_case("ADD: -5 + 5 = 0 (Z=1, cout=1)",
            -32'sd5, 32'sd5, 1'b0,
            32'd0, 1'b1, 1'b1, 1'b0, 1'b0);

        // 3. Unsigned Addition Overflow (0xFFFFFFFF + 1 = 0, cout=1, V=0)
        check_case("ADD: Unsigned wrap 0xFFFFFFFF + 1",
            32'hFFFF_FFFF, 32'd1, 1'b0,
            32'd0, 1'b1, 1'b1, 1'b0, 1'b0);

        // 4. Signed Positive Overflow (INT_MAX + 1 = INT_MIN, V=1, N=1)
        check_case("ADD: Signed overflow 0x7FFFFFFF + 1",
            32'h7FFF_FFFF, 32'd1, 1'b0,
            32'h8000_0000, 1'b0, 1'b0, 1'b1, 1'b1);

        // 5. Signed Negative Overflow (INT_MIN + (-1) = INT_MAX, V=1, N=0, cout=1)
        check_case("ADD: Signed underflow 0x80000000 + (-1)",
            32'h8000_0000, 32'hFFFF_FFFF, 1'b0,
            32'h7FFF_FFFF, 1'b1, 1'b0, 1'b0, 1'b1);

        // 6. Basic Subtraction (10 - 10 = 0, Z=1, cout=1)
        check_case("SUB: Equal numbers 10 - 10 = 0",
            32'd10, 32'd10, 1'b1,
            32'd0, 1'b1, 1'b1, 1'b0, 1'b0);

        // 7. Signed vs Unsigned Divergence: -1 vs +1
        // Signed: -1 < 1 (N^V = 1). Unsigned: 0xFFFFFFFF > 1 (~cout = 0).
        check_case("SUB: -1 (0xFFFFFFFF) - 1 = -2",
            32'hFFFF_FFFF, 32'd1, 1'b1,
            -32'sd2, 1'b1, 1'b0, 1'b1, 1'b0);

        // 8. Unsigned Less Than: 1 - 2 = -1
        // Signed: 1 > -1? Wait: 1 < 2 is true for both signed (N^V=1) and unsigned (~cout=1)
        check_case("SUB: 1 - 2 = -1 (Borrow: cout=0)",
            32'd1, 32'd2, 1'b1,
            -32'sd1, 1'b0, 1'b0, 1'b1, 1'b0);

        // 9. Subtraction with Signed Overflow: INT_MIN - 1 = INT_MAX
        // -2147483648 < 1 is TRUE -> N=0, V=1 => N^V = 1!
        check_case("SUB: Signed overflow INT_MIN - 1",
            32'h8000_0000, 32'd1, 1'b1,
            32'h7FFF_FFFF, 1'b1, 1'b0, 1'b0, 1'b1);

        // 10. Subtraction with Signed Overflow (Opposite): INT_MAX - (-1) = INT_MIN
        // +2147483647 < -1 is FALSE -> N=1, V=1 => N^V = 0!
        check_case("SUB: Signed overflow INT_MAX - (-1)",
            32'h7FFF_FFFF, 32'hFFFF_FFFF, 1'b1,
            32'h8000_0000, 1'b0, 1'b0, 1'b1, 1'b1);

        $display("=== Verification Complete ===");
        $finish;
    end

endmodule