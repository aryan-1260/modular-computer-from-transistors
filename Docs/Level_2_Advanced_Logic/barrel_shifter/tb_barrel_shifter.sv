`timescale 1ns / 1ps

module tb_barrel_shifter;

    // Inputs to DUT
    logic [31:0] A;
    logic [4:0]  B;
    logic        srl;
    logic        sra;

    // Output from DUT
    logic [31:0] S;

    // Expected result & tracking
    logic [31:0] expected;
    int          errors = 0;

    // Instantiate Device Under Test (DUT)
    barrel_shifter dut (
        .A   (A),
        .B   (B),
        .srl (srl),
        .sra (sra),
        .S   (S)
    );

    // Reusable verification task
    task automatic check_shift(
        input logic [31:0] in_a,
        input logic [4:0]  in_b,
        input logic        in_srl,
        input logic        in_sra,
        input string       test_name
    );
        begin
            A   = in_a;
            B   = in_b;
            srl = in_srl;
            sra = in_sra;
            #10; // Wait for combinational propagation

            // Calculate golden reference value
            if (in_sra)
                expected = $signed(in_a) >>> in_b;
            else if (in_srl)
                expected = in_a >> in_b;
            else
                expected = in_a << in_b;

            // Compare actual output vs expected
            if (S !== expected) begin
                $display("[FAIL] %s | A=%h B=%0d srl=%b sra=%b | Got=%h, Expected=%h",
                         test_name, A, B, srl, sra, S, expected);
                errors++;
            end else begin
                $display("[PASS] %s | A=%h B=%0d -> S=%h",
                         test_name, A, B, S);
            end
        end
    endtask

    initial begin
        // Dump waveforms for WaveTrace / GTKWave
        $dumpfile("tb_barrel_shifter.vcd");
        $dumpvars(0, tb_barrel_shifter);

        $display("--- Starting Barrel Shifter Tests ---");

        // 1. SLL (Shift Left Logical: srl=0, sra=0)
        check_shift(32'h0000_0001, 5'd0,  1'b0, 1'b0, "SLL by 0 (no shift)");
        check_shift(32'h0000_0001, 5'd4,  1'b0, 1'b0, "SLL by 4");
        check_shift(32'h0000_0001, 5'd31, 1'b0, 1'b0, "SLL by 31 (to MSB)");
        check_shift(32'hDEAD_BEEF, 5'd16, 1'b0, 1'b0, "SLL by 16");

        // 2. SRL (Shift Right Logical: srl=1, sra=0)
        check_shift(32'h8000_0000, 5'd0,  1'b1, 1'b0, "SRL by 0 (no shift)");
        check_shift(32'h8000_0000, 5'd1,  1'b1, 1'b0, "SRL negative MSB by 1 (zero fill)");
        check_shift(32'h8000_0000, 5'd31, 1'b1, 1'b0, "SRL MSB to LSB");
        check_shift(32'hDEAD_BEEF, 5'd8,  1'b1, 1'b0, "SRL by 8");

        // 3. SRA (Shift Right Arithmetic: srl=0, sra=1)
        check_shift(32'h8000_0000, 5'd4,  1'b0, 1'b1, "SRA negative input by 4 (sign fill 1s)");
        check_shift(32'h8000_0000, 5'd31, 1'b0, 1'b1, "SRA negative input by 31 (all 1s)");
        check_shift(32'h7FFF_FFFF, 5'd4,  1'b0, 1'b1, "SRA positive input by 4 (sign fill 0s)");
        check_shift(32'hFFFF_FFEC, 5'd2,  1'b0, 1'b1, "SRA -20 >> 2 = -5 (0xFFFFFFFB)");

        // 4. Exhaustive sweep across all 32 shift amounts
        for (int k = 0; k < 32; k++) begin
            check_shift(32'hA5A5_5A5A, k[4:0], 1'b0, 1'b0, "Sweep SLL");
            check_shift(32'hA5A5_5A5A, k[4:0], 1'b1, 1'b0, "Sweep SRL");
            check_shift(32'hA5A5_5A5A, k[4:0], 1'b0, 1'b1, "Sweep SRA");
        end

        $display("-------------------------------------");
        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("FAILED with %0d error(s).", errors);

        $finish;
    end

endmodule