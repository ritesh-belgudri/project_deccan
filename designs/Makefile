# ==========================
# Unified Makefile: iCE40 + Artix7 + Zynq7 (openXC7)
# ==========================

# ====== Configurations ======

# Project defaults (override with command line: make build PROJ_NAME=myproject)
PROJ_NAME ?= led_blink
BOARD_FILE ?= boards/lattice/upduino2_v2/upduino_v2.pcf

# If BOARD_FILE is provided, auto-detect FAMILY from file extension and path
ifneq ($(BOARD_FILE),)
	ifeq ($(suffix $(BOARD_FILE)),.pcf)
		FAMILY := ice40
	else ifeq ($(suffix $(BOARD_FILE)),.xdc)
		# Check filename for pynq/zynq keywords (case-insensitive)
		ifeq ($(findstring pynq,$(shell echo $(BOARD_FILE) | tr A-Z a-z)),pynq)
			FAMILY := zynq7
		else ifeq ($(findstring zynq,$(shell echo $(BOARD_FILE) | tr A-Z a-z)),zynq)
			FAMILY := zynq7
		else
			FAMILY := artix7
		endif
	endif
endif

# Default to ice40 if no BOARD_FILE or FAMILY specified
FAMILY ?= ice40

# Set defaults based on detected/specified FAMILY
ifeq ($(FAMILY),ice40)
	BOARD_FILE ?= boards/lattice/upduino2_v2/upduino_v2.pcf
	DEVICE     ?= up5k
	PACKAGE    ?= sg48
	TOP_MODULE ?= top_upduino
else ifeq ($(FAMILY),artix7)
	BOARD_FILE ?= boards/Xilinx/artix7_example.xdc
	DEVICE     ?= xc7a50tfgg484-1
	TOP_MODULE ?= top_numato
else ifeq ($(FAMILY),zynq7)
	BOARD_FILE ?= $(shell find boards/Xilinx -type f -iname 'pynq*.xdc' -print -quit)
	ifeq ($(BOARD_FILE),)
		BOARD_FILE := $(shell find boards/Xilinx -type f -iname '*.xdc' -print -quit)
	endif
	DEVICE     ?= xc7z020clg400-1
	TOP_MODULE ?= top_pynq
endif

$(info [INFO] FAMILY=$(FAMILY), BOARD=$(BOARD_FILE), DEVICE=$(DEVICE))

proj_name = $(PROJ_NAME)
src_dir   = $(proj_name)
pcf_file  = $(BOARD_FILE)

build_dir = build
sim_dir   = sim


# Output file depends on family
ifeq ($(FAMILY),ice40)
	output_bin = $(build_dir)/$(proj_name).bin
else
	output_bin = $(build_dir)/$(proj_name).bit
endif

# Debug: print NEXTPNR path
print-nextpnr:
	@echo "[DEBUG] NEXTPNR resolved to: $(NEXTPNR)"

timing_rpt = $(build_dir)/$(proj_name)_timing.rpt
util_rpt   = $(build_dir)/$(proj_name)_utilization.rpt
sim_exe    = $(sim_dir)/$(proj_name)_sim
sim_vcd    = $(sim_dir)/$(proj_name).vcd

# iCE40-only helper
clean_pcf  = $(build_dir)/$(notdir $(basename $(BOARD_FILE)))_clean.pcf

# Xilinx (openXC7) helper files
fasm_file   = $(build_dir)/$(proj_name).fasm
frames_file = $(build_dir)/$(proj_name).frames



# --- prjxray / toolchain auto-detection ---
# --- prjxray auto-detection (robust search) ---
# Try several likely locations for the prjxray repo
# Determine Makefile directory and search nearby for a prjxray checkout.
# Use `cd ... && pwd` so the path is fully resolved (no `..` components).
MAKEFILE_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

# Try several places relative to the Makefile location, then common system locations
PRJXRAY_ROOT ?= $(shell for d in \
	$(MAKEFILE_DIR)../prjxray \
	$(MAKEFILE_DIR)../../prjxray \
	$(MAKEFILE_DIR)../../../prjxray \
	$(HOME)/Documents/prjxray \
	$(HOME)/prjxray \
	/opt/prjxray; do \
	if [ -d "$$d" ] && [ -f "$$d/utils/fasm2frames.py" ]; then \
		cd "$$d" && pwd && break; \
	fi; \
done)

ifeq ($(PRJXRAY_ROOT),)
$(error PRJXRAY_ROOT not set and could not be auto-detected. Please set PRJXRAY_ROOT manually.)
endif

# venv location (common name inside the repo)
PRJXRAY_VENV ?= $(PRJXRAY_ROOT)/.venv_prjxray

# Auto-detect PRJXRAY_DB from common locations if not provided
PRJXRAY_DB ?= $(shell for d in \
	$(abspath ../prjxray-db) \
	$(abspath ../../prjxray-db) \
	$(abspath ../../../prjxray-db) \
	$(PRJXRAY_ROOT)/../prjxray-db \
	$(PRJXRAY_ROOT)/prjxray-db \
	$(HOME)/Documents/prjxray-db \
	$(HOME)/prjxray-db \
	/opt/prjxray-db; do \
	if [ -d "$$d" ] && ([ -d "$$d/artix7" ] || [ -d "$$d/zynq7" ]); then \
		echo $$d; break; \
	fi; \
done)
ifeq ($(PRJXRAY_DB),)
$(error PRJXRAY_DB not set and could not be auto-detected. Please set PRJXRAY_DB to the path of your prjxray-db directory.)
endif

# Auto-detect nextpnr-xilinx chipdb directory (for v0.8.2+ with built-in chipdbs)
NEXTPNR_XILINX_DIR ?= $(shell for d in \
	$(MAKEFILE_DIR)../nextpnr-xilinx \
	$(MAKEFILE_DIR)../../nextpnr-xilinx \
	$(MAKEFILE_DIR)../../../nextpnr-xilinx \
	$(HOME)/nextpnr-xilinx \
	$(HOME)/Documents/nextpnr-xilinx \
	/opt/nextpnr-xilinx; do \
	if [ -d "$$d/xilinx" ] && [ -f "$$d/xilinx/xc7a50tfgg484-1.bin" ]; then \
		echo $$d; break; \
	fi; \
done)

# Prefer venv python if available, else fall back to system python3
PRJXRAY_PYTHON ?= $(shell for p in $(PRJXRAY_VENV)/bin/python3 $(PRJXRAY_ROOT)/.venv_prjxray/bin/python3 $(abspath ../prjxray)/.venv_prjxray/bin/python3 $(abspath ../../prjxray)/.venv_prjxray/bin/python3 /usr/bin/python3 $(which python3 2>/dev/null); do if [ -x "$$p" ]; then echo $$p; break; fi; done)
ifeq ($(PRJXRAY_PYTHON),)
$(error PRJXRAY_PYTHON not found. Please create a prjxray venv at $(PRJXRAY_VENV) or install python3.)
endif

# Directory containing the selected Python executable (usually the venv `bin/` dir)
PRJXRAY_PYTHON_BIN := $(dir $(PRJXRAY_PYTHON))

# Auto-detect prjxray tools (xc7frames2bit) by searching common folders
PRJXRAY_TOOLS ?= $(shell for d in $(PRJXRAY_ROOT)/build/tools $(abspath ../prjxray)/build/tools $(abspath ../../prjxray)/build/tools $(PRJXRAY_ROOT)/tools /usr/local/bin /usr/bin; do if [ -x "$$d/xc7frames2bit" ]; then echo $$d; break; fi; done)
ifeq ($(PRJXRAY_TOOLS),)
$(error PRJXRAY_TOOLS not set and could not be auto-detected. Please set PRJXRAY_TOOLS to the path containing xc7frames2bit.)
endif

NEXTPNR ?= $(shell which nextpnr-xilinx 2>/dev/null)
ifeq ($(NEXTPNR),)
	NEXTPNR := $(firstword $(wildcard \
		$(MAKEFILE_DIR)../nextpnr-xilinx/build/nextpnr-xilinx \
		$(MAKEFILE_DIR)../../nextpnr-xilinx/build/nextpnr-xilinx \
		$(MAKEFILE_DIR)../../../nextpnr-xilinx/build/nextpnr-xilinx \
		$(HOME)/nextpnr-xilinx/build/nextpnr-xilinx \
		$(HOME)/Documents/nextpnr-xilinx/build/nextpnr-xilinx \
		/usr/local/bin/nextpnr-xilinx \
		/opt/nextpnr-xilinx/nextpnr-xilinx))
endif
ifeq ($(NEXTPNR),)
$(error NEXTPNR not set and nextpnr-xilinx not found in PATH or common locations. Please set NEXTPNR to the path of your nextpnr-xilinx binary.)
endif

# If PACKAGE wasn't set on the command line or environment, try to infer it
# from the board file (common PCF header contains e.g. "iCE40UP5K-UWG30").
# This makes it unnecessary to pass `PACKAGE=uwg30` for MDP boards.
ifneq ($(filter command line environment,$(origin PACKAGE)),command line environment)
PACKAGE_DETECTED := $(shell awk 'tolower($$0) ~ /(uwg30|sg48)/ {match(tolower($$0),/(uwg30|sg48)/); print substr(tolower($$0),RSTART,RLENGTH); exit}' $(BOARD_FILE) 2>/dev/null)
ifneq ($(PACKAGE_DETECTED),)
PACKAGE := $(PACKAGE_DETECTED)
$(info [INFO] Inferred PACKAGE=$(PACKAGE) from $(BOARD_FILE))
endif
endif

# Extra flags to pass to nextpnr when using PCF files (example: --pcf-allow-unconstrained)

# Default to allowing unconstrained PCF entries for ice40 so users can run
# short commands like `make build` / `make prog` without adding extra args.
ifeq ($(FAMILY),ice40)
NEXTPNR_PCF_FLAGS ?= --pcf-allow-unconstrained
endif

# ====== Colors ======
GREEN  = \033[0;32m
YELLOW = \033[1;33m
RED    = \033[0;31m
NC     = \033[0m

# ====== Mode Flags ======
MODE ?= release

ifeq ($(MODE),debug)
  SYNTH_ARGS = -dsp -noabc
else
  SYNTH_ARGS =
endif

# ====== Phony Targets ======
.PHONY: build clean prog prog_flash program info all help reports \
	timing_report util_report sim sim_wave sim_clean

all: info build prog

# ====== Help / Info ======
help:
	@echo "$(YELLOW)Available targets:$(NC)"
	@echo "  $(GREEN)help$(NC)       - Show this help message"
	@echo "  $(GREEN)info$(NC)       - Display build configuration"
	@echo "  $(GREEN)build$(NC)      - Build (synth, P&R, bitstream)"
	@echo "  $(GREEN)sim$(NC)        - Run Verilator simulation"
	@echo "  $(GREEN)sim_wave$(NC)   - Run simulation and open waveform viewer"
	@echo "  $(GREEN)reports$(NC)    - Generate timing and utilization reports"
	@echo "  $(GREEN)prog$(NC)       - Program bitstream"
	@echo "  $(GREEN)prog_flash$(NC) - Flash bitstream (iCE40 only)"
	@echo "  $(GREEN)clean$(NC)      - Remove build directory"
	@echo "  $(GREEN)sim_clean$(NC)  - Remove simulation directory"
	@echo ""
	@echo "$(YELLOW)Variables:$(NC)"
	@echo "  $(GREEN)PROJ_NAME$(NC)  - Project name (default: led_blink)"
	@echo "  $(GREEN)FAMILY$(NC)     - ice40 | artix7 | zynq7 (default: ice40)"
	@echo "  $(GREEN)BOARD_FILE$(NC) - Constraint file (.pcf/.xdc)"
	@echo "  $(GREEN)MODE$(NC)       - release or debug (default: release)"

info:
	@echo "$(YELLOW)[INFO]$(NC) Project name:   $(proj_name)"
	@echo "$(YELLOW)[INFO]$(NC) Family:         $(FAMILY)"
	@echo "$(YELLOW)[INFO]$(NC) Board file:     $(pcf_file)"
	@echo "$(YELLOW)[INFO]$(NC) Device:         $(DEVICE)"
	@echo "$(YELLOW)[INFO]$(NC) Top module:     $(TOP_MODULE)"
	@echo "$(YELLOW)[INFO]$(NC) Build mode:     $(MODE)"
	@echo "$(YELLOW)[INFO]$(NC) Output file:    $(output_bin)"
	@echo "$(YELLOW)[INFO]$(NC) Timing report:  $(timing_rpt)"
	@echo "$(YELLOW)[INFO]$(NC) Util report:    $(util_rpt)"
	@echo "$(YELLOW)[INFO]$(NC) Simulation exe: $(sim_exe)"
	@echo "$(YELLOW)[INFO]$(NC) Simulation VCD: $(sim_vcd)"

# ====== Build ======
build: $(output_bin)

# ---- Synthesis (Yosys) ----
$(build_dir)/$(proj_name).json: $(src_dir)/$(TOP_MODULE).v $(wildcard $(src_dir)/*.v)
	@mkdir -p $(build_dir)
ifeq ($(FAMILY),ice40)
	@echo "$(GREEN)[BUILD]$(NC) Synthesizing for iCE40..."
	@yosys -p "read_verilog $(src_dir)/$(TOP_MODULE).v $(src_dir)/$(proj_name).v; synth_ice40 -top $(TOP_MODULE) $(SYNTH_ARGS) -json $@"
	@echo "$(GREEN)[REPORT]$(NC) Utilization (iCE40)..."
	@yosys -p "read_verilog $(src_dir)/$(TOP_MODULE).v $(src_dir)/$(proj_name).v; synth_ice40 -top $(TOP_MODULE) $(SYNTH_ARGS); stat -top $(TOP_MODULE)" > $(util_rpt) 2>&1
else
	@echo "$(GREEN)[BUILD]$(NC) Synthesizing for Xilinx $(FAMILY)..."
	@yosys -p "read_verilog $(src_dir)/$(TOP_MODULE).v $(src_dir)/$(proj_name).v; synth_xilinx -family xc7 -top $(TOP_MODULE); write_json $@"
	@echo "$(GREEN)[REPORT]$(NC) Utilization (Xilinx)..."
	@yosys -p "read_verilog $(src_dir)/$(TOP_MODULE).v $(src_dir)/$(proj_name).v; synth_xilinx -family xc7 -top $(TOP_MODULE); stat -top $(TOP_MODULE)" > $(util_rpt) 2>&1
endif

# ---- P&R and Bitstream ----
ifeq ($(FAMILY),ice40)

$(build_dir)/$(proj_name).asc: $(build_dir)/$(proj_name).json
	@echo "$(GREEN)[BUILD]$(NC) P&R for iCE40..."
	@nextpnr-ice40 --$(DEVICE) --package $(PACKAGE) --json $< --pcf $(pcf_file) $(NEXTPNR_PCF_FLAGS) --asc $@
	@echo "$(GREEN)[REPORT]$(NC) Timing (icetime)..."
	@$(MAKE) $(clean_pcf)
	@icetime -d $(DEVICE) -P $(PACKAGE) -p $(clean_pcf) -t -r $(timing_rpt) $@

$(output_bin): $(build_dir)/$(proj_name).asc
	@echo "$(GREEN)[BUILD]$(NC) Packing bitstream (icepack)..."
	@icepack $< $@

$(clean_pcf): $(pcf_file)
	@mkdir -p $(build_dir)
	@sed 's/\#.*//; s/[[:space:]]*$$//; s/set_io -nowarn/set_io/; s/[[:space:]]\+/ /g' $< | grep -v '^[[:space:]]*$$' > $@

else  # Xilinx: artix7 / zynq7 via nextpnr-xilinx + prjxray

$(fasm_file): $(build_dir)/$(proj_name).json
	@echo "$(GREEN)[BUILD]$(NC) nextpnr-xilinx P&R..."
	@CHIPDB=""; \
	if [ -n "$(NEXTPNR_XILINX_DIR)" ] && [ -f "$(NEXTPNR_XILINX_DIR)/xilinx/$(DEVICE).bin" ]; then \
		CHIPDB="$(NEXTPNR_XILINX_DIR)/xilinx/$(DEVICE).bin"; \
	elif [ -f "$(PRJXRAY_DB)/$(FAMILY)/$(DEVICE)/chipdb.bin" ]; then \
		CHIPDB="$(PRJXRAY_DB)/$(FAMILY)/$(DEVICE)/chipdb.bin"; \
	else \
		echo "$(RED)[ERROR]$(NC) chipdb.bin not found for device $(DEVICE)"; exit 1; \
	fi; \
	$(NEXTPNR) --chipdb "$$CHIPDB" \
		--xdc $(pcf_file) --json $< --fasm $@

$(frames_file): $(fasm_file)
	@echo "$(GREEN)[BUILD]$(NC) FASM -> frames..."
	@mkdir -p $(build_dir)
	@REPROOT=""; \
	for r in "$(PRJXRAY_ROOT)" "$(abspath ../prjxray)" "$(abspath ../../prjxray)"; do \
		if [ -f "$$r/utils/fasm2frames.py" ]; then REPROOT="$$r"; break; fi; \
	done; \
	if [ -z "$$REPROOT" ]; then \
		echo "$(RED)[ERROR]$(NC) fasm2frames.py not found"; exit 1; \
	fi; \
	PYTHONPATH="$$REPROOT:$$REPROOT/third_party/fasm" \
		$(PRJXRAY_PYTHON) "$$REPROOT/utils/fasm2frames.py" \
		--db-root "$(PRJXRAY_DB)/$(FAMILY)" --part "$(DEVICE)" $< $@ || \
		(echo "$(RED)[ERROR]$(NC) fasm2frames failed"; exit 1)

$(output_bin): $(frames_file)
	@echo "$(GREEN)[BUILD]$(NC) frames -> bit..."
	@TMPBIN=$$(mktemp $(build_dir)/$(proj_name).bit.XXXXXX); \
	$(PRJXRAY_TOOLS)/xc7frames2bit --part_name $(DEVICE) --part_file $(PRJXRAY_DB)/$(FAMILY)/$(DEVICE)/part.yaml --frm_file $< --output_file "$$TMPBIN"; \
	RET=$$?; \
	if [ $$RET -ne 0 ]; then rm -f "$$TMPBIN"; echo "$(RED)[ERROR]$(NC) xc7frames2bit failed"; exit $$RET; fi; \
	mv "$$TMPBIN" $@

.PHONY: check_prjxray_tools
check_prjxray_tools:
	@echo "$(YELLOW)[CHECK]$(NC) Verifying prjxray tools..."
	@command -v timeout >/dev/null 2>&1 || echo "$(YELLOW)[WARN]$(NC) timeout not found"
	@if [ -x "$(PRJXRAY_VENV)/bin/fasm2frames" ]; then \
		timeout 10 bash -c 'PYTHONPATH="$(PRJXRAY_ROOT)" "$(PRJXRAY_VENV)/bin/fasm2frames" --help >/dev/null 2>&1' || (echo "$(RED)[ERROR]$(NC) fasm2frames failed"; exit 1); \
	else \
		echo "$(YELLOW)[WARN]$(NC) fasm2frames console script not found, skipping"; \
	fi
	@timeout 10 bash -c '"$(PRJXRAY_TOOLS)/xc7frames2bit" --help >/dev/null 2>&1' || (echo "$(RED)[ERROR]$(NC) xc7frames2bit failed"; exit 1)
	@echo "$(GREEN)[OK]$(NC) prjxray tools available."

.PHONY: prepare_prjxray_db setup_env
.DEFAULT_GOAL := all

prepare_prjxray_db:
	@echo "Preparing PRJXRAY DB (may require sudo for some operations)..."
	@./scripts/prepare_prjxray_db.sh $(PRJXRAY_DB)

setup_env:
	@echo "To configure your shell, run: source scripts/setup_env.sh"

endif

# ====== Programming ======
prog: $(output_bin)
ifeq ($(FAMILY),ice40)
	@echo "$(GREEN)[FLASH]$(NC) Programming iCE40 (iceprog -S)..."
	@iceprog -S $<
else
	@echo "$(GREEN)[FLASH]$(NC) Programming Xilinx $(FAMILY)..."
	@if [ "$(FAMILY)" = "zynq7" ]; then \
	  openFPGALoader -b pynq_z2 $<; \
	elif [ "$(FAMILY)" = "artix7" ]; then \
	  openFPGALoader -b mimas_a7 $<; \
	else \
	  openFPGALoader $<; \
	fi
endif

prog_flash: $(output_bin)
ifeq ($(FAMILY),ice40)
	@echo "$(GREEN)[FLASH]$(NC) Flashing iCE40..."
	@iceprog $<
else
	@echo "$(YELLOW)[WARN]$(NC) prog_flash is only implemented for iCE40."
endif

# Convenience alias: allow `make program` as an alternative to `make prog`
program: prog
	@echo "$(GREEN)[PROGRAM]$(NC) Programming via alias..."

# ====== Cleaning ======
clean:
	@echo "$(RED)[CLEAN]$(NC) Removing build directory..."
	@rm -rf $(build_dir)

sim_clean:
	@echo "$(RED)[CLEAN]$(NC) Removing simulation directory..."
	@rm -rf $(sim_dir)

# ====== Simulation (Verilator) ======
sim: $(sim_exe)
	@echo "$(GREEN)[SIM]$(NC) Running simulation..."
	@cd $(sim_dir) && ./$(notdir $(sim_exe))

sim_wave: $(sim_vcd)
	@echo "$(GREEN)[SIM]$(NC) Opening GTKWave..."
	@if command -v gtkwave >/dev/null 2>&1; then \
	  gtkwave $(sim_vcd) & \
	else \
	  echo "$(YELLOW)[WARNING]$(NC) GTKWave not found. VCD: $(sim_vcd)"; \
	fi

$(sim_exe): $(src_dir)/$(proj_name).v $(src_dir)/$(proj_name)_sim.cpp
	@mkdir -p $(sim_dir)
	@echo "$(GREEN)[SIM]$(NC) Compiling with Verilator..."
	@if [ -f "$(src_dir)/top_sim.v" ]; then \
	  verilator --cc --exe --build -Wno-UNUSED -Wno-UNDRIVEN -Wno-TIMESCALEMOD -Wno-STMTDLY \
	    --no-timing --trace \
	    --top-module top_sim \
	    -o $(notdir $(sim_exe)) \
	    $(abspath $(src_dir)/top_sim.v) $(abspath $(src_dir)/$(proj_name).v) $(abspath $(src_dir)/$(proj_name)_sim.cpp) \
	    --Mdir $(sim_dir)/obj_dir; \
	else \
	  verilator --cc --exe --build -Wno-UNUSED -Wno-UNDRIVEN -Wno-TIMESCALEMOD -Wno-STMTDLY \
	    --no-timing --trace \
	    --top-module $(proj_name) \
	    -o $(notdir $(sim_exe)) \
	    $(abspath $(src_dir)/$(proj_name).v) $(abspath $(src_dir)/$(proj_name)_sim.cpp) \
	    --Mdir $(sim_dir)/obj_dir; \
	fi
	@cp $(sim_dir)/obj_dir/$(notdir $(sim_exe)) $(sim_exe)

$(sim_vcd): $(sim_exe)
	@echo "$(GREEN)[SIM]$(NC) Running simulation to make VCD..."
	@cd $(sim_dir) && ./$(notdir $(sim_exe))

# ====== Reports ======
reports: timing_report util_report
	@echo "$(YELLOW)[REPORTS]$(NC) All reports generated."

timing_report: $(timing_rpt)
ifeq ($(FAMILY),ice40)
	@echo "$(YELLOW)[REPORT]$(NC) Timing report: $(timing_rpt)"
	@grep "Total path delay:" $(timing_rpt) 2>/dev/null || echo "  See full report."
else
	@echo "$(YELLOW)[WARN]$(NC) Automated timing report only for iCE40."
endif

util_report: $(util_rpt)
	@echo "$(YELLOW)[REPORT]$(NC) Utilization report: $(util_rpt)"
	@grep -A 20 "Number of cells:" $(util_rpt) | head -20 2>/dev/null || echo "  See full report."
