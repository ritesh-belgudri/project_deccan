// Simulation-only top for led_blink
module top_sim(
    input  wire clk_in,
    input  wire rst_n_in,
    output wire led_out
);

    // Instantiate core with small COUNT_MAX for fast sim
    led_blink #(
        .WIDTH(16),
        .COUNT_MAX(1000)
    ) uut (
        .clk(clk_in),
        .rst_n(rst_n_in),
        .led(led_out)
    );

    // No internal clock/reset sequencing; driven from C++ testbench
endmodule
