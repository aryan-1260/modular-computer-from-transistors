`timescale 1ns/1ps

module tb_singleCycle;

    logic        clk;
    logic        reset;
    logic [31:0] writeData;
    logic [31:0] dataAdr;
    logic        MEMWrite;

    // Instantiate Device Under Test (DUT)
    singleCycle dut (
        .reset     (reset),
        .clk       (clk),
        .writeData (writeData),
        .dataAdr   (dataAdr),
        .MEMWrite  (MEMWrite)
    );

    // 10 ns clock period (5 ns high, 5 ns low)
    always #5 clk = ~clk;

    // Main stimulus & waveform dump
    initial begin
        $dumpfile("singleCycle.vcd");
        $dumpvars(0, tb_singleCycle);

        // Initialize clock and assert reset
        clk   = 0;
        reset = 1;
        #12;              // Hold reset past the first posedge clk
        reset = 0;

        // Run for 20 clock cycles (200 ns)
        #200;
        $display("Simulation finished at t=%0t", $time);
        $finish;
    end

    // Monitor memory writes on negedge clk (after signals settle)
    always @(negedge clk) begin
        if (!reset && MEMWrite) begin
            $display("t=%0t | MEMWRITE -> addr=%0d (0x%08h) | data=%0d (0x%08h)",
                     $time, dataAdr, dataAdr, writeData, writeData);
        end
    end

endmodule