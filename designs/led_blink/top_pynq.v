// top_pynq.v - PYNQ-Z2 top wrapper (led_blink folder)
// Instantiates existing `led_blink` core without modifying it.

module top_pynq (
    input  wire sysclk,
    output wire led0
);

    wire led_int;


    // Slow blink: COUNT_MAX = 62_500_000-1 (about 0.5 Hz at 125 MHz, 1 Hz at 62.5 MHz)
    led_blink #(
        .WIDTH(26),
        .COUNT_MAX(62500000 - 1)
    ) u_blink (
        .clk(sysclk),
        .rst_n(1'b1),
        .led(led_int)
    );

    assign led0 = led_int;

endmodule
