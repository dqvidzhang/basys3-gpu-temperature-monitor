module temp_parser (
    input wire clk,
    input wire reset,
    input wire [7:0] rx_data,
    input wire rx_valid,

    output reg [7:0] temperature,
    output reg [15:0] ping,
    output reg ping_timeout
);

    // Parser states
    localparam WAIT_G     = 3'd0;
    localparam READ_GPU   = 3'd1;
    localparam WAIT_P     = 3'd2;
    localparam READ_PING  = 3'd3;

    reg [2:0] state;

    reg [7:0] gpu_build;
    reg [15:0] ping_build;
    reg ping_negative;

    always @(posedge clk) begin
        if (reset) begin
            state <= WAIT_G;

            temperature <= 0;
            ping <= 0;
            ping_timeout <= 0;

            gpu_build <= 0;
            ping_build <= 0;
            ping_negative <= 0;
        end

        else if (rx_valid) begin
            case (state)

                // Wait for ASCII 'G'
                WAIT_G: begin
                    if (rx_data == "G") begin
                        gpu_build <= 0;
                        state <= READ_GPU;
                    end
                end

                // Read GPU number until comma
                READ_GPU: begin
                    if (rx_data >= "0" && rx_data <= "9") begin
                        gpu_build <= (gpu_build * 10)
                                     + (rx_data - "0");
                    end

                    else if (rx_data == ",") begin
                        temperature <= gpu_build;
                        state <= WAIT_P;
                    end
                end

                // Wait for ASCII 'P'
                WAIT_P: begin
                    if (rx_data == "P") begin
                        ping_build <= 0;
                        ping_negative <= 0;
                        state <= READ_PING;
                    end
                end

                // Read ping until newline
                READ_PING: begin
                    if (rx_data == "-") begin
                        ping_negative <= 1;
                    end

                    else if (rx_data >= "0" && rx_data <= "9") begin
                        ping_build <= (ping_build * 10)
                                      + (rx_data - "0");
                    end

                    else if (rx_data == 8'h0A) begin
                        if (ping_negative) begin
                            ping <= 0;
                            ping_timeout <= 1;
                        end
                        else begin
                            ping <= ping_build;
                            ping_timeout <= 0;
                        end

                        state <= WAIT_G;
                    end
                end

                default: begin
                    state <= WAIT_G;
                end

            endcase
        end
    end

endmodule