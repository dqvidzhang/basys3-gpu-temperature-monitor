module seven_seg (
    input  wire       clk,
    input  wire       reset,
    input  wire [7:0] value,

    output reg  [6:0] seg,
    output reg  [3:0] an
);

    reg [16:0] refresh_counter = 0;
    wire [1:0] digit_select;

    reg [3:0] digit;

    wire [3:0] ones;
    wire [3:0] tens;

    assign ones = value % 10;
    assign tens = (value / 10) % 10;

    always @(posedge clk) begin
        if (reset)
            refresh_counter <= 0;
        else
            refresh_counter <= refresh_counter + 1;
    end

    assign digit_select = refresh_counter[16:15];

    always @(*) begin
        case (digit_select)

            2'b00: begin
                an = 4'b1110;
                digit = ones;
            end

            2'b01: begin
                an = 4'b1101;
                digit = tens;
            end

            2'b10: begin
                an = 4'b1011;
                digit = 0;
            end

            2'b11: begin
                an = 4'b0111;
                digit = 0;
            end

        endcase
    end

    always @(*) begin
        case (digit)

            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;

            default: seg = 7'b1111111;

        endcase
    end

endmodule