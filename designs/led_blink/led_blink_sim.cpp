// Verilator wrapper for led_blink/top_sim
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vtop_sim.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    Vtop_sim* top = new Vtop_sim;
    VerilatedVcdC* tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("../sim/led_blink.vcd");

    // initial signals
    top->clk_in = 0;
    top->rst_n_in = 0;

    // hold reset a few cycles
    for (int i = 0; i < 5; ++i) {
        top->clk_in = !top->clk_in; top->eval(); tfp->dump(i);
    }
    top->rst_n_in = 1;

    // run and capture activity
    const int MAX_TICKS = 5000;
    bool prev_led = top->led_out;
    int toggles = 0;
    for (int tick = 0; tick < MAX_TICKS; ++tick) {
        top->clk_in = !top->clk_in;
        top->eval();
        tfp->dump(2*tick);
        if (top->led_out != prev_led) {
            prev_led = top->led_out;
            toggles++;
            if (toggles >= 4) break;
        }
    }

    tfp->close();
    top->final();
    delete top; delete tfp;
    return 0;
}
