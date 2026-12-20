`timescale 1ns/1ps

module tb;

    parameter CLKS_PER_BIT = 16;
    parameter BIT_PERIOD = CLKS_PER_BIT * 10;

    reg clk;
    reg rst;
    reg start;
    reg [7:0] data_in;

    wire tx;
    wire busy;

    reg [7:0] received_byte;
    reg [7:0] received_string [0:4];

    integer i;
    integer j;

    // DUT instantiation
    uart_tx uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .tx(tx),
        .busy(busy)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // UART receiver task
    task receive_byte;
        integer k;
        begin
            received_byte = 0;

            @(negedge tx);

            #(BIT_PERIOD/2);

            if (tx !== 1'b0)
                $display("Start bit error!");

            for (k = 0; k < 8; k = k + 1) begin
                #BIT_PERIOD;
                received_byte[k] = tx;
            end

            #BIT_PERIOD;

            if (tx !== 1'b1)
                $display("Stop bit error!");

            $display("Received byte: %c", received_byte);
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        rst = 1;
        start = 0;
        data_in = 0;

        #100;
        rst = 0;
        #100;

        $display("Starting UART transmission...");

        for (i = 0; i < 5; i = i + 1) begin

            case (i)
                0: data_in = "H";
                1: data_in = "E";
                2: data_in = "L";
                3: data_in = "L";
                4: data_in = "O";
            endcase

            // Start receiver
            fork
                receive_byte();
            join_none

            // Start transmitter
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            // Wait for transmission to complete
            wait (busy == 0);

            // Wait until receiver finishes
            wait (tx == 1'b1);
            #100;

            received_string[i] = received_byte;

        end

        $display("--------------------------------");
        $write("Received string: ");

        for (j = 0; j < 5; j = j + 1)
            $write("%c", received_string[j]);

        $display("");
        $display("--------------------------------");
        $display("UART transmission completed!");

        #100;
        $finish;

    end

endmodule
