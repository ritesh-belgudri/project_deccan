`timescale 1ns / 1ps

module led_blink_tb;

    // Parameters - using smaller values for faster simulation
    parameter WIDTH = 8;
    parameter COUNT_MAX = 10;
    parameter CLK_PERIOD = 10; // 10ns = 100MHz

    // Testbench signals
    reg clk;
    reg rst_n;
    wire led;

    // Counter for tracking blinks
    integer blink_count;

    // Instantiate the Unit Under Test (UUT)
    led_blink #(
        .WIDTH(WIDTH),
        .COUNT_MAX(COUNT_MAX)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .led(led)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // Test stimulus
    initial begin
        // Initialize waveform dump
        $dumpfile("led_blink_tb.vcd");
        $dumpvars(0, led_blink_tb);

        // Display header
        $display("========================================");
        $display("LED Blink Testbench");
        $display("WIDTH = %0d, COUNT_MAX = %0d", WIDTH, COUNT_MAX);
        $display("========================================");

        // Initialize inputs and counter
        rst_n = 0;
        blink_count = 0;

        // Apply reset
        #(CLK_PERIOD*2);
        rst_n = 1;
        $display("Time=%0t: Reset released, LED=%b", $time, led);

        // Wait for and count several blink transitions
        repeat(10) begin
            @(posedge led or negedge led);
            blink_count = blink_count + 1;
            $display("Time=%0t: LED transition #%0d, LED=%b", $time, blink_count, led);
        end

        // Test reset during operation
        #(CLK_PERIOD*5);
        $display("Time=%0t: Applying reset during operation", $time);
        rst_n = 0;
        #(CLK_PERIOD*2);
        $display("Time=%0t: During reset, LED=%b", $time, led);
        rst_n = 1;
        $display("Time=%0t: Reset released, LED=%b", $time, led);

        // Run for a few more blinks
        repeat(4) begin
            @(posedge led or negedge led);
            $display("Time=%0t: Post-reset LED transition, LED=%b", $time, led);
        end

        // Additional runtime
        #(CLK_PERIOD * COUNT_MAX * 2);

        // Test completion
        $display("========================================");
        $display("Test completed successfully!");
        $display("Total LED transitions observed: %0d", blink_count);
        $display("========================================");
        $finish;
    end

    // Timeout watchdog
    initial begin
        #(CLK_PERIOD * COUNT_MAX * 30);
        $display("ERROR: Simulation timeout!");
        $finish;
    end

    // Monitor internal counter for debugging
    always @(posedge clk) begin
        if (uut.counter == 0)
            $display("Time=%0t: Counter reset, LED toggled to %b", $time, led);
    end

endmodule
