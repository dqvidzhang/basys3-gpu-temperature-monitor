module top (
    input  wire       clk,
    input  wire       reset,
    input  wire       uart_rx_pin,

    output wire [6:0] seg,
    output wire [3:0] an
);

    wire [7:0] rx_data;
    wire       rx_valid;

    wire [7:0] temperature;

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

    temp_parser parser (
        .clk(clk),
        .reset(reset),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .temperature(temperature)
    );

    seven_seg display (
        .clk(clk),
        .reset(reset),
        .value(temperature),
        .seg(seg),
        .an(an)
    );

endmodule