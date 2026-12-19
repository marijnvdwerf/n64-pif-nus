#!/bin/sh
set -eu
cd "$(dirname "$0")"
../.venv/bin/python -sB src/join12.py
tool=../.tools/icarus-verilog/13.0
exe=$(mktemp)
trap 'rm -f "$exe"' EXIT
"$tool/bin/iverilog" -g2012 -B "$tool/lib/ivl" -s tb12 -o "$exe" switches.sv pair12.sv pair12_tb.sv hdl/west_split.sv hdl/combinational.sv
"$tool/bin/vvp" -M "$tool/lib/ivl" "$exe"
"$tool/bin/iverilog" -g2012 -B "$tool/lib/ivl" -s tbPWQReturn -o "$exe" switches.sv pair12_tb.sv
"$tool/bin/vvp" -M "$tool/lib/ivl" "$exe"
