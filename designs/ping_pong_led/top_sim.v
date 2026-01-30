// Simulation-only top for ping_pong_led
// Instantiates the core with a simple clock & reset for Verilator

module top_sim(
    input  wire clk_in,
    input  wire rst_n_in,
    output wire led_a,
    output wire led_b
);

    // Instantiate the core with a smaller COUNT_MAX for faster simulation
    ping_pong_led #(
        .WIDTH(16),
        .COUNT_MAX(1000)
    ) uut (
        .clk(clk_in),
        .rst_n(rst_n_in),
        .led_a(led_a),
        .led_b(led_b)
    );

endmodule
