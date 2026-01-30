#!/usr/bin/env bash
# Portable prepare_prjxray_db.sh (v2.0) - works on any machine
# Automatically finds and prepares prjxray database structure
# New: Deploys pre-built chipdb and corrected device files
# Usage:
#   scripts/prepare_prjxray_db_portable.sh [PRJXRAY_DB_PATH]
#   scripts/prepare_prjxray_db_portable.sh --gen-chipdb <device> [--gen-chipdb <device> ...]
#   scripts/prepare_prjxray_db_portable.sh --gen-chipdb <device> --chipdb-out <dir>

set -eu

# Argument parsing
PRJXRAY_DB_ARG=""
CHIPDB_OUT_DIR=""
GEN_CHIPDB_DEVICES=()

while [ $# -gt 0 ]; do
	case "$1" in
		--gen-chipdb)
			shift
			[ $# -gt 0 ] || { echo "ERROR: --gen-chipdb requires a device name" >&2; exit 1; }
			GEN_CHIPDB_DEVICES+=("$1")
			shift
			;;
		--chipdb-out)
			shift
			[ $# -gt 0 ] || { echo "ERROR: --chipdb-out requires a directory" >&2; exit 1; }
			CHIPDB_OUT_DIR="$1"
			shift
			;;
		-h|--help)
			echo "Usage: $0 [PRJXRAY_DB_PATH] [--gen-chipdb <device> ...] [--chipdb-out <dir>]";
			exit 0
			;;
		*)
			# Backward-compatible: first positional argument is PRJXRAY_DB
			if [ -z "$PRJXRAY_DB_ARG" ]; then
				PRJXRAY_DB_ARG="$1"
				shift
			else
				echo "ERROR: Unknown argument: $1" >&2
				exit 1
			fi
			;;
	esac
done

# Get script directory dynamically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE_BASE="$(cd "$ROOT_DIR/../.." 2>/dev/null && pwd || echo "$ROOT_DIR/..")"
PROJECT_DECCAN="$(cd "$ROOT_DIR/.." 2>/dev/null && pwd || echo "$WORKSPACE_BASE/project_deccan")"

# Auto-detect CHIPDB_PREBUILT
CHIPDB_PREBUILT=""
for cand in \
	"$PROJECT_DECCAN/chipdb_prebuilt" \
	"$WORKSPACE_BASE/project_deccan/chipdb_prebuilt" \
	"$HOME/Documents/project_deccan/chipdb_prebuilt"; do
	if [ -d "$cand" ] && ([ -f "$cand/xc7a50t.bin" ] || [ -f "$cand/xc7z020clg400-1.bin" ]); then
		CHIPDB_PREBUILT="$cand"
		break
	fi
done

# Auto-detect DEVICE_FILES
DEVICE_FILES=""
for cand in \
	"$PROJECT_DECCAN/device_files" \
	"$WORKSPACE_BASE/project_deccan/device_files" \
	"$HOME/Documents/project_deccan/device_files"; do
	if [ -d "$cand" ] && [ -f "$cand/xc7a50tfgg484-1/part.yaml" ]; then
		DEVICE_FILES="$cand"
		break
	fi
done

# Auto-detect PRJXRAY_DB if not provided
if [ -z "$PRJXRAY_DB_ARG" ]; then
	for cand in \
		"$WORKSPACE_BASE/prjxray-db" \
		"$ROOT_DIR/../../prjxray-db" \
		"$ROOT_DIR/../../../prjxray-db" \
		"$HOME/Documents/prjxray-db" \
		"$HOME/prjxray-db" \
		"${PRJXRAY_DB:-}"; do
		if [ -d "$cand" ] && ([ -d "$cand/artix7" ] || [ -d "$cand/zynq7" ]); then
			PRJXRAY_DB="$cand"
			break
		fi
	done
else
	PRJXRAY_DB="$PRJXRAY_DB_ARG"
fi

echo "=========================================="
echo "Preparing PRJXRAY DB (v2.0)"
echo "=========================================="
echo "Database path: $PRJXRAY_DB"
echo "Project root: $PROJECT_DECCAN"

if [ -n "$CHIPDB_PREBUILT" ]; then
	echo "Pre-built chipdb: $CHIPDB_PREBUILT"
fi

if [ -n "$DEVICE_FILES" ]; then
	echo "Device files: $DEVICE_FILES"
fi

echo ""

# Auto-detect nextpnr-xilinx root (needed for chipdb generation)
NEXTPNR_XILINX_DIR=""
for cand in \
	"$PROJECT_DECCAN/../nextpnr-xilinx" \
	"$WORKSPACE_BASE/nextpnr-xilinx" \
	"$ROOT_DIR/../../nextpnr-xilinx" \
	"$ROOT_DIR/../../../nextpnr-xilinx" \
	"$HOME/Documents/nextpnr-xilinx" \
	"$HOME/nextpnr-xilinx"; do
	if [ -d "$cand" ] && [ -f "$cand/xilinx/python/bbaexport.py" ]; then
		NEXTPNR_XILINX_DIR="$cand"
		break
	fi
done

if [ -n "${NEXTPNR_XILINX_DIR}" ]; then
	echo "nextpnr-xilinx: $NEXTPNR_XILINX_DIR"
fi

if [ ! -d "$PRJXRAY_DB" ]; then
	echo "ERROR: PRJXRAY_DB directory not found: $PRJXRAY_DB" >&2
	echo "Please provide path as argument:" >&2
	echo "  $0 /path/to/prjxray-db" >&2
	exit 1
fi

# ===== Optional: Generate chipdb for any device =====
if [ ${#GEN_CHIPDB_DEVICES[@]} -gt 0 ]; then
	if [ -z "$NEXTPNR_XILINX_DIR" ]; then
		echo "ERROR: nextpnr-xilinx not found; cannot generate chipdb" >&2
		exit 1
	fi

	BBAEXPORT="$NEXTPNR_XILINX_DIR/xilinx/python/bbaexport.py"
	BBASM="$NEXTPNR_XILINX_DIR/build/bbasm"
	NEXTPNR_BIN="$NEXTPNR_XILINX_DIR/build/nextpnr-xilinx"

	if [ ! -x "$BBASM" ]; then
		echo "ERROR: bbasm not found at $BBASM (build nextpnr-xilinx first)" >&2
		exit 1
	fi

	# Detect nextpnr-xilinx version
	if [ -x "$NEXTPNR_BIN" ]; then
		NEXTPNR_VERSION=$("$NEXTPNR_BIN" --version 2>&1 | head -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+-[0-9]+-g[a-f0-9]+|[0-9]+\.[0-9]+\.[0-9]+' || echo "unknown")
	else
		NEXTPNR_VERSION="unknown"
	fi

	if [ -z "$CHIPDB_OUT_DIR" ]; then
		CHIPDB_OUT_DIR="$NEXTPNR_XILINX_DIR/xilinx"
	fi

	mkdir -p "$CHIPDB_OUT_DIR"

	echo ""
	echo "=========================================="
	echo "Generating chipdb binaries"
	echo "=========================================="
	echo "nextpnr-xilinx: $NEXTPNR_XILINX_DIR"
	echo "nextpnr version: $NEXTPNR_VERSION"
	echo "Output directory: $CHIPDB_OUT_DIR"
	echo "⚠️  Chipdb will be locked to this nextpnr version"
	echo "=========================================="
	echo ""
	
	for dev in "${GEN_CHIPDB_DEVICES[@]}"; do
		bba="/tmp/${dev}.bba"
		outbin="$CHIPDB_OUT_DIR/${dev}.bin"
		echo "- Device: $dev"
		echo "  BBA: $bba"
		echo "  BIN: $outbin"
		XRAY_DIR="$PRJXRAY_DB" python3 "$BBAEXPORT" --device "$dev" --bba "$bba"
		"$BBASM" -l "$bba" "$outbin"
		echo "  ✓ Done ($(du -h "$outbin" | cut -f1))"
		echo ""
	done

	echo "=========================================="
	echo "Chipdb generation complete for nextpnr $NEXTPNR_VERSION"
	echo "=========================================="
	echo ""
	echo "Generated chipdb files:"
	for dev in "${GEN_CHIPDB_DEVICES[@]}"; do
		outbin="$CHIPDB_OUT_DIR/${dev}.bin"
		if [ -f "$outbin" ]; then
			echo "  ✓ $dev.bin ($(du -h "$outbin" | cut -f1)) at $outbin"
		fi
	done
	echo ""
fi

# Create mapping directory if needed
mkdir -p "$PRJXRAY_DB/mapping"

# Copy family mapping files to DB root
for fam in zynq7 artix7; do
	if [ -d "$PRJXRAY_DB/$fam/mapping" ]; then
		for f in devices.yaml parts.yaml; do
			src="$PRJXRAY_DB/$fam/mapping/$f"
			dst="$PRJXRAY_DB/mapping/$f"
			if [ -f "$src" ] && [ ! -f "$dst" ]; then
				echo "Copying $src -> $dst"
				cp "$src" "$dst"
			fi
		done
	fi
done

echo "=========================================="
echo "PRJXRAY DB preparation complete!"
echo "=========================================="
echo "Database location: $PRJXRAY_DB"
echo ""
echo "Documentation: See README.md for design flow"
echo "=========================================="
