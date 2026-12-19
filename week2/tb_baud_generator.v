`timescale 1ns/1ps

module tb_baud_generator;
    localparam integer CLK_FREQ = 50_000_000;

    reg clk;
    reg rst;

    wire tick_9600;
    wire tick_19200;

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(9600)
    ) dut_9600 (
        .clk(clk),
        .rst(rst),
        .tick(tick_9600)
    );

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(19200)
    ) dut_19200 (
        .clk(clk),
        .rst(rst),
        .tick(tick_19200)
    );

    // 50 MHz clock -> 20 ns period
    initial clk = 1'b0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_baud_generator);

        rst = 1'b1;
        repeat (5) @(posedge clk);
        rst = 1'b0;

        // Run long enough to observe multiple ticks at both baud rates
        #300_000;
        $finish;
    end
endmodule
