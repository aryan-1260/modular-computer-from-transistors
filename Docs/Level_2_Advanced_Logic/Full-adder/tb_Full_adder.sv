`timescale 1ns/1ps

module tb_full_adder;

    // Signals that connect to the DUT (device under test)
    logic A, B, cin;
    logic S, cout;

    // Expected result: A + B + cin as a 2-bit number {cout, S}
    logic [1:0] expected;
    int errors = 0;

    // Instantiate the full adder
    full_adder dut (
        .A    (A),
        .B    (B),
        .cin  (cin),
        .S    (S),
        .cout (cout)
    );

    initial begin
        // Waveform dump (open tb_full_adder.vcd in GTKWave or EPWave)
        $dumpfile("tb_full_adder.vcd");
        $dumpvars(0, tb_full_adder);

        $display(" A B cin | S cout | exp S cout");
        $display("---------+--------+-----------");

        // Exhaustive test: all 8 input combinations
        for (int i = 0; i < 8; i++) begin
            {A, B, cin} = i[2:0];       // split the 3-bit count into the inputs
            expected = A + B + cin;     // 2-bit result keeps the carry
            #10;                        // let the outputs settle

            $display(" %b %b  %b  | %b  %b   |   %b    %b",
                     A, B, cin, S, cout, expected[0], expected[1]);

            if ({cout, S} !== expected) begin
                $error("Mismatch at A=%b B=%b cin=%b: got S=%b cout=%b, expected S=%b cout=%b",
                       A, B, cin, S, cout, expected[0], expected[1]);
                errors++;
            end
        end

        if (errors == 0)
            $display("\nPASS: all 8 cases correct");
        else
            $display("\nFAIL: %0d mismatch(es)", errors);

        $finish;
    end

endmodule