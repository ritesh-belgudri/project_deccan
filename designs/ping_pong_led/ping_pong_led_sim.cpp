// Verilator C++ wrapper for ping_pong_led/top_sim
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vtop_sim.h"

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    Vtop_sim* top = new Vtop_sim;
    VerilatedVcdC* tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("../sim/ping_pong_led.vcd");

    // initial signals
    top->clk_in = 0;
    top->rst_n_in = 0;

    // hold reset a few cycles
    for (int i = 0; i < 5; ++i) {
        top->clk_in = !top->clk_in; top->eval(); tfp->dump(i);
    }
    top->rst_n_in = 1;

    const int MAX_TICKS = 20000;
    bool prev_a = top->led_a;
    bool prev_b = top->led_b;
    int toggles = 0;
    for (int tick = 0; tick < MAX_TICKS; ++tick) {
        top->clk_in = !top->clk_in;
        top->eval();
        tfp->dump(2*tick);
        if (top->led_a != prev_a || top->led_b != prev_b) {
            prev_a = top->led_a; prev_b = top->led_b; ++toggles;
            if (toggles >= 8) break;
        }
    }

    tfp->close();
    top->final();
    delete top; delete tfp;
    return 0;
}
