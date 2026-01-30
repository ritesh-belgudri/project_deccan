module blink_core #(
    parameter WIDTH = 20,
    parameter COUNT_MAX = 1_000_000 - 1
)(
    input  wire               clk,
    input  wire               rst_n,
    output wire               led
);

    reg [WIDTH-1:0] counter;
    reg led_out;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= {WIDTH{1'b0}};
            led_out <= 1'b0;
        end else begin
            if (counter >= COUNT_MAX[WIDTH-1:0]) begin
                counter <= {WIDTH{1'b0}};
                led_out <= ~led_out;
            end else begin
                counter <= counter + {{(WIDTH-1){1'b0}}, 1'b1};
            end
        end
    end

    assign led = led_out;

endmodule
