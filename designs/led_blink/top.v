// Top wrapper that uses the ping-pong 2-LED core on Numato / Mimas A7
module top (
    input  wire sys_clk,
    output wire [7:0] led
);

    wire led_a, led_b;

    // Instantiate ping_pong_led core (fast clock, short period)
    ping_pong_led #(
        .WIDTH(23),
        .COUNT_MAX(5_000_000 - 1)
    ) u_core (
        .clk(sys_clk),
        .rst_n(1'b1),
        .led_a(led_a),
        .led_b(led_b)
    );

    // Drive LED[0] and LED[1]; keep others off
    assign led[0] = led_a;
    assign led[1] = led_b;
    assign led[7:2] = 6'b0;

endmodule

