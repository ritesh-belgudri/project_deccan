// Verilator wrapper for rgb_blink/top_sim
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vtop_sim.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    Vtop_sim* top = new Vtop_sim;
    VerilatedVcdC* tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("../sim/rgb_blink.vcd");

    // initial signals
    top->clk_in = 0;
    top->rst_n_in = 0;

    // hold reset a few cycles
    for (int i = 0; i < 10; ++i) {
        top->clk_in = !top->clk_in;
        top->eval();
        tfp->dump(i);
    }
    top->rst_n_in = 1;

    // run through color cycles (4 states × 500 cycles = 2000 cycles)
    // capture at least 2 complete cycles through all colors
    const int MAX_TICKS = 5000;
    int color_changes = 0;
    uint8_t prev_state = (top->led_r << 2) | (top->led_g << 1) | top->led_b;
    
    for (int tick = 0; tick < MAX_TICKS; ++tick) {
        top->clk_in = !top->clk_in;
        top->eval();
        tfp->dump(2*tick + 10);
        
        uint8_t curr_state = (top->led_r << 2) | (top->led_g << 1) | top->led_b;
        if (curr_state != prev_state) {
            prev_state = curr_state;
            color_changes++;
            // Stop after seeing 8 color transitions (2 full cycles)
            if (color_changes >= 8) break;
        }
    }

    tfp->close();
    top->final();
    delete top;
    delete tfp;
    return 0;
}
