// top_pynq.v - PYNQ-Z2 top wrapper for `rgb_blink`
// Instantiates existing `rgb_blink` core without modifying it.

module top_pynq (
    input  wire sysclk,
    // Use canonical PYNQ XDC names for RGB LEDs so XDC mapping applies
    output wire led4_r,
    output wire led4_g,
    output wire led4_b
);

    // Internal signals from the core
    wire r_int, g_int, b_int;

    // Instantiate the shared core (do not modify the core file)
    // COUNT_MAX tuned for visible blink on 125 MHz input clock if needed.
    rgb_blink #(
        .COUNT_MAX(62500000 - 1)
    ) u_rgb (
        .clk(sysclk),
        .rst_n(1'b1),
        .led_r(r_int),
        .led_g(g_int),
        .led_b(b_int)
    );

    // PYNQ-Z2 LED polarity: assume active-high; invert if needed
    // Map internal signals to board pin names
    assign led4_r = r_int;
    assign led4_g = g_int;
    assign led4_b = b_int;

endmodule
