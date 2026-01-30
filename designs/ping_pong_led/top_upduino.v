// Ping-pong on UPDuino RGB channels (use R and G)

module top_upduino(
    output wire led_r,
    output wire led_g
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

    // UPDuino RGB pins are active-low (0 = ON)
    localparam ACTIVE_LOW = 1'b1;
    assign led_r = ACTIVE_LOW ? ~a_on : a_on;
    assign led_g = ACTIVE_LOW ? ~b_on : b_on;

endmodule
