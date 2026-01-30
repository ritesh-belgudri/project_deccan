module rgb_tb;
    // Testbench signals
    reg clk;
    reg rst_n;
    wire led_r, led_g, led_b;

    // Instantiate DUT
    rgb_blink #(.COUNT_MAX(100000)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .led_r(led_r),
        .led_g(led_g),
        .led_b(led_b)
    );

    // Clock generation: 100 MHz
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Reset and stimulus
    initial begin
        rst_n = 1'b0;
        #20 rst_n = 1'b1;
        
        // Run for 10 color cycles (each ~100k clock cycles)
        #(100000 * 10 * 10);
        
        $finish;
    end

    // VCD dump for waveform analysis
    initial begin
        $dumpfile("rgb_sim.vcd");
        $dumpvars(0, rgb_tb);
    end

    // Monitor color transitions
    initial begin
        $monitor("Time: %0d ns | Red: %b | Green: %b | Blue: %b", 
                 $time, led_r, led_g, led_b);
    end

endmodule
