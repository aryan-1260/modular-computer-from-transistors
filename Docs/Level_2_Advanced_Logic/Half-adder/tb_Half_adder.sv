`timescale 1ns/1ps

module half_adder_tb;

    // Signals that connect to the DUT (device under test)
    logic A, B;
    logic S, cout;

    // Expected result: A + B as a 2-bit number {cout, S}
    logic [1:0] expected;
    int errors = 0;

    // Instantiate the half adder
    half_adder dut (
        .A    (A),
        .B    (B),
        .S    (S),
        .cout (cout)
    );

    initial begin
        // Waveform dump (open half_adder_tb.vcd in GTKWave or EPWave)
        $dumpfile("half_adder_tb.vcd");
        $dumpvars(0, half_adder_tb);

        $display(" A B | S cout | expected");
        $display("-----+--------+---------");

        // Exhaustive test: all 4 input combinations
        for (int i = 0; i < 4; i++) begin
            A = i[1];
            B = i[0];
            expected = A + B;   // 2-bit result keeps the carry
            #10;                // let the outputs settle

            $display(" %b %b | %b  %b   |   %b %b", A, B, S, cout, expected[0], expected[1]);

            if ({cout, S} !== expected) begin
                $error("Mismatch at A=%b B=%b: got S=%b cout=%b, expected S=%b cout=%b",
                       A, B, S, cout, expected[0], expected[1]);
                errors++;
            end
        end

        if (errors == 0)
            $display("\nPASS: all 4 cases correct");
        else
            $display("\nFAIL: %0d mismatch(es)", errors);

        $finish;
    end

endmodule