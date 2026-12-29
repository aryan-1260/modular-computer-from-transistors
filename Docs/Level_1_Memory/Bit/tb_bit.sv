`timescale 1ns / 1ps

module tb_bit;

    // Testbench stimulus signals (inputs to DUT)
    logic tb_clk;
    logic tb_load;
    logic tb_d;

    // DUT output signal
    logic tb_q;

    // Verification and debug signals (visible in waveform)
    logic expected_q;
    logic mismatch;

    // Flag mismatch whenever output does not match expected
    assign mismatch = (tb_q !== expected_q);

    // Instantiate your bit cell
    bit_cell dut (
        .D    (tb_d),
        .Clk  (tb_clk),
        .load (tb_load),
        .Q    (tb_q)
    );

    // 10ns clock generator (100 MHz)
    initial begin
        tb_clk = 0;
        forever #5 tb_clk = ~tb_clk;
    end

    // Dump all signals to waveform
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_bit);
    end

    // Monitor transitions in console
    initial begin
        $monitor("Time=%0t | Clk=%b | load=%b | D=%b | Q=%b | Expected=%b | Mismatch=%b", 
                 $time, tb_clk, tb_load, tb_d, tb_q, expected_q, mismatch);
    end

    // Test sequence
    initial begin
        // Initial setup
        tb_d       = 1'b0;
        tb_load    = 1'b0;
        expected_q = 1'bx;

        repeat (2) @(posedge tb_clk);

        // ----------------------------------------------------
        // Test 1: Load a 1 into the bit
        // ----------------------------------------------------
        @(negedge tb_clk);
        tb_load    = 1'b1;
        tb_d       = 1'b1;
        expected_q = 1'b1;

        @(posedge tb_clk);
        #1; // Allow output to propagate
        if (mismatch) begin
            $display("[FAIL] Time=%0t: Expected Q=%b, got Q=%b", $time, expected_q, tb_q);
        end else begin
            $display("[PASS] Time=%0t: Loaded 1 correctly", $time);
        end

        // ----------------------------------------------------
        // Test 2: Disable load, change D to 0 (Hold Test)
        // Q should remain 1
        // ----------------------------------------------------
        @(negedge tb_clk);
        tb_load    = 1'b0;
        tb_d       = 1'b0;
        expected_q = 1'b1;

        repeat (3) @(posedge tb_clk);
        #1;
        if (mismatch) begin
            $display("[FAIL] Time=%0t: Hold failed! Expected Q=%b, got Q=%b", $time, expected_q, tb_q);
        end else begin
            $display("[PASS] Time=%0t: Held value 1 successfully with D=0", $time);
        end

        // ----------------------------------------------------
        // Test 3: Load a 0 into the bit
        // ----------------------------------------------------
        @(negedge tb_clk);
        tb_load    = 1'b1;
        tb_d       = 1'b0;
        expected_q = 1'b0;

        @(posedge tb_clk);
        #1;
        if (mismatch) begin
            $display("[FAIL] Time=%0t: Expected Q=%b, got Q=%b", $time, expected_q, tb_q);
        end else begin
            $display("[PASS] Time=%0t: Loaded 0 correctly", $time);
        end

        // ----------------------------------------------------
        // Test 4: Disable load, change D to 1 (Hold Test)
        // Q should remain 0
        // ----------------------------------------------------
        @(negedge tb_clk);
        tb_load    = 1'b0;
        tb_d       = 1'b1;
        expected_q = 1'b0;

        repeat (3) @(posedge tb_clk);
        #1;
        if (mismatch) begin
            $display("[FAIL] Time=%0t: Hold failed! Expected Q=%b, got Q=%b", $time, expected_q, tb_q);
        end else begin
            $display("[PASS] Time=%0t: Held value 0 successfully with D=1", $time);
        end

        $finish;
    end

endmodule