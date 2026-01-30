// Simulation-only top for rgb_blink
module top_sim(
    input  wire clk_in,
    input  wire rst_n_in,
    output wire led_r,
    output wire led_g,
    output wire led_b
);

    // Instantiate core with small COUNT_MAX for fast simulation
    rgb_blink #(
        .COUNT_MAX(500)  // Fast simulation: 500 cycles per color
    ) uut (
        .clk(clk_in),
        .rst_n(rst_n_in),
        .led_r(led_r),
        .led_g(led_g),
        .led_b(led_b)
    );

endmodule
