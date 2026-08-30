module top (
    input wire clk,
    input wire reset,
    input wire uart_rx_pin,

    input wire sw0,

    output wire [6:0] seg,
    output wire [3:0] an,

    output wire [3:0] led
);

    wire [7:0] rx_data;
    wire rx_valid;

    wire [7:0] temperature;
    wire [15:0] ping;
    wire ping_timeout;

    wire [7:0] display_value;

    // UART receiver
    uart_rx #(
        .CLK_FREQ(100_000_000),
        .BAUD_RATE(115_200)
    ) uart_receiver (
        .clk(clk),
        .reset(reset),
        .rx(uart_rx_pin),
        .data_out(rx_data),
        .data_valid(rx_valid)
    );

    // Parse:
    // G44,P12\n
    temp_parser parser (
        .clk(clk),
        .reset(reset),
        .rx_data(rx_data),
        .rx_valid(rx_valid),

        .temperature(temperature),
        .ping(ping),
        .ping_timeout(ping_timeout)
    );

    // SW0 chooses what appears on seven-seg
    //
    // SW0 = 0 -> GPU temp
    // SW0 = 1 -> ping
    assign display_value =
        (sw0 == 1'b0)
        ? temperature
        : ping[7:0];

    seven_seg display (
        .clk(clk),
        .reset(reset),
        .value(display_value),
        .seg(seg),
        .an(an)
    );

    // Network watchdog LEDs
    assign led[0] =
        (!ping_timeout && ping < 50);

    assign led[1] =
        (!ping_timeout && ping >= 50 && ping < 100);

    assign led[2] =
        (!ping_timeout && ping >= 100);

    assign led[3] =
        ping_timeout;

endmodule