module ping_pong_led #(
    parameter WIDTH = 20,
    parameter COUNT_MAX = 750_000 - 1
)(
    input  wire clk,
    input  wire rst_n,
    output wire led_a,
    output wire led_b
);

    reg [WIDTH-1:0] counter;
    reg sel;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= {WIDTH{1'b0}};
            sel <= 1'b0;
        end else begin
            if (counter >= COUNT_MAX[WIDTH-1:0]) begin
                counter <= {WIDTH{1'b0}};
                sel <= ~sel;
            end else begin
                counter <= counter + {{(WIDTH-1){1'b0}}, 1'b1};
            end
        end
    end

    assign led_a = (sel == 1'b0);
    assign led_b = (sel == 1'b1);

endmodule
