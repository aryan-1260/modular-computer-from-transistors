`timescale 1ns/1ps

module tb_multi_func_reg;

    // ------------------------------------------------------------
    // Operation codes (same encoding as the DUT's case statement)
    // ------------------------------------------------------------
    localparam logic [1:0] HOLD = 2'b00;
    localparam logic [1:0] LOAD = 2'b01;
    localparam logic [1:0] SHR  = 2'b10;
    localparam logic [1:0] SHL  = 2'b11;

    // ------------------------------------------------------------
    // DUT signals
    // ------------------------------------------------------------
    logic [7:0] A;
    logic [1:0] oprtn;
    logic       Clk;
    logic       rst;
    logic [7:0] B;

    // ------------------------------------------------------------
    // Reference model + scoreboard
    // ------------------------------------------------------------
    logic [7:0] expected;
    int         errors = 0;
    int         checks = 0;

    // ------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------
    multi_func_reg dut (
        .A     (A),
        .oprtn (oprtn),
        .Clk   (Clk),
        .rst   (rst),
        .B     (B)
    );

    // ------------------------------------------------------------
    // Clock: 10 ns period
    // ------------------------------------------------------------
    initial Clk = 1'b0;
    always #5 Clk = ~Clk;

    // ------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------
    function automatic string op_name(input logic [1:0] op);
        case (op)
            HOLD:    return "HOLD";
            LOAD:    return "LOAD";
            SHR:     return "SHR ";
            SHL:     return "SHL ";
            default: return "????";
        endcase
    endfunction

    // What B should be after one clock edge.
    // Written with << and >> so it is independent of the DUT's coding style.
    function automatic logic [7:0] model(input logic [7:0] cur,
                                         input logic [1:0] op,
                                         input logic [7:0] a);
        case (op)
            HOLD:    return cur;
            LOAD:    return a;
            SHR:     return (cur >> 1) | ({7'b0, a[0]} << 7);   // A[0] enters at B[7]
            SHL:     return (cur << 1) |  {7'b0, a[0]};         // A[0] enters at B[0]
            default: return 'x;
        endcase
    endfunction

    // Compare DUT output against the reference model
    task automatic check(input string msg, input bit quiet = 0);
        checks++;
        if (B !== expected) begin
            errors++;
            $error("[%0t] %s -> expected B=%b, got B=%b", $time, msg, expected, B);
        end
        else if (!quiet) begin
            $display("[%0t] %s   B = %b", $time, msg, B);
        end
    endtask

    // Drive inputs on the falling edge, sample just after the rising edge
    task automatic cycle(input logic [1:0] op, input logic [7:0] a_val, input bit quiet = 0);
        @(negedge Clk);
        oprtn = op;
        A     = a_val;
        @(posedge Clk);
        #1;
        expected = model(expected, op, a_val);
        check($sformatf("%s A=%b", op_name(op), a_val), quiet);
    endtask

    // A value with the serial bit in A[0] and random junk in A[7:1].
    // Proves the shifts only look at A[0].
    function automatic logic [7:0] serial_a(input logic bit_in);
        logic [7:0] a;
        a    = $urandom;
        a[0] = bit_in;
        return a;
    endfunction

    // Fill B through the shift-right path, LSB first, so B ends up equal to data
    task automatic shift_in_right(input logic [7:0] data);
        $display("--- Serial fill via shift right: 8'b%b (LSB first) ---", data);
        for (int i = 0; i < 8; i++) cycle(SHR, serial_a(data[i]));
        if (B === data) $display("    Byte loaded: B = %b", B);
    endtask

    // Fill B through the shift-left path, MSB first, so B ends up equal to data
    task automatic shift_in_left(input logic [7:0] data);
        $display("--- Serial fill via shift left: 8'b%b (MSB first) ---", data);
        for (int i = 7; i >= 0; i--) cycle(SHL, serial_a(data[i]));
        if (B === data) $display("    Byte loaded: B = %b", B);
    endtask

    // Assert reset between clock edges to confirm it acts asynchronously
    task automatic async_reset();
        @(negedge Clk);
        oprtn = LOAD;
        A     = 8'hFF;          // a load is pending: reset must still win
        #2 rst = 1'b1;
        #1;                     // no rising clock edge has happened yet
        expected = '0;
        check("async reset asserted (no clock edge)");
        @(posedge Clk);
        #1;
        check("clock edge while reset is high");
        @(negedge Clk);
        rst   = 1'b0;
        oprtn = HOLD;
    endtask

    // ------------------------------------------------------------
    // Stimulus
    // ------------------------------------------------------------
    initial begin
        $dumpfile("tb_multi_func_reg.vcd");
        $dumpvars(0, tb_multi_func_reg);

        // Power-up reset
        A        = '0;
        oprtn    = HOLD;
        rst      = 1'b1;
        expected = '0;
        repeat (2) @(posedge Clk);
        #1 check("power-up reset");
        @(negedge Clk) rst = 1'b0;

        // 1. Parallel load
        $display("--- Parallel load ---");
        cycle(LOAD, 8'hA5);
        cycle(LOAD, 8'h3C);
        cycle(LOAD, 8'hFF);
        cycle(LOAD, 8'h00);

        // 2. Hold: B must not change no matter what A does
        $display("--- Hold ---");
        cycle(LOAD, 8'h5A);
        repeat (4) cycle(HOLD, $urandom);

        // 3. Shift right: new bit comes in at B[7]
        $display("--- Shift right ---");
        cycle(LOAD, 8'b1001_0110);
        cycle(SHR, 8'h00);
        cycle(SHR, 8'h01);
        cycle(SHR, 8'h00);
        shift_in_right(8'b1100_1010);

        // 4. Shift left: new bit comes in at B[0]
        $display("--- Shift left ---");
        cycle(LOAD, 8'b1001_0110);
        cycle(SHL, 8'h00);
        cycle(SHL, 8'h01);
        cycle(SHL, 8'h00);
        shift_in_left(8'b0011_0101);

        // 5. Walking 1 in both directions (shifts out the end)
        $display("--- Walking 1: left, then right ---");
        cycle(LOAD, 8'h01);
        repeat (8) cycle(SHL, 8'h00);
        cycle(LOAD, 8'h80);
        repeat (8) cycle(SHR, 8'h00);

        // 6. Back-to-back mixed operations
        $display("--- Mixed operations ---");
        cycle(LOAD, 8'hF0);
        cycle(SHL,  8'h01);
        cycle(HOLD, 8'hAA);
        cycle(SHR,  8'h00);
        cycle(SHR,  8'h01);
        cycle(LOAD, 8'h0F);

        // 7. Asynchronous reset in the middle of operation
        $display("--- Asynchronous reset mid-cycle ---");
        async_reset();

        // 8. Random operations and data
        $display("--- 500 random cycles (only mismatches are printed) ---");
        repeat (500) cycle($urandom_range(3), $urandom, 1'b1);
        $display("    Random test done, final B = %b", B);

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