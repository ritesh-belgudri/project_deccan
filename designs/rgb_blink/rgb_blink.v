// Wrapper module to match Makefile naming convention (PROJ_NAME.v)
module rgb_blink #(
    parameter COUNT_MAX = 3_000_000
)(
    input  wire clk,
    input  wire rst_n,
    output wire led_r,
    output wire led_g,
    output wire led_b
);

    reg [21:0] prescaler;
    wire clk_div;
    reg [19:0] counter;
    reg [1:0]  color_state;

    // Divide clock by 4: prescaler[1] = 12MHz/4 = 3MHz
    assign clk_div = prescaler[1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            prescaler <= 22'd0;
        end else begin
            prescaler <= prescaler + 1'b1;
        end
    end

    always @(posedge clk_div or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 20'd0;
            color_state <= 2'b00;
        end else begin
            if (counter >= COUNT_MAX[19:0]) begin
                counter <= 20'd0;
                color_state <= color_state + 1'b1;
            end else begin
                counter <= counter + 1'b1;
            end
        end
    end

    // Combinational output: cycle through Red -> Green -> Blue -> Off
    // Active-low: 0 = on, 1 = off
    assign led_r = (color_state == 2'b00) ? 1'b0 : 1'b1;
    assign led_g = (color_state == 2'b01) ? 1'b0 : 1'b1;
    assign led_b = (color_state == 2'b10) ? 1'b0 : 1'b1;

endmodule
