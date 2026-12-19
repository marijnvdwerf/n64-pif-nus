#!/bin/sh
set -eu
cd "$(dirname "$0")"
../.venv/bin/python -sB src/netlist.py
tool=../.tools/icarus-verilog/13.0
exe=$(mktemp)
trap 'rm -f "$exe"' EXIT
for reverse in 0 1; do
 "$tool/bin/iverilog" -g2012 -B "$tool/lib/ivl" -s tbPHCycle -PtbPHCycle.REVERSE=$reverse -o "$exe" switches.sv tb.sv
 "$tool/bin/vvp" -M "$tool/lib/ivl" "$exe"
 "$tool/bin/iverilog" -g2012 -B "$tool/lib/ivl" -s tbNorthCycle -PtbNorthCycle.REVERSE=$reverse -o "$exe" switches.sv tb.sv
 "$tool/bin/vvp" -M "$tool/lib/ivl" "$exe"
 for swap in 0 1; do
  "$tool/bin/iverilog" -g2012 -B "$tool/lib/ivl" -s tbFeedback -PtbFeedback.SWAP=$swap -PtbFeedback.REVERSE=$reverse -o "$exe" switches.sv tb.sv
  "$tool/bin/vvp" -M "$tool/lib/ivl" "$exe"
 done
done
for top in tbExtended tbPHD tbPHC tbPHW tbPH4 tbMask tbSouthFeedback tbMatrixInputs tbProcessorControls tbWestChoices tbWestRepeaters tbFourWay tbMLBuffers tbRamColumnPass tbRamIO tbComparatorStorage tbLatchBanks tbIndex tbMJControl tbIndexBranches tbEF tbPhases tbPad tbWest tbPartial tbPartialAlt tbNorth tbEast tb02 tb34 tbseq; do
 opt=
 if [ "$top" = tbPartialAlt ]; then top=tbPartial; opt=-PtbPartial.SWAP=1; fi
 "$tool/bin/iverilog" -g2012 -B "$tool/lib/ivl" -s "$top" $opt -o "$exe" switches.sv tb.sv hdl/combinational.sv hdl/rotation.sv
 "$tool/bin/vvp" -M "$tool/lib/ivl" "$exe"
done
"$tool/bin/iverilog" -g2012 -B "$tool/lib/ivl" -s tbseq -Ptbseq.JOIN=1 -o "$exe" switches.sv tb.sv hdl/rotation.sv
"$tool/bin/vvp" -M "$tool/lib/ivl" "$exe"
