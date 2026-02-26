# Project Deccan — Complete Guide

**Unified Open-Source FPGA Framework for Verilog-to-Bitstream Generation, Simulation and Debug Utilities**

This comprehensive guide provides complete, step-by-step documentation for building, simulating, and programming FPGA designs using Project Deccan. It is designed to be easy to follow, works on any machine, and covers all supported platforms.

## Introduction

Project Deccan integrates Yosys, nextpnr, Icestorm, and Verilator tools into a seamless pipeline for FPGAs. It automates synthesis, place-and-route, bitstream generation, device programming, and simulation flows. This project aims to document the open-source FPGA design flow for ease of use and to enable learning of FPGA designs and their fundamentals.

**Project Background**: This work is carried out at FutureG Networks Lab, Indian Institute of Technology, Dharwad. Supported by MEITY's C2S program and hardware donations by Lattice Semiconductor. The project name [Deccan Plateau](https://en.wikipedia.org/wiki/Deccan_Plateau) is inspired by the largest plateau in the Indian peninsula.

## Features

- **End-to-end flow**: Verilog → synthesis → P&R → bitstream
- **Multi-platform support**: Lattice iCE40, Xilinx Artix-7, Xilinx Zynq-7
- **Automatic family detection**: From constraint files (.pcf → iCE40, .xdc → Artix-7/Zynq-7)
- **Configurable board files**: Via `BOARD_FILE` parameter (upduino sg48, MDP uwg30, Mimas A7, PYNQ-Z2)
- **Multi-file Verilog projects**: Automatic dependency resolution
- **Portable scripts**: Auto-detect tools and databases (no hardcoded paths)
- **Automated reporting**: Timing and resource utilization analysis
- **Verilator simulation**: Fast, cycle-accurate functional verification
- **Waveform generation**: VCD files with GTKWave integration
- **Multi-design support**: Single Makefile for all projects
- **Debug/Release modes**: Configurable build options
- **Smart tool compatibility**: Auto-generated clean PCF for icetime, original for nextpnr
 
---

---

## 1) Project Directory Structure

```
project_deccan/
├── designs/                      # Main design workspace
│   ├── Makefile                  # Auto-detects tools/DBs, multi-device support
│   ├── boards/                   # Board-specific constraint files
│   │   ├── lattice/              # iCE40 boards
│   │   │   ├── upduino2_v2/      # UPDuino v2 (sg48)
│   │   │   └── ice40-mdp/        # MDP U3 (uwg30)
│   │   └── Xilinx/               # Xilinx 7-series boards
│   │       ├── Numato/           # Numato Mimas A7 (Artix-7)
│   │       └── PYNQ-Z2/          # PYNQ-Z2 (Zynq-7)
│   ├── scripts/                  # Portable automation scripts
│   │   ├── setup_env_portable.sh          # Environment setup
│   │   └── prepare_prjxray_db_portable.sh # Database + chipdb generation
│   ├── led_blink/                # Example: Single LED blinker
│   ├── ping_pong_led/            # Example: Alternating LEDs
│   ├── rgb_blink/                # Example: RGB cycle (iCE40)
│   ├── build/                    # Build artifacts (JSON, ASC, BIN, FASM)
│   └── sim/                      # Simulation artifacts (VCD files)
└── tools/                        # Optional local tool copies
```

---

## Getting Started

### Target Devices & Platforms

**Supported FPGA Platforms:**
- **Lattice iCE40-UP5K**:
  - UPDuino v2 (sg48 package)
  - MDP U3 (uwg30 package)
- **Xilinx Artix-7 (50T)**:
  - Numato Mimas A7 (xc7a50tfgg484-1)
- **Xilinx Zynq-7**:
  - PYNQ-Z2 (xc7z020clg400-1)

### Operating System
- Ubuntu 24.04 (tested on WSL - Windows Subsystem for Linux)
- [How to install Linux on Windows with WSL](https://docs.microsoft.com/en-us/windows/wsl/install)

### Tools Requirements
- **Synthesis**: Yosys 0.33+
- **Place & Route**: nextpnr-ice40, nextpnr-xilinx 0.8.2-57-g724db28b
- **Bitstream**: icestorm (iCE40), prjxray tools (Xilinx)
- **Simulation**: Verilator 5.020+
- **Waveform Viewing**: GTKWave (optional)

---

## 2) Install dependencies (Ubuntu 24.04)

### Pre-requisites
```bash
sudo apt-get install build-essential clang bison flex libreadline-dev \
  gawk tcl-dev libffi-dev git mercurial graphviz xdot pkg-config \
  python3 libftdi-dev python3-dev libboost-all-dev cmake libeigen3-dev
```

### Install following tools using the commands given:

#### IceStorm (iCE40 bitstream tools)
```bash
git clone --recurse-submodules https://github.com/YosysHQ/icestorm.git
cd icestorm
make -j$(nproc)
sudo make install
```

#### Yosys (Synthesis)
```bash
sudo apt-get install yosys
```

#### nextpnr-ice40 (iCE40 Place & Route)
```bash
sudo apt-get install nextpnr-ice40
```

#### openFPGALoader (Programming tool)
```bash
sudo apt-get install openfpgaloader
```

#### Verilator (for simulation)
```bash
sudo apt-get install verilator
```

#### GTKWave (for waveform viewing - optional)
```bash
sudo apt-get install gtkwave
```

---

## 3) Environment setup (every shell)
```bash
cd ~/project_deccan/designs
source scripts/setup_env_portable.sh
```

Optional diagnostics:
```bash
./scripts/setup_env_portable.sh --show-search
./scripts/setup_env_portable.sh --show-version
```

---

## 4) Build nextpnr-xilinx (required for Artix-7/Zynq-7)
```bash
cd ~/project_deccan

git clone https://github.com/gatecat/nextpnr.git nextpnr-xilinx
cd nextpnr-xilinx

# Use any version (master or specific tag)
# git checkout <version>  # optional

mkdir -p build
cd build
cmake .. -DARCH=xilinx -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)

./nextpnr-xilinx --version
```

---

## 5) Generate chipdb (locked to installed nextpnr version)

**Important**: Chipdb generation uses the nextpnr-xilinx version currently installed on your machine. If you change nextpnr version, regenerate chipdb.

### Use the script (recommended — works for any device)
```bash
cd ~/project_deccan/designs

# Artix-7 (Numato Mimas A7)
./scripts/prepare_prjxray_db_portable.sh --gen-chipdb xc7a50tfgg484-1

# Zynq-7 (PYNQ-Z2)
./scripts/prepare_prjxray_db_portable.sh --gen-chipdb xc7z020clg400-1

# Any other device in prjxray-db
./scripts/prepare_prjxray_db_portable.sh --gen-chipdb xc7a50tftg256-2
```

### Manual generation (if needed)
```bash
cd ~/project_deccan
XRAY_DIR=$(pwd)/prjxray-db python3 \
  nextpnr-xilinx/xilinx/python/bbaexport.py \
  --device xc7a50tfgg484-1 \
  --bba /tmp/xc7a50tfgg484-1.bba

cd nextpnr-xilinx
./build/bbasm -l /tmp/xc7a50tfgg484-1.bba xilinx/xc7a50tfgg484-1.bin
```

**To switch nextpnr versions:**
1. Build/checkout the new nextpnr version (step 4)
2. Re-run the chipdb generation script

---

## 6) Quick start (build + program)

**Now that prerequisites are complete, here's how to build and program:**

### Artix-7 (Numato Mimas A7)
```bash
cd ~/project_deccan/designs
source scripts/setup_env_portable.sh
make build PROJ_NAME=led_blink BOARD_FILE=boards/Xilinx/Numato/numato.xdc
make prog  PROJ_NAME=led_blink BOARD_FILE=boards/Xilinx/Numato/numato.xdc
```

### Zynq-7 (PYNQ-Z2)
```bash
cd /home/prathamesh-desai/Documents/IITDh/project_deccan/designs
source scripts/setup_env_portable.sh
make build PROJ_NAME=led_blink BOARD_FILE=boards/Xilinx/Numato/numato.xdc
make prog  PROJ_NAME=led_blink BOARD_FILE=boards/Xilinx/Numato/numato.xdc
```

### Zynq-7 (PYNQ-Z2)
```bash
cd ~/project_deccan/designs
source scripts/setup_env_portable.sh
make build PROJ_NAME=led_blink BOARD_FILE=boards/Xilinx/PYNQ-Z2/pynq-z2.xdc
make prog  PROJ_NAME=led_blink BOARD_FILE=boards/Xilinx/PYNQ-Z2/pynq-z2.xdc
```

### iCE40 (UPDuino v2)
```bash
cd ~/project_deccan/designs
make build PROJ_NAME=led_blink BOARD_FILE=boards/lattice/upduino2_v2/upduino_v2.pcf
make prog  PROJ_NAME=led_blink
```

---

## 7) Build + program commands (generic)

```bash
# Build
make build PROJ_NAME=<design_dir> BOARD_FILE=<board_file>

# Program (SRAM)
make prog PROJ_NAME=<design_dir> BOARD_FILE=<board_file>
```

---

## 8) Make Targets (Complete Reference)

### Help and Information
```bash
make help        # Show all available targets
make info        # Display build configuration and detected tools
```

### Build Targets
```bash
make build       # Build (family inferred from BOARD_FILE extension)
make clean       # Clean build artifacts
```

### Simulation Targets
```bash
make sim         # Run Verilator simulation
make sim_wave    # Run simulation and open GTKWave viewer
make sim_clean   # Clean simulation artifacts
```

### Reporting Targets
```bash
make reports     # Generate timing + utilization reports
make timing_report  # Timing analysis only
make util_report    # Resource utilization only
```

### Programming Targets
```bash
make prog        # Program SRAM (default, volatile)
make prog_flash  # Program flash (persistent, iCE40 only)
```

### Build Examples
```bash
# Default project (led_blink) for UPduino
make build

# Build specific project
make build PROJ_NAME=ping_pong_led

# Build for different board
make build BOARD_FILE=boards/lattice/ice40-mdp/io_mdp_u3.pcf

# Build in debug mode
make build MODE=debug

# Complete workflow (info + build + program)
make all

# Generate design reports
make reports

# Simulation examples
make sim PROJ_NAME=led_blink
make sim_wave PROJ_NAME=ping_pong_led
```

---

## 9) Build Variables & Parameters

### Key Variables
- `PROJ_NAME` — Project/design directory name (default: led_blink)
- `BOARD_FILE` — Constraint file path (.pcf or .xdc)
- `DEVICE` — Xilinx device part number (e.g., xc7a50tfgg484-1)
- `MODE` — Build mode: release or debug (default: release)

### Usage Examples
```bash
# Set single variable
make build PROJ_NAME=myproject

# Set multiple variables
make build PROJ_NAME=myproject BOARD_FILE=boards/custom.xdc MODE=debug

# Use in programming
make prog PROJ_NAME=myproject BOARD_FILE=boards/custom.xdc
```

---

---

## 10) Advanced Build Features

### Multi-File Verilog Projects
Projects can contain multiple Verilog modules:
- Automatically includes `top.v` and `{project_name}.v`
- Excludes testbench files (`*_tb.v`) from synthesis
- Supports hierarchical module designs
- Automatic dependency resolution

### Smart PCF Processing
The build system automatically processes PCF files for tool compatibility:
- **nextpnr**: Uses original PCF with all constraints and comments
- **icetime**: Uses auto-generated clean PCF without comments
- Automatic cleanup: Removes inline comments and formatting issues for compatibility

### Multi-Board Support
The Makefile automatically detects the target board:
- **UPduino boards**: Automatically uses sg48 package
- **MDP boards**: Automatically uses uwg30 package  
- **Custom boards**: Specify via `BOARD_FILE` parameter

### Build Modes
- **Release** (default): Optimized synthesis for performance
- **Debug**: May use additional resources for debugging

---

## 11) Key Scripts

### setup_env_portable.sh
Sets up environment variables and auto-detects tool/database locations.

**Usage:**
```bash
# Standard setup
source scripts/setup_env_portable.sh

# Show search paths (for debugging)
./scripts/setup_env_portable.sh --show-search

# Show detected nextpnr version
./scripts/setup_env_portable.sh --show-version
```

**What it detects:**
- PRJXRAY_ROOT (prjxray repository location)
- PRJXRAY_DB (prjxray-db database location)
- NEXTPNR_XILINX (nextpnr-xilinx installation directory)
- Tool versions and availability

### prepare_prjxray_db_portable.sh
Prepares prjxray database and generates chipdb binaries for nextpnr-xilinx.

**Usage:**
```bash
# Deploy prjxray database and chipdb files
./scripts/prepare_prjxray_db_portable.sh

# Generate chipdb for specific device
./scripts/prepare_prjxray_db_portable.sh --gen-chipdb xc7a50tfgg484-1

# Custom output directory
./scripts/prepare_prjxray_db_portable.sh --gen-chipdb xc7a35tcsg324-1 --chipdb-out /path/to/out
```

**Features:**
- Auto-detects nextpnr-xilinx installation
- Displays installed nextpnr version
- Warns that chipdb is locked to detected nextpnr version
- Shows generated file sizes
- Supports multiple device generation

---

## 12) Important notes
- **Chipdb is locked to the nextpnr-xilinx version on your machine.** If you switch nextpnr versions, regenerate chipdb.
- The script auto-detects your installed nextpnr and generates compatible chipdb.
- Artix-7/Zynq-7 use nextpnr-xilinx + prjxray-db.
- iCE40 uses nextpnr-ice40 + icestorm.

---

## 13) Supported Target Boards

### Lattice iCE40
- **UPDuino v2**: UP5K (sg48 package)
- **MDP U3**: iCE40 (uwg30 package)

### Xilinx Artix-7
- **Numato Mimas A7**: xc7a50tfgg484-1 (Artix-7 50T)

### Xilinx Zynq-7
- **PYNQ-Z2**: xc7z020clg400-1 (Zynq-7020 SoC)

---

## 14) Makefile Key Targets

```bash
# Help and info
make help        # Show all available targets
make info        # Show detected tool/DB paths

# Build targets
make build       # Family inferred from BOARD_FILE (.pcf → ice40, .xdc → artix7/zynq7)

# Simulation
make sim         # Run Verilator simulation
make sim_wave    # Run simulation and open GTKWave
make sim_clean   # Clean simulation artifacts

# Reports
make reports     # Generate timing + utilization reports
make timing_report  # Timing analysis only (auto for iCE40)
make util_report    # Resource utilization only

# Programming
make prog        # SRAM program (iceprog -S for iCE40, openFPGALoader for XC7)
make prog_flash  # Flash program (iCE40 only)

# Cleanup
make clean       # Clean build outputs
```

### Key Variables
- `PROJ_NAME` — Design directory name (default: led_blink)
- `BOARD_FILE` — Constraint file (.pcf for iCE40, .xdc for Artix-7/Zynq-7)
- `DEVICE` — Xilinx device (e.g., xc7a50tfgg484-1, xc7z020clg400-1)
- `MODE` — release | debug (defaults to release)

---

## 15) Simulation Flow (Verilator)

Project Deccan includes comprehensive simulation support using Verilator for fast, cycle-accurate functional verification.

### Simulation Features
- **Verilator-based**: Fast C++ simulation
- **Automatic testbench compilation**: Seamless Makefile integration
- **VCD waveform generation**: For signal analysis
- **GTKWave integration**: Automatic waveform viewer launch

### Simulation Process
1. Write `*_tb.v` testbench in your design directory
2. Create C++ wrapper: `{project_name}_sim.cpp` (handles clock, reset, VCD)
3. Run: `make sim PROJ_NAME=<design>`
4. View: `make sim_wave PROJ_NAME=<design>`

### Simulation Output
- `sim/{project_name}_sim` — Compiled executable
- `sim/{project_name}.vcd` — VCD waveform file
- `sim/obj_dir/` — Verilator artifacts

### Installation
```bash
sudo apt-get install verilator gtkwave
```

---

## 16) Timing and Resource Reports

### Timing Reports (iCE40)
- Generated automatically during build using `icetime`
- Provides gate-level timing breakdown of critical paths
- Shows logic delays, interconnect delays, setup times
- Identifies exact logic cells and nets in critical path
- Location: `build/{project}_timing_report.txt`

### Utilization Reports
- Generated using `yosys` statistics during synthesis
- Shows LUT, flip-flop, memory, I/O usage
- Location: `build/{project}_utilization_report.txt`
- Debug mode may show different utilization

### Generate Reports
```bash
make reports PROJ_NAME=<design>    # Both timing + utilization
make timing_report PROJ_NAME=<design>  # Timing only
make util_report PROJ_NAME=<design>    # Utilization only
```

---

## 17) Portability Checklist (New Machine)

Run these commands on each new machine to verify toolchain compatibility:

```bash
# 1. Check nextpnr version
nextpnr-xilinx --version
# Expected: 0.8.2-57-g724db28b

# 2. Verify binary type
file $(which nextpnr-xilinx)
# Expected: x86-64 PIE executable

# 3. Check library dependencies
ldd $(which nextpnr-xilinx)
# Verify: Boost 1.83.0, libstdc++ resolved

# 4. Check compiler version
strings $(which nextpnr-xilinx) | grep -E "GCC:|GLIBCXX" | head

# 5. Check build info
readelf -p .comment $(which nextpnr-xilinx)
# Expected: GCC 13.3.0

# 6. Verify chipdb compatibility (after regeneration)
nextpnr-xilinx --chipdb nextpnr-xilinx/xilinx/xc7a50tfgg484-1.bin --json /dev/null

# 7. Binary hash (may differ across builds)
sha256sum $(which nextpnr-xilinx)
```

---

## 18) Troubleshooting (one-liners)
```bash
# Verify nextpnr-xilinx
nextpnr-xilinx --version

# Verify chipdb works (example)
nextpnr-xilinx --chipdb nextpnr-xilinx/xilinx/xc7a50tfgg484-1.bin --json /dev/null

# Show environment variables
./scripts/setup_env_portable.sh --show-search
./scripts/setup_env_portable.sh --show-version

# Test chipdb generation for any device
./scripts/prepare_prjxray_db_portable.sh --gen-chipdb xc7a35tcsg324-1
```

---

## 19) Design Examples Included

### led_blink
Single LED blinker with testbench - reference design for testing board setup and simulation support

### ping_pong_led
Alternating LEDs with timing control - demonstrates sequential logic

### rgb_blink
RGB LED color cycling (iCE40 specific) - uses iCE40 RGB LED hard IP

---

## 20) Additional Resources

### External Links
- [Project X-Ray (prjxray)](https://github.com/f4pga/prjxray): Xilinx 7-series bitstream documentation
- [nextpnr](https://github.com/YosysHQ/nextpnr): Portable FPGA place and route tool
- [Yosys](https://github.com/YosysHQ/yosys): Open synthesis suite
- [IceStorm](https://github.com/YosysHQ/icestorm): iCE40 bitstream tools

### Support
For questions and support:
- **Email**: ritesh.belgudri@iitdh.ac.in
- **Institution**: FutureG Networks Lab, IIT Dharwad

---

## 21) Notes on FAMILY Auto-Detection

The Makefile automatically detects FPGA family from constraint file extension:
- `.pcf` → ice40 (Lattice iCE40)
- `.xdc` → artix7 or zynq7 (Xilinx 7-series)
  - If filename contains "pynq" → zynq7
  - Otherwise → artix7

### Top Module Naming Convention
- **iCE40**: `top_upduino` or `top` (depends on design)
- **Artix-7**: `top_numato` or `top`
- **Zynq-7**: `top_pynq` or `top`

Ensure your design's top module matches the expected naming for your target board.

---

## 22) Important Reminders

1. **Chipdb Version Lock**: Always regenerate chipdb when switching nextpnr-xilinx versions
2. **Environment Setup**: Run `source scripts/setup_env_portable.sh` in every new shell
3. **Database Preparation**: Run `./scripts/prepare_prjxray_db_portable.sh` once per machine
4. **Portability**: All scripts auto-detect tool locations - no hardcoded paths
5. **Version Detection**: Scripts automatically detect and display installed nextpnr version
6. **Timing Reports**: Only generated automatically for iCE40 builds (icetime tool)
7. **Programming**: iCE40 uses iceprog, Xilinx uses openFPGALoader

---

## References

1. [Project X-Ray (prjxray)](https://github.com/f4pga/prjxray) — Xilinx 7-series bitstream documentation
2. [nextpnr](https://github.com/YosysHQ/nextpnr) — Portable FPGA place and route tool
3. [Yosys](https://github.com/YosysHQ/yosys) — Open synthesis suite  
4. [IceStorm](https://github.com/YosysHQ/icestorm) — iCE40 bitstream tools
5. [Verilator](https://www.veripool.org/verilator/) — Fast cycle-accurate simulator

---

## Contact & Support

For questions, issues, or feedback about Project Deccan:
- **Email**: ritesh.belgudri@iitdh.ac.in
- **Institution**: FutureG Networks Lab, IIT Dharwad
- **Supported by**: MEITY's C2S program and Lattice Semiconductor hardware donations

---

**Last Updated**: January 29, 2026  
**Project Status**: Active Development  
**nextpnr-xilinx Version**: 0.8.2-57-g724db28b  
**Yosys Version**: 0.33+  
**Tested Platform**: Ubuntu 24.04 (including WSL)
