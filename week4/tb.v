`timescale 1ns/1ps

module tb;

    parameter CLKS_PER_BIT = 16;

    reg clk = 0;
    reg rst = 1;
    reg start = 0;
    reg [7:0] data_in = 0;

    wire tx;
    wire tx_busy;

    wire [7:0] data_out;
    wire data_valid;
    wire framing_error;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    reg [7:0] message [0:4];

    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) transmitter (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .tx(tx),
        .busy(tx_busy)
    );

    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) receiver (
        .clk(clk),
        .rst(rst),
        .rx(tx),
        .data_out(data_out),
        .data_valid(data_valid),
        .framing_error(framing_error)
    );

    always #5 clk = ~clk;

    initial begin
        message[0] = "H";
        message[1] = "E";
        message[2] = "L";
        message[3] = "L";
        message[4] = "O";

        $display("================================");
        $display(" UART TX-RX LOOPBACK TEST");
        $display("================================");

        #20;
        rst = 0;

        for (i = 0; i < 5; i = i + 1) begin

            @(negedge clk);
            data_in = message[i];
            start = 1;

            @(negedge clk);
            start = 0;

            wait(data_valid == 1);
            #1;

            if (data_out == message[i] && framing_error == 0) begin
                $display("PASS: Sent %c | Received %c",
                         message[i], data_out);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: Expected %c | Received %c",
                         message[i], data_out);
                fail_count = fail_count + 1;
            end

            wait(tx_busy == 0);
        end

        $display("--------------------------------");
        $display("Total Passed: %0d", pass_count);
        $display("Total Failed: %0d", fail_count);
        $display("--------------------------------");

        if (pass_count == 5 && fail_count == 0)
            $display("FINAL RESULT: ALL TESTS PASSED");
        else
            $display("FINAL RESULT: TEST FAILED");

        $finish;
    end

    initial begin
        #20000;
        $display("TIMEOUT: Simulation did not finish");
        $finish;
    end

endmodule
