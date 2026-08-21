module temp_parser (
    input  wire       clk,
    input  wire       reset,
    input  wire [7:0] rx_data,
    input  wire       rx_valid,

    output reg  [7:0] temperature
);

    reg [7:0] temp_build = 0;

    always @(posedge clk) begin
        if (reset) begin
            temp_build  <= 0;
            temperature <= 0;
        end
        else if (rx_valid) begin

            // ASCII '0' through '9'
            if (rx_data >= 8'h30 && rx_data <= 8'h39) begin
                temp_build <= (temp_build * 10) + (rx_data - 8'h30);
            end

            // Newline means full number received
            else if (rx_data == 8'h0A) begin
                temperature <= temp_build;
                temp_build  <= 0;
            end
        end
    end

endmodule