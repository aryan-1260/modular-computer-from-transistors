`timescale 1ns / 1ps

module tb_DFF;

    logic D;
    logic Clk;
    logic Q;

    logic expected_Q;
    logic mismatch;
    int   errors = 0;

    // Instantiate DUT
    DFF dut (
        .D(D),
        .Clk(Clk),
        .Q(Q)
    );

    // Free-running clock (10ns period)
    initial Clk = 0;
    always #5 Clk = ~Clk;

    // Only flag mismatch if expected_Q is known (not 'x') AND they differ
    assign mismatch = (expected_Q !== 1'bx) && (Q !== expected_Q);

    // Cleaned-up verification task: eliminates sampling skew
    task automatic check_cycle(input logic d_val, input logic exp_q);
        begin
            // 1. Setup stimulus and prediction on falling edge
            @(negedge Clk);
            D = d_val;

            // 2. Wait for rising clock edge where DFF captures
            @(posedge Clk);
            
            // 3. Update reference prediction at the exact moment output resolves
            expected_Q = exp_q;

            // 4. Strobe check 1ns after edge to let gates settle cleanly
            #1;
            if (mismatch) begin
                $display("[FAIL] Time: %0t | D: %b | Expected: %b | Got: %b", 
                         $time, d_val, exp_q, Q);
                errors++;
            end else begin
                $display("[PASS] Time: %0t | D: %b | Q: %b", 
                         $time, d_val, Q);
            end
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_DFF);

        D          = 0;
        expected_Q = 1'bx; // Unknown until first clocked capture
        @(negedge Clk);

        $display("=== Running Edge Verification for DFF ===");

        check_cycle(1'b1, 1'b1);
        check_cycle(1'b1, 1'b1);
        check_cycle(1'b0, 1'b0);
        check_cycle(1'b1, 1'b1);
        check_cycle(1'b0, 1'b0);

        // Transparency check during Clk=1
        @(posedge Clk);
        #1;
        D = 1; // Toggle while clock is high; Q must stay 0
        expected_Q = 1'b0;
        #3;
        if (mismatch) begin
            $display("[FAIL] Latch is transparent during Clk=1!");
            errors++;
        end

        #10;
        $display("======================================================");
        if (errors == 0)
            $display(">>> ALL TESTS PASSED! Output matches expected_Q. <<<");
        else
            $display(">>> FAILED: %0d mismatch(es) detected. Check waveform. <<<", errors);
        $display("======================================================");

        $finish;
    end

endmodule