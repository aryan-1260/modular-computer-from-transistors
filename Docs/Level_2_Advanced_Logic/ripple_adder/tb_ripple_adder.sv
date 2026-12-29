`timescale 1ns/1ps

module tb_carry_ripple_adder;

    logic [31:0] A;
    logic [31:0] B;
    logic        cin;
    logic        cout;
    logic [31:0] S;

    logic [32:0] expected;
    int          errors = 0;

    // Instantiate DUT
    carry_ripple_adder dut (
        .A    (A),
        .B    (B),
        .cin  (cin),
        .cout (cout),
        .S    (S)
    );

    // Self-checking verification task
    task automatic check_add(input logic [31:0] a_in, input logic [31:0] b_in, input logic c_in);
        A   = a_in;
        B   = b_in;
        cin = c_in;
        #10; // Allow combinational ripple delay to settle

        expected = {1'b0, a_in} + {1'b0, b_in} + c_in;

        if ({cout, S} !== expected) begin
            $error("FAIL: A=0x%08h, B=0x%08h, cin=%b | Got cout=%b, S=0x%08h | Expected cout=%b, S=0x%08h",
                   a_in, b_in, c_in, cout, S, expected[32], expected[31:0]);
            errors++;
        end
    endtask

    initial begin
        $dumpfile("adder_wave.vcd");
        $dumpvars(0, tb_carry_ripple_adder);

        $display("--- Starting 32-bit Carry Ripple Adder Testbench ---");

        // 1. Edge & Corner Cases
        check_add(32'h0000_0000, 32'h0000_0000, 1'b0); // Zero + Zero
        check_add(32'h0000_0000, 32'h0000_0000, 1'b1); // Zero + Zero + cin
        check_add(32'hFFFF_FFFF, 32'h0000_0000, 1'b1); // Full 32-bit ripple chain via cin
        check_add(32'hFFFF_FFFF, 32'h0000_0001, 1'b0); // Full 32-bit ripple chain via B
        check_add(32'hFFFF_FFFF, 32'hFFFF_FFFF, 1'b1); // Max unsigned values + cin
        check_add(32'h7FFF_FFFF, 32'h0000_0001, 1'b0); // Signed positive overflow boundary
        check_add(32'h8000_0000, 32'h8000_0000, 1'b0); // MSB carry out

        // 2. Randomized Stress Testing
        for (int i = 0; i < 1000; i++) begin
            check_add($urandom(), $urandom(), $urandom_range(0, 1));
        end

        if (errors == 0)
            $display("PASS: All 1007 test vectors succeeded!");
        else
            $display("FAIL: %0d errors detected.", errors);

        $finish;
    end

endmodule