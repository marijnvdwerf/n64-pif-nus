# PIF-NUS

**Current focus — Phase 3 ambiguity reduction across the full PIF-NUS die.** Phase 2 established the chip-wide [block diagram](reconstruction/block-diagram.md) and column ledgers. Now systematically resolve open routes, port landings, and "unreadable-active" windows by inspecting zoomed 50× metal, 20× metal, and 20× etched crops in `/tmp/pif-work/` and tracing wires end-to-end. Only treat a junction as `visually-blocked` where a physical obstruction (bond wire, heavy stain, or stitching seam—mainly in the lower-left quadrant) genuinely hides the feature; pair any genuinely obscured link with its `provisional/inferred` functional hypothesis. Report progress by ambiguities resolved and confirmed functional/firmware links—not self-referential switch-test PASS counts.

Start with the [block diagram](reconstruction/block-diagram.md) (once created), the [SM5 firmware](references/pif-sm5-rom/pif.sm5.asm), and the [pinout](references/pif/pif-nus.html). Use [reconstruction/README.md](reconstruction/README.md) (large historical log) only via targeted lookups alongside [ports](reconstruction/ports.csv) and [connections](reconstruction/connections.csv). Coordinates use the original 50× photograph, origin at top left.

| Folder | Contents |
| --- | --- |
| [inputs](inputs/annotations.json) | Scan metadata, crop locations, cell templates and pin measurements shared across the die |
| [reconstruction](reconstruction/README.md) | [Devices](reconstruction/devices.csv), [nets](reconstruction/nets.json), [audit](reconstruction/audit.csv), supporting evidence, analysis scripts and HDL |
| [rom](rom/extract_pif.py) | Original 100× ROM photograph, extractor, [boot ROM](rom/pif.boot.bin) and [SM5 ROM](rom/pif.sm5.ntsc.rom) |
| [views](views/cell_map.py) | [Full-die coverage](views/PIF-coverage.png), [scan obstructions](views/PIF-obstructions.svg), [cell overlay](views/PIF-cells.svg), [cell table](views/cell-map.csv) and [ROM coverage](views/PIF-ROM-map.png) |
| references | Downloaded PIF and Sharp comparison material |

Run from the project root. Use the existing Python environment and Icarus Verilog installation. The image scripts use installed tools including djpeg, jpegtran and ImageMagick. All scan and reference paths are project-relative.

The [CIC and PIF comparison](references/pif/cic-pif-comparison.png) marks a proposed SM5 region. Treat its boundaries as approximate until registered against the native scans.

The [50× metal](inputs/scans/nintendo_pif-nus_mcmaster_mz_ns50xu_2.jpg), [20× metal](inputs/scans/nintendo_pif-nus_mcmaster_mz_mit20x.jpg) and [20× etched](inputs/scans/nintendo_pif-nus_mcmaster_2013-07-06_etched_04_00_mit20x.jpg) scans live in `inputs/scans/`. The audit checks their SHA-256 hashes against the [scan metadata](inputs/annotations.json).

- `sh reconstruction/run.sh` rebuilds the regional analysis, runs the circuit and ledger checks and refreshes the [full-die map](views/PIF-coverage.png) after the checks pass.
- `.venv/bin/python -sB reconstruction/src/audit_cells.py` checks the [cell reference](views/pif_cells.html), [catalog](reconstruction/cell-catalog.csv) and [placements](reconstruction/cell-instances.csv) against all three scans. Add `--strips` for flagged comparisons in `/tmp/pif-work/` or `--write` to regenerate the reference after [review](reconstruction/cell-reference.md).
- `.venv/bin/python -sB reconstruction/src/audit.py` checks the saved results without reprocessing the scans.
- `.venv/bin/python -sB reconstruction/src/obstructions.py` builds the [standalone SVG](views/PIF-obstructions.svg). Open it directly in Chrome and select a numbered site to compare locally registered 50× metal, 20× metal and 20× etched crops. Sites 01–04 cover the serial interface. Click a photograph to enlarge it, and press M to hide the marks. Solid marks show connected spans on all three layers, including inferred crossings. Dashes are reserved for unresolved alternatives. Site 18 covers only the pad rim. The etched scan can reveal lower structures even where the original metal path is lost.
- `.venv/bin/python -B views/coverage.py` redraws [PIF-coverage.png](views/PIF-coverage.png) after finishing a column or subsystem's netlist tables (skip during high-level block-diagram passes).
- `sh reconstruction/survey.sh` repeats the die-wide search using djpeg.
- `.venv/bin/python -sB rom/extract_pif.py` decodes both ROMs and verifies their hashes.

Shared analysis code lives in `reconstruction/src/`. Supporting measurements live in `reconstruction/evidence/` and reference circuits in `reconstruction/hdl/`. The source of each located port is relative to the project root.
