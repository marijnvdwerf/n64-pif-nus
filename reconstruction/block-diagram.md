# PIF-NUS functional map

**The [three-scan review](../views/PIF-obstructions.svg) resolves all 85 dashed spans and 12 hollow placements on the [coverage map](../views/PIF-coverage.png).** Sites 01–17 contain electrical continuations. Site 18 covers only the TX4 pad rim. Of 126 formerly blocked inputs, 120 join cell outputs, four reach pad M3 and two reach one SM5 contact. The 29 feed-table groups represent 27 distinct local nets because the RSP and controller surveys both include S and flag2. All four formerly blocked outputs have loads.

The [ports](ports.csv), [connections](connections.csv) and [netlist](nets.json) use the joined nets. The route ledgers retain local aliases, bends and obstruction coordinates. `traced_through_stain` denotes a continuation supported by faint metal, etched turns and track pitch. `inferred_across_obstruction` denotes a unique match by track order, layout and circuit context where metal is hidden. Solid marks include both. The [placement reviews](evidence/cell-reviews.csv) identify the twelve inferred layouts. SM5 and ROM contacts locate physical endpoints without assigning logic beyond them.

**The northeast registers share two clocks and one auxiliary line.** The [five register paths](#northeast-registers-and-east-of-ram-comparison) lead to WT, NMI, DCLK, DIO and RC. Eight comparison lanes east of RAM produce a common result. The proposed first storage section feeds the detector control, and the second returns through an inverter to the processor. The assignments of the two comparison banks and the timing of the sampled signals remain provisional.

**The P10 channel register shares its address with MD0 and its feedback with the read array.** The [Phase 3C routes](evidence/phase3c-routes.csv) give 401 terminal paths in native pixels. Each starts at a named pin. A blank peer ends at a measured feature. Opposite traversals can describe the same conductor. The [receiver checks](src/phase3c.py) distinguish capture conditions from wire continuity. No static photograph fixes the bus values on a clock edge.

**The RAM row multiplexer and the SI edge gates share one grant wire.** The [Phase 3B routes](evidence/phase3b-routes.csv) record each starting pin, measured waypoints and any identified peer. An unpaired waypoint ends the trace at a bend or contact. Supply polarity, switch order and obstructed connections have separate evidence notes.

**The read array has eleven rows and four restored outputs.** The [route ledger](evidence/phase3a-routes.csv) gives contact coordinates, measured turns and inferred continuations on the three scans. The [coverage map](../views/PIF-coverage.png) distinguishes modeled sites under obstructions from those with visible layouts. A confirmed wire establishes its physical endpoints. Port numbers below also use the firmware and the observed bit patterns.

```text
9 CLK + 11 Cmd -> ML serial shift, count and decode -> 13 Rsp
                     |          ^             ^
                     |          |             +-- Boot ROM via MX <- P6.0?
                     |          <------> RS0-7 <-> 32 x 32 RAM
                     |                   ^          shared + private
                     |                   |          SM5 nibbles
                     +-> MC -> MD4  --+  +----------------------+
Joybus 15-24 <-> 01-04 -> MF -> MD8  +-> ME0–3 -> SM5 <--------+
             +<------------ P0-4 / P10 ---------> |  ^ program ROM
3/5 CIC <- NER2/3 <-------- P5 ------------------ | -> NER4 -> 4 RC
5 DIO -> PR1 -> MD6 ---------------------------> | <- PR2 <- 4 RC
E/F compare -> S4E5374 -> S4F5451 -------------> |
                  +-> NEU/NEL timing             |
SI events? -> NEL -> A (P14.0) ----------------> |
27 button -> NEU -> B (P14.2), PR0 -> P8.3 ----> +-> P8.1/0 -> 25/7
9 CLK, 8 Power Good, 2 RC Cold -> clock/reset -> 1 CLK, 6 /Cold
```

Arrows show functional dependencies. Coordinates are approximate native 50× pixels, x right and y down from the die’s top left, before the [coverage overlay](../views/PIF-coverage.png) header. Pad order follows [REcon slide 66](../references/pif/recon.pdf#page=66), favored over the [alternate numbering](../references/pif/reference-pads.png) by alternating Joybus pad families and the ground pad. Bonds remain inferred. Status rates physical attribution. Firmware and package roles come from [SM5 definitions](../references/pif-sm5-rom/pif.sm5.asm#L122-L167) and the [pinout](../references/pif/pif-nus.html#Pinout).

## RCP SI · Stage 1b

### RSP SERIAL I/F

The 230 placements with origins at x14500–19300, y18500–25500 all have modeled switch networks. The [three-scan cuts](evidence/rsp-cells.csv) cover the 28 previously hollow sites. The [segment review](evidence/rsp-segments.csv) preserves the 223 original chords for comparison. Follow `via` for bends and `obstruction` for the hidden part of each route. Of these, 209 are clear and 14 cross the S5 stain or southern shadows. All 223 have connected paths. The [junction notes](evidence/rsp-junctions.csv) distinguish underpasses from separate line ends. All coordinates use native 50× pixels.

**Serial input and counter.** Pin 9 runs through MKP/Q and MKA to the shared predriver. MKB/C generate MK_bar. MKD/H/I/F drive MK_d. The [four local MKgap inputs](evidence/rsp-feeds.csv) end at inset contacts on the split source rows. Their absolute rail polarity remains uncertain. WIS and WID preserve the proposed pin 11 sense. WID reaches the MLA1I gate at (18189,22380). Its separate drain leaves at (18212,22348), steps west from (18212,22396) to (18191,22410) and feeds MLA1A.in1. The serial mux thus receives the complement of the WID output. The eight A/G stages shift command and address, feed the write latches, and accept parallel ROM or RAM returns. MLUR.lo drives the response toward pin 13.

The six MLX gates repeat the split p branch and independent NOR feedback of 04U1. In MLFO, MLH4O and MLH8O the center drain crosses three gate rows while the n spur stays separate. MLFD has two mirrored series n paths. Its drain passes under ML2_return to MLP, then MLS restores the count-enable sense. ML2R.lo reaches MLX2 and MLSE2L beneath clear. ML2R.hi takes the adjacent elbow to the detector. ML2_q ends at (15404,22760) above the separate ML6R clear contact at (15403,22868).

**Physical endpoints.** The [40 output traces](evidence/rsp-outputs.csv) include 13 outer latch bars, 11 register bars with no external arm, MKE/G/J, four MKgap drains and MLHAY. These 32 local ends retain any internal feedback. MKJ stops at (15356,21465) and MLHAY at (18821,22743). The other eight reach the Boot ROM. In each MLRO pair A drives B and one select. B repeats the MLRI level. Pairs 1–6 take the odd [decoder rails](evidence/boot-turns.csv) on B. Pair 7 is reflected and its lower B arm runs to [BOOTSEL63](evidence/boot-switches.csv) and the repeated switch gates. Active select polarity still depends on the array model.

MLHFI drives the perimeter strap through the paired triple contacts at x9238. D runs up the east edge, turns at (14170,21412) and reaches MLHRI.in1 via x14692. C leaves MLHRI.out at (14980,20765), goes south at x14639 and west to (14170,21378). The collar there is partial. The **provisional/inferred** continuation runs north over the twelve etched decoder tracks to (14169,20962) and west to the ROM header doublet at (14074,20962). C and D remain separate. This places a restored common signal at the decoder edge. It does not identify a lock or array-enable transistor.

**Obstructions.** Two write returns cross the S5 stain at x15860, y20790–20964 and x15883, y20803–20960. The [RAM walks](evidence/sram-feeds.csv) retain MLV8L.hi → RS0.in1 and MLV7L.hi → RS1.in1 as **provisional/inferred**. The other twelve intervals also appear in the [controller survey](evidence/controller-segments.csv). They cover the W return at y24160, ten southern bus tracks at y24979–25218 and lower clear at y25459. The H9 stain at x19779, y22533–22682 lies east of this count.

Five of the nine [input paths](evidence/rsp-feeds.csv) encounter two bond shadows each. S serves MLTN, MLTF and MLUK and crosses the diagonal shadow at x19086–19433. Flag2 serves MLCF and MLA4K and crosses at x19057–19414. The tracks reappear east toward MLJB.in2 and MLJB.in5, respectively. Their second hidden intervals are given below. The upper S track and lower flag2 track keep their order on both sides of the shadow. The transverse etched stripe has no matching contact collar. The straight continuations connect MLB4R.hi to S and MLB4R.lo to flag2, preserving the complementary Q4 outputs as distinct nets.

### Ten-column survey and functional interpretation

The [column ledger](evidence/rcp-columns.csv) covers y [19300,24850) continuously in ten strips. Cell extents include overlapping template margins. The 405 px opening at x17910 is blank. The 154 px opening at x16235 carries MLCI → MLCL and crossing tracks. The four H-decoder intervals at x18850 contain inset inverters. The other 60–77 px openings resolve to spacing or routing except the bond edge at (19474,24790–24850), blank on etch. No unreadable active window remains in this survey. The [ambiguity ledger](evidence/rcp-ambiguities.csv) pairs each uncertain site with a **provisional/inferred** connection. These proposals do not establish optical continuity.

| Column x | Mapped path | Remaining physical limit |
|---|---|---|
| 16235 | MLWI → MLY1–5, MLCF load, MLFD step, ML2R bit 0 | The MLFD finger dips to y23353 beneath ML2_return before turning south at x16188 to MLP. |
| 14855, 15565 | MK clock, MLRI/RO ROM arms, MLYK/N → MLYF, MLSE terminal tests. Counter bits 5…0 are ML6R, 4R, 3R, 1R, 5R, 2R. | MKgap1–4 have local source ties and isolated drains. The low-bit branch beneath clear at (15405,23164–23268) supplies XOR and terminal zero. |
| 16735, 17230, 17910 | Pin 11 → WIS/WID → MLA1I → A1,3,4,6 → G1–4. MLV1–8 approach [RAM byte lanes](evidence/ram-groups.csv). MLUR drives the response. | MLA1I inverts before MLA1A. A4 override timing, 8+4 spacing and RS switch phases remain conditional. |
| 18300, 18850 | MH/MJ handshake, H8 → MH3 → H9, zero/nonzero branches, two edge detectors | MJR.mx feeds lower_in on x19002–19003. The lower_control bar returns separately through the west jog at y20279 to mf/mn. Sampling phase remains conditional. |
| 19474, 20245 | MLB0/3 phases E/F, MLB1/2/4 sequencer, MLS4/5 command storage | Infer MLB4R.hi → S at (20106,24144)–(20108,24250) and MLB4R.lo → flag2 at (20082,24097)–(20084,24255) across the bond shadow. Both connections are modeled as inferred. |

**Sequencer prediction (provisional/inferred).** S feeds MLTN, MLTF, MLUK and MLJB. The complementary flag2 feeds MLA4K, MLCF and MLJB. With these straight continuations and the lower bus joins, expect byte capture leaving 001 and MLCF load at 101 with E=F=0, excluding 100 (Q1 Q2 Q4 order). This distinguishes the proposal without proving it. During serial shift, MLA4K/F pass A3 unless E · S4 · ~F · flag2 forces a one into A4. Ordinary address shifts require that mask inactive. Its framing role remains uncertain.

**Command and response.** With G high and E=F=0, S5 samples G3.hi (shift bit 6) and S4 samples G2.lo (inverse bit 5). S5 high loads 63 and tests the full count. Low loads the word nibble followed by 11 and tests only the low pair. S4 high selects terminal 0 and makes MLUR.D equal to G AND (E OR F). Low selects terminal 1 and the handshake path. This favors S4 high for read independently of the bit name. On the opposite clock phase MLUR.lo → MLUP → MLUD preserves the complemented sample through two inversions to the probable pin 13 lip (31776,21776). At x25222–25292 y17294 the metal continues straight over the vertical etched lanes with no visible contact. Pad supplies remain ambiguous.

**P7 and IRQ A.** S5/S4 → MC1R/MC2R → MD4Q1/Q2 → ME2/ME3 → SME2/3. The [handler](../references/pif-sm5-rom/pif.sm5.asm#L360-L406) needs size and direction before [P14.0 and HALT](../references/pif-sm5-rom/pif.sm5.asm#L463-L469). Infer MLS4R.hi → MC2R.d through the stain at (19949,19513–19559). The [firmware model](../references/pif-sm5-rom/cmodel.c#L263-L271) predicts request and completion events. G can mark a header only. MH5/7 and MH2/1 detect a rise and a qualified fall of MJY. MH4 can trigger the latter without a fall. MLH57Y and MLH21Y are active low for their respective sample pairs. MLHERI.out therefore gives `MH5.hi & !MH7.hi`. Its x25760 branch turns west on y7914 and reaches the metal stain at x22460–22590, y8892. Across the stain the straight connection is **provisional/inferred**. The stripe one pitch above NEUINV changes layers at (15695,8883), descends at (13096,8884) and turns west at y9101 into the SM5 gate bank at (12279,9100). [MLHERY.out ends locally](evidence/cic-outputs.csv) at (25465,7310). MLHEFY.out carries `!(MH2.hi & !MH1.hi)` to NEL2.in2 via (25380,7666) → (25328,7666). The opposed clock controls and NEL NAND qualify that sample. The photographs cannot establish that these two events set the SM5 pending latch or identify the P14.0 masking instant.

**Boundary test.** With inverted serial address bits, MLY5…1.hi equal A[10:6]. Their AND Z tests five zero shift bits. At 0x7BC the field is 11110, Z=0 and the count goes 3→0. At 0x7C0 it is 11111, Z=1 and the count goes 63→60. Straight shift polarity instead asserts Z at 0x000–0x03F. Both boundary words are all FF in the ROM photo. The [full-array comparison](src/rcp.py) therefore checks both decoder polarities against all physical rows and columns. Of the four combinations, only inverted shifting with reversed line and column selection matches all 2,048 positions including padding. Direct selection with inverted shifting differs at 1,976 positions. This checks consistency with the [extraction order](../rom/extract_pif.py), consistent with WIS/WID preserving pin sense and MLA1I inverting at the mux entry (18212,22396)–(18191,22410). The ROM test alone cannot locate that inverter.

**H decoder.** In both metal scans the four gaps between the NOR bars and the wide output gates contain inset drain pairs. The etched stripes repeat the small inverter layout. MLHATI, MLHALI, MLHBTI and MLHBLI each add one inversion before the wide gate. AY, AZ, BY and BZ are active high. During a live H8/MH3 interval S4 selects B, its complement selects A, and the zero test Z selects the lower arm of each pair. With complementary MBR drains the [boot common drive](README.md#the-line-around-the-boot-rom) therefore requires MBR.hi and BY. The delayed H9 term alone cannot assert it.

MLHBZ.out turns under the west channel at (18778,23422), reaches the northern collar at (18615,23333) and steps west at y21545. It joins the bank stripe at (18802,19276). This supplies MLRCN, MLHBUN, MLHARN and MLHSA. The southern collar at (18615,23366) runs down to MLH4O. Its buried join to the nonzero field line on MLHBL.in2 is **provisional/inferred**. MLHAZ and MLHBZ combine at MLHARN/MLHARY. The MLH9_idle stain at (19779,22470–22730) and final memory switches still limit the timing assignment.

### Block I/O

The [boundary contract](evidence/rcp-boundary.csv) separates actual driver/load pairs crossing the ten strips from inferred end-to-end roles. Directions are relative to SI.

- **Pads** — 9 → MKP/Q → MKA clock, 11 → WIS/WID command, MLUR.lo → MLUP → MLUD → 13 response.
- **Boot ROM** — A10:8 and A5 select the line, A7:6 and A4:0 the column. MLHFI → MLHRI carries the common gate. Read data approaches the parallel A/G inputs through MXA1/3/4/6 and MXG1–4. Final source selection and lock gating remain open.
- **RAM** — Six count bits address the byte. ML1/3/4/6R.lo feed RIB5/4/3/2. ML5/2R.lo feed the column NAND tree. Candidate write lanes D0–3 use MLV8–5 → RAM_w1/3/5/7 and D4–7 use MLV4–1 → RAM_e6/4/2/0. Read return and directional enables remain conditional. MLHAZ feeds MLHARN/MLHSB, MLHBY feeds MLHBRN. H9 busy reaches MLHRN. Infer MLH9LY → MLHZA.in3 across the stain for the idle arm when MLHZ_e is high.
- **SM5 and neighbors** — MD4 select gates the candidate P7 read. Size and direction leave through MC1/2 → ME2/3. MH5/7 and MH2/1 feed candidate IRQ A rise/fall buffers. WAI supplies clear, ZCO and RCKY clock the edge detectors, and MLD6I feeds MH6R.

## Joybus · Phase 3C

**All five residual intervals are classified.** The [column ledger](evidence/joybus-columns.csv) covers each surveyed strip from north to south (N or S plus nominal x, end exclusive). It includes shared neighbors. [Ambiguities](evidence/joybus-ambiguities.csv) give search windows for open terminals and disputed joins. Short intercell spaces below 38 px default to routing unless a distinct layout is visible. This convention cannot exclude a hidden switch.

[Coverage](../views/PIF-coverage.png) uses gold for logic and pass cells, pink for storage and lavender for survey windows. All 2,144 placements are filled, including the twelve identified from etched features and oriented sibling layouts. The [cell reference](../views/pif_cells.html) links each placement to a canonical layout. [Whole-cell comparisons](evidence/joybus-matches.csv) use native metal and a locally registered etched view with a vertical reversal control. [Projected sites](evidence/joybus-sites.csv) inherit local topology. Template similarity alone does not establish a wire.

| Strip | Physical path and remaining test | Status |
|---|---|---|
| 01–04 | 01C2 → B1–6b/c/d → tap. B1–6e → A sum → I1 → 01C1. 02 feeds EE5. Thirty-three shared center contacts and thirteen side returns now pair 92 former proxy terminals in column 02. 03G03 gates PWL. 04R3.Q and JB23263_20916.out (T) → [04U1](cell-reference.md#polling-generation) → 04G04 → PWCL. 04R2.hi supplies the other input to 04G04. Buried rail assignments remain conditional. The 40 px break between 04M1 and 04M2 looks like filler. | provisional |
| PHM, PV and 01 | PV3–5Y → PHM3–5R.d on PHMJ, with J feedback to PV. With PJ_ctl and ctl_a high, D outputs s705/658/612 give bits 2…0, X outputs s728/681/635 their complements. Active-low B1…6a decode 0…5, leaving 6/7 idle. [Firmware](../references/pif-sm5-rom/pif.sm5.asm#L841-L866) writes 4 and reads back before decrementing. The sixth slot has tap6 → WTI. No sixth external pair established. The three PHM copy forks feed MD0. Its address stripe turns to PV3 at y17117. The bus qualification is described below. | provisional |
| EW/EM/EE | The [eleven five-stripe banks](evidence/data-banks.csv) use XNOR(I,B). EW1–2 → EW0–1R.d, EM1–4 → EM0–3R.d, EE1–4 → EE0–3R.d and EE5 → EM4R.d. The outer return reaches stripes 1 and 5, the inner 2 and 4. With A = I the order is ABuBA, reversed in input identity to BAuAB at EE5. The middle nodes remain electrically separate in the model. | inferred |
| PWQ, PJ/PK, PV/PU and PH | PWQ shifts both ways. PU4–7 → PJ → PK. Each JBPJ4U–7U has three transverse bars in 91 px with no local rail tap. Two complementary pass pairs select the upper sample or the lower set_n feedback. The common middle bar feeds NAND.in2 → T → S. MG and the adjacent inverter supply opposite phases. PK4…7R.hi supply the samples. NAND.in1 appears to take PJ_ctl. The select sense remains inferred. | inferred |
| Western selectors | Sixteen NAND → inverter pairs in ET/EU/EV/EZ feed X.in1/3/6/8. WY feeds in7 on all four, in5 on T/V/Z and in4 on T. Twelve EP/EQ/ER/WH restorers return to NOR inputs. WM5_t reaches WH6.in2. The [return inverters](#polling-readin) separate the raw NOR outputs from the pad arms and PN4 control. | provisional |
| Cartridge, code 4 | Pin 24 → EIO5A/X (6436,4134) → B5e. B5d → tap5 → SN2B → SN2M.in1. EP_a = TEST1 & ~TEST0 selects the SN1 arm when high. SN1M → JBSN1 → SN2M.in4. Low board straps give SN2M.out = tap5 and JBSN2 → M1 = !tap5. The final pad polarity and pin 23 bond remain inferred. | provisional |
| SA–SD | EIO1Y → SD4…1 → SC4…1 → SB4…1 → SA4…1 → EQI → EQJ → EQ2. EIO3Y read and EIO4Y clock require EP_f = TEST1 & TEST0. [Both straps are grounded](README.md#grounded-pins-10-12-and-14), ruling out ordinary serial polling **if this enable is correct**. Test/scan is favored. Parallel taps shared with EW/EM/EE and SN1 remain relevant. | provisional |

### Five former survey gaps

| Location in 50× metal | Three-layer finding |
|---|---|
| PH (23268,19919–19979) | JBPH19919 is a wide inverter. The AOI contact at (23413,19998) feeds the single stripe at y19960. A separate drain bar joins x23309 to x23489 at y19924. |
| PV (17842,11859–11951) | JBPV3Q has three stripes at y11869/11900/11929. The stepped final n device matches PV1Q and PV6Q. The OAI21 assignment connects the J, K and G/V controls. JBPV2G keeps its original ID and belongs to the PV3 group. |
| PY (26119,10309–10360) | Routing clearance to the PYDQ bar at y10344, with no second transistor bank. |
| ET/MD0 (16379,11702–11885) | Five through tracks at y11734–11826 followed by an eight-contact rail at y11846. |
| ER (15201,12606–12644) | The etched inverter pattern continues to y12666. JBWM3 matches the leading WM4/5 restorers. The WM3M join passes under a stain. |

**Data contacts.** EW2I.out (27362,12203) runs directly to JBDEW2.in1 (27361,12147). EE5B.out (28981,16172) hooks at y16135 onto JBDEE5.in2 (28989,16110). Both metal views show the center separation. The etch gives less contrast there. Of the electrical candidates using every switch, ABuAB and ABuBA both need isolated middle nodes. The nested return paths distinguish their order. The inferred diffusion and supply choices are recorded separately from the contact measurements.

### Readback and write qualification

The address wire z feeds both a read gate and the local receiver. MD_common qualifies the read. The copy forks at (18600,17932) and (17147,16220) carry stored data. Each of the six horizontal address runs has more than 98% native center support between turns. Shifting the same samples by nine pixels either way gives zero above threshold.

| Read input | Receiver | Horizontal span x | Center y | Firmware interpretation |
|---|---|---|---|---|
| MD0 | PV3 | 16140–17501 | 17117 | P10 channel |
| MD2 | PV1 | 16163–17524 | 16723 | P9 |
| MD3 | PU8 | 16186–18783 | 16700 | P8 |
| MD6 | PU1 | 16232–19132 | 16654 | P5 |
| MD7 | PU4 | 16209–18550 | 16676–16677 | P4 acknowledge, Phase 3A control |
| MD9 | PV6 | 16117–17780 | 17140 | P2 transaction |

**P2 readback.** The outer etched turn from x6134 to x6288 near y5926 returns MD9F.data0 via x17054 to x17477, PV7 and PHUJ. The inner turn from x6143 to x6280 near y5943 returns data1 via x17077 to x17454, PV6 and PHVJ. Bit order follows the read fingers. The two paths are consistent with the [P2 reset sequence](../references/pif-sm5-rom/pif.sm5.asm#L1341-L1357) of 3 → 1. The firmware does not identify those wires by itself.

**PV and PU.** Write a, b and d for PV_bus_a/b/d, e for PV_enable2 and q for the stored copy. The PV3 control bundle carries `!J` at x17719, `!b` at x17742 and `J | (z & d)` at x17764, where `J = z & (a | b)`. The proposed L → B joins on PV3–5 turn west, for example through (17890,12406) and (17880,12359). The direct center gap stays dark. The audit also cuts all three returns as a control.

```text
D = (q & e & !J) | (!PN_arm & (q | !b) & (J | (z & d)))
```

- **P10.** PV3–5 → PHM3–5 capture the inverses of PN4–6_arm as bits 2…0 on a full write. Preserving both values in other rows on the same edge requires e = 1. With that constraint, a full write requires z = a = 1 and b = 0, independent of d.
- **P4.** The PJ feedback path gives `PJnext = set | (PJq & PUout)`. With the same bus qualification and PN3–6 arms high, the [zero write](../references/pif-sm5-rom/pif.sm5.asm#L1341-L1346) clears a stored one unless the set path is also asserted. Set wins on that edge. The arm polarity at the SM5 boundary and the capture timing still need independent evidence.
- **PN and PL.** PF3–6 copies reach both the N gates and the four transposed OAI21 gates at x26627/27122/27618/28113. The latter feed PN3–6B.in2. Their other inputs come from the b inverter at x28645 and the active inverter at x28241. The two rows split at x28653–28685 and x28249–28344 respectively. The e track turns at (28464,6815) and (28467,7287) into PN6N.in2 and continues to PN3. The b and d tracks turn at (28844,6777) and (28310,6862). This connects six Stage 3 cells to Joybus. The northeast Q/G source and first enable input still need tracing.

### Pad paths

**Cartridge.** The AOI contact pair at (16478,14189) and (16525,14189) and its repeat one pixel east and 316 south feed intervening inverter stripes. The SN1 strap runs from (16432,14220) through (16563,14220) and (16671,14227) to (16674,14482). SN2 leaves on the separate y14536 strap. [M1](evidence/channel-feeds.csv) follows (15954,14541), (15958,11911) and (14838,11909) to the second of four contacts at (14838,4776). The aligned upper run goes via (14839,4491), (9391,4487) and (9390,3970) toward x8586 and x9674 at y3914. This supports an inverted strap. The final bond and drive sense remain provisional.

**Controllers.** The [split predrivers](evidence/phase3c-pads.csv) feed four pairs of control arms. At tap2 the input (29644,6492) enters the first complementary pair. Its drain crosses at x29676 on the offset bridge. The control arms run toward (29850,5898) and (29774,7096). Tap1 repeats this placement, tap3 and tap4 rotate it. Each JBTX output now reaches an IO control stage, two separate gate leads and six fingers on a common electrode. Device positions in the final banks use the repeated finger pitch. The control logic, enable polarity and rail assignment remain provisional. For each of the five receive pads the proposed A/X path gives `sense | WT_side` on ext1–5 to the corresponding B.e second input.

### Block I/O

The [modeled boundary](evidence/joybus-boundary.csv) includes the PJ and PHM copy forks. JBSN2_pad follows M1 toward the cartridge driver.

- **Pads** · TX tap1–5 toward 15/17/19/21/23 (1–4 via JBTX1–4 and IO15/17/19/21 T and D), RX ext1–5 from 16/18/20/22/24. Secondary Y inputs use 16/20/22 for scan data/read/clock. Y2 ends in a stub. Y5 reaches SN1 select via the L2 step. Mode inputs 10/12 feed WJ_b/a. WT_side and EP_f drive pad gating.
- **SM5 and RAM** · [TX P0 and RX P1](../references/pif-sm5-rom/pif.sm5.asm#L909-L977) move high then low nibbles via SM5 and its RAM pointer. No dedicated Joybus RAM port established. P2 controls the transaction and resets with 3 → 1. P10 is bidirectional. P3.2 error and P3.3 busy are polled in both waits. [P4.3](../references/pif-sm5-rom/pif.sm5.asm#L605-L620) distinguishes no device (1) from timeout (0). [P4 ← 0](../references/pif-sm5-rom/pif.sm5.asm#L1341-L1357) acknowledges. 04U2 → 04G18 → MFI → MFJ now reaches the conditional MD8Q2 arm. PJ4R.hi reaches a separate MD7 bit 3 arm. The PU condition above is a candidate for the P4 clear cycle.
- **Other blocks** · [All modeled crossings by terminal](evidence/joybus-boundary.csv) include clock/control inputs clk, ctl, PL_clock, PN3–6_out and PR3–6/8/9_q. Outputs include clkIn, rot0–2, PF3–6_copy, PR3–6_d, tap6, MD4_sel, and SN1_in0. MD4 is a shared SI neighbor. The cut includes modeled cell pairs. See the [polling routes](#polling-readin) for core taps, pad contacts, source ties and physical stubs.

**Input controls.** All five A/X and B/Y pairs share the outer sense track within each pair. The [center-contact profiles](evidence/pad-profiles.csv) put the p series stack in A and the n series stack in B. Supply order remains inferred. The [input routes](evidence/rim-feeds.csv) run through the folded protection strips to the pad lips assigned to pins 16, 18, 20, 22 and 24. EIO5B shares the SM5 arm of S4W3081.in1. The two EIO2B approaches stop at the rail edge and its level remains uncertain. EIO2Y ends on a short local drain.

**Northeast correction.** The contact at (28325,4328) stops short of the separate (28365,4328) turn. The latter steps down to y4382 and runs west to the EIO3B enable. On x29335 the y7130–7320 interval follows the same stripe across the stain. WJ1I.out drives EIO1B.in2 through EP_f along with the EIO3B and EIO4B loads. The gap at x28325 remains intact.

## Timing, reset, CIC and ROM lock · Stage 3

The [strip ledger](evidence/stage3-columns.csv) uses half-open 50× intervals along the named axis. Overlapping margins include existing output buffers and nearby clock contacts. Pad banks and inner strips have separate rows. The [layout comparisons](evidence/stage3-matches.csv) give native and etched scores against reversed controls. The [site table](evidence/stage3-sites.csv) separates switch models from survey footprints. A survey probe is a location only. The [ambiguity ledger](evidence/stage3-ambiguities.csv) labels functional proposals separately from measured traces.

### Rim route and cell review

The [cell inventory](cell-instances.csv) covers 2,144 placements in 111 physical types. Of those, 2,132 have a reviewed layout on clear silicon. Twelve have a model based in part on repeats beneath a bond or stain. The [coverage map](../views/PIF-coverage.png) fills those twelve and records the inventory in the PNG field `cells`. Every placement has a switch, passive element or contact model. The tables count physical endpoints under the proposed wiring. Timing, polarity and buried contacts can still be uncertain.

| Measure | Before rim review | After first pass | After perimeter review | After three-scan review |
|---|---:|---:|---:|---:|
| Unmodeled custom footprints | 64 | 42 | 0 | 0 |
| Clear hollow gates | 88 | 49 | 0 | 0 |
| Untraced rim inputs | 224 on 220 nets | 189 | 0 | 0 |
| Untraced rim outputs | 80 | 70 | 0 | 0 |
| Original rim dashes | 528 | 3 obscured | 3 obscured | 0 |
| Die-wide dashes | — | 106 | 85 obscured, 0 clear | 0 |

The original rim cut used 252 cell origins outside x14500–29500, y1500–25500. The [north strip cuts](evidence/north-cuts.csv) preserve three through-track windows and seven fragments of neighboring folded banks. Counting them separately would duplicate wiring. The 120 north windows became 114 placements after those ten exclusions, the S4NB7504 split, the reflected S4M5296 and two WT restorers. Four of the eight Joybus control and driver placements fall inside the rectangle, leaving 250 rim origins. The four inset H inverters are also inside the rectangle. The two JBTX outputs inside the cut bring the first pass's die-wide untraced output count to 72.

Of the 106 dashes on the first map, 84 already matched obstruction records. The other 22 follow JBTX3/4 and the EIO3 pad sense lead. Their bends and contacts are in the last 22 rows of the segment review. The new MLHETY branch adds one obscured interval on y8869. The [map generator](../views/coverage.py) retains all 85 resolved chords in `resolved_segments`. The site viewer splits these into 93 individual intervals at measured bends and shadow boundaries.

The [segment review](evidence/rim-segments.csv) retains each original chord, three-scan measurements, bends and any obstruction. Of the original 528 dashes, 525 have traced paths. The old WTC chord spans two distinct nets separated by S4M12327. The two leads are drawn separately. The three remaining intervals below are now connected by matching pitch and the turns on both sides of each shadow.

| Net | 50× interval | Interpretation |
|---|---|---|
| RAM_w2 | (13651,14585)–(13651,14662) | Stain between RS1 and BPL1.d. The companion resumes on the same pitch. |
| WA_a | (17690,25636)–(17996,25637) | Bond shadow on the WIA return toward WAN and the pin 2 branch. |
| MK_pin | (18200,25552)–(17760,25553) | Same southern shadow one track group north, on MKQ → MKA. The downstream MK_bar obstruction is separate. |

The 387 [feeds](evidence/rim-feeds.csv), 46 [outputs](evidence/rim-outputs.csv) and 66 [north fork arms](evidence/north-branches.csv) retain the approaches to cell pins, SM5 and ROM contacts, supplies, pad lips, stubs and shadows. The connection table names MD4Q1 and MD4Q2 separately. The map draws these two series pairs by device on the shared readout and excludes them from the placement count. Their rail pins share the MD return stripe at (16618,12766), with VSS inferred. RIB5core at (7323,17151) is the contact on RIB5_dataB. Its direction inside the core remains uncertain.

Across the die, the [connection table](connections.csv) assigns 4,315 of 4,649 input pins to cell drivers, 240 to SM5 taps, 8 to ROM contacts, 30 to pad contacts and 55 to rails. BRD0.in1 ends in a physical stub. Of 2,557 output pins, 2,333 have local loads, 27 reach SM5, 17 reach ROM, 21 reach pads, 64 drive RAM word lines and 100 end in stubs. WJ3I, WY5, MLHERI, JB15195_16219 and S4N10310 each have local and external destinations.

**Pad fingers.** The [comb measurements](evidence/rim-fingers.csv) cover the five smaller output banks at pins 1, 3, 6, 7 and 25. Each shows two p doublets and one n doublet. All 30 drain mouths reach their corresponding pad lip in a four-neighbor mask of the 50× metal at threshold 135. The independently aligned 20× mask connects all 30 inner lip probes but only 15 probes farther into the mouths. The etched scan shows a narrow transverse crossing there. The proposed common-gate drive and supply polarity remain inferred. The [pin 13 bank](evidence/pad-rails.csv) has twice as many fingers, with separate upper and lower spines meeting on the lip.

**Input protection.** The [pin 8 and 9 structures](evidence/rim-protection.csv) have a single bias gate at (18615,26700) and (23501,26711) respectively. The gate straps head to the inner rail. The two-contact side returns to the protected lead, and the other terminal reaches the guard. Four interleaved pad fingers and the dense opposite bank are represented as analog clamps. The etched path between the sense node and the electrode is modeled as a series resistance. Pin 9 has a fingered U where pin 8 has two folds. Clamp thresholds, resistance and bias polarity are unknown. The digital switch export omits the analog elements.

**Timing.** The pin 9 chain reaches MKP/Q → MKA → MKB/C. The tap from MK_bar is **provisional/inferred** at the obscured bond between (19200,25033) and (19439,25025). The etched turn favors the third strap. The adjacent turns at x19509 and x19581 serve different lines. From y25398 the trace passes the supply at x14673, rises to y18250 and returns via (13531,20039) to the west loop at x4873.

At x5012 y21553–21680 the tail comprises two inverters. TMWJ → TMWK drives the x4919 return to (4919,20213), then TMW0 and the two TMF contacts. The other branch, TMWI, clocks TMW1 on the opposite phase. The clear branch at (4942,21301) reaches TMW1.d. Its low arm drives WVB. TMW1.hi ends on the transverse bridge at y20957. The independent WVA lead runs via (4989,19520), (6133,19066) and x6240, steps west to x6187 and reaches an SM5 tap at (6387,13496). Direction remains inferred. WVN → WVI gives `WV_bus = WVA.out | WVB.out | ctl`.

TMW0.hi → WUB → (5199,20236) returns inverted state to the D arm and feeds WUC/D. WUA and WUE qualify WUG/H through WUN. The 605 px bodies TMF1/2 repeat at x5816 and x6828. Separate returns at x5909 and x6920 run to WVM/WUF and WVZ/WUJ respectively. WVZ → WZA → WZC/D/E distributes `WV_bus & WU_return2` to polling and the pin 1 fork at (4029,19410). The [switch model](src/rim.py) uses a hold and toggle selector followed by two clocked storage sections in each TMF. The [three-scan matches](evidence/rim-cells.csv) separate the phase inputs, clock pair, local link and feedback taps. Buried keeper order and active edge remain inferred. The two local horizontal links (6002,20235)–(6264,20235) and (7013,20232)–(7275,20232) sit one track above the long returns. Neither is a continuation of WUB.out. With `E = WV_bus` and `Q0 = TMW0.hi`, the modeled NAND output is `WU_left = !(Q0 & E)`. WUD gives `!Q0` and WUH gives `WU_left & !(E & WU_return1)`. For E high these are the two conditions needed to toggle the upper bits on a binary down-count if the returned bits are true outputs. With those assumptions the switch network steps 0 → 7 → 6 → … → 1 → 0. The third bit drives north_clock at 16 MHz ÷ 8 = 2 MHz. This is a prediction conditional on common-edge sampling. No clock waveform was measured. WUF and WUJ end on separate short drain bars. The facing WZL/R elbows at x7651–7709, y20300 close a cross-coupled NOR pair. Neither drain has a visible third arm to the clock strip or a test contact.

**Cold reset.** [Power Good and RC Cold](README.md#two-pad-routes-for-the-shared-control) use separate control and sense conductors. Pin 8 → WIP → WIA reaches the A drive at (4053,21684) beside pin 2. B returns at (4101,21585) to WAN. The proposed NAND and inverter give `WAI = A & B`. The A span under the local drain at x19568–19670 y10773 matches MLD6N across both gate fingers at 0.9594, 0.9439 and 0.9391 on native metal, 20× metal and etch. The reversed controls score 0.5944 or less. PHV3N gives 0.9206 on etch. The model joins the arms through the common gate. RC bias and external active sense remain conditional. The shared clear fork at (14623,14545) runs south on x14530, crosses the supply at x14534 and turns west at y25671 to IO6P at (10849,25926). This identifies the pin 6 predriver input. The NMI wire at x14557 is separate. The [interrupt handler](../references/pif-sm5-rom/pif.sm5.asm#L370-L383) masks B, then writes P8=2. The [reset routine](../references/pif-sm5-rom/pif.sm5.asm#L760-L783) still polls P8.3, so mask and switch level must be independent.

**CIC and northeast.** [Slide 66](../references/pif/recon.pdf#page=66) groups several different functions under CIC MUX/REG. Column 04 feeds PR7–9. PR7 clocks PR3–6, whose data come from PD3–6 and whose outputs enter PWL4–1. PN3–6Y drive PL3–6R. The upper MX selector receives the MD5 row signal and drives MBR. The [northeast register map](#northeast-registers-and-east-of-ram-comparison) separates the pad outputs, readbacks, detector controls and byte comparison.

The pin 3 predriver matches the output family. Pin 5 has separate IO5R drive and sense pairs and an IO5D bank on a common electrode. Although the whole-window comparison to RC Cold is weak, [independent registration](evidence/pad-edge.csv) of the folded strip, doublets, guard and receivers matches pin 4 in reflection and pin 2 after rotation. Etched contrast is weakest at the control elbows. Pin 2 takes WA_a to its control pair and returns WA_b to WAN. [CicReadBit](../references/pif-sm5-rom/pif.sm5.asm#L305-L344) writes 3 before sampling P5.3. Releasing DIO when P5.0 is high would permit an external low. PR1.hi reaches MD6 bit 3. Bias and return polarity remain inferred.

### Northeast registers and east-of-RAM comparison

The [input traces](evidence/cic-feeds.csv) and [output traces](evidence/cic-outputs.csv) extend the [register and qualifier survey](evidence/phase3b-routes.csv), [pad paths](evidence/phase3a-routes.csv) and [polling routes](evidence/phase3c-routes.csv). Coordinates are in native 50× metal pixels. The coverage window selects 126 cell origins. Traces continue beyond it.

**Register controls.** RCKY feeds the north pair through NE28345_5465 → NE28277_5465 and the south three through NE24616_6322 → NE24663_6323. The first branch shares PR0.clock at y5396, the other PR1/2.clock at y6250–6252. WAI at (19355,10726) runs through the x23819 fork to the separate auxiliary lines at y5224 and y6227–6229. Each long body has two short local control contacts on the proposed high rail. Clear polarity and the assignment of the internal feedback terminals follow the MJR model and remain inferred.

| Register | Data | Drive path | Return |
| --- | --- | --- | --- |
| NER0 | PV8Y | NE28436_4908 → NE28688_4907 → WT_other on the north rim → WTB.in2 | NE28568_4906 → NE28615_4906 → PV8 |
| NER1 | PU8Y | NE26811_5462 → NE26551_5463 → IO7P, pin 7 | NE26704_5463 → NE26637_5463 → MD3 bit 0 and PU8 |
| NER2 | PU2Y | Outer arm via NE25534_6321 → IO3P, DCLK on pin 3 | NE25478_6320 → MD6 bit 1 and PU2 |
| NER3 | PU1Y | NE26352_6319 → IO5R, DIO on pin 5 | NE26485_6320 → NE26527_6319 → MD6 bit 0 and PU1 |
| NER4 | PV2Y | NE27990_6321 → RC4R, pin 4 | NE28125_6323 → NE28172_6323 → MD2 bit 0 and PV2 |

The y6205 pad straps branch at the **inputs** of NE26485_6320 and NE28125_6323. Each subsequent inverter pair restores a readback. The independent pin 5 sense path goes through PR1 to MD6 bit 3. This separates the written P5 value from the sampled bit used by [CicReadBit](../references/pif-sm5-rom/pif.sm5.asm#L305-L344).

**PN controls.** The y7011 arm returns to the shared A tee at (16921,9003). The adjacent y7034 arm meets the 03R4.d data4 line at (12933,16811) and continues to (8345,16141). NE28710_7396.in3 and NE28278_7395.in2 share the y6940 arm. It descends at x24631 and follows the stained y8938 lane to the proposed processor contact at (10331,14149). The b, d and enable arms use the same processor contacts as MX and PV.

**Comparison.** Eight reflected splits match JBDEE3 on all three layers. The E lanes reverse vertically and the F lanes horizontally. Seven use adjacent INV_EF stripes. S4FB5077 includes its own restoring stripe. Each lane therefore contributes a mismatch bit. S4F5302 and S4F5638 NOR four mismatches each. S4F5576 followed by S4F5532 gives equality across both groups. The [fixed-window measurements](evidence/cic-bodies.csv) and [switch model](src/cic.py) separate the repeated geometry from the inferred role of each bank.

| Comparison lane | Nearby contact | Southwest contact | NOR group |
| --- | --- | --- | --- |
| S4EB4860 | 22969,5340 | 4960,24898 | upper |
| S4EB5076 | 22969,5012 | 5030,24473 | upper |
| S4FB4912 | 23380,5340 | 5030,24095 | upper |
| S4FB5077 | 23380,5012 | 5030,23717 | upper |
| S4EB5820 | 22969,5176 | 5030,23338 | lower |
| S4EB6037 | 22969,4850 | 5030,22962 | lower |
| S4FB5835 | 23380,5176 | 5030,22582 | lower |
| S4FB6061 | 23380,4850 | 5030,22195 | lower |

The nearby arms reach mirrored storage layouts. The long arms turn south at x13142–13305 and west below the register array to eight staggered peripheral contacts. Their `SM5` classification describes the proposed bank association. The drive direction and firmware register names are inferred. JB15196_15856 feeds S4E5283 → S4E5330. Their opposed phases reach two sections offset by (+3,+194) inside S4E5374. JB15195_16219 drives the y7396 detector control and the west arm at (21484,5545). That arm turns south to (21578,5594), separate from the first drain at x21609. The second section drives S4F5451 and returns via (12953,19458) to (6974,17510).

**Comparator storage.** On the two metals and the etch, the two folded sections have the same staggered clock contacts and transverse drain bars as the 14 rotated or reflected CORE_FOLDED pairs. Their pitch is about 194 pixels here versus 163 in S4MB10830. The additional pitch and separate west arm support an extra control stripe. The model routes the first drain to the lower data pair at y5601 and treats the west arm as a common active-high clear, with a series p and parallel n at each output. The extra devices are **provisional/inferred**. The photographs do not uniquely resolve the buried contacts or the control polarity. With this assignment, the upper section samples S4F5532 while S4E5283.out is high and the lower transfers when S4E5330.out rises. The switch test exercises capture, hold and clear through both phase inverters. Its one-unit output delay models continuity across a clock transition. It does not measure chip timing. The NEU/NEL keeper ordering remains provisional.

**Coverage accounting.** The [original 114 dashed spans](evidence/cic-segments.csv) include 111 visible paths, the two IRQ stain crossings and the EIO1B shadow identified during the rim review. The new PN trace adds a third distinct crossing of the same stain. Of the 42 input pins without an opposing modeled output, 32 terminate on proposed processor contacts, including both receivers on the y8938 PN stripe at (10331,14149). Ten terminate on supply straps. Of the 16 outputs without a modeled load, S4F5451 reaches a processor contact. The 15 isolated drains are PR0–9.lo, MLHERY and four unused inverter outputs. None of these counts treats a survey boundary as a terminal.

### Boot lock

[P6=1](../references/pif-sm5-rom/pif.sm5.asm#L651-L655) locks the ROM and [P6=0](../references/pif-sm5-rom/pif.sm5.asm#L771-L775) unlocks it before NMI. The latch must be rewritable. [BRD1–4](evidence/boot-row-bodies.csv) align with A10:8 and A5. BRD0 has no corresponding long input or demonstrated feedback. The [north input paths](evidence/rim-feeds.csv) connect BRD1…4 to MLY5L.hi, MLY4L.hi, MLY3L.hi and ML6R.lo through the RIB2 branch. Each body has two opposed inverters in the model. The east-first order and BRD0 bias are provisional. BRD0's west leg reaches the array common while the short east arm stops at (9284,20868). The rail has no visible via there. BRD1…4 continue past the corresponding cap.

**Byte path.** The [eight plane tracks](evidence/boot-plane-paths.csv) meet BPL0…7 in order. The companion arms come from RS0, 1, 2, 3, 7, 6, 5 and 4 respectively. The [return tracks](evidence/polling-gen-feeds.csv) reach MXA1I, MXA3I, MXA4I, MXA6I and MXG1I…4I. Each modeled lane has separate RAM and ROM transfer pairs, a plane inverter, a return inverter and one p precharge finger on the MLHRY/S7 fork. MLRCN and MLRCY run on opposite sides. With precharge released and complementary enables the inferred order gives the plane level when MLRCN is high and the inverted RAM level when it is low. The photos leave buried pass order and active polarity uncertain. The RS1 arm has a stain on x13651 at y14585–14662.

The best suppression candidate is the **MBX-qualified boot term**. `MLHF_out = WY_N7 & MB_x & MLB6_track` and `MX_enable = (MB_x & MLB6_track) | MLHB_lower`. Holding MB_x low suppresses the normal ROM term while preserving the RAM override. Forcing MLHB_lower high would enable every MX lane. MXY drives MBR.d. PL_clock → MBB/MBC → MBR.clock is shared with MC. MBJ.out returns through (19284,8518) both west to MD5 bit 0 and east to MXL/MXN. This identifies MX_data as stored feedback. MBR.lo feeds MBX. PN6_arm feeds MXB through (16143,8351), separate from the MD0 input below y9115. MX also shares PV_bus_a/b/d and PV_enable2 with the channel logic. Let `q = MB_copy`, `z = MD5_input`, `e = PV_enable2`, and `a,b,d` be the three PV bus wires. For `J = z & (a | b)`, the proposed data equation is `D = (q & e & !J) | (!PN6_arm & (q | !b) & (J | (z & d)))`. The [control check](src/phase3b.py) evaluates every combination of stored state and arm at capture.

- **Overwrite** with `!PN6_arm` exactly when `z & !b & (a | (d & !e))`.
- **Hold** the previous value exactly when `e & (!z | (!a & !b & !d))`.
- MXQ.in3 and MXG.in2 share the fifth track at y5074. It turns down at x24138, runs west at y8593 and reaches (16334,9852). The etched step through (16297,9876) reaches (16122,9853) on the MD5 row from (4593,12747). WXI_raw turns west at (15983,9872) and reaches the north pad strip at (9684,3995). The metal ends are separate. With MD5 low and e high, the modeled P6 bit holds for any bus value. The timing of e at MBC remains inferred.

### Block I/O

The [boundary CSV](evidence/stage3-boundary.csv) separates modeled strip crossings from functional contracts. Contract directions follow the receiving or driving interface named in each row.

- **Clock and cold reset** — 9 → MKP/Q → MKA. WZ → polling and IO1P/D → 1. Power Good 8 → WIP/WIA, RC Cold 2 ↔ A/B, WAI → shared clear and WAB/C → MC/MB. The same clear drives IO6P → pin 6, with final polarity inferred.
- **Button and interrupts** — 27 → P8.3 and IRQ B, masked by P14.2. P8.1 → 25 pre-NMI. P8.0 → 7 NMI on writes 9 → 8. The PR0 sample and MLHETI input share IO27_RX. The two output tracks are listed below.
- **CIC and NE neighbors** — P5.1 → 3 DCLK, P5.0 → 5 DIO, 5 → P5.3. NE receives column 04, PD, PF, MD5, WT and SI edge signals and feeds PL, PWL, PWR and MBR.
- **Boot** — P6.0 → inferred inhibit. MLY and counter → row and column selects. MLHFY → MLHFI → MLHRI common gate. MLD6 and the override feed MLRC. West byte and MLHBUY → MXA1/3/4/6 and MXG1–4 → SI parallel inputs.

## RAM, SM5 periphery and RC timing · Stage 4

The [strip ledger](evidence/stage4-columns.csv) partitions each surveyed span at template edges. [Layer comparisons](evidence/stage4-matches.csv) include reflected controls. [Ambiguities](evidence/stage4-ambiguities.csv) give coordinates and provisional electrical interpretations. A probe on an opaque body is a location marker. Only named arms propose electrical continuity.

**RAM organization.** The [array](evidence/ram-sites.csv) has 32 rows × 8 groups × 4 columns, or 128 bytes at one bit per site. Of 1,024 positions, 1,019 match the layout and five are tentative under stains (hollow marks on the map). The [firmware clears from $80](../references/pif-sm5-rom/pif.sm5.asm#L220-L228). The [model](../references/pif-sm5-rom/cmodel.c#L1156-L1173) places SI byte `b` at nibble addresses `$80 + 2b` and `$81 + 2b`. Thus $00–7F is private and $80–FF is shared, 64 bytes each. Even addresses hold the high nibble, including [FE/FF](../references/pif-sm5-rom/pif.sm5.asm#L26-L39) for the final command byte.

**Arbitration.** The [grant trace](evidence/sram-grant.csv) runs south from (13955,7081) to the D6 junction at (13953,18180). Every span has at least 97.6% center support on both metal scans. The continuation to MLD6I.out shares the MH6R.d and MLRCN.in1 net. The neck near the southern crossing is inferred. MLD6N and MLD6I give `grant = MLD6R.d & MLD6R.hi`. The current D arm reaches the [SM5 contact](evidence/polling-gen-feeds.csv) at (11660,8158). MLD6R samples on the inverted PL clock. S4S16720 and S4S16779 provide separate complements for the row and column gates. The [firmware handoff](../references/pif-sm5-rom/pif.sm5.asm#L439-L469) writes P14 and halts. The switching delay and holdoff during this handoff have yet to be established.

**Row decode.** Each RIB gate computes `~((top & B) | (grant & C))`. The five outputs run north through the staggered contacts at x18249, 18341, 18433, 18525 and 18619. The [feed survey](evidence/sram-feeds.csv) follows each branch to the two polarities entering the aisle. The [contact survey](evidence/sram-contacts.csv) distinguishes 126 collars from 44 plain crossings in 17 bands. At the collars, the two horizontal flanks are brighter on average than the center. All 44 controls show the opposite sign. Adjacent rows can use the same collar. From west to east the pairs change member every 16, 8, 4, 2 and 1 rows respectively. Row 0 has tracks 2, 4, 6, 8 and 10. Row 31 has 3, 5, 7, 9 and 11. Each two-row body drives an upper and lower access stripe on its own side. The [64 word-line ends](evidence/sram-tips.csv) span sixteen sites per arm.

- With grant low, RBI1–4 restore the four SM5 inputs at x9873, 9903, 9981 and 10012 near y12745. The fifth arm runs separately via (12912,7469), y19411 and x7043 to (7323,17151). This arm has one fewer inversion.
- With grant high, RIB1.C runs north to y6976 and west to the p rail at (15828,7045). This selects the shared half. RIB2–5 reproduce counter bits 5…2 from ML6/4/3/1R.lo. With the proposed series n discharge and restored word-line polarity, the physical row is `16 × bank + 15 − (count >> 2)`, where shared is bank 1 and `count = 63 − b` for byte offset b. This puts private rows above shared rows. The order of the contacts is measured. The discharge polarity, release path and resulting absolute assignment of the two halves are inferred.

**Column decode.** ML5R.lo and ML2R.lo feed S4S19223 and S4S19316 via the MLRI6 and MLRI7 branches. Two more pairs at x19408 and x19500 take core inputs via x12890 and x12866. In each four-term tree the fast literal alternates and the slower one changes after two NAND gates. S4S16928 and S4S17144 are AOI22 gates. S4S17340 and S4S17530 each include a west restoring pair at x17314 and x17501 respectively, giving ten-device AO22 gates for RAM_sel2 and RAM_sel3. The proposed SI column select is `3 − (count & 3)`. The [32 paired switches](evidence/ram-columns.csv) select column `3 − select` in the west and `select` in the east. For example, SI byte 0 would select row 16, west column 3 and east column 0. Byte 63 would select row 31, west column 0 and east column 3. [Address enumeration](evidence/stage4-address.csv) retains the alternative bank and select polarities. The last two west term connections below the grant gates remain less certain than the literal contacts.

**Data paths.** Each RAMX pair links a pair of bit lines to the [folded A and B collectors](evidence/ram-mux.csv). Each collector serves four columns and one RS lane. The [input paths](evidence/sram-feeds.csv) follow the latch arms to their lower-layer entries between the flanking contacts. The [returns](evidence/sram-outputs.csv) run to the boot bank. The companion and MX contacts are distinct. Their pairing at the bank supports a switched read path through MX to the SI parallel inputs. A permanent short would bypass the boot selection.

| SI bit | RS | Proposed write source | Companion | Bank contact | Adjacent read arm |
|---|---|---|---|---|---|
| 0 | 0 | MLV8L.hi | WY_N8 → WY_S8 | 8741,20899 | WY_S9 → MXA1 |
| 1 | 1 | MLV7L.hi | RAM_w2 | 8219,21186 | WY_S10 → MXA3 |
| 2 | 2 | MLV6L.hi | RAM_w4 | 8266,21473 | MXA4 |
| 3 | 3 | MLV5L.hi | RAM_w6 | 8310,21756 | MXA6 |
| 4 | 7 | MLV4L.hi | RAM_e7 | 8357,22043 | MXG1 |
| 5 | 6 | MLV3L.hi | RAM_e5 | 8403,22329 | MXG2 |
| 6 | 5 | MLV2L.hi | RAM_e3 | 8451,22612 | MXG3 |
| 7 | 4 | MLV1L.hi | RAM_e1 | 8497,22898 | MXG4 |

The core has four reflected lane pairs, RS3/4, RS2/5, RS1/6 and RS0/7. Each has two arms on RAM_e8…15. The tracks turn on the east rim then run west to the SM5 fan near x10627–11055. The lower address arm at S4S19595 passes the (12837,19342) elbow. PU4_z turns one pitch west at (12814,19318) and returns north at (10381,19314). The S4S19595 arm continues west to (7190,19342) and reaches the SM5 contact at (7289,18100) via (7220,18421). The [switch model](devices.csv) assigns the even-numbered RAM_e arms to the write inputs and the odd-numbered ones to the shared read returns. These directions are conditional. Each A/B pair spreads out just above the mux. In group 0, column 0, the B arm turns at (15838,5613) toward x15865. A turns at (15890,5625) toward x15939. Their [north caps](evidence/sram-tips.csv) are at (15864,1950) and (15938,1950). The bit-line paths interpolate between registered cell positions. The [collector survey](evidence/ram-mux.csv) records the four switch taps, the separate vertical drop and the two return forks for each group.

**RS control routing.** Both metal views show the western run from MLHSA at (19703,6887) toward (18743,6889). MLHSB starts at (19812,6908), changes tracks near (18898,6913) and reaches (18040,6982). The etch separates the lower approaches from the MLHDV turn at (18017,6610). The y6190 and y6566 tracks stop or change at the aisle. Tracks near y6273, y6343, y6367 and y6521 cross it. Across x17900–18999 the longest low-contrast gap at y6190 is 88 pixels on native metal and 79 on registered 20× metal. The four proposed shared tracks have gaps of at most 5 pixels in either view. For each column of the aligned (17900,5550,1300,2030) crop, the peak within ±4 pixels of the track must exceed the mean of the two flank minima at offsets 7–13 by 15 levels after normalizing each metal crop to 0–255. This supports two byte-wide pairs in addition to the local nibble arms. The assignments from the approaches to the inverter pairs and the final RS switches are **provisional/inferred**. The added switch centers are projections within the repeated forks. The photographs establish track positions more securely than transistor count or switch order.

| RS pins | Source | Proposed function |
|---|---|---|
| IN3/4 | S4S20005 → RRTL0 pair 0 west, S4S20284 → RRTR0 pair 0 east | Core write and complement |
| IN5/6 | MLHSB → RRTL1 pair 1, y6367/6521 | SI write complement and true, all eight lanes |
| IN7/8 | MLHDV → RRTL1 pair 0 west, MLHDT → RRTL0 pair 1 east | Core read and complement |
| IN9 | MLHTY west, MLHVY east | Access high, precharge low |
| IN10/11 | MLHSA → RRTR1 pair 0, y6273/6343 | SI read complement and true, all eight lanes |

**Access and direction.** In each return pair, `tap` is the first inverter drain and `ret` the second. The SI NAND outputs are active low. The tap of MLHSB's pair selects MLV and enables the differential write path. The tap of MLHSA's pair enables the inverted A return to BPL, where a second inversion restores the SI byte. Either SI strobe isolates the core return. The write branches are open during reads even though IN9 is high. With IN9 low both collectors precharge and the output arms are isolated. The switch simulation uses a weaker stacked sense discharge than the differential data source.

**Nibble controls.** S4SB20090 and S4SB20369 have parallel p contacts and a series n strip sharing the ground end with the neighboring NOR. Their common input reaches MLHZ_w on y7406. Their other contacts are T at (20094,7499) and V at (20366,7474). The NOR outputs give `!MLHD_neighbor & !RIB_base & T` and the corresponding V term. S4S19177 inverts MLHD_common, so these write strobes exclude the MLHDV/T read strobes. With MLHD_common low, MLHDV gives `!V = T` for RS0…3 and MLHDT gives `!T = V` for RS4…7. The core return senses the complementary B collector, restoring the even-arm data on the odd arm.

The AOI33 access gates take T and V at (20613,7498) and (20861,7477). Their restored arms turn west on y7029 and y7005. T jogs to (18672,6565), crosses the bridge to x18565 and runs north to y5800, ending west at x18236. V returns through the doubled collars at y6889 and takes the neighboring x18596 path toward the east row bank at y5627. The precise split between row selection and local gating remains inferred.

**Enable and test paths.** WD2 → WD1.out → S4S19133 supplies the two phases of SN1_in0. MLHDV goes west at y6934 toward RRTL1. RAM_e2 passes between that run and the RAM_e3 elbow at (19907,6888). MLHDT turns west at y6840. On SI grant MLHZA → MLHZY selects H9 idle and both MLHTY/VY emit `H9_idle & (MLHB_lower | MLHA_lower)`. On core grant each passes `MLHZ_f & lane_data`. MLHSA/B qualify MLHBZ and MLHAZ respectively. Outside the SRAM window the H9 feed is obscured by the stain at x19779 y22470–22730. Its continuation from MLH9LY to MLHZA.in3 is **provisional/inferred**.

WJ1I.out carries `EP_f = TEST1 & TEST0` to S4W3081.in2. The other input shares EIO5B control. The local NOR and S4W2977 inverter give their OR, which runs south via x14396 then west below the boot bank to the core near (5091,24978). The EQ1 return through JBEQ1Y reaches a pad contact beside EIO2 at (30272,4006). A gap in the x15463 metal separates its east turn at y8072 from the WM3_low contact at y8040. The tee at (15462,7084) carries WM3_low north to S4W3787, which drives PN4_arm. The [fanout check](src/sram.py) starts independently at WIQ and WIR, traverses every modeled combinational output and stops at state elements, opaque cells and external terminals. Neither path establishes a test override of the bank tie, the RIB grant or the RS strobes. There is no demonstrated direct test access to either half. Indirect effects through the SM5 or clocked state remain possible.

The [69 reviewed segments](evidence/sram-segments.csv) have no physical obstruction in the SRAM window. The five weak storage-site matches in the array survey and the external H9 stain are separate observations. Solid cell drawings mean that the ledger has a switch model. They do not prove the unobserved electrical assignments.

- **East neighbors.** The two groups of four comparison lanes at x21555 and x21950 converge on S4F5302 and S4F5638. Their joint result feeds S4E5374. See the [operand and return paths](#northeast-registers-and-east-of-ram-comparison). A connection to an SRAM collector has yet to be demonstrated.

## CONTROLLER

**Channel and transfer control.** The [SM5 channel loop](../references/pif-sm5-rom/pif.sm5.asm#L841-L866) writes P10, reads it back and counts down. PV3…5 feed PHM3…5R. Their buffered phases feed the 01 decoder and the MD0 readback arms. The [nine register surveys](evidence/controller-registers.csv) cover PHM3…5, PHU/V and PH1/3/4/5. In each one the master bus enters the lower inverter, the lower control drain returns to mf and mn, and lo returns to sn. The high level on the ten short control arms of PHM3…5 and PHU/V is inferred from the rail side.

**Bit selection.** PH1X reaches the H inverter and PH1Y appears to supply the adjacent T inverter. H and T select the PD3…6 terms in [polling generation](#polling-generation). 04G04 qualifies the zero and both terms at [PWCL](evidence/controller-cells.csv). Its three gate crossings share the center return. The n-side spur is separate. PWCX and the double inversion through JB20771_18429 and PWCY give opposite phases at SW6 and SW8. PWQ4R.lo also reaches JB26357_18297, whose west arm appears to continue to PSXA.in2. At x24007 the break between y19358 and y19411 rules out a direct PH2Y → PH2T connection. The lower arm joins PH5X.out through the PST stain at PH2T.in2.

**Request and readback.** In lanes 4…7 the path runs PU → PJ → PK. Each PK.hi reaches input 2 of its JBPJ pass pair. The other input takes the local PJ set complement from T. The selected value reaches the request NAND and returns through T and S. The other NAND input appears to reach WAI through PJ_ctl. The PJ copies enter MD7 in order 7…4, so PJ4 corresponds to [P4.3](../references/pif-sm5-rom/pif.sm5.asm#L605-L620). The readback path and the [write of zero](../references/pif-sm5-rom/pif.sm5.asm#L1341-L1357) leave the select polarity and capture phase uncertain. The four spare inverters on PJ4…7_set_n (JB22532_23743, JB22532_20802, JB21634_23743 and JB21642_20662) each end at a local drain bar.

**Serial path.** EIO1Y feeds SD4R.d. The sixteen stages shift from SD4 down through SC, SB and SA to SA1R.hi → EQI. Each parallel input fans out to a V gate and an H gate. V returns through K to the stage's auxiliary input. H reaches the two control gates. The read arm also couples these banks back to the polling registers, for example SA1G → PH1R.ctl_a/b and SA1J → PH1R.aux. The AB/CD select fork runs north at x26744. The stripe at y17548 continues across x23950…24280 to x14668 and then north to the M3 pad arm at (9220,4133). All four select loads share the pad net.

**Evidence and limits.** Of 536 cells, 529 have clear internals. Etched repeats identify MLB4R and PWQ4R as reflected 01C1 registers, MLBJ/K as an opposed 01B1e pair and MLJB, MLJK and MLJO as 04U2, 01W3 and 01A3 layouts. See the [placement reviews](evidence/cell-reviews.csv) for the obscured contacts. The [segment review](evidence/controller-segments.csv) preserves 194 original chords and their bends. The 47 obscured intervals and three additional crossings on MLJB and Q2 now have solid routes. The [feeds](evidence/controller-feeds.csv) and [outputs](evidence/controller-outputs.csv) distinguish the following assignments. PWQ4R’s outer contact at (21244,24124) runs to PD6A and the inner contact at (21151,24217) returns to PWQ4M. The reflected low/high assignment remains **provisional/inferred** beneath the y24240–24560 bond shadow.

| Previously open | Traced peer | Inferred peer | Peer through stain | Peer across obstruction | Pad M3 | Inferred supply | Physical stub |
|---|---:|---:|---:|---:|---:|---:|---:|
| 131 inputs | 50 | 53 | 10 | 4 | 4 | 10 | 0 |
| 39 outputs | 16 | 5 | 0 | 3 | 0 | 0 | 15 |

The weakest candidate joins include the PH4S/PHBZ/PHDO branch to PYHV across the gap at x28011 y15978…16073 and the folded arms west of PH2. The model includes these as **provisional/inferred**. At the PST stain, PH4S.in1 shares PH5X.out with PHRQ.in4. PH4M.in3 and PHRQ.in2 follow the southern PWCX.out branch. PH4_b1, SB1_parallel, JB23268_19980.in3 and JB23271_19210.in2 share PH5Y.out with the WM5 return. The [polling-generation survey](#polling-generation) identifies the SD1 and EE1 tracks separately.

## POLLING GENERATION

**Channel and bit selection.** The [firmware loop](../references/pif-sm5-rom/pif.sm5.asm#L841-L866) writes channel 4, reads it back and counts down. PHM and column 01 decode the channel. The generator also selects a bit within the transfer. Four staggered turns at y18325–18394 connect PWQ1R.hi, PWQ2R.hi, PWQ3R.hi and PWQ4R.lo to PD3A…PD6A.in1 in that order. T from JB23263_20916 and H from JB23263_20838 reach the second and fourth inputs. Thus each restored PD result is `(PWQ tap & T) | (in3 & H)`. The fourth tap also drives JB26357_18297. The SM5 contact at (10547,12193) serves both WZF.in1 and 03R6.d. The 01F4.in2 contact at (25133,15676) follows PSTX (PSW_c, u1033). PH2X (PSX_a, u1126) reaches 01F5.in4. The D2/F2 pair shares c3_hi and D3 uses c1_lo and c1_hi.

**State and clock.** 03R3.lo drives 04G03.in1. 04R2.hi supplies both 04M1.in3 and 04M2.in5 under the 03G13 clock. If C complements f2 and P complements Q, simultaneous capture gives a [bidirectional Johnson counter](README.md#what-changed). U advances, W reverses and V holds. The clock continuation across y13506–13744 is **provisional/inferred** from the [independent metal profiles](evidence/polling-gen-overlaps.csv). The [two inverter pairs](evidence/polling-gen-buffers.csv) have different consequences. RCKY → JB20753_16311 → JB20752_16244 preserves polarity at PL3R…PL6R.clock. PWCL → PWCX drives SW6, while PWCL → JB20771_18429 → PWCY delivers the opposite level to SW8 and lanes 5 and 6. The [enable](README.md#column-04-and-the-two-western-control-outputs) is `!(04R2.hi | (04R3.Q ^ T))`.

**Eastern chain.** EE5I starts with `G36 & G69`. Follow EE4…EE1, EM4…EM1, EW1 then EW2. At each stage the AOI22 gives `A = !((in1 & G08) | (in3 & (G08 ^ G36)))`. The NOR and inverter accumulate `I = A | previous I`. U1_28946_15506 drives the fourth input of all ten gates. G08 on the second inputs and the SC2J return to EM2R remain **provisional/inferred** where metal passes over buried elbows. [Register landmarks](evidence/polling-gen-registers.csv) locate the master stripe, lower inverter and slave return on eleven eastern registers, MBR and PH2R. The register loops do not establish the external enable timing.

**Four data paths.** PN3Y…PN6Y feed the PL master switches. Each master drain returns to its first inverter. Its lower control drain supplies the hold path. The slave sense nodes reach PF3Q…PF6Q in order. This puts the PF copies used by PN and PD downstream of the PL storage stage. The [four register fits](evidence/polling-gen-pl.csv) add 22 switches per stage beyond the original eight clock and data switches. These fits establish the local paths. The operating level of the common control strap and the capture edge still need independent confirmation.

**Clock, control and data.** The [native scan profiles](evidence/polling-gen-profiles.csv) separate the two turns on etched row 6104. The west arm of 03G14.in1 appears to reach the WZ clock. The east arm appears to take 04G18 through the MF branch to 03R3…6.control and 04R1.control. The intervening data lane feeds 03R4.d and 04R1.d from the SM5 contact at (8345,16141). The processor-side direction is inferred. 01C2.d reaches JB23264_20761 and 01B6e.in2 reaches the pad fork at (4032,6982). The pad number remains unassigned. MLD6R and MLD6N share the SM5 tap at (11660,8158). Eight MX inputs reach successive ROM peripheral drains. MLHBUN and MLHARN meet the bank control stripe at (8998,23324). The ROM contacts alone do not establish read direction.

**Conditional joins.** The electrical ledger marks these routes **provisional/inferred**. PYWI appears to supply SW1 and PHLQ through the buried link at x25670. PHCJ appears to drive PH4N across the PH4 data elbow. PHWJ reaches the joint PH1U and PH4A input through two faint rail legs. PX5B appears to take the PHV1N drain. The weakest local link is PX5H → PX5I. Only 8 of 16 etched samples exceed a contrast of 10. If that link conducts, 01C1 selects one half of lane 5 and lanes 5 and 6 cannot request a set together. PY5C ends at (27027,16414) with no facing contact.

**Trace limits.** All 518 [cells](cell-reference.md#polling-generation) are modeled. Of 413 [original dashed segments](evidence/polling-gen-segments.csv), 409 have clear geometry. The three near (24050,17530) and one on PHV_alt below y18640 now continue through the stains. The [inputs](evidence/polling-gen-feeds.csv) and [outputs](evidence/polling-gen-outputs.csv) record the local aliases and joined nets. The nine polling returns account for 93 recovered loads, the EE straps for five and the EM sense contact for one.

| Direction | Pins | Modeled peer | SM5 | ROM periphery | Local supply | Pad | Physical stub | Obstructed | Unassigned |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Input | 1,113 | 1,096 | 5 | 9 | 2 | 1 | 0 | 0 | 0 |
| Output | 588 | 563 | 0 | 0 | 0 | 0 | 25 | 0 | 0 |

**Site 12 · polling returns.** PH1Y already reaches eight loads on u1147 above the stain. The other nine returns follow four upper elbows interleaved with five lower rings. The etched staircase fixes the order of the faint metal tracks across the oblique band. The two western returns keep that order at the PST stain near y20100.

| Local net | Turn in 50× pixels | Driver | Recovered inputs |
|---|---|---|---:|
| 12/u963 | 23982,17500 | PH5Y.out | 10 |
| 12/u985 | 24007,17756 | PH5X.out | 12 |
| 12/u1007 | 24029,17478 | PSTY.out | 9 |
| 12/u1033 | 24052,17733 | PSTX.out | 8 |
| 12/u1056 | 24076,17456 | PH3Y.out | 12 |
| 12/u1077 | 24099,17710 | PH3X.out | 11 |
| 12/u1100 | 24122,17433 | PH2Y.out | 9 |
| 12/u1126 | 24145,17687 | PH2X.out | 10 |
| 12/u1172 | 24191,17663 | PH1X.out | 12 |

**Sites 15–16 · sense and control.** The sense jog from (28224,11186) to (28215,11143) joins EM1R.hi to EM1Y.in1. At y14400, the ordered continuations are SC4G.out → EE0R.ctl_a/b at x28461, EE1Y.out → SD1V/H.in1 at x28508, SD1J.out → EE1R.aux at x28530 and SD1G.out → EE1R.ctl_a/b at x28554. The four parallel tracks cross the same stain without changing order.

## POLLING READ/IN

The [segment review](evidence/polling-segments.csv) covers 279 dashed segments wholly inside x14500–19300 y9000–18500 and 37 crossing an edge. Each row preserves the original endpoints. Contrast statistics measure the original chord. Follow the intermediate points in `via` for corrected bends. The three ER5/WM3 spans and the MD common feed continue through stains. Solid paths include inferred intervals. Consult the [pin links](evidence/polling-links.csv) for electrical qualifications.

The [315 cells](cell-reference.md#polling-readin) have 585 input pins. Modeled cells drive 458, including WM5M.in2. Another 98 reach SM5 contacts, 12 share the M2 pad arm, and 17 reach five local source stripes with inferred supply polarity. The [input routes](evidence/polling-feeds.csv) run from the load toward the source. The [output routes](evidence/polling-outputs.csv) run in the opposite direction. Both tables retain the local net name and the net used in [connections](connections.csv).

| Former crossing | Nets | Pins | Modeled source | SM5 contact | Pad | Obstructed |
|---|---:|---:|---:|---:|---:|---:|
| North | 16 | 81 | 7 | 8 | 1 | 0 |
| West | 25 | 31 | 0 | 25 | 0 | 0 |
| East | 11 | 25 | 10 | 1 | 0 | 0 |
| South | 5 | 11 | 0 | 5 | 0 | 0 |
| **Total** | **57** | **148** | **17** | **39** | **1** | **0** |

**Read and write paths.** PR2.hi, PR1.hi and PR0.hi branch to PV1, PU3 and JBPU8N respectively, sharing the MD2, MD6 and MD3 samples. The companion RC4, IO5, IO3 and IO7 readbacks reach PV2, PU1, PU2 and PU8. NE28615_4906 drives PV8 through the inner U on y9217. The outer U on y9193 carries the PV8 return. S4W3702/3787/3871/3955 drive PN3/4/5/6_arm in order. PWL1K–4K drive MD10F.data0–3, tying the four selector copies to the [firmware receive path](../references/pif-sm5-rom/pif.sm5.asm#L909-L977). The P1 assignment follows the row order and nibble width.

**Processor contacts.** The shared a, b, d and e tracks reach (5593,10942), (12029,5895), (12029,5864) and (12062,12034). These nets also feed MX and the northeast gates. The MD10, MD9, MD8 and MD7 row inputs reach four neighboring contacts at x10128 on y14180, 14210, 14241 and 14272, respectively. Their elbows at x12745, 12768, 12791 and 12814 turn west on y19249, 19272, 19295 and 19318. The MD6, MD5, MD4 and MD3 inputs reach (4593,12724), (4593,12747), (4593,12771) and (4617,12791). PU4_z shares the MD7 contact. The west branch of WY5_data and the tee on EZX_in4 pass over the MLRO4 decoder lines and turn west below the boot bank to (5776,25247) and (5714,25247), respectively. The processor logic behind these contacts remains outside the gate model. ET_b reaches the M2 pad arm at (9305,4086).

**Loads.** Of the 24 previously unpaired outputs, 13 reach modeled inputs, three reach pad controls and eight terminate physically. All six return inverters reach pad contacts. Of 329 outputs, 312 have a modeled load, nine reach pads and eight end in stubs.

| Source | Destination and interpretation |
|---|---|
| PV8Y, PU8Y, PU2Y, PU1Y, PV2Y | NER0–4 D approaches in order. The first pair shares PR0 clock and the other three share PR1/2 clock. WAI reaches the separate auxiliary inputs. |
| JB15195_16142, JB15196_15856 | MLHZA.in1 on MLHZ_f and the west gate of S4E5283, which drives S4E5330. |
| JB16380_9894, JBSN2, JB15194_14025 | R0, M1 and IO26 pad controls. M1 package assignment remains provisional. |
| EP3, EQ1, EQ3, ER1, ER3, WH5 | Each drives a separate return inverter. Their outputs reach R1, two separate contacts beside EIO2 at (30272,4006) and (30559,3982), the two read controls and a second IO26 control respectively. |
| PV1Y, PU3Y, JB18844_14926 | The first stops below the north rail. The other two end beside populated rail crossings without a contact or continuation on the etched layer. |
| WJ4I, WYB, WZG, WD0, JB16379_11886 | Two west spurs at x16325, one south spur at (17989,16297) and two isolated drain bars. The three scans show no second landing. |

**WM5 return.** WM5M.in2 follows `east/WM5_high` through (15203,17482) above the clock stripe. Faint metal at x23959…24142 on y17500–17501 aligns with u963 and reaches the tee at (24933,17501). Its east arm turns at (27275,17504) toward SB1V.in3 and SB1H.in1. The south arm follows the PST crossing at (24919,20223) to PH5Y.out at (24923,24171). The three loads and u963 share `east/PSW_b`. The [input walk](evidence/polling-feeds.csv) records both stained intervals.

**Local controls and qualifications.**

* ETX, EUX, EVX and EZX reach EP5, EQ5, ER5 and WH7 through adjacent restoring inverters. The WM2, WM4 and WM3 restorers reach EP4, EQ4 and ER4. EIO3Y reaches ER2.in1 via read_feed. EUX.in5 at (15819,11330) runs via (15815,17000), (14274,16995) and (14275,15458) to the SM5 contact at (12337,15459). There is no intervening WYU5 inverter.
* EIO5Y reaches SN1I, SN1M and both select loads of WM2–WM5. At x15488 y9764–9772 the L2 center exceeds the flank mean on all nine cuts on 50× metal and etch, but only three on 20× metal. PH2Y reaches WM2M.in2 along the SA2 trunk at x17194. See the [fixed probes and controls](evidence/polling-probes.csv).
* WYH.in1 follows x16301 to y15044, steps west to x16279 and reaches WJ1I.out at the y15179 tee. This gives `WT_side = EP_a | EP_b | EP_f = TEST1 | TEST0`, consistent with the separate WY_any path.
* The four short laterals to WD1's SN1_in0 at (16703,11459), (15125,11514), (15122,13541) and (15118,15588) are **provisional/inferred**. At ET3, EU3, EV3 and EZ3 each contact is brighter between tracks than the two neighboring controls on all three scans. The margins are small at ET and EU. Joining these contacts gives one-hot selection and accounts for eight loads.
* MD1F.data0 and data2 join beneath ME3 at x16917 with no ME3 via. The stripe doubles back via (16718,12166) to MD1N.in1. A fixed-low tie at the adjacent MD1I source (16567,12196) is **provisional/inferred**. It would park this row inactive.
* WZF.out runs south to y16909 and west to x16798, turns north and returns to (16046,13707) at MD10D.in2. The final gate approaches under the west stain remain **provisional/inferred**. MD10D.d and in1 trace back to (10128,14180) and (12139,5926). WZF.in1 and 03R6.d share the core tap at (10547,12193). A gap separates this branch from c1_lo.

## Phase 3A · physical routes

**Read array.** The [select fingers](evidence/east-routes.csv) and [populated arms](src/phase3a.py) place two contacts on each select. Upper/lower on the left feed ME1/0, upper/lower on the right feed ME2/3. The MD4 and MD8 center straps at y12766 and y13446 reach the decoder source stripe at x16618. They share MD_return. VSS and series n-channel operation are inferred. MD10 has four arms below MD9. Its common feed is obscured by a stain at x16285–16405 y13660–13800. The straight continuation to (16338,13809) is **provisional/inferred** from the etch.

| Physical row | Populated ME bits | Port attribution and evidence |
|---|---|---|
| MD0 | 0,1,2 | P10. PHM5J/4J/3J feed PV5/4/3 and turn north at x17101/17124/17147 to the read gates. |
| MD1 | 0,2 | Shared stripe to MD1N. Low tie inferred. P14 attribution unproved. |
| MD2 | 0,3 | P9. RC drive readback and PR2.hi. |
| MD3 | 0,3 | P8. NMI readback and PR0.hi. |
| MD4 | 2,3 | P7. MC1 and MC2 carry the SI fields. |
| MD5 | 0 | P6. MBJ feedback shared with MX. |
| MD6 | 0,1,3 | P5. DIO and DCLK readbacks, PR1.hi sample. |
| MD7 | 0–3 | P4. PJ7…4R.hi via four small/wide inverter pairs into PU7…4 and the four MD7 gates. PJ4 gives bit 3. |
| MD8 | 2,3 | P3. PJ complements → PHWQ → JB22527_22494 → MF_high and 04G18 → MFI → MFJ. The independent MD7 return separates error type from busy. |
| MD9 | 0,1 | P2. PHUJ and PHVJ on nested copy forks. MD9 shares PV6_z. |
| MD10 | 0–3 | P1 inferred from order and width. The four data paths cross x19300 at y16938, 16961, 16984 and 17007. The four paths terminate on PWL1K–4K.out respectively. |

**Core receivers.** ME0/1 turn south at x7215/7578 and reach (7294,8048)/(7602,7987). ME2/3 reach (6922,8148)/(6969,8210) after the y7113/7090 approaches. The four drain straps turn back north. The two [mirrored inverter banks](evidence/stage4-matches.csv) match at 0.947 on native metal and 0.897 on etch. The y6766 windows are active. S4M7939 contains a strapped group with a lower return at (7950,6982). S4M8430 contains two combs at y6820/6905 extending toward S4M8659. The ME tracks bypass these groups. S4M5431.out turns at (5454,7205), runs east on y7183 and ends at (8276,7137) between the two ME0 contact triplets.

**Write controls.** MD7N.in1 at (16211,13268) runs through (16209,16499) and turns east at y16676 to PU4_z. The [six read and write paths](#readback-and-write-qualification) distinguish the common address from the feedback and bus controls.

**Button and interrupt candidates.** The pin 27 electrode enters the folded strip at (2452,9568), beside the clamp banks and bias gate. The inner end at (3206,9585) drives the opposed IO27R receiver pair. Pin 27 receiver → (4281,9990) → (4278,4208) → (14568,4211) → (14570,1678) → (21483,1680) → (27519,4250) forks to PR0.d and MLHETI.in1. PR0.hi reaches MD3 bit 3. WTB.in2 uses the adjacent elbow (14591,4234). Neither that stripe nor tap6 is the button.

Pin 27 → IO27R → MLHETI → MLHETY reaches NEU2. MLH21 → MLHEFI → MLHEFY reaches NEL2. MLHERY ends on its isolated drain at x25465. The MLHER_n branch takes the inner x25760 lane. JB15195_16219 drives the y7396 control shared with S4E5374.in4. NE25450_7451 returns the complementary level at y7419, crossing MLHERY without a contact. The two rows have opposed timing taps. NE25116_7095 and NE25124_7451 return along y7372 and y7728 to NEUN and NELN. Each NAND also takes the short section-0 arm. In the proposed model its exit inverter gives `U0 & !U2` or `L0 & !L2`. On y7372 the metal joins x25094 to x25124 and breaks before x25156. The lower copy repeats this at (+8,+356). The three folded stages in each row show the same return pattern. With two inversions per stage the model requires persistence over two samples. No alternate tap was visible. The storage polarity, sampling times and behavior for single-cycle pulses remain unverified.

NEUINV takes x25783, y7937 and y8915. NELINV leaves south to y8043 and turns via (22683,7996) to y8962. Both tracks are obscured by the stain at x22460–22590 y8860–8970. A separate PN control passes between them at y8938. The three straight continuations are **provisional/inferred**. West of the stain the upper route rises at x12774, returns via (4664,5694) and enters the core edge at y6687, then turns north at (9926,6691) toward S4NB9921. The lower rises at x13724, returns via (4641,5671) and turns at (8789,6713) to y7090. It turns up into S4MB10000 at (10183,7090). The y7113 descent at x10360 is independent.

**SM5 gate groups.** The [three-layer comparisons](evidence/north-cells.csv) register both halves of 14 folded bodies against the NEU1 section at (24924,7092). Each proposed pair has ten p and ten n switches. Four control contacts are distinct. Their timing and keeper order remain inferred. Five staggered combs have an isolated end finger and a four-gate series path on the n bank. The complementary p bank gives the proposed function `!(IN1 | (IN2 & IN3 & IN4 & IN5))`. The two IRQ approaches enter separate combs at S4NB9921 and S4MB10000.

**North feedback.** S4N9319 combines the three inverter returns from S4N8639, S4N8920 and S4N9137 with S4N9267. Its metal runs west from (9333,6524) to S4NB7504.in3 at x7603. The poly bend from (9000,6618) to the x9124 gate crosses that metal without a contact. The shared input to S4N8680, S4N8792, S4N9009 and S4N9197 instead follows y6618. The source assignment to S4M8430 via (8470,6798) and the short neck at x8659–8691 is **provisional/inferred**. S4NB7504 has a sixth finger at x7511. The proposed two end fingers take S4M7741 and S4M7895. Its inverter S4N7442 turns east at (7451,6478) toward S4NB7705.in2. The buried end order and adjacent S4M8038 branch are inferred.

**North register returns (SCC #12).** On 50× metal and both 20× views, S4N7173 has three gate fingers. Its drain reaches the single S4N7269 inverter pair near (7279,6331). The short strap along y6209 reaches the first of the two NOR fingers at x7336 and x7367. S4N7317’s drain reaches the single S4N7390 pair near (7403,6309). The drain at (7420,6393) steps east near y6501 to (7450,6618). The metal continues east to (8052,6618). The adjacent contact at (7426,6618) runs west to x7312, up to y6524 and west to the S4N6833 branch at x6869. The two folded input landings at S4MB8119.in2 and S4MB7412.in2 are **provisional/inferred**.

S4M6741 has eight paired stripes. Its drain bar reaches the separate S4M6990 inverter at (7000,6918). No contact joins the proposed x7016 descent to the y6524 line, and no westward elbow reaches x6977 at y6688. The south finger near (6970,6974) leads to (6977,7090). Its metal runs east to x7395. The same return has contacts at (7395,6594) and (7396,6478), with S4N7173.in3 still on (7256,6478) and (7256,6125). The y6594 arm runs east to x8183. The buried link to S4MB8119.out via y6640 is **provisional/inferred**, as is the assignment of the southern finger to in1. S4N7008.in1 follows the separate westward y6594 arm from x7039 toward x5716. This model places a folded storage stage in the return and removes the five-gate combinational cycle.

S4M7939 is a lower-confidence strapped NAND3 proposal. The collar at (7999,6798) and lower return at (7950,6982) take the same comparison lead. The adjacent inverter uses the drain, with no proposed gate short across x7904. The comparison tracks run on y7486 and y7509, turn at x10962 and x10985 and meet the [S4EB4860 and S4EB5076 arms](evidence/cic-feeds.csv) toward (4960,24898) and (5030,24473). S4M8430 has a separate end gate at x8562. Its AOI31 output feeds S4M8659, a distinct NAND2. The two westbound arms use y7692 to x6499 and y7669 to x6568.

The MLHETY branch at NEU2 runs through (24561,8869) and (13771,8861) to (11923,5719) and S4N11883.in1. The interval x22460–22590 at y8869 is obscured and its straight continuation is **provisional/inferred**. The MLHEFY branch at NEL2 uses (22738,8985) and (12820,8978) and returns via (4526,5554) and y7276 to S4M6304.in1. The y8985 stripe survives just below the stain.

**Rim.** Four drive tracks reach pin 3 via (13115,19621), pin 5 via (14487,25599), pin 7 via (14557,25694) and pin 4 via (14463,25576). Adjacent bank exits feed separate readback tracks. WTA and WTB feed S4M12085 and S4M12210, then WTC. S4M12327 restores its output to IO25P via (14258,6081), (14257,4259) and (4278,2940). The short drain assignments remain inferred. The lower elbow at y6104 belongs to tap6. Pin 5 sense returns via (14510,25622) to PR1.d.

**RC timing.** At pin 4 the x3798 sense track passes under y25710 with no contact and turns east at y25687. It reaches PR2.d via (14440,25553). PR2.hi drives MD2 bit 3 → ME3. The drive at (3698,25933) enters the RC4R control pair and returns to the RC4E n doublet. The two RC4W p doublets take their bias from the outer rail. The common electrode RC4PAD returns through the fold at (4329,26782) to RC4L. The [pad model](src/pad_edge.py) represents the fold as a resistor of unknown value. [Firmware](../references/pif-sm5-rom/pif.sm5.asm#L1631-L1646) writes 1, increments $68:$69 until P9.3 rises, then writes 0. The drive polarity, receiver threshold and RC time constant remain undetermined.

### Block I/O

The [boundary ledger](evidence/stage4-boundary.csv) distinguishes the firmware contract from modeled strip crossings. Coordinates on unlocated ports identify search anchors only.

- **RAM** — RIB_top/base, RBI and SI count → row selection. Low byte-index pair → four selects. MLV8…5 and MLV1…4 → west and east lanes respectively. Companions → possible MX return. SM5 ↔ high/low nibbles.
- **Joybus** — P0 TX, P1 RX, P2 transaction/reset, P10 channel write/readback. MF_high and MFJ → MD8 → ME2/3 favor P3.2/3. The PJ4 return is independent of the P4 write acknowledge.
- **SI and interrupts** — MC1/2 → MD4 → ME2/3 favors P7 size/read. The MLHER_n branch and MLHEFY are candidates for [request and completion](../references/pif-sm5-rom/cmodel.c#L263-L271) into A, masked by P14.0. MH4 can also trigger the fall path. Pin 27 → P8.3 and B, masked by P14.2. Neither pending latch is traced.
- **Rim and boot** — P5.1 → 3, P5.0 → 5 → P5.3. P6.0 → inferred rewritable MB_x inhibit. P8.1/0 → 25/7. P9.0 → RC enable, 4 → P9.3. See the confirmed conductors and conditional bank assignments above.

## Die regions

| Block | x / y in 50× pixels | Firmware and pins | Evidence and remaining gap | Status |
|---|---|---|---|---|
| RCP SI | 14855–20400 / 19300–25200 | P7, P14.0 enables A, 9/11/13 | Ten continuous ML strips through y24850, with southern bus extensions. Q4 crossings inferred. Command inversion and MD4 to SME2/3 traced. P7.2 size and P7.3 read favored. IRQ A source and final memory enables open. | provisional |
| Joybus | 14800–29000 / 9200–16400, SE bank 20500–29000 / 18000–25200 | P10 select, P3.3 busy, P3.2 error, P4.3 type, P4 write acknowledges | PHM → 01 selects [paired channels](README.md#four-candidate-controller-channels). JBTX1–4, restored SN2 → M1, PJ pass pairs and eleven XNOR returns modeled. MD0, MD7 and MD9 share receiver address inputs. Final pad drives and capture timing open. | provisional |
| Timing and reset | WU/WV/WZ 5000–8150 / 20300–21680, WA x19485 y10717–13611, west and south rims | 9 → 1, 2/8 → 6, 27 → P8.3 and B, P14.2 mask, P8.1 → 25, P8.0 → 7 | WZ → IO1P/D and the button fork traced. The TMF model gives ÷8 on a common edge. Buried phase order, bond tap and final polarity inferred. | provisional |
| CIC | (1700,23800), (7400,28200) | P5.1 DCLK 3, P5.0 DIO 5, P5.3 sense | PR1 → MD6 and PU2/PU1 → NER2/3 drive paths traced. Pad bias and polarity remain inferred. | provisional |
| NE mixed logic | 21500–29500 / 4000–9000 | Polling, SI edges, MX → MB, byte comparison | NER clocks split 2+3. WAI is common. NER2/3 drive DCLK/DIO. Detector phase and comparison-bank function remain inferred. | provisional |
| Boot ROM | 9500–14100 / 21100–25100 | SI reads via 13 | [Decoded IPL bytes](README.md#boot-rom-row-selection) and ML page paths identify array. | confirmed |
| ROM lock | BRD x9256–9566, y20911, MLHF x8866 y23353, MB/MX x19485 | P6.0 set and clear | MBX can suppress normal ROM read while retaining the RAM override. MBR clock and MBJ → MX/MD5 traced. Write and hold conditions derived. MD5 reaches MXQ/MXG. P6 strobe phase open. | provisional |
| SM5 and program ROM | 4700–12500 / 5500–18900, ROM 5900–8100 / 20800–24600 | P0–10, P14 | [CIC/PIF layout comparison](../references/pif/cic-pif-comparison.png) and decoded program identify core and ROM. | confirmed |
| RAM | 15270–21100 / 1950–7330 | 64 B private + 64 B shared | D6 → RIB_base / MLHZ_e, five binary row pairs, four reflected column selects, eight RS lanes. SI forces RIB1 low. RS gate assignments and release phase inferred. | provisional |
| Port and IRQ interface | MD 16368–16920 / 11940–13844, core edge 5050–12400 / 6180–8260 | P0–10, P14.0/2 | MD0–10 and ME0–3 mapped. IRQ steering and write qualification remain conditional. | provisional |
| RNG | 2690–5010 / 25690–28800 | 4, P9.0 enable, P9.3 sense | Drive and sense separated. PR2 → MD2 → ME3 traced. Threshold open. | provisional |

| Read conductors | x6615–17347 / y7090–13809 | ME0–3 | Four independent routes to SME0–3. | confirmed |
| Reset sample | x4033–29249 / y1678–12607 | 27 → P8.3 | IO27_RX → PR0 and MLHETI, PR0.hi → MD3 bit 3. | confirmed |
| Lock feedback | x16699–26417 / y5004–13469 | P6.0 candidate | MBJ → MX and MD5, MBC → MBR.clock. | confirmed |

## Phase 2 / 3 open items

Phase 3A reduced the SI, Stage 3 and Stage 4 ledgers from 571 to 552 open entries (126 → 121, 121 → 118 and 324 → 313). The Joybus ledger separately fell from 1,230 to 1,206. These are net changes including newly identified sites. A remaining uncertainty in polarity, qualification or cell topology stays in the ledger even when its wire has been located.

Phase 3B reduced these three ledgers by 19 entries, from 552 to 533. SI fell from 121 to 120, Stage 3 from 118 to 105 and Stage 4 from 313 to 308. Joybus stayed at 1,206. All three formerly unreadable intervals have measured footprints. The E pair remains in Stage 4 with unresolved switch order.

The current ledgers contain 14 SI, 442 Joybus, 58 Stage 3 and 285 Stage 4 entries. These record electrical and timing uncertainties, provisional joins and physical obstructions. The graph has 4,254 proposed internal driver–load pairs. The [rim review](#rim-route-and-cell-review) counts pins separately from pairs.

**Physical obstructions.** The [18-site viewer](../views/PIF-obstructions.svg) retains the photographs, endpoints and covered cell outlines. No reviewed obstruction leaves competing drivers. The lower-left bonds still hide individual contacts, so the Q4 returns and covered cell interiors remain inferred. The northeast stain crosses separate MLHETY, IRQ and PN tracks on y8869, y8915, y8938 and y8962. The Joybus stain over tap2–4 and ext2–3 preserves etched track order. At (23758,2878) the TX4 stain is confined to the pad rim.

**Clear-scan limits.** See [POLLING READ/IN](#polling-readin) for the narrow L2 measurement, selector laterals and MD1 tie. Every directional pin has a proposed endpoint, including physical stubs. This accounting does not resolve buried switch order, SM5 transfer direction, or bus levels on PJ, PHMJ and MBC edges. Several ledger entries can refer to a single electrical uncertainty.

| Survey | Remaining physical questions |
|---|---|
| [1b · SI](evidence/rcp-ambiguities.csv) | MKgap rail polarity, ROM header collar and IRQ A acceptance timing. |
| [2b · Joybus](evidence/joybus-ambiguities.csv) | PJ sample and request inputs, PV west joins, PN control levels, capture edges, selector laterals, pad enables and return polarity. |
| [3 · Timing, CIC, boot](evidence/stage3-ambiguities.csv) | TMF keeper order and edge, RC sense, NER clear polarity, detector sample order and mask logic. |
| [4 · RAM, ports, RC](evidence/stage4-ambiguities.csv) | Word-line ordering, sense/write internals, E/F comparison bank ownership and keeper order. Core combs at x7939 and x8430, MD1 source polarity, IRQ mask inputs and pad polarity. |
