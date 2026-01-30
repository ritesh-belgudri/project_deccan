module top(
    output wire LED_R,
    output wire LED_G,
    output wire LED_B
);

    // Internal HFOSC as clock source (same as UPDuino - it worked!)
    wire clk;
    SB_HFOSC inst_osc(.CLKHFEN(1'b1), .CLKHFPU(1'b1), .CLKHF(clk));

    // RGB color cycle (already outputs active-low: 0=on, 1=off)
    rgb_blink rgb_inst (
        .clk(clk),
        .rst_n(1'b1),
        .led_r(LED_R),
        .led_g(LED_G),
        .led_b(LED_B)
    );

endmodule
