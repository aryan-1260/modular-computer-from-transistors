`timescale 1ns/1ps

module tb_RegisterFile;
    logic        clk;
    logic [4:0]  A1, A2, A3;
    logic [31:0] WD3;
    logic        WE3;
    logic [31:0] RD1, RD2;

    int errors = 0;

    // Instantiate DUT
    RegisterFile dut (
        .clk (clk),
        .A1  (A1),
        .A2  (A2),
        .A3  (A3),
        .WD3 (WD3),
        .WE3 (WE3),
        .RD1 (RD1),
        .RD2 (RD2)
    );

    // 10ns clock period (5ns low, 5ns high)
    initial clk = 0;
    always #5 clk = ~clk;

    // Helper task to check both read ports
    task automatic check_reads(
        input logic [4:0]  addr1,
        input logic [31:0] exp1,
        input logic [4:0]  addr2,
        input logic [31:0] exp2,
        input string       label
    );
        A1 = addr1;
        A2 = addr2;
        #1; // let combinational reads settle
        if (RD1 !== exp1 || RD2 !== exp2) begin
            $display("FAIL [%s]: RD1=%h (exp %h), RD2=%h (exp %h)",
                     label, RD1, exp1, RD2, exp2);
            errors++;
        end else begin
            $display("PASS [%s]: RD1=%h, RD2=%h", label, RD1, RD2);
        end
    endtask

    initial begin
        $dumpfile("tb_RegisterFile.vcd");
        $dumpvars(0, tb_RegisterFile);

        // Initialize inputs
        WE3 = 0; A1 = 0; A2 = 0; A3 = 0; WD3 = 0;
        @(posedge clk); #1;

        // 1. x0 must read 0 even before any writes
        check_reads(5'd0, 32'd0, 5'd0, 32'd0, "x0 initial read");

        // 2. Attempt to write to x0 -> must still read 0
        WE3 = 1; A3 = 5'd0; WD3 = 32'hDEAD_BEEF;
        @(posedge clk); #1;
        check_reads(5'd0, 32'd0, 5'd0, 32'd0, "x0 write ignored");

        // 3. Write to x5 and x10 on consecutive clock edges
        WE3 = 1; A3 = 5'd5;  WD3 = 32'h1234_5678;
        @(posedge clk); #1;
        WE3 = 1; A3 = 5'd10; WD3 = 32'hCAFE_BABE;
        @(posedge clk); #1;

        // 4. Read both x5 and x10 simultaneously
        WE3 = 0;
        check_reads(5'd5, 32'h1234_5678, 5'd10, 32'hCAFE_BABE, "dual read x5 & x10");

        // 5. Try writing to x5 with WE3 = 0 -> x5 must stay unchanged
        WE3 = 0; A3 = 5'd5; WD3 = 32'hFFFF_FFFF;
        @(posedge clk); #1;
        check_reads(5'd5, 32'h1234_5678, 5'd0, 32'd0, "WE3=0 blocks write");

        // 6. Read-during-write timing: before posedge clk, RD1 must show OLD value
        A1 = 5'd5;
        WE3 = 1; A3 = 5'd5; WD3 = 32'h0000_0042;
        #1;
        if (RD1 !== 32'h1234_5678) begin
            $display("FAIL [pre-edge read]: got %h (exp 12345678)", RD1);
            errors++;
        end else begin
            $display("PASS [pre-edge read]: got old value %h", RD1);
        end
        @(posedge clk); #1;
        check_reads(5'd5, 32'h0000_0042, 5'd10, 32'hCAFE_BABE, "post-edge read new x5");

        // Summary
        if (errors == 0)
            $display("\nALL TESTS PASSED!");
        else
            $display("\nFINISHED WITH %0d ERROR(S).", errors);

        $finish;
    end
endmodule