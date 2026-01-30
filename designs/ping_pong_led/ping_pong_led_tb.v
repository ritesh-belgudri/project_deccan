`timescale 1ns / 1ps

module ping_pong_led_tb;

    // Parameters - using smaller values for faster simulation
    parameter WIDTH = 8;
    parameter COUNT_MAX = 10;
    parameter CLK_PERIOD = 10; // 10ns = 100MHz

    // Testbench signals
    reg clk;
    reg rst_n;
    wire led_a;
    wire led_b;

    // Instantiate the Unit Under Test (UUT)
    ping_pong_led #(
        .WIDTH(WIDTH),
        .COUNT_MAX(COUNT_MAX)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .led_a(led_a),
        .led_b(led_b)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // Test stimulus
    initial begin
        // Initialize waveform dump
        $dumpfile("ping_pong_led_tb.vcd");
        $dumpvars(0, ping_pong_led_tb);

        // Display header
        $display("========================================");
        $display("Ping Pong LED Testbench");
        $display("WIDTH = %0d, COUNT_MAX = %0d", WIDTH, COUNT_MAX);
        $display("========================================");

        // Initialize inputs
        rst_n = 0;

        // Apply reset
        #(CLK_PERIOD*2);
        rst_n = 1;
        $display("Time=%0t: Reset released", $time);

        // Monitor LED transitions
        repeat(5) begin
            wait(led_a == 1 && led_b == 0);
            $display("Time=%0t: LED_A is ON, LED_B is OFF", $time);
            
            wait(led_a == 0 && led_b == 1);
            $display("Time=%0t: LED_A is OFF, LED_B is ON", $time);
        end

        // Test reset during operation
        #(CLK_PERIOD*5);
        $display("Time=%0t: Applying reset during operation", $time);
        rst_n = 0;
        #(CLK_PERIOD*2);
        rst_n = 1;
        $display("Time=%0t: Reset released again", $time);

        // Run for a few more cycles
        #(CLK_PERIOD * COUNT_MAX * 4);

        // Test completion
        $display("========================================");
        $display("Test completed successfully!");
        $display("========================================");
        $finish;
    end

    // Timeout watchdog
    initial begin
        #(CLK_PERIOD * COUNT_MAX * 20);
        $display("ERROR: Simulation timeout!");
        $finish;
    end

    // Monitor changes in outputs
    always @(led_a or led_b) begin
        $display("Time=%0t: LED_A=%b, LED_B=%b", $time, led_a, led_b);
    end

endmodule
