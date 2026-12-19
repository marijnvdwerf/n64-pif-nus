# PIF-NUS cell identification

The [reference](../views/pif_cells.html) groups 2,140 coverage IDs into 109 physical types. The [catalog](cell-catalog.csv) identifies the canonical placement for each type. [Instances](cell-instances.csv) retain each source ID, local reference, original flip, canonical orientation, displacement and score. All 109 types have models. Of the 2,140 placements, 2,128 have reviewed layouts on clear silicon and 12 have inferred layouts from etched features, visible metal and oriented repeats. The [review ledger](evidence/cell-reviews.csv) records their physical obstructions under `inferred_across_obstruction`. Twenty-five types have only one example. Their self-score supplies no independent evidence of a match.

## Reading the drawings

The [plate generator](src/cell_plates.py) crops the original 50× metal, 20× metal and 20× etched scans at native resolution. It rounds registered coordinates to whole pixels, applies the canonical orientation and enlarges small crops by repeating pixels. The labels sit in a separate margin. The original RGB values are preserved. On 81 complementary layouts the row drawing orders the two banks by position and chooses a source/drain orientation that maximizes adjacent shared terminals. This is a proposed arrangement. It does not establish exact diffusion boundaries, contacts or wire routes.

The [circuit generator](src/cell_schematic.py) numbers the switches from [devices.csv](devices.csv) in the same order as the device rows and reduces series and parallel paths between supply and output nodes. Transmission pairs use the same two terminals and complementary controls. Repeated stage labels represent a shared node. The 109 schematics include two passive contact symbols for RC4PAD and RIB5core. The pad models distinguish folded sense resistors, protection elements and controlled switches. Their analog values are unknown. Pin names refer to the displayed reference. For a remote endpoint a tick marks its associated row where known.

## RSP serial interface

The [SI measurements](evidence/rsp-cells.csv) cover the 28 reviewed instances in the [230-cell region](block-diagram.md#rsp-serial-if). For the six XORs and three receivers, x and y identify the placement. The [fixed cuts](src/audit_cells.py) use the canonical orientation. The XOR checks compare the p elbow with its bypass and the NOR stem with a potential short to the output. On MLFO and MLH4O the narrow center return has slightly negative native contrast against the bright flanks. Both 20× views resolve the waist, and all three gate crossings are positive in all three views.

For the other 19 sites the columns locate the actual [probe](src/rsp.py). The seven boot pairs have separate drain bridges on opposite sides of a split source row. The etched scan retains the return legs but loses the metal bridge contrast on several B drains. The four wide spares have inset source contacts and continuous drain bridges. MLFD has a drain upright at x16358 and a separate outer gate return at x16382. The switch audit checks the conducting paths from each output to both rails, including the internal XOR NOR node.

## Changes to the physical classification

[Cell variants](evidence/cell-variants.csv) records the 104 placement-specific decisions used by the [generator](src/audit_cells.py). Other instances inherit their template family or use the geometry and population rules below. A source flip describes a placement relative to its immediate search reference. The canonical orientation instead maps the native crop to the final template. The original measurements remain available for reproducing the searches.

| Source family | Physical distinctions and corrections |
| --- | --- |
| Inverter | I3, I2 and I1 give `INV_X1`, `INV_X2` and `INV_X2_B`. The slim and wide patterns remain separate. MLB5P has the I3 continuous bar, despite its B5c survey label. S4M5227 also matches I3. PG1I, PG2I and their rotated repeat S4N6234 have paired central rings and stepped shoulders (`INV_PG`). MLHFI, MLHRI and WR0–WR4 belong with the SME contacts (`INV_ME`). These names describe geometry only. |
| Inverter pairs and taps | Separate `BOOT_A/B`, `CLK_A/B`, `EDGE_A/Y`, `OUT_A/Y` and `PAIR_Y` by contact order and end bars. RCKCA matches the PHV3I output. JBWM3 has the reflected receiver layout (`INV_RX`). The poll-column twin-via taps match S4M6990 and S4N8920 (`INV_TAP`). Matrix, E/F and core stripes have distinct end contacts (`INV_MATRIX`, `INV_EF`, `INV_CORE`). |
| NAND and NOR | NAND2 has 69 px, wide, parallel (MLFD) and WU (WVM, WVZ) layouts. NAND3 has standard and wide versions. NOR2 has standard, wide and WZ fork (WZL, WZR) versions. EP3, EQ1, EQ3, ER1, ER3 and WH5 share the short `NOR3_RETURN`. MLNC is the 131 px `NOR4_DUAL`. |
| Compound gates | Separate the AOI21 bar (JB20771_18754, MLBU, RCKA) and receiver (JBPV2G, MXG, NE28278_7395, PU1G, PU4G, PU8G, PV1G, PV6G) from 02G07. Separate OAI21 receiver and short JBPV3Q from 01F3. The displayed equations follow each reference's pin order. |
| Storage | 61 standard registers (707 px, including transverse TMW0), 48 extended registers (880 px), 20 compact registers (632 px) and 13 latches (382 px reference). PHM5R retains the extended pattern across a stitch at (23390, 24750). The [review](evidence/cell-reviews.csv) records the two local translations. The two TMF cells use a separate clock feedback model with inferred phase order. The detector pairs have provisional clocked inverter and keeper models. |
| Readout and RAM | Separate MD read pairs from banks populated on lines 0, 01, 012, 0123, 013, 02 or 03. MD10D is a separate compound body. RAM pass cells have four select positions, with groups 4–7 reflected horizontally relative to groups 0–3. Separate left and right word drivers, sense lanes, returns and edge segments. ROM row and byte bodies remain separate. |
| Pads | Separate receiver A/B/X/Y arms, transmit, predriver, final driver, input and restore pairs. The [pad measurements](evidence/pad-edge.csv) compare seven features on pins 2 and 5 with pin 4. Pin 27 has a separate folded input and clamp bank. Split receivers compare p and n ends separately within one plate. |
| SM5 perimeter | The [north cuts](evidence/north-cuts.csv) distinguish three through-track windows and seven partial overlaps from active sites. The S4M11353 end ring belongs to S4MB11250. [Comparisons](evidence/north-cells.csv) cover the 28 sections of 14 folded storage pairs and six five-input combs. The [rim review](block-diagram.md#rim-route-and-cell-review) accounts for all 114 north placements and the changes in the die total. |

## Audit and review

Run `.venv/bin/python -sB reconstruction/src/audit_cells.py` from the project root. The default compares regenerated files byte for byte. Use `--strips` to write three-layer comparisons in `/tmp/pif-work/` and `--write` to refresh the CSVs, PNGs and HTML after review. The inventory includes 177 registration, 1,386 east, four clock, 139 Joybus, 100 Stage 3, 291 Stage 4 and 43 named repeated-core placements. Open intervals and unnamed survey windows do not have coverage cell IDs.

Each 20× view is registered locally in a wider 50× context. The matcher tests the eight orthogonal transforms, uses rigid translation on the shared interior and allows a three-native-pixel residual on etch. The combined score weights metal 56% and etch 44%. Review triggers include metal below 0.72, etch below 0.55, a competing reflection better by over 0.04 on either layer, a combined margin under 0.02, dimensions outside the greater of 10 px and 6%, a materially stronger alternate drive layout, or a singleton with a proposed model. MLRO7A follows its paired boot stage and RWDL10 follows the adjoining word-driver contact order.

The [review ledger](evidence/cell-reviews.csv) covers 241 flagged placements and four further inspections. Fingerprints bind each decision to its source geometry, reference, three image pairs, orientation and flags. A changed or missing decision stops regeneration. Obstruction notes give the affected coordinates and provisional interpretation. Raw low correlations remain in the data.

## CIC MUX/REG and east-of-RAM strips

All 126 placements have a switch model. The [receiver probes](evidence/cic-cells.csv) cover MXL, MXQ and the five PN receivers. The center return has positive contrast against its flanks in each layer, with the weakest native waist at MXQ. The [body comparisons](evidence/cic-bodies.csv) measure the eight reflected JBDEE3 interiors, three detector pairs and two offset sections in S4E5374. The E/F lanes match the reference at 0.866–0.921 on native metal. The keeper order and sample phases are provisional. See the [signal paths](block-diagram.md#northeast-registers-and-east-of-ram-comparison).

## POLLING GENERATION

All 518 cell origins in x19300–29500 y9000–18500 have verified layouts and modeled internal wiring. The [three-layer measurements](evidence/polling-gen-cells.csv) compare local strips with their flanks in canonical orientation. External wire coverage is tracked [separately](block-diagram.md#polling-generation).

**XOR2.** At 04U1 and U1_28946_15506 the p branch turns at x34. Both output bars cross the banks separately from the NOR feedback stem. At x96 y92–108 the proposed short between output and feedback has at most two levels of contrast on 50× metal and negative contrast on 20× metal. The stem itself at y121–140 exceeds 50 levels on both metals in both cells. The etched stripe alone would not distinguish the two paths.

**PYDO.** The OAI21_RX return matches the 22 placements below. Across the x121–129 waist at y50–58 the contrasts are +6.85, +14.38 and +36.77 on 50× metal, 20× metal and etch. The separate n spur continues near x218. This gives the same series connection to the third n device.

## POLLING READ/IN

The inclusive 50× origin window x14500–19300 y9000–18500 contains 315 IDs. All 315 have modeled wiring. The stain at x15300–15438 y12440–12755 covers parts of five layouts. ER4 and ER5 match reflected 01F2 gates. JBER5 and JBWM3 match the PHV3I and PV6V inverter layouts. WM3M matches the reflected 01D2 four-input gate. The [three-layer measurements](evidence/polling-cells.csv) use canonical cell offsets for the receiver and normalized correlations for the other three bodies.

**INV_RETURN.** The NOR3_RETURN outputs EP3, EQ1, EQ3, ER1, ER3 and WH5 drive six short inverters. The inner contacts are 61 px apart. A separate drain bar crosses the two banks above them. JBEP3Y provides the reference and the other five reflect it horizontally. [Native fits](evidence/joybus-matches.csv) include a vertical reversal control. The [20× metal scores](evidence/joybus-pins.csv) exceed 0.80 in all six placements. The [review ledger](evidence/cell-reviews.csv) records three weaker etched comparisons.

**East load pair.** S4E5283 and S4E5330 match the reflected MLHERI and MLHERY pair. The west gate at (21614,5320) takes JB15196_15856.out. The y5303 bar reaches the inset y5342 contact pair above the y5366 output. The [strip comparison](evidence/stage4-matches.csv) retains the original SA1P and WXY controls. The p and n center projections use the same x origin, 21546, for both stages.

**OAI21_RX.** PU1L–PU8L, PV1L–PV8L, PU1Q, PU4Q, PU8Q, PV1Q, PV6Q and JB18843_15127 share the same return. In canonical pixels the upper p pair shares an untapped island. The supply crosses at y81. The lower p drain at y112 returns along x125 to the upper bar at y19 and the right drain at y81. The n island near y50 instead runs out along x218 to the third n gate near (211,97), with the source at y112. This puts the parallel n pair in series with the third device. The x121–129 center remains brighter than the two flanks through y50–58 in all 22 placements on all three scans. The separate n spur and the three gate crossings also have positive contrast. The decision applies to these placements only.

**ZCI and ZCO.** Both half-turns beat the upright controls on each scan. The paired banks and drain bar distinguish INV_X2 from INV_WIDE. Follow the offset neck between (15296,16048) and (15302,16086). ZCO's drain bar sits about 21 pixels below its end rings.

**MD10D.** Two NAND2 banks share the supply. The lower drain near (16494,13748) controls the upper bank. Each bank matches MD0N–MD9N more closely than the reversed controls on each scan. The [eight switches](src/phase3a.py) give `Y = ¬(IN2 ∧ ¬(D ∧ IN1))`. The west feed metal at x16285–16405 y13660–13800 remains visually blocked. Connections from the three west contacts to the banks are provisional/inferred from etch. See the [signal paths](block-diagram.md#polling-readin).
