module uart_rx #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 115_200
)(
    input  wire       clk,
    input  wire       reset,
    input  wire       rx,

    output reg [7:0]   data_out,
    output reg         data_valid
);

    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    localparam IDLE       = 2'b00;
    localparam START_BIT  = 2'b01;
    localparam DATA_BITS  = 2'b10;
    localparam STOP_BIT   = 2'b11;

    reg [1:0] state = IDLE;

    reg [15:0] clk_count = 0;
    reg [2:0]  bit_index = 0;
    reg [7:0]  rx_byte = 0;

    always @(posedge clk) begin
        if (reset) begin
            state      <= IDLE;
            clk_count  <= 0;
            bit_index  <= 0;
            rx_byte    <= 0;
            data_out   <= 0;
            data_valid <= 0;
        end
        else begin
            data_valid <= 0;

            case (state)

                IDLE: begin
                    clk_count <= 0;
                    bit_index <= 0;

                    // UART start bit goes LOW
                    if (rx == 1'b0)
                        state <= START_BIT;
                end

                START_BIT: begin
                    // Wait until middle of start bit
                    if (clk_count == (CLKS_PER_BIT / 2) - 1) begin
                        clk_count <= 0;

                        // Make sure line is still LOW
                        if (rx == 1'b0)
                            state <= DATA_BITS;
                        else
                            state <= IDLE;
                    end
                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                DATA_BITS: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;

                        // UART sends least-significant bit first
                        rx_byte[bit_index] <= rx;

                        if (bit_index == 7) begin
                            bit_index <= 0;
                            state <= STOP_BIT;
                        end
                        else begin
                            bit_index <= bit_index + 1;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                STOP_BIT: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;

                        data_out <= rx_byte;
                        data_valid <= 1;

                        state <= IDLE;
                    end
                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

            endcase
        end
    end

endmodule