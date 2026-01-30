#!/usr/bin/env bash
# Portable setup script for prjxray-based XC7 flow (v2.0)
# Works on any machine with standard directory structure.
# Features: Auto-detects paths, validates chipdb, checks nextpnr version
# Usage: source scripts/setup_env_portable.sh
# Optional flags (when executed, not sourced):
#   --show-version   Print detected nextpnr-xilinx version and exit
#   --show-search    Print search paths and exit
# Override locations: export VAR=/path before sourcing

# Argument parsing (only if executed, not sourced)
SHOW_VERSION=0
SHOW_SEARCH=0
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
	while [ $# -gt 0 ]; do
		case "$1" in
			--show-version)
				SHOW_VERSION=1; shift ;;
			--show-search)
				SHOW_SEARCH=1; shift ;;
			-h|--help)
				echo "Usage: $0 [--show-version] [--show-search]"; exit 0 ;;
			*)
				echo "ERROR: Unknown argument: $1" >&2; exit 1 ;;
			esac
		done
fi

# Prevent exit on error in sourced mode
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
	set -e
fi

# Get script directory dynamically (works on any machine)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" >/dev/null 2>&1 && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." >/dev/null 2>&1 && pwd)"
WORKSPACE_BASE="$(cd "$ROOT_DIR/../.." >/dev/null 2>&1 && pwd)"

# ===== Auto-detect PRJXRAY_ROOT =====
if [ -z "$PRJXRAY_ROOT" ]; then
	for cand in \
		"$WORKSPACE_BASE/prjxray" \
		"$ROOT_DIR/../../prjxray" \
		"$ROOT_DIR/../../../prjxray" \
		"$HOME/Documents/prjxray" \
		"$HOME/prjxray" \
		"/opt/prjxray"; do
		if [ -d "$cand" ] && [ -f "$cand/utils/fasm2frames.py" ]; then
			PRJXRAY_ROOT="$cand"
			break
		fi
	done
fi

if [ "$SHOW_SEARCH" -eq 1 ]; then
	echo "PRJXRAY_ROOT candidates:" >&2
	echo "  $WORKSPACE_BASE/prjxray" >&2
	echo "  $ROOT_DIR/../../prjxray" >&2
	echo "  $ROOT_DIR/../../../prjxray" >&2
	echo "  $HOME/Documents/prjxray" >&2
	echo "  $HOME/prjxray" >&2
	echo "  /opt/prjxray" >&2
fi

# ===== Auto-detect PRJXRAY_DB =====
if [ -z "$PRJXRAY_DB" ]; then
	for cand in \
		"$WORKSPACE_BASE/prjxray-db" \
		"$ROOT_DIR/../../prjxray-db" \
		"$ROOT_DIR/../../../prjxray-db" \
		"$PRJXRAY_ROOT/../prjxray-db" \
		"$HOME/Documents/prjxray-db" \
		"$HOME/prjxray-db" \
		"/opt/prjxray-db"; do
		if [ -d "$cand" ] && ([ -d "$cand/artix7" ] || [ -d "$cand/zynq7" ]); then
			PRJXRAY_DB="$cand"
			break
		fi
	done
fi

if [ "$SHOW_SEARCH" -eq 1 ]; then
	echo "PRJXRAY_DB candidates:" >&2
	echo "  $WORKSPACE_BASE/prjxray-db" >&2
	echo "  $ROOT_DIR/../../prjxray-db" >&2
	echo "  $ROOT_DIR/../../../prjxray-db" >&2
	echo "  $PRJXRAY_ROOT/../prjxray-db" >&2
	echo "  $HOME/Documents/prjxray-db" >&2
	echo "  $HOME/prjxray-db" >&2
	echo "  /opt/prjxray-db" >&2
fi

# ===== Auto-detect PRJXRAY_VENV =====
if [ -z "$PRJXRAY_VENV" ]; then
	for cand in \
		"$PRJXRAY_ROOT/.venv_prjxray" \
		"$PRJXRAY_ROOT/venv" \
		"$PRJXRAY_ROOT/.venv" \
		"$ROOT_DIR/.venv_prjxray" \
		"$HOME/.venv_prjxray"; do
		if [ -d "$cand" ] && [ -x "$cand/bin/python3" ]; then
			PRJXRAY_VENV="$cand"
			break
		fi
	done
fi

# ===== Auto-detect PRJXRAY_PYTHON =====
if [ -z "$PRJXRAY_PYTHON" ]; then
	if [ -n "$PRJXRAY_VENV" ] && [ -x "$PRJXRAY_VENV/bin/python3" ]; then
		PRJXRAY_PYTHON="$PRJXRAY_VENV/bin/python3"
	elif [ -n "$PRJXRAY_VENV" ] && [ -x "$PRJXRAY_VENV/bin/python" ]; then
		PRJXRAY_PYTHON="$PRJXRAY_VENV/bin/python"
	elif command -v python3 >/dev/null 2>&1; then
		PRJXRAY_PYTHON=$(command -v python3)
	else
		PRJXRAY_PYTHON="python"
	fi
fi

# ===== Auto-detect PRJXRAY_TOOLS =====
if [ -z "$PRJXRAY_TOOLS" ]; then
	for cand in \
		"$PRJXRAY_ROOT/build/tools" \
		"$PRJXRAY_ROOT/tools" \
		"/usr/local/bin" \
		"/usr/bin"; do
		if [ -x "$cand/xc7frames2bit" ]; then
			PRJXRAY_TOOLS="$cand"
			break
		fi
	done
fi

# ===== Auto-detect NEXTPNR =====
if [ -z "$NEXTPNR" ]; then
	# Try common build locations first
	for cand in \
		"$WORKSPACE_BASE/nextpnr-xilinx/build/nextpnr-xilinx" \
		"$ROOT_DIR/../../nextpnr-xilinx/build/nextpnr-xilinx" \
		"$ROOT_DIR/../../../nextpnr-xilinx/build/nextpnr-xilinx" \
		"$HOME/Documents/nextpnr-xilinx/build/nextpnr-xilinx" \
		"$HOME/nextpnr-xilinx/build/nextpnr-xilinx" \
		"/usr/local/bin/nextpnr-xilinx"; do
		if [ -x "$cand" ]; then
			NEXTPNR="$cand"
			break
		fi
	done
	# Fall back to PATH
	if [ -z "$NEXTPNR" ] && command -v nextpnr-xilinx >/dev/null 2>&1; then
		NEXTPNR=$(command -v nextpnr-xilinx)
	fi
fi

if [ "$SHOW_SEARCH" -eq 1 ]; then
	echo "NEXTPNR candidates:" >&2
	echo "  $WORKSPACE_BASE/nextpnr-xilinx/build/nextpnr-xilinx" >&2
	echo "  $ROOT_DIR/../../nextpnr-xilinx/build/nextpnr-xilinx" >&2
	echo "  $ROOT_DIR/../../../nextpnr-xilinx/build/nextpnr-xilinx" >&2
	echo "  $HOME/Documents/nextpnr-xilinx/build/nextpnr-xilinx" >&2
	echo "  $HOME/nextpnr-xilinx/build/nextpnr-xilinx" >&2
	echo "  /usr/local/bin/nextpnr-xilinx" >&2
	if command -v nextpnr-xilinx >/dev/null 2>&1; then
		echo "  $(command -v nextpnr-xilinx)" >&2
	fi
fi

# ===== Auto-detect CHIPDB_PREBUILT =====
if [ -z "$CHIPDB_PREBUILT" ]; then
	for cand in \
		"$ROOT_DIR/../chipdb_prebuilt" \
		"$WORKSPACE_BASE/project_deccan/chipdb_prebuilt" \
		"$HOME/Documents/project_deccan/chipdb_prebuilt" \
		"$HOME/chipdb_prebuilt"; do
		if [ -d "$cand" ] && ([ -f "$cand/xc7a50t.bin" ] || [ -f "$cand/xc7z020clg400-1.bin" ]); then
			CHIPDB_PREBUILT="$cand"
			break
		fi
	done
fi

# ===== Auto-detect DEVICE_FILES location =====
if [ -z "$DEVICE_FILES" ]; then
	for cand in \
		"$ROOT_DIR/../device_files" \
		"$WORKSPACE_BASE/project_deccan/device_files" \
		"$HOME/Documents/project_deccan/device_files" \
		"$HOME/device_files"; do
		if [ -d "$cand" ] && [ -f "$cand/xc7a50tfgg484-1/part.yaml" ]; then
			DEVICE_FILES="$cand"
			break
		fi
	done
fi

# ===== Get NEXTPNR version =====
if [ -n "$NEXTPNR" ] && [ -x "$NEXTPNR" ]; then
	NEXTPNR_VERSION=$($NEXTPNR --version 2>&1 | head -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+-[0-9]+-g[a-f0-9]+|[0-9]+\.[0-9]+\.[0-9]+' || echo "unknown")
else
	NEXTPNR_VERSION="not found"
fi

if [ "$SHOW_VERSION" -eq 1 ]; then
	echo "NEXTPNR: ${NEXTPNR:-<not found>}" >&2
	echo "NEXTPNR_VERSION: ${NEXTPNR_VERSION}" >&2
	exit 0
fi

if [ "$SHOW_SEARCH" -eq 1 ]; then
	exit 0
fi

# ===== Export all variables =====
export PRJXRAY_ROOT
export PRJXRAY_DB
export PRJXRAY_VENV
export PRJXRAY_PYTHON
export PRJXRAY_TOOLS
export NEXTPNR
export CHIPDB_PREBUILT
export DEVICE_FILES
export NEXTPNR_VERSION

# ===== Update PATH and PYTHONPATH =====
if [ -n "$PRJXRAY_TOOLS" ]; then
	export PATH="$PRJXRAY_TOOLS:$PATH"
fi

if [ -n "$NEXTPNR" ]; then
	NEXTPNR_DIR="$(dirname "$NEXTPNR")"
	export PATH="$NEXTPNR_DIR:$PATH"
fi

if [ -n "$PRJXRAY_ROOT" ]; then
	export PYTHONPATH="$PRJXRAY_ROOT:$PRJXRAY_ROOT/third_party/fasm:${PYTHONPATH:-}"
fi

# ===== Print summary =====
echo "============================================" 1>&2
echo "Environment Setup Summary (v2.0)" 1>&2
echo "============================================" 1>&2
echo "Core Tools:" 1>&2
echo "  PRJXRAY_ROOT   = ${PRJXRAY_ROOT:-<not found>}" 1>&2
echo "  PRJXRAY_DB     = ${PRJXRAY_DB:-<not found>}" 1>&2
echo "  PRJXRAY_VENV   = ${PRJXRAY_VENV:-<not found>}" 1>&2
echo "  PRJXRAY_PYTHON = ${PRJXRAY_PYTHON:-<not found>}" 1>&2
echo "  PRJXRAY_TOOLS  = ${PRJXRAY_TOOLS:-<not found>}" 1>&2
echo ""  1>&2
echo "Place & Route:" 1>&2
echo "  NEXTPNR        = ${NEXTPNR:-<not found>}" 1>&2
echo "  NEXTPNR_VERSION= ${NEXTPNR_VERSION}" 1>&2
echo ""  1>&2
echo "Chipdb & Device Files:" 1>&2
echo "  CHIPDB_PREBUILT= ${CHIPDB_PREBUILT:-<not found>}" 1>&2
echo "  DEVICE_FILES   = ${DEVICE_FILES:-<not found>}" 1>&2
echo "============================================" 1>&2

# ===== Warnings =====
if [ -z "$PRJXRAY_ROOT" ] || [ ! -d "$PRJXRAY_ROOT" ]; then
	echo "WARNING: PRJXRAY_ROOT not found. Set manually:" 1>&2
	echo "  export PRJXRAY_ROOT=/path/to/prjxray" 1>&2
fi

if [ -z "$PRJXRAY_DB" ] || [ ! -d "$PRJXRAY_DB" ]; then
	echo "WARNING: PRJXRAY_DB not found. Set manually:" 1>&2
	echo "  export PRJXRAY_DB=/path/to/prjxray-db" 1>&2
fi

if [ -z "$NEXTPNR" ] || [ ! -x "$NEXTPNR" ]; then
	echo "WARNING: nextpnr-xilinx not found. Set manually:" 1>&2
	echo "  export NEXTPNR=/path/to/nextpnr-xilinx" 1>&2
else
	echo "✓ nextpnr-xilinx found: $NEXTPNR_VERSION" 1>&2
fi

if [ -z "$CHIPDB_PREBUILT" ]; then
	echo "INFO: Pre-built chipdb not found. See CHIPDB_VERSIONING_GUIDE.md for regeneration." 1>&2
else
	echo "✓ Pre-built chipdb available at: $CHIPDB_PREBUILT" 1>&2
fi

if [ -z "$DEVICE_FILES" ]; then
	echo "INFO: Corrected device files not found (optional for advanced users)." 1>&2
else
	echo "✓ Corrected device files available at: $DEVICE_FILES" 1>&2
fi

echo "" 1>&2
echo "Environment configured successfully!" 1>&2

return 0 2>/dev/null || true
