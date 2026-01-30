// top_pynq.v - PYNQ-Z2 top wrapper for ping_pong_led
// Instantiates the existing `ping_pong_led` core without modifying it.

module top_pynq (
    input  wire sysclk,
    output wire led0,
    output wire led1
);

    wire led_a_int;
    wire led_b_int;

    // Instantiate the shared core (do not modify the core file)
    // Configure COUNT_MAX to target ~1 Hz toggle at 125 MHz input clock.
    // COUNT_MAX chosen = 62_500_000 - 1
    ping_pong_led #(
        .WIDTH(26),
        .COUNT_MAX(62500000 - 1)
    ) u_pingpong (
        .clk(sysclk),
        .rst_n(1'b1),
        .led_a(led_a_int),
        .led_b(led_b_int)
    );

    // Map core outputs to PYNQ LEDs (assumed active-high)
    assign led0 = led_a_int;
    assign led1 = led_b_int;

endmodule
