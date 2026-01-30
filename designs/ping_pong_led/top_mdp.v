// Ping-pong LEDs on MDP U3 (LED_1 and LED_2)
module top_mdp(
    output wire LED_1,
    output wire LED_2
);

    wire clk;
    wire clk_slow;
    wire a_on, b_on;

    SB_HFOSC u_hfosc (
        .CLKHFPU(1'b1),
        .CLKHFEN(1'b1),
        .CLKHF(clk)
    );

    // Prescaler: divide by 64 for a comfortable slow tick
    reg [7:0] prescaler = 8'd0;
    always @(posedge clk) prescaler <= prescaler + 8'd1;
    assign clk_slow = prescaler[5];

    ping_pong_led #(
        .WIDTH(20),
        .COUNT_MAX(750_000 - 1)
    ) u_core (
        .clk(clk_slow),
        .rst_n(1'b1),
        .led_a(a_on),
        .led_b(b_on)
    );

    // Discrete LEDs on MDP are active-high
    assign LED_1 = a_on;
    assign LED_2 = b_on;

endmodule
