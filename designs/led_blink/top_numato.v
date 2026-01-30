// Top module for Numato Mimas A7 board
// Uses led_blink3 core to blink all 8 LEDs together

module top_numato (
    input  wire sys_clk,      // 100 MHz clock on H4
    input  wire sys_rst_n,    // active-low reset on M2
    output wire [7:0] led     // 8 LEDs on board
);

    wire blink_signal;

    // Instantiate led_blink to blink all LEDs at ~1 Hz (100 MHz clock)
    led_blink #(
        .WIDTH(26),                    // 26 bits for 50M count
        .COUNT_MAX(20_000_000 - 1)     // Toggle every 0.5s at 100 MHz
    ) blinker (
        .clk(sys_clk),
        .rst_n(1'b1),                 // tie reset high (disable external reset)
        .led(blink_signal)
    );

    // Drive only LED[0] with the blink signal; keep others off
    assign led = {7'b0, blink_signal};

endmodule
