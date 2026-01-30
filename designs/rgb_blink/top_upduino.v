module top_upduino(
    output wire led_r,
    output wire led_g,
    output wire led_b
);

    // Internal HFOSC as clock source
    wire clk;
    SB_HFOSC inst_osc(.CLKHFEN(1'b1), .CLKHFPU(1'b1), .CLKHF(clk));

    // RGB color cycle (already outputs active-low: 0=on, 1=off)
    rgb_blink rgb_inst (
        .clk(clk),
        .rst_n(1'b1),
        .led_r(led_r),
        .led_g(led_g),
        .led_b(led_b)
    );

endmodule
