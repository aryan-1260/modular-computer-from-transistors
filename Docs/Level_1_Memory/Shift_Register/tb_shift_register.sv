`timescale 1ns/1ps

module tb_shift_register;

    // ------------------------------------------------------------
    // DUT signals
    // ------------------------------------------------------------
    logic A;
    logic rst;
    logic load;
    logic Clk;
    logic [7:0] B;              // 8-bit vector, as Icarus sees the DUT port

    // Alias used for printing and comparing
    logic [7:0] B_packed;
    assign B_packed = B;

    // ------------------------------------------------------------
    // Reference model + scoreboard
    // ------------------------------------------------------------
    logic [7:0] expected;
    int         errors = 0;
    int         checks = 0;

    // ------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------
    shift_register dut (
        .A    (A),
        .rst  (rst),
        .load (load),
        .Clk  (Clk),
        .B    (B)
    );

    // ------------------------------------------------------------
    // Clock: 10 ns period
    // ------------------------------------------------------------
    initial Clk = 1'b0;
    always #5 Clk = ~Clk;

    // ------------------------------------------------------------
    // Helper tasks
    // ------------------------------------------------------------

    // Compare DUT output against the reference model
    task automatic check(input string msg, input bit quiet = 0);
        checks++;
        if (B_packed !== expected) begin
            errors++;
            $error("[%0t] %s -> expected B=%b, got B=%b",
                   $time, msg, expected, B_packed);
        end
        else if (!quiet) begin
            $display("[%0t] %s   B = %b", $time, msg, B_packed);
        end
    endtask

    // Drive inputs on the falling edge, sample just after the rising edge
    task automatic cycle(input logic a_val, input logic load_val, input bit quiet = 0);
        @(negedge Clk);
        A    = a_val;
        load = load_val;
        @(posedge Clk);
        #1;
        if (load_val) expected = {expected[6:0], a_val};   // B[0] <= A, B[i+1] <= B[i]
        check($sformatf("A=%b load=%b", a_val, load_val), quiet);
    endtask

    // Shift a full byte in serially, MSB first, so B ends up equal to data
    task automatic shift_byte(input logic [7:0] data);
        $display("--- Shifting in 8'b%b (MSB first) ---", data);
        for (int i = 7; i >= 0; i--) cycle(data[i], 1'b1);
        if (B_packed === data)
            $display("    Byte loaded: B = %b", B_packed);
    endtask

    // Assert reset between clock edges to confirm it acts asynchronously
    task automatic async_reset();
        @(negedge Clk);
        load = 1'b1;            // load held high: reset must still win
        A    = 1'b1;
        #2 rst = 1'b1;
        #1;                     // no rising clock edge has happened yet
        expected = '0;
        check("async reset asserted (no clock edge)");
        @(posedge Clk);
        #1;
        check("clock edge while reset is high");
        @(negedge Clk);
        rst  = 1'b0;
        load = 1'b0;
    endtask

    // ------------------------------------------------------------
    // Stimulus
    // ------------------------------------------------------------
    initial begin
        $dumpfile("tb_shift_register.vcd");
        $dumpvars(0, tb_shift_register);

        // Power-up reset
        A        = 1'b0;
        load     = 1'b0;
        rst      = 1'b1;
        expected = '0;
        repeat (2) @(posedge Clk);
        #1 check("power-up reset");
        @(negedge Clk) rst = 1'b0;

        // 1. Serially load full bytes
        shift_byte(8'b1011_0010);
        shift_byte(8'hFF);
        shift_byte(8'h00);
        shift_byte(8'hA5);

        // 2. load = 0: B must hold its value while A toggles
        $display("--- Hold test (load = 0) ---");
        for (int i = 0; i < 4; i++) cycle(i[0], 1'b0);

        // 3. Walking 1: travels B[0] -> B[7], then shifts out
        $display("--- Walking 1 ---");
        shift_byte(8'h00);
        cycle(1'b1, 1'b1);
        repeat (8) cycle(1'b0, 1'b1);

        // 4. Asynchronous reset in the middle of operation
        shift_byte(8'hC3);
        $display("--- Asynchronous reset mid-cycle ---");
        async_reset();

        // 5. Random A / load for 200 cycles (only mismatches are printed)
        $display("--- 200 random cycles ---");
        repeat (200) cycle($urandom_range(1), $urandom_range(1), 1'b1);
        $display("    Random test done, final B = %b", B_packed);

        // Summary
        $display("==============================================");
        if (errors == 0) $display("  PASS: all %0d checks passed", checks);
        else             $display("  FAIL: %0d of %0d checks failed", errors, checks);
        $display("==============================================");
        $finish;
    end

    // Watchdog in case the simulation hangs
    initial begin
        #100_000;
        $fatal(1, "Simulation timeout");
    end

endmodule