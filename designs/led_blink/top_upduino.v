// Unified LED blink (UPDuino v2.x)

module top_upduino(
    output wire led_r
);

    wire clk;
    wire led_int;

    // Internal 48 MHz oscillator
    SB_HFOSC u_hfosc (
        .CLKHFPU(1'b1),
        .CLKHFEN(1'b1),
        .CLKHF(clk)
    );

    // Keep same core; tune COUNT_MAX for visible blink
    led_blink #(
        .WIDTH(20),
        .COUNT_MAX(1_000_000 - 1)
    ) u_blink (
        .clk(clk),
        .rst_n(1'b1),
        .led(led_int)
    );

    // UPDuino RGB pins are typically active-low; many designs drive red only
    localparam POLARITY_ACTIVE_LOW = 1'b1;
    assign led_r = POLARITY_ACTIVE_LOW ? ~led_int : led_int;

endmodule
