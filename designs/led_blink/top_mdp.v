// Unified LED blink (MDP)

module top_mdp(
    output wire LED_1
);

    wire clk;
    wire led_int;

    // Internal 48 MHz oscillator
    SB_HFOSC u_hfosc (
        .CLKHFPU(1'b1),
        .CLKHFEN(1'b1),
        .CLKHF(clk)
    );

    // Use a modest divider to meet timing comfortably on MDP
    led_blink #(
        .WIDTH(20),
        .COUNT_MAX(1_000_000 - 1) // ~1 Hz region at ~48 MHz
    ) u_blink (
        .clk(clk),
        .rst_n(1'b1),
        .led(led_int)
    );

    // MDP discrete LED is active-high
    localparam POLARITY_ACTIVE_LOW = 1'b0;
    assign LED_1 = POLARITY_ACTIVE_LOW ? ~led_int : led_int;

endmodule
