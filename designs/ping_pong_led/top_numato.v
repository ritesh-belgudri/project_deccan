// Top module for Numato Mimas A7 board
// Uses ping_pong_led2 core for 2-LED ping-pong pattern

module top_numato(
    input  wire sys_clk,      // 100 MHz clock on H4
    output wire [7:0] led     // 8 LEDs on board
);

    wire led_a, led_b;

    // Instantiate ping_pong_led core
    // 100 MHz clock, toggle every 5M cycles = 0.05s = 50ms
    // Ping-pong period = 100ms (10 Hz alternation)
    ping_pong_led #(
        .WIDTH(23),                    // 23 bits needed for 5M count
        .COUNT_MAX(5_000_000 - 1)      // 50ms toggle at 100 MHz
    ) pingpong (
        .clk(sys_clk),
        .rst_n(1'b1),                  // No reset button, always enabled
        .led_a(led_a),
        .led_b(led_b)
    );

    // Drive LED[0] and LED[1] with ping-pong pattern, keep others off
    assign led[0] = led_a;
    assign led[1] = led_b;
    assign led[7:2] = 6'b0;

endmodule
