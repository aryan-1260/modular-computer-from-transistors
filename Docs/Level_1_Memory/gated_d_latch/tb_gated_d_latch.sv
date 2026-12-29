`timescale 1ns / 1ps

module tb_gated_d_latch;

    // 1. Virtual wires
    logic D;
    logic C;
    logic Q;

    // 2. Instantiate DUT
    gated_d_latch dut (
        .D(D),
        .C(C),
        .Q(Q)
    );

    // 3. Waveform dumping
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_gated_d_latch);
    end

    // 4. Stimulus sequence
    initial begin
        // Time = 0
        D = 0;
        C = 0;
        #10;

        // C is low -> changing D should have no effect
        D = 1; #10;
        D = 0; #10;

        // C is high -> Q tracks D
        C = 1; #5;
        D = 1; #10;
        D = 0; #10;

        // Latch in a 1
        D = 1; #10;
        C = 0; #10;

        // Latch closed: Q stays 1 even if D falls
        D = 0; #10;
        D = 1; #10;
        D = 0; #10;

        #20;
        $finish;
    end

endmodule