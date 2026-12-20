`timescale 1ns/1ps

module uart_tx #(
    parameter integer CLK_FREQ  = 50_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       tx_start,
    input  wire [7:0] din,
    output reg        tx,
    output wire       tx_busy
);

    // FSM state definitions
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [3:0] bit_count;

    wire baud_tick;
    wire baud_rst;

    assign baud_rst = rst | (state == IDLE);

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_inst (
        .clk(clk),
        .rst(baud_rst),
        .tick(baud_tick)
    );

    assign tx_busy = (state != IDLE);

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            tx        <= 1'b1;
            shift_reg <= 8'b0;
            bit_count <= 0;
        end
        else begin
            case (state)

                IDLE: begin
                    tx <= 1'b1;
                    bit_count <= 0;

                    if (tx_start) begin
                        shift_reg <= din;
                        tx <= 1'b0;
                        state <= START;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        tx <= shift_reg[0];
                        shift_reg <= {1'b0, shift_reg[7:1]};
                        bit_count <= 1;
                        state <= DATA;
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        if (bit_count < 8) begin
                            tx <= shift_reg[0];
                            shift_reg <= {1'b0, shift_reg[7:1]};
                            bit_count <= bit_count + 1'b1;
                        end
                        else begin
                            tx <= 1'b1;
                            state <= STOP;
                        end
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        tx <= 1'b1;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                end

            endcase
        end
    end

endmodule
