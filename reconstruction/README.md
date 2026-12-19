# PIF-NUS circuit reconstruction

The [functional map](block-diagram.md) and [full-die coverage](../views/PIF-coverage.png) use the [cell inventory](cell-reference.md). The [POLLING GENERATION review](block-diagram.md#polling-generation), [POLLING READ/IN review](block-diagram.md#polling-readin) and [Phase 3C routes](evidence/phase3c-routes.csv) supersede earlier open approaches and local hypotheses in this historical log.

Columns 01–04 account for 177 proposed cell instances including the [split p branch at 04U1](cell-reference.md#polling-generation). Beyond these columns the model includes 1,574 proposed gates and 130 candidate state blocks. Four PL registers have both an isolated input test and a complete switch model. Sixteen have testable feedback hypotheses. Sixteen have conditional clocked models with two feedback orderings. Nineteen shorter cells have a separate register hypothesis. Four form the proposed [PWQ shift paths](#pwq-state-and-bidirectional-shift-paths), with a possible [fifth under the bond wire](#fifth-pwq-bit-under-the-bond-wire). Eight more form the paired PJ and PK feedback banks below the routing channel. Two further partial blocks may [feed the selector in column 04](#two-candidate-state-returns-to-column-04). Three more partial blocks appear to [exchange data with PV3–PV5](#phm3phm5-state-and-clock-paths). One more [register candidate](#clock-and-feedback-at-mbr) may capture data selected by pin 10. [Two adjacent registers](#two-registers-sharing-the-mbr-clock) appear to share its clock. Seven more [share a proposed control line](#seven-registers-on-one-control-line), including two candidate shift pairs. [Two southern registers](#two-more-registers-on-the-mh4-and-mh6-clock) appear to share the MH4 and MH6 clock. The [column at x 18850](#buffer-outputs-and-column-coverage-at-x-18850) includes a [four-way decoder](#four-outputs-selected-by-s4-and-the-five-bit-field) and [two possible transition detectors](#two-possible-transition-detectors). One more long block may [connect the pairs to MH6](#a-possible-return-path-through-mj). Six [registers beside the boot ROM](#six-registers-on-the-proposed-pin-9-clock) may share a clock from pin 9. Five outputs appear to feed [nested zero detectors](#sixth-register-and-the-upper-count-bit). Four [candidate load registers](#four-candidate-parallel-load-registers) may supply the upper counter bits and [shift in a word](#conditional-four-bit-shift-path). Four further registers appear to [extend the shift path to eight bits](#eight-stages-and-the-sequencer-start-input). Eight [proposed latches](#eight-latches-beside-the-shift-register) may hold a copy of that byte, with [eight output routes toward RAM](#eight-latch-outputs-toward-the-ram-area). A [register above the latches](#a-second-candidate-falling-edge-detector-above-the-latches) may detect a falling input when the first counter flag is low. Its output appears to control [five latches and a zero test](#five-latched-bits-and-a-zero-test). Two outputs appear to [control the wait at 111](#five-stored-bits-control-the-wait-at-111). The [bottom register](#bottom-register-and-the-other-clock-phase) may use the opposite clock phase to the counter. [Another register](#the-third-branch-of-g) appears to sample a gated version of the eighth bit. [Two more registers](#two-registers-feeding-the-j-controls) appear to feed both sides of J and form a [four-state cycle](#how-e-and-f-advance). [A third bit](#a-third-stored-bit-controls-the-j-path) appears to supply A and B. [A fourth bit](#a-fourth-bit-feeds-back-into-the-third) appears to control the third bit’s set and hold paths. [A fifth bit](#a-three-bit-gray-sequencer) appears to complete a three-bit Gray sequencer. [Two stored selector bits](#two-stored-bits-select-one-of-four-western-signals) appear to use [shift bits 6 and 5](#how-the-byte-selects-a-western-input) to choose which of four western signals feeds E. They also appear to [control the six-bit count and load](#e-and-s4-at-the-count-gate) and [feed MC1R and MC2R](#s5-selects-the-counter-load). The six PHM outputs appear to [select external paths in column 01](#phm-selection-of-the-six-external-paths). G36 and G69 feed EE5. G36 and the inferred G08 continuation also drive the XOR that supplies the ten eastern AOI22 gates. Column 01 also has proposed connections to SN2B, WTI, the PB6 input gate and 44 inputs of the PX and PZ gates. Three column 04 outputs appear to feed the compact bank, with one uncertain crossing. Four proposed selectors feed PR3–PR6 and share T and H with columns 03–04. [Three four-bit banks may feed the PWQ shift path](#three-four-bit-banks-feeding-pwq). [Column 03 appears to select the word](#column-03-selects-the-word-for-pwq) while column 04 can rotate the write position. The [C1 returns](#c1-returns-across-the-central-channel) appear to feed eleven column 02 inputs and may also reach the PH bank. The [northern decoders and C3](#northern-decoder-paths-to-ph1) may drive a [selector feeding PH1](#phz-return-to-ph1). [Two proposed returns](#two-returns-to-column-02) feed G53 and G55 in column 02 and affect EE5I. The [mixed X and Y decoder](#mixed-x-and-y-decoder-above-ps5) shares ten inputs with the surrounding logic. Three [western routes](#three-western-routes-to-the-state-logic) may carry both polarities of a decoder output and one inverted PSQ signal into the state logic. A [second pair of routes](#the-second-pair-of-channel-routes) appears to feed the same two gates. A [PS3 branch](#ps3-and-the-two-state-paths) appears to reach both PH3 and PH5. A tentative [branch from PH1 through PSVA](#ph1-branch-through-psva) would select between two PH3 input paths and affect PH5. The proposed [PH2 branch through PSTN](#ph2-selection-through-pstn) selects between a state decoder and a test of q4 and PSQ_first. [A fourth column 04 output](#column-04-and-the-two-western-control-outputs) enables a seven-gate decoder with complementary outputs to SW6 and SW8. [Five return circuits](#two-return-paths-per-pad) may feed column 01 and the southern shift register. [Pins 10 and 12](#grounded-pins-10-12-and-14) appear to select modes. The package assignments remain provisional.

## Follow a wire

Look up a cell in [ports.csv](ports.csv), then follow its case-sensitive net in [connections.csv](connections.csv) or [nets.json](nets.json). The prefixes 12/, 34/ and east/ indicate the original regions. The first four proposed cross-region inputs use 12/g36, 12/g69, 12/tap5 and 12/tap6. Their raw eastern names are EE5_common, EE5_other, SN2_data and WT_in. The two proposed returns into 04U2 use east/PHV_en and east/PHV3_a for the original ?u2a and ?u2b. Outgoing column 04 connections use 34/rot0, 34/rot1 and 34/rot2 for PR9_d, PR8_d and PR7_d respectively. The proposed T and H connections use 34/T and 34/H for PD_b and PD_d. The PWL_a, PWL_c and PWL_e read enables use 34/X, 34/Y and 34/Z. The proposed [shared clock and clear](#pwq-capture-and-shared-clear) use 12/clk for north_clock and PH_clock, and 34/ctlA for PWQ_ctl. Signal names are local working labels. A blank cell can indicate a surveyed block edge, local supply or unresolved endpoint. Check the interpretation and coordinates in [connections.csv](connections.csv). There are 6,264 port records on 2,842 named nets, with 3,131 proposed internal driver-to-load pairs. Multiple loads can share one physical wire. Of 4,039 input pins, 2,968 have at least one modeled driver. The other 1,071 span 715 nets. Bidirectional terminals are counted separately.

The x and y fields are pixels in the original 50× metal photograph, measured right and down from its top left. They usually locate the turn where a branch reaches a routing track. They do not give a continuous polyline, via depth or a transistor terminal. Some descriptions copied from column 01 mention crop-relative offsets in prose. Use the numeric fields for full-die coordinates.

* 4,436 records have a turn, bridge, projected contact or related feature. These include 146 bridge windows, 168 column 01 associations by net and proximity to a cell band and five records marked unresolved with visible features.
* 92 column 02 records share proxy locations for 46 local links. Two records at the same search window do not establish two measured pins.
* 237 lack coordinates. Blank coordinates mean unknown. Device centers are separate proposed transistor locations. For register data inputs the signal passes through the switch channel. For most gate inputs it drives the gate electrode.
* [Horizontal samples](evidence/contact-samples.csv), [route summaries](evidence/contact-routes.csv), [neighboring spans](evidence/neighbor-runs.csv) and [bridges](evidence/bridges.csv) preserve the optical checks on 03–04. Negative tests are included. Contrast fractions measure visible rows, not probabilities of correct connectivity.

For example, inverter 03G03 takes XN at (22936,11209). Its X output turns at (22841,11178) and appears to reach 04M3 input 6, 04M4 input 3 and 04M5 input 2. The first span scores 99.2% and 99.3% strong rows in the two metal images. Both subsequent spans score at least 99.5%. The proposed electrical direction comes from the inverter and receiver layouts.

## Logic beyond columns 01–04

The [cell measurements](evidence/east-cells.csv) compare native metal, lower magnification metal and etched layouts against earlier templates or, for new layouts, another instance on the die. The [pin assignments](evidence/east-pins.csv) give 3,738 records with coordinates and leave 199 blank. Of those located, 146 are windows on 73 short candidate bridges, with both ends recorded. The [route measurements](evidence/east-routes.csv) include controls and open ends. The strong columns give fractions of rows with local vertical contrast. Parallel tracks can also score highly. A turn is stronger evidence than a crossing. Scores are not probabilities.

* EW, EM and EE contain ten proposed AOI22 → NOR2 → inverter chains. The resulting output is `override | ~((a & b) | (c & d))`. The two shared lines at x ≈ 28765 and 28788 appear to reach b and d in all four EE groups. If driven oppositely these could select between two inverted inputs. Complementary drive remains unproved. The other ten NOR gates have candidate output routes into the repeated data logic below. Their input routes are described below.
* SA–SD contain four rows each. Each group has two NAND gates and two OAI21 gates with inverters, giving two functions of the form `(a | b) & c`. The model assigns one NAND input to the middle input of the first OAI. The NAND inputs are symmetric and pin order is tentative. The second inverter output K reaches a turn alongside each long block. A second route from the shared tap appears to reach a different turn in all 16 groups. In SA and SC it steps sideways by one track. SC4 crosses a stitching seam near (28130,23948) and relies on the separate 20× check below. The U–K continuation tests do not establish a join.
* The [long block search](evidence/repeated-cores.csv) found 38 strong windows including the seed and five weaker candidates. The 704-pixel search window covers only part of each layout. The ck and buf fields locate matches to the ends of 01C1, without assigning electrical functions. Across the 16 southeast copies the separation exceeds C1 by 161–167 pixels. The etched clock-end match can be as low as 0.37. The state models exclude devices already counted in the 202 gates.

The switch test exercises 128 northern and 32 southern patterns with correlated stimulus across groups. It checks 164 proposed eastern gate outputs against Boolean equations. The 18 additional inverters are exercised through their loads. Twenty-one eastern sites outside R have weak metal contrast, listed in the audit.

## Parallel inputs and paired outputs

The southeast model now behaves like a 16-bit parallel and serial register. The four strips contain two groups of eight stages, AB and CD. Each group has separate buffer gates for the same proposed control signals. The working names describe simulated behavior. The scans have not established whether the register belongs to a particular external interface or internal bus.

* Each stage has its own proposed parallel line D. For example SA1 has turns at (27181,19749) and (27178,20751) feeding V and H. In both metal scans all 16 lines continue north of V and terminate below H. The 140-pixel checks below H have at most 3.3% strong rows. The [route table](evidence/east-routes.csv) records the long runs and these negative controls.
* The shared lines run across the two banks near y 18899, 18922 and 18946. Each of the 12 downstream vertical controls branches at four turns, with one arm to each side. [Horizontal measurements](evidence/block-branches.csv) record the receiving cell and pin. The two sides share a turn coordinate. The proposed transistor locations remain separate in [ports](ports.csv).
* L and M buffer select twice while T inverts it once. D and E buffer read twice while N inverts it once. Y and Z buffer allow on the input side, F and I on the output side. These 20 new inverter placements score at least 0.80 on native metal. The different polarities rely on the shared inputs, especially the short bend near (26739,19296) and the step near (28207,19298). The weaker horizontal evidence leaves those joins conditional.

Let L, A and R stand for select, allow and read, and Q for the observed stage tap. The surrounding gates give `H = ~(D & L)`, `K = (D | ~L) & A`, `G = ~(Q & R)` and `J = (Q | ~R) & A`. Substitution in the proposed control gate gives `F(x) = A & (L ? D : ~x)`. This explains how one data wire can reach both storage halves.

| Conditions | Predicted behavior |
| --- | --- |
| A low | Both control gates force zero. The visible tap polarity remains uncertain. |
| A high, L high | Both gates force D, permitting parallel loading. |
| A high, L low | Both gates invert their local inputs, permitting retention and serial shifting. |
| A high, R high | J follows Q and G follows its complement. |
| A high, R low | Both output lines are high. |

All 160 previously missing southeast port locations now have candidates. This does not establish continuity beyond the turns. On the 160 horizontal branches the native median contrast exceeds 14 grayscale levels in every case, while 52 fall below 14 at 20×. The weakest U3 turn lies near (26775,23977) at the SA4 seam. The original 20× termination at (9654,8655) matches the corresponding CD termination at (10184,8654) with correlation 0.9285. Both have a visible incoming line and a gap below it.

The [switch tests](test-results.txt) exercise each of 16 one-bit patterns through the proposed parallel inputs, then switch read on and off and check both outputs. The serial tests retain both output polarities and master orderings. Simulations assume settled signals and cannot distinguish wiring alternatives by themselves.

### Crossing the channel north of the stages

Each stage has three candidate wires that reach the channel. The 16 D inputs and 32 G/J outputs can be followed from the local arms through 384 segments in [east-routes.csv](evidence/east-routes.csv) with role `parallel run`. Sort by y1 within a net. The northern segment gives the paired contact in native coordinates and its match on raw 20× metal. The row order agrees across both photographs. Each segment has at least 90% strong samples on 50× and 87% on 20×. Neighboring lanes are also bright, so these fractions alone cannot identify a bit.

[Channel bends](evidence/channel-bends.csv) continues each net onto a proposed lower track. The etchedLegs field gives etched x and the bottom and top y coordinates, in order from the stage. Each probe omits five pixels at either end and tests center contrast against both edges two pixels away. minFraction is the lowest fraction above ten grayscale levels across those legs. turnX and turnY locate the next candidate contact on native metal. Direction describes visible routing from south to north, independent of signal flow.

* SC1 through SD3 have seven staggered J contacts. Both metal and etched images show the horizontal and northern arms with a break to the south. Their order reverses at the bends. The next three contacts toward SC1 lead west and the other four lead east.
* SA2 G has a weak turn match at (26858,17873). SB2 J and SB3 J have inferred steps. SD1 G likely steps east to etched x 10408. Going straight would reuse the proposed SD4 entry on x 10399. The short step is unresolved and neither net has been merged.
* SB2–SB4 and the eight CD parallel inputs have a second measured horizontal arm in [block-branches.csv](evidence/block-branches.csv). farX and farY give the opposite turn. Ten candidates reach paired contacts near y 16427. SC4 remains open at (28443,17502). Its straight probe only scores about 31% and the stronger nearby track overlaps SD3 G. The next section follows the tracks beyond those pairs.

### Western branches of the 16-bit register

The [channel measurements](evidence/channel-feeds.csv) trace 16 westward arms from the original stage turns. Each horizontal span has over 93% strong samples on both metal scans. Coordinates x1,y1 are the western contact and x2,y2 the original turn. The raw coordinates are native 20× pixels. SA2 G still has a weak eastern contact. A bright line between two locations cannot establish either buried join.

| Stage lines | Western contacts at 50× | Evidence beyond the contact |
|---|---|---|
| SA1–SA2 G and J | x 23712–23780 | Separate turns toward the south. Etched support is only 46–66% |
| SA3, SA4 and SB1 G and J | x 25416–25532 | Six separate turns with 85–94% etched support. SB1 J has a weak pair match |
| SA1–SA4 and SB1 parallel | x 24749–24934 | Five taps spaced about 46 pixels apart. Metal continues west across each tap. The two outside south legs are tentative |
| SB2 parallel | (22404,18005) | West arm from (27296,18008). The opposing turn at (22123,18006) faces away. The intervening span is blank in both metal scans. Tentative branch to [PWQ4M input 4](#pwq-inputs-from-i-and-the-sb2-branch) |

For the first 15 arms, pairX and pairY locate possible contacts below the crossing. Seven south legs are tentative because fewer than 80% of etched samples pass or the pair score is below 0.70. Nine further tracks labeled `western approach` in [east routes](evidence/east-routes.csv) reach turns below the pairs with over 97% strong rows in each metal view. The link field names the route being tested. SA3 and SA4 parallel have candidate loads, and the SA4 G and J probes reach PH4. SA2 parallel, G and J appear to reach PH2. The SA1 parallel probe appears to connect PH1Y to SW4. The SB1 parallel probe still has an empty net field. Negative elbow50 indicates a stronger west arm. SA1–SA3 parallel turn west, SA4 and SB1 parallel turn east. These are potential additional loads or drivers.

Three turns point toward candidate cells. A search of column 01 bands up to 230 pixels tall across each turn row found the following best native matches. The follow-up used the same three-scan comparison as `identify` in east.py. Scores are correlations in 50×, 20× and etched order. The model includes these three windows, a second OAI21 and NAND3, and six inverters. Physical pin numbering follows the stripes from top to bottom.

| Probe turn | Candidate 50× origin | Template | Match | Vertically reversed rival |
|---|---|---|---|---|
| SA1 (24746,18759) | 24128,18634 | flipped F5 NOR4 | .879 / .710 / .729 | .451 / .500 / .426 |
| SA3 (24839,18411) | 24129,18352 | F3 OAI21 | .765 / .792 / .796 | .249 / .162 / .284 |
| SA4 (24884,18404) | 25021,18359 | flipped F4 NAND3 | .787 / .805 / .727 | .357 / .365 / .351 |

### Parallel tracks across the central channel

Follow the same net through the `bus east` and `bus west` rows of [channel feeds](evidence/channel-feeds.csv). The five lines keep their order through the crossing between x 19736 and 20710. The bridge fields measure exposed stripes on the etched scan between x 7105 and 7456. At least 89% of samples pass on each stripe. Both metal scans support over 99% of each span west of that crossing. A stain affects the east side. Gap lengths below are native pixels in the respective scans.

| Line | East gap 50× / 20× | West turn 50× | Northern evidence |
|---|---|---|---|
| SA1 | 26 / 5 | 16861,17394 | Candidate SN1M input 4 via (16857,14165) |
| SA2 | 31 / 4 | 17194,17417 | A 41-pixel gap in both registered views below y 16179 leaves the route toward (17198,10623) open |
| SA3 | 144 / 5 | 15886,17440 | West from (15888,12865) to (15586,12865), then north to (15586,12702) |
| SA4 | 91 / 9 | 15770,17464 | Turn at (15775,10683) toward the strip around x 15200 |
| SB1 | 184 / 31 | 15203,17482 | Western contact appears to reach WM5 via a step under the rail. The damaged eastern segment remains open |

The [vertical measurements](evidence/east-routes.csv) use `western trunk` for the north runs. The metal ends immediately above the proposed SA1, SA3 and SA4 turns. In particular, SA3 has a separate contact at (15888,12765). The 65-pixel interval just above the lower turn has 0% and 6% strong samples, ruling against a straight join. The [arms](evidence/block-branches.csv) reach proposed data inputs WM3M.in2 and WM4M.in2. Both are candidate loads.

**Two proposed inverting selectors.** SN1 and SN2 each have an I2 inverter beside a D2 AOI22. The inverter input reaches AOI input 3 and the inverter output reaches input 2, producing `~(select ? in1 : in0)` where in0 and in1 are the first and fourth physical AOI pins. On SN1 the high-select data input is SA1_parallel. This makes SN1 a proposed load. SN2 has a weaker 20× arm at pin 4. The AOI outputs have device anchors. Their precise contact with the following metal remains uncertain.

**Possible cascade.** The [branch measurements](evidence/block-branches.csv) show transverse metal across both banks at y 14220 and 14536. Each lies about 55 pixels below the last data input. An extra stripe near the drain could indicate an additional inversion. The first strap reaches (16671,14227) and runs down to SN2M input 4 at (16674,14482). JBSN1 now models an inverter between SN1_out and SN2_in1. JBSN2 similarly terminates at the output strap. The [layout comparisons](evidence/joybus-matches.csv) favor these buffer placements, while their buried inputs remain provisional. The [testbench](tb.sv) checks 64 independent patterns and 64 coupled patterns, testing a direct link and an inversion. The coupled model would select one of three data sources. Both versions satisfy their own Boolean predictions, so this test does not determine physical polarity.

SN2M input 1 is driven in the model by SN2B, an I2 inverter near (16368,14239). Its output contact at (16586,14289) is seven pixels above the turn at (16650,14296). At 20× the angled arm has median contrast 88.8 versus 1.8 on the straight alternative. Only three samples fit along that arm. Its input runs from (16695,14266) toward (16745,16499) via the short step near y 15824. All three measured vertical sections have over 99% strong samples on both scans. The proposed source is 01B5d via tap5, described below.

The second strap extends west to (15954,14541). Its possible continuation runs north to (15958,11911), west to (14838,11909) and north through (14842,9200). Four vertical spans in [east routes](evidence/east-routes.csv) exceed 99% strong samples in each view. The first two have equally strong neighbors. The next contact at (15959,11888) has six intervening samples, all weak on both scans. The ledger leaves the final load open.

**Candidate route into the upper I/O row.** Six more spans lead to (14838,4776). Both metal views give at least 97.8% strong samples on each span. A dark spot near y 7950 obscures part of the track. The adjacent lanes are just as strong. The [channel measurements](evidence/channel-feeds.csv) record a possible lower-metal link at etched x 5330 to (14839,4491), then a 5,448-pixel westward run to (9391,4487). Both metal views exceed 99% there. At etched x 3359 the stripe heading north scores 94.9% versus 11.9% and 10.8% one pitch to either side. At x 5330 both neighboring stripes also score above 80%, so the eastern leg depends on the alignment of the turns.

At (9390,3970) the track appears to meet a line extending from (8586,3973) to (9674,3972) beneath the middle pad of the three-pad group centered near x 9270. Both arms have over 98% strong samples in each view and little contrast beyond their outer ends. This is a candidate interface connection. The tap, pad driver direction and SN2 output polarity remain unresolved. No package pin or net has been assigned.

**Repeated pad wiring.** The same [table](evidence/channel-feeds.csv) indexes four routing positions per pad. L, M and R mean left, middle and right in the photograph. The digits identify corresponding positions, independent of pin numbers. Each outer group matches the reflected middle layout at all four sites (93 × 91 pixel patches, normalized correlation 0.943–0.983). The template covers the tap and adjacent tracks. It does not establish a transistor function.

| Position | Left | Middle | Right |
| --- | --- | --- | --- |
| 0 | continues at 13006,4329 | 14862,4776 | 14885,4776 |
| 1 | 13679,4760 | 14838,4776 (SN2 candidate) | 14815,4775 |
| 2 | continues at 14869,4375 | continues at 14869,4468 | 14606,4759 |
| 3 | 13562,4759 | 14676,4759 | 13979,4760 |

Coordinates give the candidate south contact after the second etched leg, or a sampled tap where the horizontal metal continues. The padX and padY fields locate the first contact. The two metal runs across each outer position 1 span roughly 1,088 pixels, matching the middle span. All twelve eastbound tracks exceed 97% strong samples on both photographs. The etched approach at M3 is the weakest at 85.1%. M1 and R1 emerge one track apart. The two tracks turn east one pitch apart. The wide stripe near x 8686 reaches the separate row at y 3877. Proximity to M1 at y 3970 does not establish a direct connection to that stripe.

**Left pad routes.** At L0 the contact at (5971,3994) leads to (5973,4324) and east to (13006,4329). The buried step ends at (13006,4889). The metal runs south to (13006,10036), where the etched stripe turns east to EQ1.in3 at (15149,10035) on `east/EP_b`. The WJ3I driver assignment follows the existing model.

At L1 the tap at (6258,3970) reaches (6260,4347) and the buried step at (13680,4350). The proposed continuation runs south from (13679,4760) to (13674,16727), steps west to x 13557 and follows the jogs near (13474,17716) and (15033,17716). At y 18975 it heads west across the SM5 perimeter, crossing beneath the rail between x 8813 and 8705. From (4524,18967) it runs north to (4525,12606) and east into the processor near (5056,12600). The `memory/sm5` label records this provisional destination. No device port or signal direction is assigned there.

**Middle pad to four banks.** The M2 approach at (9305,4086) crosses the upper routing area to (14869,4468). A proposed continuation reaches (15509,4467), descends to (15511,9756), then bends to the ET_b contact at (15635,9849). The [vertical measurements](evidence/east-routes.csv) show over 99% strong samples on the long descent in both metal images. The etched crossing and bend score 99.5% and 100%, versus at most 40.7% on the offset rows. The straight alternative below the bend scores zero in both metal views. This is a plausible route to twelve inputs. The direction at M2 and the electrical join under the crossing remain unverified.

**Left pad and SN1.** L2 reaches (15488,9756) by a similar route. The next 23 pixels to (15488,9779) are unresolved, with zero strong samples on 20× metal. The upstream route has no assigned net. From the bend, a candidate line reaches (15612,9849) and runs south through (15605,14008) to (15606,16498). The middle tap reaches SN1I and SN1M via SN1_select. Four [side branches](evidence/block-branches.csv) end one contact pitch above the ET, EU, EV and EZ inverter outputs. All four intervening gaps have zero strong samples on 50× metal. No inverter output is joined here.

The EIO5Y trace adds a second check at the 23-pixel gap. Average five pixels across the etched image centered on x 5566. At y 3536, 3540, 3541 and 3544 the levels are 176, 107, 105 and 184. The corresponding 20× metal samples at x 5564 and y 3517, 3521, 3522 and 3525 give 113, 68, 78 and 110. Both show a dip between the contact and the lower row. The neighbor at (15464,9771) is a separate contact. The two bright ends alone cannot justify assigning EIO5Y to all ten SN1_select loads.

At the southern boundary, the etched tests from y 5974 to 6364 score 1.1% for ET_b and 12.6% for SN1_in0. The neighboring track at etched x 5662 scores 99.7%. Neither control has a supported straight continuation across that channel.

**SN1 first data input.** SN1_in0 also reaches the third gate of ET, EU, EV and EZ. Its proposed northern route turns west at (15726,7797). The [exposed vertical line](evidence/east-routes.csv) at etched x 5652 is strong on 92.4% of samples below the turn and 4.4% above it. The [crossing](evidence/channel-feeds.csv) to (13514,7792) has 93.1% strong samples on the etched image. Ten spans follow the track south to (13509,20017). Two branches stand out.

* At (13514,13894), the line heads east, steps north at x 14282 and reaches the paired contacts at (15512,13837) and (15512,13900) just below EV. The two continuations beyond the jog score zero on both metal scans. These are the candidate WD0 input and WD1 output.
* At (13509,20017), the line turns west to (4849,20017), crossing two pairs of contacts. The exposed spans at etched y 7248 and 7249 are strong throughout their sampled interiors. Both outer turns have zero strong samples on the straight alternatives. The line then passes the contact pair at y 20320 and 20428 and reaches a T at (5372,21750). One arm approaches a cell at (5240,21924). The other reaches (5374,20949) beside the small ROM.

The [branches](evidence/block-branches.csv) stop short of a ROM assignment. The step from (5543,20925) to (5543,20949) has zero strong samples in either metal view. The adjacent line nearer the array is separate. The proposed route depends on lane order in dense parallel groups where neighboring wires also score highly. These checks support a common route hypothesis without identifying its driver or establishing a package pin.

**Candidate driver and western inverters.** WD0 and WD1 match two reflected inverter layouts immediately below EV. Their native scores are 0.874 and 0.837, with a minimum of 0.630 on the other scans. The overlapping template margins cover the central strip. The projected gate rows are distinct at y 13837 and 13868–13869. The proposed lower output reaches the upper input via the two turns at x 15512. WD2 appears to drive WD1_source between (15302,13938) and (15294,13869). The etched lane at x 5499 passes every sample from y 5025 to 5049 against 14% on adjacent lanes. Both metal scans show less than 35% continuity, so this depends on a buried connection. WD2_in reaches (13096,13956). Its source and WD0_out remain open. The layout supports this direction, but the drain assignments are inferred. In the [cell table](evidence/east-cells.csv), flip bit 0 reflects left to right and bit 1 reflects top to bottom.

WR0 through WR4 are five weaker I2 candidates at x 5023, with native scores of 0.488–0.540 and etched scores of 0.277–0.358. Register the whole stack to avoid slipping a row at 20×. Each favors the stated orientation over its vertical reverse in all three views. WR1 receives SN1_in0 at (5373,21924). Its proposed output forks at (5350,21893) to WR0 above and WR3 below. WR2 has separate arms. WR4 has no assigned routing turns. The [switch tests](tb.sv) check 1,024 combinations with the two selectors and four decoder banks. In this interpretation WR0 and WR3 reproduce SN1_in0. The test assumes the proposed transistor and port assignments.

**Four western selectors.** WM2–WM5 each have an inverter and an AOI22 candidate. SN1_select appears to reach both the inverter and gate input 1. The inverter output reaches input 3. All eight local runs exceed 97% strong samples on both metal scans. Each nearby possible continuation to a separate strap scores below 33%. The implied gate output is the inverse of input 2 when selected and the inverse of input 4 otherwise. WM3M is the weakest layout match, particularly at 20× (0.338 versus 0.160 for the opposite vertical orientation).

SA3 and SA4 reach the proposed selected inputs of WM3 and WM4. The 41-pixel gap leaves WM2_high separate from SA2. Over y 16281–16362, x 17194 has 22% and 27% strong samples in the two metal scans. Both neighboring lanes at x 17171 and 17217 have at least 87% across the same rows. The loss is local to this track. A buried connection remains possible. WM5_high runs south from (15096,14762) to (15096,16494). The proposed path then steps east to x 15203 near y 16519 and reaches the western bus contact at (15203,17482). The short step is weak in both metal scans. On etched row 5981, all 32 interior samples between x 5427 and 5467 show a dark edge. Both outside windows have negative median contrast. The west lane fades below the step and the east lane is absent above it. The straight alternatives score below 20% each in the etched scan.

The western contact belongs to the track aligned with SB1. On the eastern side of the channel a damaged area interrupts that track at x 23959–24142 in native metal and x 8646–8676 at 20×. The bus label records the alignment. WM5_high remains electrically separate from SB1_parallel in the model. The four raw outputs remain unlocated.

The initial stretches from the alternate inputs at pin 4 have 51 measured vertical segments in [east routes](evidence/east-routes.csv) and seven horizontal steps in [block branches](evidence/block-branches.csv). The audit walks the coordinates from each pin. WM4 and WM5 continue along the perimeter below. Signal direction beyond the gates and electrical continuity across turns still require confirmation.

| Input | Path in native 50× coordinates | Main uncertainty |
|---|---|---|
| WM2_low | From (17176,10686) north to (17176,9259), then west to (16790,9257) | The next interval west toward x 16478 has less than half the contrast of this step in both views. The repeated horizontal tracks can obscure a break. |
| WM3_low | North at x 15888, west near y 12265 to x 15587, east at y 11268 to x 15796, north to (15795,8042), then west to (15696,8040) | The two lower steps are weak at 20×. The gap to ER3.in1 and three nearby vertical breaks argue against extending either step straight through. |
| WM4_low | North to (15010,9812), west to x 14375, north to (14373,5145), west to x 13817, south to (13813,17089) | A line continues north at the upper turn. The contact 117 pixels south of the lower turn is separate. |
| WM5_low | North to (15055,5101), west to x 13864, south to (13860,17066) | A branch toward the top edge remains unexplored. The lower turn also has a 117-pixel break below it. |

The two long return tracks stay about 46 pixels apart. Each local vertical segment on the returns has at least 97.9% strong rows in both views. Their turns near the central channel lie one horizontal track apart. This suggests a paired route, with no evidence that the two signals are electrically joined.

**WM4 and WM5 around the SM5 region.** The two alternate inputs appear to share a route around the processor on separate wires. Follow the perimeter rows of [channel feeds](evidence/channel-feeds.csv), the selector perimeter legs in [east routes](evidence/east-routes.csv), and the short elbows and steps in [block branches](evidence/block-branches.csv). Coordinates follow the traces from the selectors and imply no direction of information flow.

| Landmark | WM4_low | WM5_low |
|---|---|---|
| Channel bend south | (15056,17089) | (15080,17066) |
| Transition to upper metal | (15056,17777) | (15080,17777) |
| Bend west | (15056,18998) | (15080,19021) |
| Contact near rail | (15011,18998) | (15011,19021) |
| Contact west of the next rail | (12519,18996) | (12519,19019) |
| Underpass from x 8813 to 8705 | y 18995 | y 19018 |
| Bend north | (4501,18990) | (4478,19013) |
| Bend east | (4503,11034) | (4479,11011) |
| South step | x 5632 to y 11104 | x 5671 to y 11080 |
| First candidate tap | (7864,11109) | (7888,11086) |
| Second step | x 8346 to y 11124 | x 8369 to y 11100 |
| Second candidate tap | (8623,11124) | (8723,11100) |

The etched underpass has continuous contrast on rows 6879 and 6888 between x 3116 and 3155. In both metal views the long western legs stop above the bends east. At the second taps, etched x 3084 and 3121 have 99.2% and 96.4% strong samples going north to etched y 3902. The southern alternatives have 6.9% and 16.7%. Both branches reach native y 10769, where WM5 turns east. WM4 continues north. Both horizontal tracks continue east, and the first taps remain unresolved. The repeated structures immediately south have separate contacts. None is assigned as a driver on proximity alone.

**Processor layout matches.** Four 250 × 638 pixel windows in the SM5 region repeat the same layout. These are survey windows. Gate functions, boundaries and pin direction remain open. The [branch table](evidence/block-branches.csv) records the approach to each window and the strength of the layout match against PC. PC uses PA as its reference. The rival reflects the reference vertically as well. Scores measure local image similarity, including common routing.

| Window | Native origin | Left-right reflection | Contact | Native / 20× / etched score |
|---|---|---|---|---|
| PA | (7412,9836) | No | (7740,10373) | .951 / .911 / .834 |
| PB | (7914,9836) | Yes | (8238,10373) | .942 / .876 / .762 |
| PC | (8518,9837) | No | (8824,10374) | .951 / .912 / .834 |
| PD | (9021,9838) | Yes | (8917,10373) | .941 / .864 / .772 |

WM4_low may reach PC. The weakest step runs east under the crossing at y 10650. Only 7.3% of the 20× samples pass, compared with 97.5% at 50× and all samples on etched row 3862. The two vertical approaches have 73% and 86% etched support. Extending them straight beyond the bend gives less than 8% each. The upper metal then shifts from x 8802 to 8824 near y 10435. At PC the route forks toward the block and the contact at (8823,9847).

WM5_low may reach PD via (8916,10769) and (8918,10496). The intervening etched leg has 74% support. The final run to PD has at least 94% strong samples in each metal scan. Both scans go dark for the sampled interval immediately north toward (8917,10311). On native metal, all four samples between PC and PD are weak. Median contrast is 6.9 against 33.8 and 32.6 on neighboring rows. At 20× only two of four samples are weak and the median changes from 24.0 to 11.4 when the eastern endpoint is moved down one native pixel. The 20× check is inconclusive. The model leaves the contacts separate. PA and PB have separate vertical runs up to y 9814. Their selector assignments are unknown.

**Western processor controls.** Near x 6640, PG0 matches a rotated three-input NAND at y 9731. Its output remains unlocated. Two NOR layouts start at y 9843 and 9982. Their central contacts approach possible inverters across 37 pixels at y 9930 and 10070. Those short spans each have only one sample. The inverter margins over competing layouts are just 0.035 and 0.028. The switch model exposes both NOR results and the conditional OR results. All 128 input combinations pass under that interpretation. Physical polarity remains uncertain.

Five input tracks reach adjacent contacts at x 6945, 6969, 6992, 7015 and 7038 near y 10487. The 20× scan has a 185-sample gap between PG0 input 2 and PG2 input 1 despite similar x coordinates. Keep them separate. PG1_y reaches (6921,9952) with a 49-sample gap on its possible continuation. PG2_y approaches the PT1 turn at (7178,10092). Further south, apparent two-input matches at y 10114 and 10384 cover only part of longer patterns with additional possible inputs. Those stay outside the model.

**Five paths under the rail.** The [vertical measurements](evidence/east-routes.csv) compare etched lines before and after each apparent landing. The five lower tracks have separate ends. Their horizontal continuations in [channel feeds](evidence/channel-feeds.csv) have at least 96% strong samples in each metal view. The table follows physical paths from the gates without assigning signal direction.

| Input | Southern landing | Etched contrast pass, before / after | Metal path from landing |
|---|---|---|---|
| PG0_in1 | 6944,10969 | 59% / 0% | West to 5843,10967. The narrow break near x 6960 rules against a straight join east to 7223. |
| PG1_in1 | 6970,10884 | 87% / 15% | East and down at x 7904 to 8167,10945 |
| PG1_in2 | 6991,10744 | 89% / 15% | Both directions to x 6005 and via x 8089 to x 8580. Both ends open. |
| PG2_in1 | 7015,10905 | 73% / 11% | East and down at x 7881 to 8143,10946 |
| PG2_in2 | 7038,10926 | 71% / 8% | East to 7748,10930 |

PG0_in1 is the weakest. From the two adjacent contacts near x 8150, the etched scan favors south over north by 76% to 7% and 86% to 9% respectively. The [PM00 and PM01 records](evidence/processor-matrix.csv) continue the measurements in raw etched pixels. PG2_in1 at x 2911 and PG1_in1 at x 2919 remain visible down to y 4057 and 4049. Beyond those turns the vertical contrast falls to 11% and 0%. Eastward profiles reach the vicinity of PM00 and PM01, with weak samples at x 2956 and x 2962–2963. Short bright traces at x 2959 and 2970 reach the two contact windows. The turns between the profiles and those short traces are unresolved. Neither candidate is an assigned PM pin.

**Processor matrix.** The [upper edge survey](evidence/processor-matrix.csv) uses independent left and right half templates at 50× (50 × 289 pixels) and 20× (18 × 104 pixels). PM00 and PM01 are the references. Another 25 positions match on both metal scans and the etched image. PM18 near x 9145 has a vertical contact strip where the left half would be. Its coordinates record failed search peaks. The adjacent PM19 matches normally.

The eastern half of the [contact grid](evidence/matrix-grid.csv) has 19 horizontal tracks and 14 central contact positions per track. Each x is near the division between two half sites. The table excludes the extra routing at the right edge. Coordinates are window centers, indexed from the upper left. Positive margins favor a ring over an uninterrupted stripe. The two reference pairs use rows 0/1 at column 0 and 16/17 at column 8. Both pairs agree in both metal scans on 176 rings and 90 stripes. Six rings have a margin below 0.06 in at least one comparison. This describes visible metal only. The meaning of the rows, transistor polarity and correspondence to the upper contacts remain open.

The western half has 19 tracks with 13 sampled positions each. Both metal scans use the same reference pairs from the eastern half. They agree on 138 rings and 103 stripes. Six windows have conflicting results, including two beneath the blemish at x 7239. The unusual spacing from x 6582 to 6635 is intentional. Rows and columns start at zero separately in each half.

The [row traces](evidence/matrix-rows.csv) suggest one linked matrix. Western rows 1–10 turn south and then east into eastern rows 0–9. Both metal scans show strong vertical contrast across every sampled row on those ten legs. The intensity falls beyond both bends by at least 73 gray levels. The first path goes from x 7641 along y 11323, turns at x 8113 and runs east along y 11633 to x 8292. Western row 0 turns separately at x 8136 toward the contacts near y 11462. Eastern row 18 remains separate.

For western rows 11–18 the two horizontal arms remain visible, but the middle section crosses a dark strip. Etched tracks follow roughly the same pitch there. Other vertical lines also cross this strip, so those eight paths remain tentative. In particular, the last lower bend has the opposite horizontal contrast to the expected turn in both metal images. The table stores the western and eastern row numbers and the two bend coordinates for each path. The row numbering expresses geometry only. There is no assigned signal direction, logic level or decoded instruction yet.

**Western matrix inputs.** Four blocks near x 6042 have two gate stripes each. The corresponding layout at (9311,12788) supplies an independent placement reference. Each half beats a vertically reflected copy and scores at least 0.94 on native metal, 0.88 on 20× metal and 0.61 on etched. Similarity establishes repetition. The proposed inverter function comes from the two opposed active strips, separate central supply taps and outer contact pairs joined by bright crossbars. At the middle of the cell each outer crossbar is more than 65 grayscale levels brighter than the center gap on both metal scans. Supply polarity follows the earlier columns and remains provisional.

| Proposed pair | Input bends at 50× | East ends of output crossbars |
|---|---|---|
| PI0, PI1 | (6018,11311), (6002,11342) | (6257,11289), (6257,11364) |
| PI2, PI3 | (5980,11419), (5956,11450) | (6257,11395), (6258,11475) |
| PI4, PI5 | (5932,11528), (5909,11559) | (6258,11505), (6258,11583) |
| PI6, PI7 | (5886,11636), (5863,11667) | (6258,11611), (6257,11691) |

The [vertical approaches](evidence/east-routes.csv) have at least 93% strong samples on both metal scans. The [branches](evidence/block-branches.csv) record each stripe, output crossbar, center tap and the western ends MW00–MW18 of the 19 rows. MW00 turns south to (6319,11813) then east to (6412,11815). MW18 turns to (6344,11784). The other 17 rows have contact candidates near x 6344 and 6375. Eight inputs and their possible complements would account for only 16 of those 17 contacts. Alignment by row order alone would risk shifting several assignments. The ledger leaves the PI nets separate from the MW rows. The switch model tests inversion over all 256 input words without assuming a row mapping.

The [etched profiles](evidence/matrix-paths.csv) favor PI7_n reaching MW16 and a separate feed reaching MW17. From the PI7 output at (6257,11691), the proposed route steps north at etched x 2251. The three segments have two-sided contrast on 70%, 100% and 95% of samples. A straight extension toward MW17 scores at most 29% across six nearby rows. These short segments leave the join uncertain.

The other route runs from (5347,10332) through a weak crossing to (5340,10785), then east to x 5646, south to y 11736 and east to x 6344. In the etched scan the final turn north toward MW17 has two-sided contrast at all 16 samples. Continuing south toward MW18 passes none of 14. The upstream driver is unknown and the upper crossing has only 58% strong samples on 20× metal. The [row table](evidence/matrix-rows.csv) records both proposals without assigning either downstream leg.

**Possible common wiring.** The [channel measurements](evidence/channel-feeds.csv) label four horizontal paths PT1–PT4. Each reaches the edge of a neighboring strip at x 6888 through a vertical turn. All four turn segments exceed 96% strong samples in both metal scans. Each opposing test scores below 25% at 20×. The horizontal runs through the repeated layouts are weaker, especially PT4 east of (8376,10217). The PT1 arm and vertical turn carry the conditional label PG2_y. The row across the blocks and the other tracks remain unassigned.

| Track | West turn | Arm toward x 6888 | Additional contact |
|---|---|---|---|
| PT1 | (7178,9874) | (7178,10092) | Possible PG2I output |
| PT2 | (7363,10061) | (7363,10238) | Continues to (7364,10495) |
| PT3 | (7316,10154) | (7317,10440) | Open |
| PT4 | (7201,10217) | (7201,10410) | Branch at (8376,10217) to (8377,10449) |

SN2_select appears at WH3 and WH6. WH3 and WH7 also share WH_b. Three short runs reach the proposed NOR3 WH5 near WH4, WH6 and WH7, and another reaches WH6 near WM5. The [switch tests](tb.sv) drive those four lines independently across all 262,144 combinations because their connections to the adjacent gate outputs and their polarities are unresolved. WH4 input 1 also lacks a turn.

**SM5 ROM edge.** The WR0 output, named WR_row in the ledger, heads north at x 5396, one pitch east of SN1_in0. The etched scan shows a bright and dark pair near y 7591 and 7596. The top-metal samples on the eastern leg at x 5670 are weak, including zero strong samples at 20×. The join stays open. Beyond it the [contact table](evidence/channel-feeds.csv) follows 33 positions spaced 69–71 native pixels apart from (5917,20899) to (8160,20894). The 20× positions were located again using the first contact as a template. The short gaps between contact windows leave just one or two interior samples per span at 20×. No ROM control function or bit assignment is inferred from this spacing.

**Right pad return.** R1 follows nine [vertical spans](evidence/east-routes.csv) south to (14815,11887), then [turns east](evidence/block-branches.csv) to (15959,11888). This is the contact immediately above the gap previously tested at the SN2 turn. From there R1 heads north to (15960,10136). Both metal views exceed 99% strong samples on the two return sections and fall below 14% on the 146-pixel test above the turn. The lateral approach reaches a strap at (16413,10139) and (16597,10142), extending to (16730,10140). There is no confirmed drive direction or gate assignment here. M0 and R0 also run together south, then turn east near y 9873 and 9896. M0 continues past the sampled tap at x 15983.

#### Middle pad return and pin 10

From (15983,9872), six [measured spans](evidence/east-routes.csv) run south to (15977,14735). More than 99% of samples pass on both metal scans in each span. Continuing straight gives only 8% and 11%. The [east arm](evidence/block-branches.csv) reaches the proposed WXI inverter output at (16403,14730) and crosses to (16588,14729). The rival west arm scores below 7 gray levels on both photographs. The long M0 branch could carry an output back toward the pad. The upper tap and pad direction remain provisional.

The adjacent WXN candidate matches the NOR2 template in all three views. A larger 224 × 122 window including its strap also matches reflected EP1 and WH3 above 0.92 on native metal. The two inputs extend WH_b from (15698,14579) and WH_d from (15652,14611). The 20× metal samples are uneven, with 11 of 30 and 10 of 32 weak. On etched rows 5283 and 5294, 98% and 100% of interior samples pass the dark-edge check. Median contrast drops from 49.5 and 51 to −0.5 west of the turns.

**A possible separate use for pin 10.** The short stage WXY between WXN and WXI changes the predicted polarity. The 224 × 122 WXN/WXY window at (16382,14548) matches PU3R/PU3Y at 0.946. The [44-pixel inverter strip](evidence/east-cells.csv) matches the transposed PN3 reference at 0.947, 0.760 and 0.659 on the two metal scans and etch, versus 0.341, 0.177 and 0.395 reversed. The common bar, two outer supply taps and paired stripes at (16439,14642) and (16549,14642) are visible separately. The input bridge at (16487,14635) is projected from the repeated layout.

The weakest link runs from the WXY drain at (16402,14652) to (16395,14691), then east to the WXI gate approach at (16425,14690). Strong rows cover 82% at 50× and only 50% at 20×. The etched stripe at x 5892 passes 8/8 samples from y 5312 to 5319, compared with 1/8 at the other end of the bar. The [ledger](ports.csv) marks the join tentative. The [switch test](tb.sv) exercises all three stages. With complementary decoder inputs, WXY produces `EP_b | EP_f = b` and WXI produces `~b`. Connecting WXN directly to WXI would reverse every result. The [transistor audit](src/audit.py) also checks the entire path from both proposed mode inputs. At (pin 12, pin 10) = (1,0), WXI is high and WJ4 is low. Both are high at the board setting.

**Upper branch of the proposed M0 line.** Starting at the through contact (15983,9872), the following [arms](evidence/block-branches.csv) and [legs](evidence/east-routes.csv) use the label WXM. The two proposed receiving gates are [MXQ and MXG](#upper-mode-receiver).

| Feature | Coordinates on native metal | Main evidence and uncertainty |
| --- | --- | --- |
| Small step and rise | (16297,9876) → (16297,9852) → (16334,9852) → (16331,8583) | Three of thirteen 20× approach samples are weak. The 1,269-pixel rise passes 100% and 98% on metal and 98% on the etched stripe. |
| Long upper metal run | (16331,8583) → (24145,8593) | Over 99% at both magnifications. At 50× the longest gap is two pixels. Moving the far end one track either way gives gaps of 387 and 720 pixels. The PR4 Q line appears to pass underneath near y 8591. No contact assigned there. |
| Rail and upper bend | (24145,7812) → (24145,7570) → (24138,5074) | The etched rail crossing at x 8693 passes all interior samples. The fifth wire from the left in a six-wire group turns east. Straight ahead past the corner gives zero support. |
| Entry to a logic strip | (25600,5074) → (25600,5400) → (25945,5399) → (25945,5500) | Both horizontal runs exceed 99% in both metal images. The final approach passes only 71% and 60% on metal. The exposed stripe at x 9346 passes all 29 interior samples. The proposed load here is MXG input 2. |

This route could distribute the same mode signal to the upper pad circuitry and a separate logic strip. Its continuity through the small step and its electrical role at both ends remain provisional.

#### Upper mode receiver

**Pin 10 appears to change the value sent to a register input.** The line from WXI reaches two gates in a strip above the main routing channel. The strip resembles one of the PU/PV receivers turned sideways. The proposed output returns through the channel to a possible data input. This path would give pin 10 a role even when pin 12 is low. It does not establish a factory test protocol.

**What is visible.** On native metal the line turns at (25600,5400) toward MXQ input 3 and continues east to (25945,5399) toward MXG input 2. At the second approach the exposed stripe is clearer than the metal. The [12 gate windows](evidence/east-cells.csv) match the transposed PU1 layouts at 0.910–0.952 on 50× metal, 0.860–0.917 on 20× metal and 0.531–0.857 on etched silicon. An independent comparison with the reflected PV1 cells gives over 0.86 on native metal for each, versus under 0.41 in the other orientation. This supports the layout. The [gate comparison](audit.csv) still favors a different family for MXQ by 0.0274 and MXL_p3 is weak.

The [12 local horizontal connections](evidence/block-branches.csv) have gaps of at most three native pixels. The four rival spans have gaps of at least twelve. The proposed J line from (25839,5592) to (25917,5592) passes the K drain. On the [etched scan](../inputs/scans/nintendo_pif-nus_mcmaster_2013-07-06_etched_04_00_mit20x.jpg), all 22 samples at x 9311–9332 pass at y 2026 and none pass two pixels above or below. Which drain drives that stripe is uncertain. Q has a nine-pixel offset between the turn at (25686,5377) and the descent at x 25677. The L-to-B bridge and the earlier WXY-to-WXI contact also remain provisional.

**Model prediction.** Define `Z = ~pin10` and `J = Z & (a | b)`. The six local inputs use the prefix `MX_` in [ports.csv](ports.csv). Their sources are open. The proposed output is `(data & enable2 & ~J) | (~arm & (data | ~b) & (J | (Z & d)))`.

| Pin 10 | Local condition | Predicted MXY output for either value of pin 12 |
| --- | --- | --- |
| High | Any | `data & enable2` |
| Low | a or b high | `~arm & (data \| ~b)` |
| Low | Both low | `(data & enable2) \| (d & ~arm)` |

The [switch bench](test-results.txt) and [device graph audit](src/audit.py) check all 256 combinations of the two proposed pad inputs and six local inputs. Toggling pin 10 changes the output in 19 of 64 local settings. Substituting K for J at G changes 54 of 256 results. Forcing just the Q or G mode input low changes 22 or 6. These differences distinguish hypotheses in simulation. No silicon measurements select the winning circuit.

**Probable destination.** Follow MXD in the [horizontal](evidence/block-branches.csv) and [vertical](evidence/east-routes.csv) measurements. From MXY at (26370,4818), the line turns south at (23882,4819), crosses the rail on the eighth track from the west and turns west at (23889,8336). The tap at (20018,8332) descends to (20021,9855). A westward continuation ends near (16070,8327) with no assigned load. On the exposed layer the drop at x 7204 passes 99.8% of interior samples. Changing one endpoint by a single track on any long horizontal run gives a gap of at least 141 pixels versus at most one on the traced path.

The line detours east to x 20144 between y 10023 and 10340. The straight shortcut passes just 21% and 14% of samples on the two metal images. From (20019,10340) it descends to (20013,12554) and turns west into [K19481_12440](evidence/repeated-cores.csv) near (19704,12554). All thirteen samples on the arm pass on both metal scans. The first 174 rows of this block match [PH4](#ph4-and-ph5-select-data-for-the-next-stage) at 0.920, 0.853 and 0.745 on the three images, versus at most 0.334 at the displaced positions. Aligning the PH4 and PH5 input stages separately predicts the observed row to within one native pixel. Their proposed data inputs enter from opposite sides.

The [MBR register candidate](#clock-and-feedback-at-mbr) now provides a proposed load for MXY. Its two possible feedback orders remain separate in the simulations.

#### Clock and feedback at MBR

**Pin 10 may affect what gets stored on a shared clock.** The [register at (19481,12440)](evidence/repeated-cores.csv) is a weak match as a whole. Separate fits of the clock, input, transfer and output sections support a more specific interpretation. MXY reaches the proposed data row. A separate pair of inverters supplies three clock taps. A possible fifth branch on the WAC line reaches the auxiliary stage. The [ledger](connections.csv) includes all three proposed loads.

| Proposed path | Native metal coordinates | Evidence |
| --- | --- | --- |
| Clock input | (19261,8817) → (19263,9862) → (19263,10865) → (19448,10865) | The [vertical measurements](evidence/east-routes.csv) pass on 96.4% of the exposed stripe at x 6929. The next WA_b turn at (19263,10958) is separate. Only 8% of the 20× samples pass between them. The [western extension](#opposite-clock-edges-at-d6-and-mc) reaches x 13608. The driver remains open. |
| MBB → MBC | Bridge (19632,10888), output (19425,10928) | Both [inverters](evidence/east-cells.csv) match the same families as WAB and WAC. All three images favor this orientation. |
| MBC → three clock inputs | (19423,11629), (19419,12337), (19419,12398) | Each vertical span exceeds 99.7% on both metal scans. All three [arms](evidence/block-branches.csv) approach independent clock landmarks within two rows. The northern two correspond to R19487_10946 and R19484_11656 in the [survey](evidence/sites.csv). |
| MXY → MBR.d | Turn (20013,12554), projected switches (19543,12524) and (19682,12525) | The data arm enters on the predicted row. Clock and data landmarks match the C1 pattern at 0.980 and 0.923. |
| WAC → MBR.aux | Tap (19393,12776), etched (6981,4628) | The [WAC line](#candidate-source-of-the-shared-control) passes within a pixel of this contact. The native contact match is only 0.618, versus 0.417 at the next crossing. The etched scan shows a bright point at the first contact. The auxiliary input is tentative. |
| Auxiliary drain → both control banks | (19443,12717) → (19442,12747) → (19437,13004) | A 78-pixel gap on both metal images separates this return from the nearby output loop starting at (19438,13099). |
| Outputs | MBY at (19415,13130) → MBI at (19413,13408) → MBJ via (19622,13429). MBX input at (19437,13190) | The Y line passes over 98% of samples on each metal image. MBX appears to take the separate loop. The sense link remains provisional. MBY appears to feed MLHRN and MBX appears to feed MLHBRN. |

**Feedback uncertainty.** The [section fits](evidence/block-banks.csv) recover transfer landmarks 19–21 at 0.935–0.947. The neighboring [landmark 18](evidence/block-sites.csv) scores only 0.097. At the master node the center track is continuous, but farther down the track 16 pixels east scores better on native metal. The two middle stripes at y 12685–12686 and 13037–13045 lack the obvious external arms seen on PH4. Their sources remain independent in the model. The etched N-side stripe comparison slightly favors the other orientation, 0.419 against 0.383. Both metal scans favor the proposed orientation.

**What the tests establish.** The [device audit](src/audit.py) checks 1,024 combinations with feedback connections held open. The [switch bench](tb.sv) then closes the feedback in both orders. With both controls and the WAC copy high, the input stage follows MXY while the clock is low and the register captures it on the rising edge. Both models reproduce that behavior and hold the sampled bit across 256 receiver settings. In that case MBX follows the sampled data and MBJ carries its inverse. With the clock high, pulling the auxiliary input low predicts opposite stored values in the two models. In total 28 of 32 [control cases](test-results.txt) distinguish them. Those are model predictions. The available photographs do not show which of these settings the chip can enter.

#### Two registers sharing the MBR clock

**MC1R and MC2R appear to sample separate signals.** The first two MBC clock taps line up with mirrored C1 registers directly above MBR. WAC taps 1 and 2 reach the slave and master control rows of MC1R. Taps 3 and 4 do the same for MC2R. The tentative fifth tap reaches a different structure inside MBR. There is no demonstrated serial connection between the three. Sharing these two wires does not establish that the pair belongs to a test register.

| Native 50× feature | MC1R | MC2R |
| --- | --- | --- |
| [Survey](evidence/registers.csv) | R19487_10946 | R19484_11656 |
| Clock and master control | (19423,11629), (19400,11412) | (19419,12337), (19396,12121) |
| Slave control | (19401,11097) | (19399,11808) |
| Data turn → south bend → west contact | (19902,11476) → (19899,18485) → (15907,18482) | (20432,12185) → (20435,19136) → (19946,19136) |
| Q turn → first crossing | (19309,11060) → (19307,11900) → (18665,11900) | (19331,11769) → (19330,11939) → (18634,11939) |
| Second crossing → last proposed arm | (18671,11459) → (17291,11460) → (17288,12752) → (16852,12752) | (18634,11498) → (17314,11499) → (17307,12781) → (16852,12781) |

All 68 [landmarks](evidence/sites.csv) score above 0.67. Both [feedback straps](evidence/dual-loops.csv) in each register exceed 97% support in both metal images. The [device model](devices.csv) uses the C1 layout fitted in six sections per register. Each [data line](evidence/east-routes.csv) has at least 99.5% support on its ten southbound spans in both metal images. The 20× scan shows a break north of each data contact. Above MC2R.d the native trace alone is ambiguous at 81% versus 14% on the other scan.

The [etched checks](src/audit.py) follow both Q crossings at rows 4309 and 4150 for MC1R and 4323 and 4164 for MC2R. Over 97% of samples pass on each. The final [arms](evidence/block-branches.csv) are weaker at 56% and 60% on 20× metal. Dark edges at etched rows 4621 and 4632 support separate tracks. The arms approach a [shared row control](#ten-row-controls-beside-the-mc-outputs). The [selector returns](#s5-selects-the-counter-load) suggest S5 drives MC1R.d and S4 drives MC2R.d. The row device type and routing from the complementary drains remain open. The [switch tests](test-results.txt) exercise all 64 starting states, input words and WAC input combinations. The proposed pair captures on a rising edge, holds across subsequent data changes and clears when WAC goes low. The test drives the data inputs independently. It cannot establish their source or the purpose of the circuit.

#### Ten row controls beside the MC outputs

**The two MC wires enter the same row on separate tracks.** At x 16852 the upper and lower control arms surround both register arms. This fits two separately gated bits sharing one enable. It does not show that the registers form a shift chain, or that a test pin enables the row.

| 50× y | Proposed role | Evidence |
| --- | --- | --- |
| 12727 | Upper enable | From the MD4I turn at (16781,12682) |
| 12752 | Upper data | MC1R.hi through (17288,12752) |
| 12766 | Center contact | Etched row 4625, x 5981–6060. The line approaches the supply track at x 16626. The join and polarity are open. |
| 12781 | Lower data | MC2R.hi through (17307,12781) |
| 12804 | Lower enable | Same MD4I line as the upper enable. The following 40-pixel interval to MD5I fails continuity on both metal scans. |

**Row logic.** The ten [gate pairs](evidence/east-cells.csv) MD0–MD9 each fit a reflected A3 NAND and an I3 inverter. All twenty beat the best available different-family competitor by at least 0.315 in the [layout audit](audit.csv). The center joins are inferred from the repeated pattern. The ten common input taps run between (16344,12090) and (16338,13645). All nine intervening [spans](evidence/east-routes.csv) exceed 97% support in both metal images. West of the last tap the line turns north at (15999,13644) and reaches (16006,9851). The ten outputs have separate breaks between rows. The MD1 individual input has a contact candidate inside the cell and no established western approach. The stained next row near y 13700 has a different layout and stays outside the gate count.

**Two long inputs.** The MD4 and MD5 branches pass through their respective contacts. Both continue north to the rail and south across the channel. The [arm measurements](evidence/block-branches.csv) and [vertical runs](evidence/east-routes.csv) use slice MD and labels row4 and row5 in walking order. Neither driver has been identified.

| Input | North contact | Tap | South offset | West bend → south bend | Last contact |
| --- | --- | --- | --- | --- | --- |
| MD4N.in1 | 16098,9851 | 16095,12758 | 16030,14866 → 15930,14866 | 15931,18229 → 15318,18229 | 14808,18906 |
| MD5N.in1 | 16122,9853 | 16118,12912 | 16092,14913 → 15952,14913 | 15954,18267 → 15366,18267 | 14808,18929 |

**Independent checks.** The 238 × 140 patch starting at (16660,12674) repeats at (16660,13355) beside MD8. Correlations are 0.887, 0.885 and 0.778 on 50× metal, 20× metal and the etched scan respectively. A horizontal reflection and shifts of one wire pitch score lower in each view. The MD4 upper gate arm has only 28% support on 20× metal, despite 96% on the native photograph. Its lower counterpart scores 67% and 98%. These short arms and the center connection remain provisional.

**Electrical interpretation.** The transistor walk checks all 2,048 input patterns for `sel[i] = common & row_input[i]`. Multiple rows can be active unless upstream logic prevents it.

#### Four wires from the row bank to the processor

**Two register bits may share a readout with a second row.** The two rightmost wires run beside both MD4 and MD8. At each row, a short bright bar at the top reaches ME2 and the bottom bar reaches ME3. The metal gate arms fall between those bars. The upper and lower contact windows match across the two rows at 0.745 and 0.838 on native metal. Both beat shifts of ±23 pixels by at least 0.28. The lower MD8 bar is the weakest at 66% strong samples on native metal. Its 20× photo has only a short interior. The [lower data arm](#two-data-arms-at-md8) appears to come from a buffer.

| Wire | Bank tap | Turn toward the processor | Western turn | Processor entry | Last point examined |
| --- | --- | --- | --- | --- | --- |
| ME0 | 16655,12866 | 14071,5579 | 4549,5577 | 5092,7160 | 7215,7160 |
| ME1 | 16753,12897 | 14094,5602 | 4572,5600 | 5092,7137 | 7578,7137 |
| ME2 | 16814,12515 | 14117,5625 | 4596,5623 | 5091,7114 | 6921,7113 |
| ME3 | 16913,12554 | 14140,5648 | 4619,5646 | 5093,7090 | 6615,7090 |

**How to follow the four routes.** For each ME slice, follow link 0 through link 12, including the subdivisions of 5 and 9, in the [vertical](evidence/east-routes.csv) and [horizontal](evidence/block-branches.csv) tables. The order follows the trace from the bank and leaves direction open. The four elbows in link 3 coincide with etched stripes at x 5833, 5841, 5850 and 5857. The fourth is fainter. Near the upper edge the lanes cross the broad supply at x 12028–12139. Independent 20× coordinates preserve their order across this crossing and along the long western section where matching a single wire can slip by a pitch. Order reverses in y at the processor. No processor gate, bit significance or transaction type is assigned. ME1 has a 60-pixel weak interval above its bank tap. Its continuation through the entire bank is less certain than the long external route.

**Center connection.** Five additional [outer rail spans](evidence/pad-rails.csv) extend from (16629,9910) to (16620,12766) and (16619,13446). On these narrower sections the bright fraction measures interior contrast of at least 25 above the two edges. The minimum is 93% at 50× and 96% at 20×. The center square near (16615,12766) repeats at (16615,13448) with correlation 0.933. This puts both squares within the same apparent rail. Ground is plausible under the [supply convention](#five-gates-around-r1). The buried joins and polarity are unresolved.

**Electrical check.** The [switch trial](tb.sv) connects MD4 and MD8 to the same two lines. It uses the two MC outputs for MD4. For MD8 it uses a free upper bit and a second bit passed through MFI and MFJ. If each branch has two active-high series switches, either selected row can connect its line to the center rail when its data bit is high. With both rows enabled the two conditions combine by OR. With neither conducting the model leaves the line floating. All [65,536 combinations](test-results.txt) pass, including both center levels and simultaneous selection. This checks the conditional model only. The [SI ledger](block-diagram.md#rcp-si--stage-1) includes the MD4 series pairs as weak projections, with the center rail left undriven. MD8 remains outside the device count. There is no established link between these row enables and the [grounded test inputs](#grounded-pins-10-12-and-14).

#### Two data arms at MD8

The two inner fingers between the MD8 select arms head east and then south. Their order reverses at the channel. The names high and low describe position at MD8, independent of voltage. Follow slice MF in the [vertical measurements](evidence/east-routes.csv) and [horizontal measurements](evidence/block-branches.csv).

| Arm | MD8 finger → turn | Etched crossing row | South turn → contact | Proposed source |
| --- | --- | --- | --- | --- |
| MF_high | (16852,13431) → (17168,13438) | 6531 | (22088,22501) → (22561,22501) | Open. This bar lies above PHWQ and is separate from its assigned output at (22653,22673). |
| MF_low | (16852,13461) → (17029,13469) | 6522 | (22070,22395) → (22574,22389) | MFJ output, provisional |

At the central underpass, 93% and 85% of the exposed samples show a bright center. The flanks four pixels away score under 7%. The two short legs crossing the east rail are less clear at 55% and 72%. Only 56% of the native metal samples support the final lower arm across a stitch. A dark stripe runs along 95% of the same stretch on the etched photo.

**Buffer hypothesis.** The next pair below PWTK and PWTL repeats their two-inverter layout. On the native photo the top of W7 is displaced by (0,139) and the bottom by (−5,131). On both 20× photos the whole pair fits 50 pixels below its neighbor. The intact pair correlations are 0.867 on metal and 0.705 on the etch. Shifting by a wire pitch scores below 0.22. The native W7 score alone is weak at 0.549. The projected n-channel sites of both cells also have low etched contrast, especially MFJ_n1 (−1.85). MFI and MFJ appear to share (22668,22426). Two inversions would preserve the input bit.

The input runs from (22251,22447) north via (22256,21814) and (22442,21815) to the rail at (22449,18271). The proposed continuation to (22452,16874) has 58% etched support. The [column 04 route](#column-04-to-md8-and-the-adjacent-clock-line) continues from there. The [device audit](src/audit.py) checks both values through the four switches. The two proposed links into MFI and MFJ enter the driver count. The MD8 fingers remain conditional loads in the [switch trial](tb.sv).

#### Column 04 to MD8 and the adjacent clock line

**Possible readback of shared state.** The proposed route from 04G18 to MFI would carry the auxiliary bit through two inverters to the lower MD8 finger. With complementary Q and P, the bit would be `T & PHV_en` when Q is high and `H & PHV3_a` when Q is low. These are the two [returns to 04U2](#two-candidate-state-returns-to-column-04). The upper finger still ends above PHWQ. The similar PYDQ layout has an output at the top, but PHWQ also has a distinct lower route to PHWE. No short between those arms is assumed.

| Proposed path | North contact | Channel turn → west end | Rail exit |
| --- | --- | --- | --- |
| 04G18.out → MFI.in1 | (23024,16158) | (23031,16850) down to (23031,16873) → (22452,16874) | (22449,18271) |
| 03G17.in1 and MG4–7.in1 | (23000,16375) on the arm from (22814,16375) | (23007,16851) → (22474,16848) | (22472,18271) |

**How to distinguish the turns.** The vertical strips at etched x 8292 and 8283 show a bright center in 92% and 90% of the samples respectively. The 23-pixel step below the eastern contact has only six interior samples on the native photograph. All six pass, compared with zero under the western contact and zero toward PHM3. The second metal image supports four of six resampled points. The resulting two westbound arms pass at least 89% in both metal photographs. These are tentative joins. In particular the 03G17 input at y 16375 has a short break to the output at y 16344. The ledger keeps `clkB` separate.

**Four inverter inputs.** Follow slice MG in the [route table](evidence/east-routes.csv) and [branch table](evidence/block-branches.csv). The wire south of the rail has over 98% support in both metal views. The candidate inverters immediately above PK4–7 resemble a vertical reflection of 02G36. MG6 is the weakest on native metal at 0.666. Its other two scores are 0.742 and 0.704. The projected n-channel points for MG4–6 have weak etched contrast. Comparing a 21 × 21 window around the n strip alone gives 0.701–0.794 across all four etched copies. Moving by one pitch scores at most 0.365. The outputs remain local hypotheses with no assigned loads.

| Cell | Turn on shared line | Dark etched arm (x range, y) | Candidate output contact |
| --- | --- | --- | --- |
| MG4 | 22464,24228 | 8098–8127, 8769 | 22672,24175 |
| MG5 | 22462,21288 | 8098–8127, 7706 | 22670,21234 |
| MG6 | 22464,24228 | 7875–8082, 8769 | 21774,24174 |
| MG7 | 22462,21141 | 7875–8082, 7653 | 21772,21086 |

**Where the clock evidence weakens.** At (22472,18146) a branch runs west through the underpass at etched row 6564, then south at (18964,18140) and west to (18687,19400). ZCO is a candidate driver farther west. The underpass has 95% bright support compared with at most 2% on either flank. Only 31% of samples pass on the short etched section between the branch and the rail exit, despite the strong double contact at the exit. The four loads are provisionally grouped with `34/clkIn`. The earlier 04R1 assignment and the destinations of the four local outputs remain uncertain.

**Electrical checks.** The [switch bench](tb.sv) compares the four local outputs with 03G17 under the shared-input hypothesis and checks both MD8 buffer stages across 64 combinations. The [graph audit](src/audit.py) also propagates both register returns through the selector and MFI/MFJ for 512 settings. The clock and auxiliary logic are driven independently. No experiment here establishes a factory test function.

#### Two registers on the western clock branch

**MH2 may shift one bit into MH1 on a rising edge.** Both candidates fit the mirrored C1 layout in six sections. The [site survey](evidence/sites.csv) finds 34 of 34 landmarks above 0.65 on MH1 and 32 of 34 on MH2. Each has two [feedback straps](evidence/dual-loops.csv) with more than 97% support on both metal scans. One proposed transistor, MH2R_master_inv_p, is weak on both metal images. No wire from the test pads to this pair has been established.

* The [clock line](evidence/east-routes.csv) continues south from (18687,19400) to (18684,22155) and (18686,22858). Both legs have over 98% support on each metal scan. The [second clock arm](evidence/block-branches.csv) follows y 22865 toward the projected gate row at 22866. The original trace put the outer arm on the contact center at y 22858. At x 18542–18566 all 25 samples pass at y 22865 and all have negative contrast at 22858. The two superseded pieces remain as disconnected controls. Across x 18445–18671 the fixed line passes 223/227 samples, against zero on either flank eight pixels away. The corresponding 20× line passes 56/81, compared with at most seven on either flank. Etched row 8274 passes 44/79, compared with at most one. The straight span is supported. The last twelve pixels into the ring at (18686,22858) are less clear. The next 45 interior samples below the second tap all fail on both metal scans. The gate below it appears to use another wire.
* The control line near x 18731 has four westward arms at y 21620, 21937, 22333 and 22649, matching both latch controls in both cells. Two contacts at y 22170 and 22486 face east. They appear to reach the two latch controls of MH3. The southern extension appears to reach WAI.
* The lower data input runs from (18253,22712) to (18253,22921) and turns east. Tracing through either end to the neighboring feedback loops fails on both photographs. The east arm reaches the proposed MHB output.
* The upper data input turns south at (18591,22000). A break separates the contacts at y 22178 and 22201. Following the lower contact west would lead to the proposed complementary output. At the upper contact the etched stripe instead bends east to x 6698 on row 8026 and south to row 8069, where it turns west toward the other output. The [audit](src/audit.py) checks the two bends and the intervening stripe. Metal hides the exact layer change. Output polarity and continuity through the bend remain tentative.

#### Seven registers on one control line

**One incoming bit appears to reach two register pairs by different routes.** The line called MH_src reaches MH5 directly. It also appears to reach MHB, a two-input NOR feeding MH2. If the short connection from MH4 is on its complementary output, MH2 receives `MH4.Q & ~MH_src`. A high MH4 would let the two pairs sample opposite polarities. A low MH4 would force MH2's next bit to zero. The clock groups may change at different times.

The [control track](evidence/east-routes.csv) runs from (18734,19446) to (18732,23490). Fourteen arms line up with seven pairs of latch controls, including two eastward arms to MH3. All 14 intervening vertical spans exceed 96% strong samples on both metal scans. An extra eastward turn at (18732,20581) appears to feed MJN. The [site survey](evidence/sites.csv) and [feedback measurements](evidence/dual-loops.csv) are independent of this routing assignment. All seven cells have at least 32 of 34 site matches above 0.65 and two feedback straps with more than 95% support on both metal photographs.

| Proposed clock group | Data connections | What remains uncertain |
| --- | --- | --- |
| MH1 and MH2 | MHB → MH2 → MH1 | The offset clock contact and the output polarity at MH2 |
| MH5 and MH7 | MH_src → MH5 → MH7 | Driver of the proposed PL clock and polarity of MJY |
| MH4 and MH6 | MHN → MHI → MH4, separate MH6 input at (18215,21274) | Clock step at etched x 6698 and the MH6 data source |
| MH3 and candidate MJ | H8 → MH3 → H9, MJX feedback via MLHJN | Overlap above the fall detector, shadow at the third clock strap |

**Proposed PL clock driver at the RAM edge.** The [output track](evidence/east-routes.csv) runs from the left drain at (15311,3285) through (14708,3284) and (14708,3955), then bends at y 4080 to meet the western backbone at (13608,4921). The three contact matches score 0.965, 0.927 and 0.941. The [horizontal sections](evidence/block-branches.csv) show different contrast on the etched scan. Row 1198 is dark through 180 of 185 sampled columns and row 1484 is bright through 388 of 390. The neighboring input follows rows 1178 and 1470. The [audit](src/audit.py) checks the two paths separately against displaced controls.

RCKI and RCKY match I3 and W8 inverter layouts in both metal photographs and the etched view. The proposed central connection at (15418,3270) gives two inversions. The polarity is a circuit prediction. The input passes (14685,3230) and (14685,3955), turns west at y 4041 and appears to reach (13029,7054) via (13513,4875). The short jog at y 4123 and its two adjoining legs remain dashed because the native metal measurements are weak. The proposed upstream gate is RCKA.

**A possible clock control at the SM5 edge.** RCKA at (12101,8243) resembles a vertically reflected copy of MLBU inside the lower-left quadrant. Comparing the interiors gives 0.804, 0.689 and 0.713 on native metal, 20× metal and the etched image. Without reflection these fall to 0.255, 0.213 and 0.145. Its six proposed devices come from 02G09. The transistor walk predicts `PL_clock = !(A | (B & C))` after the two inverters. A high A would hold the line low. With A low, both other inputs must be high to pull it low. Which input carries the periodic signal is unknown.

From (13029,7054) the line goes west to x 12348, bends around the rail near y 7356 and returns west at y 7746. Five of six [fixed etched runs](src/audit.py) pass more than 96% of samples. Displacing the centers by three pixels gives fewer than 5%. The elbow at y 7356 has only 16% native support and 39% etched support. The proposed branch at (12246,8030) leads via (12185,8185) to the central contact near (12222,8262). The descent and final bend into this contact are uncertain. The route and three approaches add 15 solid and five dashed segments to the [map](../views/PIF-coverage.png).

| Input | Turn | Evidence and open ends |
|---|---|---|
| A | (12448,8271) | South to (12448,8629), both fixed metal centers pass over 96% with zero shifted hits. The northern stretch to (12448,8055) is weaker. |
| B | (11915,8304) | North past (11915,8135), possibly to (11915,7826). The gate arm passes 78 of 79 columns on etched row 3014. |
| C | (12068,8334) | South to (12069,8605), west and north to (11952,8449). All 26 samples on etched row 3025 pass at the gate. |

The connected [test](tb.sv) drives all 64 ordered pairs of three-bit input values. After settling, MC captures on 15 rises, D6 on 15 falls and both hold on the other 34 trials. A separate transistor calculation checks all eight levels through RCKA, both inverters and four downstream branches. These are logical predictions under the proposed wiring. Neither test establishes physical clock timing or excludes glitches.


**Driver of C.** The line from RCKA input 3 returns to a drain at (11846,8452). All 34 sampled columns on etched row 3064 support the [short arm](evidence/block-branches.csv) to (11952,8449). The proposed inverter RCKCA has a local bridge at (11725,8429). The upstream three-input cell RCKCN matches a vertically reflected copy of EQ1 at 0.871, 0.774 and 0.683 on native metal, 20× metal and the etched image. The unreflected controls score below 0.33. The A2 and output A windows overlap at the bridge. They describe separate transistor sites.

The supply order matters. A narrower F4 NAND3 template also fits. The [rail check](src/audit.py) shows a bright crossbar from (11878,8096) to (12101,8096), joining the right bank here to the left bank at RCKA. Native and 20× medians are 218 and 197. The displaced rows are below 95. Both vertical legs have native medians above 205. Taking the left rail at RCKA as VDD gives a mirrored NOR3 here, followed by an inverter. The rail connection is clearer than its absolute polarity.

This predicts `C = c1 | c2 | c3`. Input c1 runs west to (11460,8343) with a weak northern extension. Input c2 steps from (11360,8374) to (11360,8335) and west to (11056,8335). Input c3 turns south at (12022,8404) toward (12022,8574). Their sources remain open. The rival NAND3 and inverter would give `C = c1 & c2 & c3`.

**Timing consequence for MC and D6.** The [connected test](tb.sv) drives the five inputs in two groups. For each of 1,024 ordered pairs it lets A and B settle before the three C inputs, then repeats the experiment in the opposite order. In each sweep 207 net rises and 207 net falls are expected from the endpoints. Another 21 cases have a pulse between equal endpoints, so MC and D6 each capture 228 times. Six of the 32 settled inputs distinguish the two supply interpretations. With A low and B high, set one or two of the three c inputs high. The proposed OR pulls PL_clock low whereas the AND alternative leaves it high.

For example, go from `A B c3 c2 c1 = 00001` to `01000`. If B rises first, PL_clock falls until C clears. D6 then MC can capture. If C clears first, PL_clock stays high. The first simultaneous switch simulation also showed a capture on this transition, prompting the two explicit order checks. These trials assume enough time to settle between changes. Actual delays, pulse filtering and whether these inputs can change together on the chip remain unknown.

The [switch tests](tb.sv) drive the proposed pair into all eleven loads in separate fixtures. They cover 16,384 patterns at the four PL master inputs, 16 combinations at the western NOR pair and 1,024 rising and falling cycles at MH5/MH7 and MC with opposite sampling at D6. The independent transistor calculation checks both input levels through the four downstream inverters. These checks constrain polarity and capture behavior. They cannot verify the hidden layer changes or determine the absolute clock rate.

**MH5 and MH7 appear to use the PL clock.** From MH7 at (18641,19980) the wire turns east at (18640,19361) and north at (18935,19361). Two contacts 85 pixels apart carry it across the wide rail. The [upright](evidence/east-routes.csv) ends at (18933,18117), one track below PHU_copy. The [horizontal runs](evidence/block-branches.csv) meet the third lane from the bottom of the bus at (19738,18119) and (20710,18124), then PL_clock at (21352,18122). PHU_copy uses the fourth lane through (19738,18094) and (20710,18101).

The [audit](src/audit.py) checks five fixed lines in both metal scans. Each passes over 98% of native samples and at least 95% at 20×. The displaced controls pass under 2%. Adaptive tracking loses ten consecutive samples on the 20× upright, so the fixed check matters here. In the gap between the metal runs, 327 of 350 columns on etched row 6556 clear both flanks on average by more than ten levels. Moving four rows up or down gives at most 16. The [map](../views/PIF-coverage.png) shows the six measured spans. The transitions between layers remain provisional. RCKY is the proposed driver. The [ledger](ports.csv) groups eleven inputs under PL_clock, including MBB, MLD6C and the two buffered clock paths to PHM and PJ.

**Western continuation to the MB feed.** From (18933,18117) the same bright lane runs west to a contact near (15204,18113). On the native scan, interpolating y 18111 to 18117 from x 15220 through 18916 gives 3,697 of 3,697 samples more than ten levels above the mean at ±9. At 20×, interpolating y 6539 to 6538 over x 5475–6808 gives 1,333 of 1,334 at ±3. Both displaced centers give zero passes on both scans. The lane is above north_clock and below PHU_copy. Etched row 6557 has 93.3% support across x 4894–5460 toward the MB_feed turn at (13604,18110). The upper contact scores 0.949 on the native photograph. At y 18110, 115/115 samples east of it pass the fixed contrast test and 0/69 to the west do. The corresponding 20× counts are 39/40 and 0/24. The etched upper arm ends here while the vertical metal continues south.

**Two separate turns.** The adjacent contact at (13581,18134) scores 0.934. The second etched lane has 541/567 strong samples at row 6565, against just one at the intervening row 6561. Its continuation through (15203,18133) reaches the MG_phase fork at (18964,18140) feeding MH1 and MH2. The proposed PL_clock branch stays on the upper lane. The [route table](evidence/east-routes.csv) and [crossings](evidence/block-branches.csv) follow both lines around the southwest bend.

| Register pair | Bend west | Etched row across both rails | Last contact above the WZ cells |
|---|---|---|---|
| MH1 and MH2 | (13580,20087) | 7273 | (7693,20154) |
| MH5 and MH7 | (13604,20110) | 7281 | (7753,20152) |

Each rail crossing passes all 36 western and 32 eastern etched samples. Moving four rows in either direction gives at most two passes per crossing. The two last contacts score 0.942 and 0.917. They sit between WUJ and WZB, with narrow traces crossing the WZ_a and WV_bus rows. On etched rows 7305–7353 the ridges at x 2751 and 2774 pass 28 and 32 of 49 samples against flanks four pixels away. At the four crossings near native y 20186 and 20230 the best ring matches within eleven pixels score 0.331–0.576. Below the rail, contrast shifts sideways and the straight paths lose support. A contact near (7747,20424) scores 0.850, but its connection to the vertical arm is unresolved. The solid routes stop at the two stronger contacts above the rail. Two tentative extensions reach the outer gate stripes below. Neither contact establishes the clock driver. The parallel WZC–WZE outputs reach a separate lane.

**Candidate source for MG_phase north of the bend.** Follow the native stripe from (13581,18134) north to (13580,16394), then east to (14834,16393), north to (14833,16014) and east to the contact near (15226,16009). The three turns score 0.908, 0.934 and 0.947 against the ring template. The two vertical runs pass 100% and 99.7% of native samples and 99.8% and 97.5% on raw 20× using `measure`. The first run has an equally strong neighbor, so the turn matters. In the etched view the westward line stops near (5333,5941) and a separate line starts near (5411,5942). The native row between x 14850 and 15034 lacks the northern edge of the westward line. Keep WYZ7_data at (15050,16393) separate.

**Two proposed inverter stages.** The [cell fits](evidence/east-cells.csv) favor rotated 01I2 for ZCI and rotated 01B6d for ZCO. Native, raw and etched scores are 0.864/0.787/0.626 and 0.819/0.675/0.798 respectively. Reversing the vertical orientation scores at most 0.468. The paired contacts at (15226,16009) and (15403,16010) lie on the projected output side of ZCO. The [drain bar](evidence/block-branches.csv) passes only 80% of native and 58% of raw samples, but all 49 interior etched samples on row 5799. The next pair at (15226,16148) and (15403,16150) remains separate.

ZCI's output contact at (15302,16086) is six native pixels east of the proposed link to the ZCO gate at (15296,16048). The [neck](evidence/east-routes.csv) passes 76% at 50× and 52% at 20×. Fixed lines at x 5500 pass 11/13 raw and 14/14 etched samples. The lateral step remains tentative. ZCI's input reaches the middle bend at (14759,16106), heads north to (14761,15908) and then west to (12522,15909). On the etch, 780/792 samples pass at row 5761 compared with fewer than six three rows either way. The driver west of this contact is unknown.

**Capture polarity.** The [device audit](src/audit.py) propagates both input values through ZCI and ZCO to MG4–7 and 03G17. These five outputs invert the proposed buffer input. The [switch bench](tb.sv) first checks that MH4 low masks MH2 data, then raises MH4 and presents all 256 eight-bit sequences, complementing each bit between edges. With both inverters MH2 captures the complement of the rising-edge data and MH1 follows one sample later. Tapping the intermediate node changes all 2,048 MH2 captures and all 1,792 subsequent MH1 comparisons. This distinguishes the models under that stimulus. Physical polarity still depends on the offset link and MH2 routing.

**A possible clock receiver between WUJ and WZB.** The [cell fits](evidence/east-cells.csv) favor two opposing NOR gates, WZL and WZR. Each has two p devices in series and two n devices in parallel in the [switch model](switches.sv). All eight projected devices clear the metal screening test. The complete layout has three transposed copies at native upper-left coordinates (6318,17363), (11652,8908) and (12125,10177). The [audit](src/audit.py) compares a 144 × 202 window starting at (7655,20324) with each copy. Native correlations range from 0.837 to 0.847, raw 20× from 0.834 to 0.885 and etched from 0.623 to 0.785. All reflections score below 0.30. This identifies a repeated layout more reliably than either individual gate.

| Proposed gate | Clock and outer p gate | Inner p gate | Possible p drain | NOR vs NAND layout score |
|---|---|---|---|---|
| WZL | MG_phase (7687,20371) | (7706,20371) | (7663,20331) | 0.592 vs 0.223 |
| WZR | PL_clock (7759,20369) | (7740,20369) | (7782,20330) | 0.564 vs 0.203 |

The [two approaches](evidence/east-routes.csv) end within one native pixel of the projected p gates. The contacts would be inputs in this model, so neither resolves a missing clock driver. The central contact pattern differs from the straight bridge on MLHAT and MLHAL. Averaging over x 7715–7731, row 20416 is 64.7 levels darker than the brighter flank eight rows away. Nine rows farther south the line is 60.2 levels brighter. All three rotated copies show the same reversal. An offset bright line does not identify which two terminals connect.

**Feedback remains open.** The [bench](tb.sv) drives the four stripes independently and checks all 16 combinations. If each output connects to the other inner input, the pair acts as a set/reset latch. With both clocks low, either complementary output pair is stable. With one high, its own output is low and the opposite output high. With both high, both outputs are low. This gives five stable assignments in total. The test does not predict which state wins if both clocks fall together. The [ledger](ports.csv) leaves the inner inputs and output loads open pending evidence for the ties.

**Shared clock prediction.** In the [connected switch bench](tb.sv) the proposed direct MH5 and MH7 clock rises with the two-stage MC clock. MLD6C inverts this same input, so D6 samples on the falling edge. All 256 pairs of independent four-bit histories passed across 1,024 cycles. Forcing both data inputs to change between edges makes a competing MH5 model clocked after MLD6C differ on every capture. The test checks polarity and timing under the proposed wiring. It does not resolve the buried contacts.

**Which clock would change the result?** The [switch test](tb.sv) independently pulses PL and the adjacent PHU copy in separate data windows, with MH1 and MH2 stopped. Each of the 16 four-bit input sequences on PL is paired with all 16 sequences on PHU. The PHM and PJ buffers follow PL. Choosing PHU instead for MH5 and MH7 changes the register pair in 704 of 1,024 samples and the rising-edge detector in 416. This is a prediction for those stimuli. The phase relationship on the actual device is unknown.

The [shared input](evidence/block-branches.csv) runs from a turn beside the long block K18846_19727 at (18780,19740) through (18779,20550) to (18778,22905). MJY is the proposed driver. The first turn faces east and the second feeds MH5 to the west. At the third, an etched edge at row 8290 leads west to a small step towards MHB. The other input appears to reach the central contact (18437,22975) from (18438,23058). The two vertical feedback loops inside MH4 lie farther west. The mirrored NOR template scores 0.852, 0.731 and 0.687 on the two metal scans and etch. The opposite orientation scores at most 0.372.

The [MH5 output](ports.csv) at (18709,20131) runs north to MH7 data at (18710,19825) and south to (18709,21506). Only 9% and 1% of the samples pass in the interval to the MH3 turn at (18707,22131). The two outputs remain separate. The MH4 clock arm uses an etched bend from row 8558 to 8581. Its outer arm shares a long upright track with the MH6 clock contact at (18755,21429). The MH6 output appears to reach the east side at (18662,20611). The arm aligns with the second input of MJN.

#### Two possible inputs from the central bus

**MH6 and MLA4 take separate paths.** The short break between (18215,20657) and (18215,20690) separates MLA4A.in4 from MH6.D. Looking north from MH6, the metal jogs east to x 18238, passes the end of the MLA4 wire, then moves west by six pixels. The two tracks approach the S4 crossing 19 pixels apart. Their [vertical segments](evidence/east-routes.csv) and [horizontal segments](evidence/block-branches.csv) use the D6 and A4 labels in slice MH.

| Receiver | Possible path through the supply rail | Turn east and then north | Remote contact |
| --- | --- | --- | --- |
| MLA4A.in4 | (18210,19356) to (18167,19356), then (18167,19280) | (18169,18858) to (20272,18858) | (20270,15113) west to (19705,15107) |
| MH6R.d | (18229,19334) to (18190,19334), then (18190,19281) | (18193,18904) to (20295,18904) | (20299,9884) west to (19710,9885) |

Both long eastward runs exceed 99% support on both metal photographs. The [fixed native profiles](src/audit.py) through the two northern tracks and the lower MH6 track exceed 99.7% at the ten-level threshold. Neither nine-pixel displacement passes anywhere. At y 17179 the MLA4 center ties its flanks. Both buried sections are provisional. The weakest join is the MH6 elbow beside S4. The original broad test gave only 36% on the upright. Centering on the visible metal at x 18190 gives 33/33 interior rows and at 20× x 6547 gives 11/11. The horizontal arm also passes through x 18217 (28/28 native and 10/10 at 20×), with zero hits on four displaced lines in each view. A trough near x 18220 still interrupts the approach to x 18229. That join, the S4 crossing and the buried supply crossing farther north remain conditional. The proposed MLA4 driver is MXA4. Its own input is open.

The [switch test](tb.sv) drives the two candidate lines separately with independent capture clocks. Swapping them changes MH6 in 16 of 32 cases and MLA4 in six. MLA4 only distinguishes them when the right select is high and the other term is low. This tests the receivers without assuming which cells drive the contacts.

#### Eight parallel inputs to the eight-bit shift path

The eight proposed inverter outputs north of the channel follow the shift register in reverse order from top to bottom. G4 is the last stage and A1 is the first. Each output appears to feed the fourth input of one selector. The [inverter fits](evidence/east-cells.csv) use 04G09. All eight score above 0.73 on each of the three photographs, with the opposite vertical orientation below 0.36. The output contacts and turns below are native 50× coordinates. Each inverter input is a projected gate window. Its proposed NAND driver is described [below](#shared-enable-and-the-western-byte).

| Candidate driver | Drain | Turn south | Turn west | Above supply | Below supply | Selector |
| --- | --- | --- | --- | --- | --- | --- |
| MXG4 | 19701,13752 | 20127,13757 | 20132,18719 | 17518,18718 | 17517,19279 | MLG4A.in4 |
| MXG3 | 19701,14022 | 20058,14028 | 20062,18648 | 17070,18646 | 17066,19275 | MLG3A.in4 |
| MXG2 | 19701,14294 | 20011,14300 | 20016,18602 | 17000,18600 | 16997,19275 | MLG2A.in4 |
| MXG1 | 19705,14565 | 20038,14571 | 20039,18625 | 17046,18623 | 17044,19274 | MLG1A.in4 |
| MXA6 | 19704,14836 | 20224,14842 | 20225,18811 | 18115,18811 | 18113,19280 | MLA6A.in4 |
| MXA4 | 19705,15107 | 20270,15113 | 20272,18858 | 18169,18858 | 18167,19280 | MLA4A.in4 |
| MXA3 | 19705,15376 | 20201,15383 | 20202,18788 | 17588,18788 | 17586,19279 | MLA3A.in4 |
| MXA1 | 19705,15647 | 20179,15653 | 20179,18765 | 17565,18765 | 17563,19279 | MLA1A.in4 |

The [audit](src/audit.py) walks each route from the selector to its proposed driver. On both long legs of every path, fixed native centerlines pass over 99.2% of samples. Controls displaced nine pixels pass under 0.1%. The metal entering the supply crossing is visible on each side. Continuity underneath remains inferred. The G2 vertical run has a 260-sample gap in the 20× measurement, so the map also marks that run as tentative. The short drain arms have lower 20× support (62–80%) than the long runs.

Three [lower-layer approaches](evidence/block-branches.csv) account for the less direct paths.

* A3 ends at (17588,21599), separated from the MLA1R return at y 21636. The etched stripe steps down near x 6344 and back up near x 6418. Its middle run at etched y 7825 passes 86% of samples. The clear input above takes a separate path.
* A6 turns at (18113,19434). The etched vertical at x 6546 passes 82 of 84 interior samples. The final short arm at etched y 7125 passes only 68%. The projection overlaps the long MLA1_north metal run. No junction is assumed.
* G3 crosses east from (17068,20111) to (17657,20115), south to (17657,21081) and west across the register bank. The two etched horizontal profiles pass 100% and 99%. The [stepped return](evidence/east-routes.csv) at etched x 6156 and 6172 reaches the existing MLA_side arm at y 21813 in native coordinates. The second leg passes only 73%, leaving the join provisional.

For each bit, the proposed gate pair produces `(serial & enable) | (right & ~driver_input)`. A1 uses S for enable and the other seven use L. Across 524,288 combinations of the 19 independent inputs, the transistor model matches these expressions. Each of the 56 substitutions of another lane changes 98,304 results. Reversing any one polarity changes 196,608. These predictions distinguish candidate wirings in simulation. They have yet to be checked on a running chip.

The [clocked test](tb.sv) drives the eight inverter inputs in physical row order. For all 256 bytes, the register captures the complement, holds it when every input changes and advances one stage on the next serial clock. The test puts the previous top input on the external serial pin to check the entering bit. It does not imply a physical loopback.

#### Shared enable and the western byte

The common stem is the continuation of [MLHBUY](#b-nonzero-and-the-shared-western-line). Its output at (19439,15920) reaches the lowest tap at (19441,15774) via the existing `H north BU 1` segment. Seven further [segments](evidence/east-routes.csv) reach the highest tap at (19440,13880). Every tap is within five native rows of both projected transistor gates on the upper NAND stripe. The lower stripe lies at least 20 rows away. Reversing the pins makes no logical difference to NAND, so the [audit](src/audit.py) checks their positions separately.

Each row contains a proposed reflected 02G69 input inverter, an upright A3 NAND2 and the previously fitted 04G09 output inverter. Independent matches for the two added gates exceed 0.59 on all three scans, beating the opposite orientation by over 0.15. The short internal links between those gates are inferred from the layout. Their continuity is less certain than the shared stem. The enable arms have 88–99% support on native metal and 51–62% at 20×. The west input arms have 91–99% and 72–85% respectively. The projection predicts `parallel = enable & ~west` on each bit, with `enable = (MB_x & MLB6_track) | MLHAR_side`. An inactive enable therefore offers zero to each parallel selector. It does not directly clear the registers.

The [switch walk](src/audit.py) and [clocked test](tb.sv) cover all 256 western bytes under all eight combinations of the three control inputs. Each bit differs from an ungated complement in 384 of 2,048 cases. Reversing its data polarity changes 1,280 outcomes. With parallel load selected, the eight registers capture the predicted byte and hold it while both data and control change. This tests the wiring hypothesis independently of the unresolved source cells.

| Bit | Input contact | Channel bend | Western turn | ROM-side contact or last visible point | Etched arm row |
| --- | --- | --- | --- | --- | --- |
| G4 | 19162,13980 | 19164,17166 | 13906,17160 | 8474,22867 | 8282 |
| G3 | 19184,14251 | 19188,17189 | 13859,17183 | 8428,22581 | 8179 |
| G2 | 19209,14521 | 19211,17212 | 13813,17206 | 8380,22298 | 8076 |
| G1 | 19232,14792 | 19234,17235 | 13767,17229 | 8333,22012 | 7973 |
| A6 | 19255,15063 | 19257,17258 | 13720,17252 | 8287,21725 | 7869 |
| A4 | 19278,15332 | 19280,17281 | 13674,17275 | 8243,21442 | 7766 |
| A3 | 19301,15603 | 19304,17305 | 14228,17298 | WY_N10 at 14229,20262 | Open |
| A1 | 19324,15874 | 19327,17327 | 14205,17321 | WY_N9 at 14206,20201 | Open |

The eight channel runs pass more than 99% of both metal profiles. Crossing the supply rail near y 16500 remains conditional. MXA3 has weaker 20× registration on the approach from y 15603. Six lanes continue south and then west on alternate tracks. Their long westward spans exceed 99.4% on both scans. Narrow registration can slip to an adjacent lane. On the 20× metal photo, wide windows at native (7952,19872) and (13280,19520) register at (2848,7180) and (4774,7050). The fixed tracks between those independently located elbows pass over 97.8% of samples. Moving them three pixels to either side gives under 13%. The paired contacts near x 8750 straddle a rail. The next crossing, at y 20802–20894, passes 30 to 33 of 33 etched samples per lane. Six [arms toward x 8965](evidence/block-branches.csv) pass 92.7–100% on the etched image, compared with at most 5.2% on displaced controls. The 20× metal alone gives only 16–51% here. The [companion arms](#ram-lines-beside-the-mx-arms) now have separate routes. The exact local gates remain open. In a search around the G4 arm at (8474,22867), short inverter windows near (8867,22857) and (8867,22863) match in opposite orientations at 0.648 and 0.667. That is insufficient to identify either the local gate or its polarity. The two remaining inputs MXA1I and MXA3I follow WY_N9 and WY_N10 through the [dark intervals](evidence/rom-overlap.csv) toward S9 and S10 respectively. The names distinguish the measured halves. The electrical joins are inferred.

#### A possible two-sample condition at MH6

The northern end of the proposed MH6 path meets the upper drain at (19710,9885). MLD6N and MLD6I together match the WAN and WAI pair below at 0.954, 0.919 and 0.864 on native metal, 20× metal and etch. The other three reflections score below 0.50. The proposed NAND to inverter link at (19618,9906) would give AND at the eastern exit. The west spur remains open. On the etched photo, 203 of 203 samples support the east arm and 30 of 32 support the southern arm into MH6. The intervening crossings limit confidence in the full connection.

* The first NAND input at (19402,9931) appears to continue south to the data turn at (19401,10448). Its source north of the rail is unknown. The second input at (19424,9962) leads toward the register output at (19425,10101). The two etched arms pass 38/41 and 33/34 samples respectively.
* MLD6R occupies y 9997–10629. All six sections fit a reflected 24-device compact register. The complete PR0 comparison scores 0.824 on native metal and 0.717 on the etch. Glare reduces the 20× score to 0.216. Both feedback straps are visible at x 19448, y 10039–10132 and 10232–10355. The proposed clock gate near (19546,10602) appears to take an inverted copy of the MB feed. The complementary exit remains unlocated.
* The [switch tests](tb.sv) independently clock the two registers over all 32 five-bit histories. If MH6 samples first, it sees the current bit AND the previous bit, high in 32/128 captures. Sampling after the local register updates changes 32 results. Taking the complementary output instead changes 64. Driving the NAND inputs independently through MH6 and both MJ controls gives a low control only when both inputs, S4 and F are high and E is low. These tests distinguish the models. The clock order, output polarity and connection through S4 still need physical confirmation.

#### Opposite clock edges at D6 and MC

The [upper channel](evidence/block-branches.csv) runs west from (19261,8817) through (15696,8812) to (13608,8815). On both metal scans the eastern part passes over 99.5% of samples. The part under the supply rail passes 99.4% on native and 94.2% on raw metal. The bright etched track passes 712/749 samples at y 3195. The metal-only alignment can slip a whole row here. The reconstruction uses the contacts in wider windows to register the endpoints. PR6 Q occupies a similar row farther east in a separate layer. No junction to that wire is assigned.

At x 13608 the [vertical metal](evidence/east-routes.csv) continues north past y 8187 to y 4921 and south to (13604,18110). The long automatic 20× match fails on the southern section. From (4885,3177) to (4889,6540), a straight interpolation between the actual 20× contacts keeps positive contrast on all 3,355 interior rows. Across all three sections the fixed paths in both photographs pass the ten-level test on over 98.8% of samples. Shifting each path one flank either way gives under 10.6%. This identifies a continuous track. RCKY appears to drive this track through the northern bend.

The vertical wire at x 19448 reaches the MBB input at (19448,10865). The ring center is one row lower. Across the intervening WA tracks, all 181 native and 65 raw interior samples exceed their flanks on average. Neither displaced line passes anywhere. At (19448,10664) the upper arm turns east into MLD6C. Its [layout](evidence/east-cells.csv) matches a reflected 02G11 at 0.946, 0.727 and 0.669 against 0.415, 0.292 and 0.474 in the competing orientation.

The MLD6C drain at (19524,10641) appears to turn north slightly west of the contact center. Between y 10607 and 10625 at x 19517 its minimum contrast is 42 levels. The corresponding minima at raw x 7021 and etched x 7023 are 24.5 and 40.5. Both displaced controls fail in each view. The short bend into the contact remains inferred. The map shows the long feed and input arm solid and the clock connection provisional.

The [connected test](tb.sv) drives MLD6C and MBB together. One inversion into MLD6R predicts a falling-edge capture on MB_feed. Two inversions through MBB and MBC predict a rising-edge capture for MC1 and MC2. Over 128 cycles the MC pair held its earlier sample while D6 took the newer bit. Bypassing MLD6C changed 64 D6 samples. The relation between MB_feed and the separate MH6 clock MK_d remains open.

#### How the zero branch can set MH4

**The proposed MH4 circuit remembers a selector write until MH2 responds.** The third input of MLH4O appears to return from MH4's complementary output. With clear released, the [switch model](switches.sv) predicts the following. Each register takes its own next value on its own clock.

```
request = !MLHB_lower & !J1
        = (H8.Q | MH3.Q) & S4 & zero & G & !E & !F
MH_w    = MH4.Q | request
MH4.D   = !MH2.Q & MH_w
MH2.D   = MH4.Q & !MH_src
```

S4 here is the **old** selector. On a write edge both E and F are zero, so H8 samples zero regardless of which signal supplies the qualifier. That same edge can set MH4 from a previous H8 sample. Once MH2 samples a low source while MH4 is set, the next MH4 edge clears MH4 even if the request persists. This suggests a control function for the second sampling pair. The source polarity, relative sample timing and any protocol meaning remain uncertain.

* **Gate and drain.** The [cell](evidence/east-cells.csv) at (18299,23931) matches PWCL at 0.772, 0.905 and 0.817 on native metal, 20× metal and etched silicon. Reversing it gives 0.279, 0.277 and 0.318. The OAI21 assignment inherits PWCL's inferred internal topology. The western drain at (18253,23948) connects to MHN at (18253,23879). The reflected MHN and MHI pair scores 0.884 as a complete window.
* **Two inputs from the x 18850 column.** The [B zero branch](#four-outputs-selected-by-s4-and-the-five-bit-field) turns at (18616,23970). The adjacent gate stripe runs east under the clock, then north at x 18755 to J1 at (19220,23940). On etched x 6748 all 16 samples support the bend. The three exposed arms clear both flanks on 16/17, 53/67 and 77/113 columns. The turn under the clock is inferred.
* **Feedback.** The upper comb contact at (18515,23037) resembles those on MH6 and MH1 with correlations 0.828 and 0.833. The [arm](evidence/block-branches.csv) runs east to (18662,23044). The 981-pixel descent to (18663,24025) passes 100% and 99.5% on the two metal scans. A separate contact at (18665,24050) carries the E-or-F return. The eight-row native gap has no strong samples. The second view resolves only three weak rows there.
* **MH2 crossing.** The track between (18591,23335) and (18591,23422) passes only 80% and 11% of the original wide checks. The [audit](src/audit.py) now includes both approaches at fixed x 18589 and raw x 6694. The weakest running margins against the mean of both flanks are +16.9 and +4.1 levels. Shifting either profile by one edge width fails in both directions. The etched step on the neighboring route and absence of a clear via favor a separate overpass. The [ledger](ports.csv) joins MH2.lo to MHN.in2 provisionally.

The [32-state transistor walk](src/audit.py) distinguishes reversed feedback in 12 settings and exchanging J1 and the feedback gate in four. The [clocked experiment](tb.sv) preloads H8, then varies the five-bit field, previous S4, G and source. Only two of 256 trials set MH4. Both hold after the request vanishes. Only the low-source case clears after an MH2 sample. The test controls the MH2 sampling time independently.

The original open-loop [switch bench](tb.sv) reaches all 128 states through the clock and data ports. It exercises 32 input words in each state with and without the feedback link. Closing the gap changes MH4's predicted input in 1,024 of 4,096 comparisons, specifically when the western input is high and the external eastern value differs from the complement of MH2. A separate [transistor walk](src/audit.py) checks both supplies on all three gates for 16 input combinations. The tests verify the consequences of the proposed wiring. They cannot resolve the weak metal crossing or establish a package function. The MH3 slave inverter and MH5 high output each have one weak device site.

#### A possible return path through MJ

**MH6 may control what reaches the two shift pairs.** Its proposed output and the shared MH control enter MJN. The adjacent inverter MJI would give `MJ_aux = MH_ctl & MH6.Q`. This line runs north into the long register candidate MJR. At its other end MJY appears to drive MH_src, the input to MH5 and the NOR feeding MH2. This would connect the clock groups through data and control. There is no established link from MJ to a particular test pin.

| Proposed path | Coordinates in the 50× image | Cross-check |
| --- | --- | --- |
| MH_ctl and MH6.Q → MJN | (18732,20581) and (18662,20611) | Two separate arms on etched rows 7450 and 7461. The first is weaker on 20× metal. |
| MJN → MJI → MJR.aux | Projected bridge (18994,20558), then (19314,20518) → (19313,20092) | The reflected gate pair scores 0.896 versus 0.152 upright. More than 99% of vertical samples pass on both metal scans. Etched rows 7427 and 7273 show the two arms. |
| MJR auxiliary inverter → two return stripes | (18802,20123) north to (18803,19864) and south to (18802,20154) | Both vertical sections pass throughout. The next interval toward the data contact at (18802,20317) passes only 12% and 1% on the metal scans. |
| Second control → MJR | (19291,20657) → (19291,20186) → (19291,19833) | The two upper contacts align with the independently fitted middle stripes to one pixel. The southern arm leads to the proposed MLNY drain at (19066,20651). |
| MJR → MJY → MH_src | (19000,19803) → (18990,19749), then west to (18780,19740) | The short sense leg passes 86% and 84% on metal. The etched scan shows arms on both sides of the output on row 7145. The eastern branch appears to reach [MLB6](#the-eastern-branch-of-mjy) at (19359,22471). |

**Visible wiring.** The [fixed checks](src/audit.py) follow the center of the short MJR to MJY link at native x 18996, 20× x 6837 and etched x 6836. The line clears both flanks by over ten levels on 31/34, 11/11 and 10/12 rows respectively. None of the six displaced controls passes on any row. The [eight exposed arms](evidence/block-branches.csv) at the enable, auxiliary input, eastern drain, upper loop, data, clock and both ends of MJX show 67–90% support against both etched flanks. Moving three rows either way gives under 8%. The last MJX arm reaches the proposed [NAND feedback gate](#the-mj-feedback-path).

**Clock phases at the master pass gates.** The incoming clock tap (18990,20472) sits one row from the stripe between the first inverter gates at x 18911 and 19043. At y 20471 the stripe passes 133/133 native, 33/49 raw and 43/49 etched samples. A parallel bar at y 20488 passes 112/112, 40/40 and 40/40. Its position suggests the first inverter drain. The path from this bar to the second inverter input is unresolved.

From the second inverter gate row at y 20441 the west arm turns at x 18872, runs north to y 20379 and turns east to the p-channel master hold gate at x 18903. The [upright](evidence/east-routes.csv) passes 62/62 native, 23/23 raw and 22/23 etched positions. Aligning the 43 registers on the east side, excluding this upright, gives more than 80% passing rows in 39 native, 42 raw and 29 etched copies. Moving one flank either way gives at most three native copies and zero on the two smaller scans. The [short arm](evidence/block-branches.csv) passes 32/32, 11/12 and 7/12. The two sides of the second gate row stop at x 18978 and 18999. Across the intervening ring at (18988,20449) the straight row passes only 5/21, 3/7 and 2/7. Its bend is inferred. The east stem runs between rings at (19066,20355) and (19066,20433), with template scores 0.920 and 0.951. Its phase is tentative and neither end has a confirmed route to the gate row.

**Which phase is active?** The [device audit](src/audit.py) computes both inverter outputs, then tries all 256 ways of assigning their phases to the eight pass transistors. Four assignments select one complete p/n pair for each storage node on each clock level. Two of those open both data paths at once. The two remaining assignments reverse the active edge. If the west arm carries the second inverter input, the p-channel master hold device turns on with the incoming clock high. This favors the existing rising-edge model, conditional on the clock inverter and pass gate identifications.

**Two central tracks.** Continuing straight past (18975,20255) and (19015,20275) passes only 10/85 and 16/65 native samples. The tracks instead step outward to (18967,20265) and (19023,20282). Both steps together pass 19/19 native and 9/10 raw samples. The shifted tracks pass all 115 native and 40/43 raw samples down to y 20330 and 20332. The etched comparison is weaker on the west at 14/25 versus 17/18 east. Both tracks remain unassigned. The steps show how these tracks cross the lower inverter region without establishing a junction to its output.

**Where the offset tracks end.** The west approach at x 18965 reaches the rim of the ring at (18960,20340). The east approach at x 19023 runs beside (19020,20340). The [measurements](evidence/block-branches.csv) pass 18/18 and 17/17 native samples respectively. The west side also passes 6/6 raw and 6/7 etched samples. The east side passes 4/6 raw and 4/7 etched. With the copies aligned using the clock bank below the load gates, the west section passes in 43 native, 39 raw and 30 etched copies. The east section passes in 34, 5 and 25. On the east side the nearby native track also passes in 16 copies, so its lateral position is less certain.

The p-side load stripe runs from (18903,20347) to (18951,20347). The n side runs from (19029,20348) to (19044,20348). Together their centers pass 59/65 native, 20/26 raw and 25/25 etched samples. The remaining intervals of 14 and 6 native pixels to the rims include weak metal. If those joins are real and the west hold assignment is correct, the west track carries cp and the east carries cn. Their independent identifiers remain in the table until these joins are established.

**From master load to slave hold.** The [two measured tracks](evidence/east-routes.csv) can now be followed to both ends of the bank. At the slave end, the west track approaches the ring at (18968,20022) and the east track approaches (19017,20017). Short sections along their rims pass 31/31 native, 10/12 raw and 9/12 etched positions. The proposed slave hold gate arms at y 20023 run from x 18902 to 18955 and x 19028 to 19058. They pass 80/85 native, 20/30 raw and 27/30 etched positions. The [four joins](evidence/block-branches.csv) between the two tracks and the gate arms at either end are inferred.

The hold arms repeat in 38 and 41 of 43 native windows with no shifted passes. The same 80% threshold gives zero passing arms on raw metal and 16 and 35 on the etched image. The eastern rim is short and particularly ambiguous. Its native comparison gives 26 passes at x 19014 and 22 one flank east. These windows participate in registration, so the counts describe repeatability only.

The [phase test](src/audit.py) pairs each master load gate with the slave hold gate on the same side. Exactly two of the four complete selectors satisfy those pairings. Both alternate the master and slave, with opposite active edges. Crossing the tracks instead selects the other two possibilities, which open the master and slave data paths simultaneously. The same-side pairing supports a two-stage register, but the active edge still depends on the independent west hold connection.

**Adjacent n-channel gates.** The hold arm at y 20379 extends from x 19044 west to x 19023. The [vertical leg](evidence/east-routes.csv) then runs south to y 20419. The two sections pass 62/62 native, 14/23 raw and 17/23 etched positions. A straight connection north from this bend to the load gate is ambiguous. Between y 20349 and 20378 it passes 15/30 native, 4/10 raw and 10/10 etched positions. Across 43 registers the corresponding counts of passing windows are 1, 0 and 29. The etched feature alone cannot establish electrical continuity.

The [switch test](src/audit.py) tries each clock phase as the sole driver of both n gates, retaining the proposed p-side controls. For either choice, both data sources conduct and disagree in two of eight clock, data and feedback combinations. Four other settings have only a p-channel path. The model keeps the gates separate. It does not infer a metallic short from the etched stripe.

**Shared master terminal.** Between rings at (18946,20370) and (19003,20366) the bar on y 20370 passes 37/37 native, 10/13 raw and 13/13 etched positions. Both terminal joins remain inferred. The east ring is also the proposed start of the master inverter input wire.

**Master contact.** The middle pass terminal (19003,20366) runs north to (19002,20297). Both [rings](evidence/east-routes.csv) score above 0.92. At fixed x 19000 and 6838 the center clears the mean flank level by more than ten on 50/50 native rows and 16/16 raw rows. The adjacent western line has its own bright center. The pair of contacts and the crossing together match the vertically reflected MB register near (19641,12542) at 0.926, 0.683 and 0.726 on native metal, raw metal and etched silicon. The best of the other orientations stays below 0.40 on each scan. This supports a physical wire to the ring. The contact's position beside the inverter does not establish whether the next gate is the inverter or the control network.

**Master hold branch.** A separate wire runs from the ring (18995,20069) through (18996,20236), jogs west 14 pixels on y 20279 and reaches (18987,20395). Between that ring and (18946,20396) the interior span passes 17/17 native, 5/7 raw and 7/7 etched samples. All six shifted comparisons fail throughout. The measured west ring is three pixels above MJR.mf projected from C1. The two-ring patch alone matches the corresponding MB contacts at (19584,12475) and (19625,12478) after vertical reflection. Its native score is 0.914 versus 0.652 for the closest alternative. The two lower-resolution margins are only 0.066 and 0.113.

The [middle jog](evidence/block-branches.csv) passes all 15 native and six raw columns. Fixed centers in the [three vertical sections](evidence/east-routes.csv) pass 255/259 native and 90/93 raw rows. A separate western line at x 18975 passes 209/210 and 71/76. None of their displaced controls passes. The full route window matches reflected MB at 0.771, 0.721 and 0.667. The [ledger](ports.csv) retains MJR_mf as the local observation and gives it the proposed source MJR.lower_control.

**Which master order fits?** The working preference for MJR is order 1 in [tbMJControl](tb.sv). The proposed mf trace crosses a bar between (18954,20239) and (19036,20232) at the bottom of the three-stripe control gate. The two sides pass 37/38 native and 15/16 raw samples. Etched row 7326 passes 21/21. The distinct mx ring lies between two arms on etched row 7345, with 39/43 passing samples. If the bar is the control drain and the second row is the inverter input, mx feeds the inverter first and the control gate returns to mf. The central contact and the gate boundaries are not sufficiently resolved to exclude the other order.

**Master inverter input.** The [two arms](evidence/block-branches.csv) now follow the bend underneath the (19002,20297) contact. On the etched scan the stripe steps from row 7344 through 7346 to 7348 at x 6836–6838 and back. From x 6802 to 6857, 55 of 56 samples clear the ten-level contrast threshold. Shifting that path three rows either way gives only two hits per direction. The bend supports a connection from mx to both gates at (18902,20285) and (19058,20285). The depth of the contact remains inferred. In the direct model, forcing only this inverter input low changes MJX in 28 of 128 captures. This measures the effect of the connection under the assumed inverter output routing.

**Lower inverter output.** Two possible drain rings at (18880,20244) and (19036,20259) score 0.817 and 0.851. Between them the west section at y 20253 over x 18893–18921 passes 29/29 native, 10/11 raw and 10/10 etched positions. The longer section at y 20263 over x 18926–19025 passes 98/100 native and 33/36 raw. Etched row 7336 passes 38/38 with dark contrast, opposite to the bright west section on row 7330. The step from (18922,20253) to (18925,20263) clears oblique flanks by at least 63.5 levels on native and 28 on raw metal. Aligning on the east part of each register, outside the bend, reproduces it in 43/43 native and 42/43 raw copies with zero passes on either displaced line. The etched path switches from bright to dark. The [route table](evidence/block-branches.csv) records a continuous metal shape with a tentative output assignment.

The two short joins to the rings are less certain. On the fixed west row only 3 native and 11 raw copies pass throughout. The east row passes in 15 native and zero raw copies. A diagonal toward the eastern ring improves that to 27 on raw metal but zero on native. A dark ring center can interrupt this measurement even on connected metal. The drive connection to the control gate is still open in the physical trace.

**Lower control gate input.** The stepped line from (18920,20215) to (19055,20208) passes within one pixel of both projected drive gates. It turns at (18999,20215) and (19006,20208). All 136 native samples, 32/49 raw and 48/50 etched pass. Moving the path by one flank gives at most 14, 2 and 8 hits respectively. The [branch table](evidence/block-branches.csv) records the two gates under `MJR_drive` separately from the proposed source `MJR_lower_out`.

I traced conducting paths through the six lower control transistors with independent bits on the two ends of this line. All eight equal-bit cases drive one rail. Of the eight unequal cases, six are masked by the other controls. With MJ_aux and MJ_ctl both high, p-side low and n-side high connects both rails. The reverse leaves the output floating. These are predictions of the proposed gate arrangement. They distinguish a shared input from independent switching but do not identify its source.

**Competing drain connections.** The [switch audit](src/audit.py) finds that each side of the proposed inverter supplies a rail for only one input polarity. Tying the inverter output to its own input eliminates all stable solutions. Joining it to the neighboring control drain leaves only three of sixteen closed-loop settings, all with low clock and forced data. This supports keeping those drains separate under the current model.

Another vertical stripe at x 19015 passes 250/250 native rows from y 20025 through 20274 and 86/90 raw rows at x 6844. Both displaced controls score zero on both scans. Etched x 6842 passes only 26/90. The [vertical route](evidence/east-routes.csv) ends at y 20275 with no assigned signal or assumed contact to either drain.

**Lower control drain.** The n-side ring at (19036,20232) leads north to (19033,20139) and then east to (19048,20139), beside the auxiliary return transistor. The vertical center passes 77/77 native and 26/27 raw rows against a ten-level threshold. The short east arm passes 17/17 and 6/6. None of the displaced tracks passes. The three-contact drain and this stem together match the reflected MB bank at 0.900, 0.810 and 0.578, compared with at most 0.540, 0.540 and 0.488 for other orientations. The etched comparison is weaker than either metal view. The shape and landing resemble the independently traced upper control return. This is the basis for assigning the lower gate as the proposed driver at the center contact (18996,20236).

**Independent test of the two loops.** The [device audit](src/audit.py) joins the lower control output to mf and the upper output to sn. With the inverter first and mn independent, eight of 32 settings have two stable states. The other 24 have one. On low clock the master follows D and the slave can hold. High clock exchanges those roles. The [clocked test](tb.sv) drives a second copy with the opposite mf level. The change is invisible while loading. After capture it changes the upper output in 56 of 128 trials with complementary transfer. That calculation leaves the transfer driver free. Requiring mn to equal the lower control drain gives four bistable settings and twelve driven settings. The master and slave nodes agree throughout the high phase in this model.

For a direct test, hold the MJ clock low while MH6.Q is low and MH_ctl is high. The model then predicts a low at the hold contact for order 1 and a high for order 0, independent of data. Across all 128 transparent states the two predictions differ in 72 cases. This is a simulated distinction. Neither the 384 successful feedback captures nor similarity to MB measures the actual voltage.

**Two rows at the transfer gate.** The upper row passes through (18934,20043), (18995,20044) and (19036,20046). The lower row bends from (18873,20061) to (18995,20069) and meets the master hold branch. Across the two upper spans and the lower span combined, 126/128 native, 40/45 raw and 42/45 etched samples clear a ten-level contrast margin. The lower row turns north on the west side. The straight section ends at (18873,19982). The [route table](evidence/east-routes.csv) follows the corner separately to the proposed transfer contact (18881,19965).

I aligned all 43 long registers on the eastern part of this window, excluding the western bend. The upright passes on over 80% of rows in 40 native, 41 raw and 39 etched copies. Moving one flank east gives 1, 0 and 0 respectively. All five contact patches, including the upper end candidate, score above 0.70 on native metal with four pixels of local adjustment. The gap between the two middle rings is darker than the adjacent eastern stripe by over 25 levels in every copy. At the western bend the three central rows around native y 19975 pass in only 2, 5 and 11 copies. The raw view gives 39, 30 and 31 near y 7212 while the etched view gives 1, 1 and 11 near y 7230. Repetition supports their positions. Neither the gap nor the nearby bend establishes the buried connections.

**The western bend favors direct transfer.** The previous fixed center x 18872 misses the turn. At x 18874 the stripe clears the average of its eight-pixel flanks by at least 13 gray levels across y 19968–19982. At 20×, x 6792 clears its two-pixel flanks by at least 18.5 across y 7210–7214. The [audit](src/audit.py) allows the same lateral search at nearby breaks, including the two middle rings, the clock boundary and the turn away from C. None clears seven levels on its weakest row. On raw metal 39 of 43 copies clear five levels throughout the turn, compared with zero between the middle rings. On native metal only seven copies clear five throughout this fixed window. The etched comparison remains inconclusive. The [ledger](connections.csv) therefore proposes one lower control drain for both mf and mn, with lower confidence at mn. The smaller C1 layout does not resolve the turn.

**The load contacts on opposite sides of the transfer gate.** From (18881,19965) the short east arm reaches (18918,19966). Its fixed metal samples pass 19/26 and 8/9, but the etched row passes only 3/9 and the displaced rows are stronger. The [route table](evidence/block-branches.csv) keeps the rise to (18954,19955) and the turn from (19025,19955) to (19036,19972) as inferred joins with zero measured samples. The eastern ring scores 0.726 against the contact template.

The middle stripe itself is clear. On native y 19955, 69/72 samples pass against zero eight rows either way. On raw row 7203 the result is 22/26 against zero on either flank. On etched row 7223 the dark stripe passes 23/26 against at most one. After alignment on the surrounding eastern layout, more than 65% of the stripe passes in 43 native, 38 raw and 34 etched copies. Moving one flank south gives zero qualifying copies on all three scans. That registration includes the stripe. A second alignment excludes the first 38 native rows or 15 lower-magnification rows, including the stripe and its controls. The counts become 42, 38 and 34, again with zero qualifying displaced copies. The repetition supports the geometry without establishing its function.

**Could these be independent inputs?** The [switch audit](src/audit.py) separates the proposed p and n load contacts while retaining their shared output sx. It follows both clock inverters, the four pass devices and the slave inverter. Low clock selects the hold input for all eight assignments. High clock enables both load devices. Independent opposite inputs would drive conflicting levels onto sx in four of eight assignments. A common input resolves all four. This constrains the levels during transfer, but two distinct wires carrying the same value would also work. The direct connection to mf remains provisional.

**Proposed slave feedback from MJR.lo to MJR.sn.** The [two drain contacts](evidence/block-branches.csv) at (18957,19779) and (19021,19779) sit on the same side of the upper control bank. Between them the stripe rises to y 19771 and crosses the separate sense line. It clears the average flank brightness by more than ten levels at 42 of 43 native positions and all 16 raw positions. The east contact leads south to (19020,19884). There the wire runs east to the proposed return transistor drain at (19050,19884) and west to (19000,19884). Both arms together pass 52/52 native and 17/17 raw positions.

The [vertical measurements](evidence/east-routes.csv) follow this turn to the upper middle ring (18995,20044). The first leg passes 86/86 native and 31/33 raw samples. The second passes 134/146 and 43/52. The weakest native section near y 20000 stays only one gray level above the average of the flanks. Moving the centers by one flank gives at most two passes per leg. The whole window matches vertically reflected MB at 0.811, 0.630 and 0.672 on the native, raw and etched scans. Other orientations score below 0.27. The [ledger](ports.csv) now assigns the upper control as the candidate driver. The exact metal contact to the device is inferred.

**West transfer terminal.** A visible L runs from (18926,19952) south to (18926,20008), then west to (18910,20008), two rows below the refit of site 20. Both metal scans support the entire center of the [upright](evidence/east-routes.csv) and [foot](evidence/block-branches.csv), with 57/57 and 17/17 native samples and 21/21 and 7/7 raw. The etched scan supports 15/19 and 7/7. In 43 copies registered on the east side, the two sections pass separately in 42 and 39 native, 40 and 41 raw, and 37 and 40 etched copies. The displaced etched foot passes in four copies three rows north. All other displaced controls give zero. The EE0 candidate at (29030,9844) has the same offset from its core origin.

The L is recorded as `MJR_transfer_west`. Its south end suggests sx. Its north end overlaps the proposed rise of mn in projection. The photos do not resolve a contact there. If sx were permanently joined to mn, all 128 transfer settings would still pass. On hold, 48 forced settings would conflict and all 32 settings that allow either bit would retain only the bit equal to mn. Those counts leave the master inputs free. With both feedback loops connected and mn driven by the lower control, all 16 settings still have solutions. Only the two enabled low-clock cases change. The slave now follows D during hold for either bit. This rules out that junction **under the proposed register model**. It does not establish a layer change or prove which signal owns the L.

**East transfer terminal.** From (19014,19934) a [vertical stripe](evidence/east-routes.csv) runs south to (19014,19993), crossing the projected load bar at y 19955. It passes 60/60 native, 23/23 raw and 15/23 etched positions. The [upper arm](evidence/block-branches.csv) runs east to (19041,19993) beside the projected n-channel load gate. Its center passes 28/28 native and 11/11 raw samples. The corresponding etched row is dark at 11/11 positions. The separate middle tip from (19035,20008) to (19051,20008) lies between the projected gates at y 19992 and 20023. It passes 17/17 native, 7/7 raw and 7/7 etched samples with a bright center in all three images.

Across the 43 registered copies the upper arm passes in 42 native, 43 raw and 26 etched windows. The middle tip passes in 42, 34 and 39. Alignment used this side of the register, so those counts describe repeatability. Extending the vertical through y 20017 fails the ten-level margin somewhere on every fixed track within four pixels on each image. Extending the middle tip west to x 19014 fails on both metal scans even allowing two rows of displacement. Etched row 7239 passes 8/8. The two traces retain separate identifiers, `MJR_transfer_east` and `MJR_transfer_tip`. Neither the load crossover nor either endpoint establishes a junction.

**Which connections can the circuit test distinguish?** With the proposed clock connections, the p and n sides independently select the same bit in all eight combinations of clock, hold and load. A missing link between the two sides can therefore escape the binary test. Reversing the n-side phase instead makes them disagree in all four cases with unequal data. Shorting sx to either clock phase in the closed model eliminates six of sixteen settings and removes one stored state in each of the four bistable settings. The [audit](src/audit.py) checks these alternatives against the device rows. The photos still have to establish how the two sides reach the inverter.

**Slave inverter and output toward MJY.** The [input and output bars](evidence/block-branches.csv) start within one native pixel of refitted C1 sites 23 and 24. The proposed input sx runs between (18951,19928) and (19019,19934). Fixed interiors pass 45/45 native, 15/15 raw and 14/16 etched samples. The output s runs between (18962,19903) and (19021,19906), with 36/38, 13/14 and 14/16 respectively. These measurements locate the bars. A southward probe from site 23 at x 18950 on rows 19928–19947 passes 16/20 native, 9/9 raw and 7/7 etched samples. A proposed west turn on y 19946 over x 18932–18951 passes 0/20 native, 5/8 raw and 8/8 etched. Eight rows farther south the native count rises to 14/20 near the competing load stripe. The path from the transfer diffusion at site 20 to site 23 is still open in the physical trace. The [switch model](switches.sv) assumes the same sx node.

The [southern stem](evidence/east-routes.csv) runs north from the output to (18965,19866). The other stem runs south from the MJY branch at (19000,19803) to (18997,19870). Together their fixed interiors pass 74/75 native, 26/27 raw and 26/26 etched samples. The two short horizontal arms face one another and pass 28/28 native and 11/12 raw samples. The join from (18979,19866) to (18985,19870) remains inferred.

**Could s continue straight into sn?** On native rows 19871–19882 every fixed line within four pixels of x 18997 loses contrast on at least one row. The same happens around raw x 6837 on rows 7171–7176. Etched x 6835 instead passes all 26 rows from 7170 through 7195. The [audit](src/audit.py) tests the competing short by requiring the slave inverter output to equal the upper feedback wire in every stable transistor solution. With the clock low, sx already follows sn and s inverts sx. A direct short leaves no stable solution in any of 128 hold settings. Only 48 of 128 transfer settings survive. The model therefore keeps these wires separate. That conclusion depends on the inverter and pass gate assignments.

**Reflected control at MB.** The 107 × 89 window at (18933,19861) matches the vertically reflected MB window at (19565,12921) with correlation 0.949. The raw and etched comparisons score 0.739 and 0.680. All other orientations score below 0.31. On MB rows 12988–12999 even the best fixed line within four pixels of x 19629 falls to −12.5 levels on its weakest row. At 20×, the same search around x 7066 on rows 4685–4690 finds a line clearing the flanks by at least 24.5 levels throughout. This is a counterexample to treating continuous lower-resolution contrast as sufficient evidence for a junction.

**What the return does.** With auxiliary and control both high, the upper control reproduces the slave input during hold. The [switch audit](src/audit.py) finds two stable values in 32 of 256 settings and one in the remaining 224. The [clocked test](tb.sv) checks 384 holds per gate order and transfer polarity. Driving the isolated return with the opposite value in the complementary model changes the upper output on 168 holds per order. During transfer, that input has no effect. This behavior explains why the upper contact needs a return while leaving the source of the lower contact unresolved.

**Polarity remains tentative.** The two [output banks](evidence/block-banks.csv) match the opposite orientation slightly better as a pair. The individual [inverters](evidence/east-cells.csv) favor the proposed orientation on all three scans. Three transfer landmarks score 0.888–0.930 after local registration, but site 18 scores only 0.113. Its C1 projection falls 17 pixels west and eight pixels north of the proposed hold contact in the long layout. The etched transfer banks are also weak. The [ledger](ports.csv) uses direct transfer while the tests retain complementary transfer as a rival. The proposed clock follows MH3 over the [fall detector](#h9-returns-to-the-input-side-of-mh3).

**What reaches MH5 and MH2.** With direct transfer, order 1 and all three controls high, MH5 receives the sampled bit. MH2 receives its inverse when MH4 is high and zero otherwise.

**Prediction with complementary transfer.** With MH_ctl, MH6.Q and MJ_ctl high, both feedback orders give MH5 the inverse of MJ's sampled bit. MH2 receives the bit if MH4 is high and zero otherwise. With MH6 low and MJ's clock high, the two orders give opposite values at MH_src. This is a way to distinguish the models. The [transistor audit](src/audit.py) checks 512 open-loop settings and compares eight etched spans with shifted rows. The [switch tests](test-results.txt) exercise both orders and both transfer polarities in 256 trials through MH6, MJ, both receiving registers and MLB6. None of these checks establishes which clock sequences occur on hardware.

#### The MJ feedback path

**The proposed NAND at (18848,20832) returns the inverted, qualified output to MJ.** Its first input comes from MJX at (19220,20879). MLJA appears to supply the other from below. The western output turns at (18802,20863) and reaches MJR.D 546 pixels north. This is a new candidate driver for the register. The assignment depends on the internal connection at the western contact and the lower turn.

* **Gate and output.** MLHJN matches reflected 01A3 at 0.821, 0.673 and 0.624 on native metal, 20× metal and etched silicon. The opposite orientation scores 0.447, 0.413 and 0.329. The western output is assigned by analogy with 03G04. The [arm](evidence/block-branches.csv) toward (18879,20871) beats both etched flanks in 12/16 samples on row 7553. Its inner contact is weaker than the outer one, with correlation 0.793 versus 0.928.
* **Alternative input.** The clear contact at (18732,20894) lines up with the lower gate. Across etched x 6747–6762 on row 7564 there are zero strong samples. The metal scans give 19% and 20% support for a continuation. I left this wire out of the model.
* **Short approach.** From (19065,20935) the MLJA drain runs west to (18888,20934). The etched evidence covers 49/59 columns against both flanks on row 7582. At x 18879 the 26 native rows from y 20897 through 20922 clear the average of both flanks by at least 14.5 levels. The [audit](src/audit.py) compares two overlapping windows against the proposed ML6V → MLX6 link and a separate SA1J drain beside SA1G. The narrow approach scores 0.958, 0.892 and 0.801 against 0.681, 0.672 and 0.498. The contact scores 0.975, 0.937 and 0.819 against 0.865, 0.820 and 0.709. The controls support the visible connection. Both reference circuits are also reconstructions.
* **Register entry.** Two exposed parts of the data arm at etched y 7355 pass 14/18 and 14/14 samples. A contact at (18880,20324) separates them. The MJR clock entry at (19197,20472) passes 26/35 on row 7410. The strongest displaced control passes 1/35.

With shared clear released, the [switch model](switches.sv) predicts

```
dec      = E | ~F | D
MJR.D    = ~(MJ_x & dec)
MJ_x'    = ~MH6.Q | (MJ_ctl & ~MJR.D)    direct transfer
MJ_x'    = ~MH6.Q | (MJ_ctl &  MJR.D)    complementary transfer
```

**Direct transfer predicts a flag that stays cleared.** With MH6.Q high and the proposed E and S4 connections, MJ_x holds unless EF is 01 and either S4 is high or the controller is in state 001. That condition clears MJ_x. A low MH6.Q sets it again. The [phase test](tb.sv) drives MH6.Q low at reset and high afterward, uses the simulated E, F and three controller bits, and samples MJ opposite their clock. Across 538 steps in 16 runs it clears once per run. Six clears require state 001 because S4 is low. MJ_x remains low on all 166 subsequent samples. The test observes the flag without using it to force the controller to advance. The actual MH6 waveform remains unknown.

With complementary transfer and MH6.Q and MJ_ctl high, MJ_x toggles on each capture while dec is high. With dec low the next MJ_x is one. The [phase decoder](#the-candidate-terminal-gate) predicts that exception only at EF = 01 in state 001. When MH6.Q is high and MJ_ctl low, the control forces the next MJ_x low instead. The apparent tie to clear would erase the dec exception. The two versions differ in one of 16 independent static settings with clear released.

**Forced controls discriminate between models.** With MH6.Q low in 64 trials or MJ_ctl low and MH6.Q high in eight, MJ_x stayed fixed across both phases for all four models. MH_src stayed fixed only for complementary transfer with order 0 and direct transfer with order 1. In the other two it reversed at each edge. If the controls should force both outputs regardless of phase, that favors the first two combinations. A phase-sensitive output is still possible.

**Distinguishing the two transfer polarities.** Driving the transfer input from mf instead of its complement reverses MH_src in all 128 seeded trials and changes MJ_x in 56 per gate order. In 384 subsequent captures per order the direct model holds MJ_x during the 156 enabled steps where the complementary model toggles. A distinguishing measurement would seed MJ_x low, hold MH6.Q, MH_ctl, MJ_ctl and dec high and observe MJ_x after one capture. A high result favors complementary transfer and a low result favors direct transfer. This test assumes the proposed NAND return.

The [clocked experiment](tb.sv) seeds MJR, then connects the NAND for three more captures in each of 128 trials. With complementary transfer both internal orderings pass all 384 captures, including 156 in toggle mode. This establishes a testable feedback hypothesis. The three feedback captures now use the MK_bar output of the pin 9 driver model. Both orders give the same result at MJX, so this test cannot distinguish the internal connections or establish a clock rate.

#### Two more registers on the MH4 and MH6 clock

**MLH8R and MLH9R appear to sample successive values of the same signal on the same edge as MH4 and MH6.** The proposed clock is MK_d, the phase used by the byte shift register and counter. The clear line shared by MH1–MH7 and MJN reaches the WAI row. That gives the MH6 input to the [MJ control gates](#mh6-and-the-second-mj-control) a proposed timing relationship to the byte receiver. MH3 appears to use the opposite phase. The clocks of the two shift pairs remain independent in this model.

| Observation | MLH8R, west | MLH9R, east |
| --- | --- | --- |
| [Survey origin](evidence/registers.csv) | (18298,24087) | (18847,24086) |
| [C1 fit](evidence/east-cells.csv) on native, 20× and etched images | 0.810, 0.670, 0.735 | 0.806, 0.654, 0.713 |
| Data contact and northern limit | (18782,24639) to (18778,23970) | (18713,24592) to (18708,23885) |
| Proposed Q contact | (18689,24174) north to (18685,23908) | (18643,24197) |
| Complementary drain window | (18414,24121) | (18963,24120) |

Each register has all 34 [survey landmarks](evidence/sites.csv) above 0.65. The four [feedback legs](evidence/dual-loops.csv) exceed 97% support in both metal views. The two data arms approach the cells at y 24616. Their separate steps go in opposite directions, with the west input turning south and the east input turning north. Neither step joins the adjacent vertical clock or clear. The short east bend has reversed contrast on the etched image. All seven samples at x 6745 are darker than the average of the flanks by at least 36 levels. An overlapping vertical remains a possible explanation.

**Where the data comes from.** MH3.Q leaves (18707,22131) and runs south to (18708,23885). The line branches into the first input of MLH9N and continues to MLH9R.D at (18713,24592). Fixed centerlines on the upper part have minimum average margins over +6 native and +15 on 20× metal. The lower part has 100% and 99% support. MH5.Q ends north of MH3 and remains separate.

**Which output reaches H9?** The [drain measurements](evidence/block-branches.csv) extend both west arms to the paired contacts. In each case the wire runs seven native pixels above the center of the first contact. The [audit](src/audit.py) measures fixed lines between the contacts and repeats the west-arm measurements on the complementary row. Each table entry counts samples brighter than the average of both flanks by over ten levels.

| Path | Native metal | Raw 20× | Etched |
|---|---:|---:|---:|
| MH3 west, y 22131 | 153/153 | 52/55 | 40/54 |
| MH3 opposite row, y 22032 | 4/153 | 5/55 | 4/54 |
| MH3 strap (18887,22138) to (19064,22138) | 140/141 | 39/52 | 52/52 |
| H9 west, y 24197 | 219/220 | 69/80 | 34/77 |
| H9 opposite row, y 24098 | 106/220 | 35/80 | 8/77 |
| H9 strap (18892,24204) to (19068,24203) | 140/140 | 40/52 | 45/52 |

The H9 etched arm has a stronger dark edge at y 8756 than a bright center at 8754. The opposite row crosses unrelated bright tracks in the wider H9 window. The [shorter gap test](#four-outputs-selected-by-s4-and-the-five-bit-field) checks for an uninterrupted exit. Both routes favor the lower drain pair. Electrical polarity depends on the C1 inverter assignment.

**Opposite output test.** A second [switch circuit](tb.sv) drives the same H9 register and OR with the complementary MH3 output. The two H9 captures differ on all 128 trials. The OR differs on 64 because a high H8 masks the MH3 input. After MH3 changes again, H9 holds the earlier bit while the OR follows the current one. This tests the consequences of the assignment independently of the contact fits.

MLH8I supplies the other register. Its input runs from (18801,23622) to (18801,24001). The neighboring contact at (18801,23599) is separated by a gap on both views. The inverter drain at (18778,23970) reaches MLH8R.D. The projection from the OR output directly above it fails for 138 consecutive native pixels. These remain separate signals.

**The OR gate sees MH3 before the second clock samples it.** MLH8R.Q reaches the second input of MLH9N. Its proposed NOR output at (18995,23854) drives the inverter MLH9Y. The two cells together match PHKR and PHKL at 0.881, 0.896 and 0.822 in native metal, 20× metal and etched silicon. The reversed comparison stays below 0.34. Under that assignment the output at (18778,23815) is `MH3.Q | MLH8R.Q`. The [selector gates](#how-s4-selects-the-input-and-steers-the-result) use the OR and supply MLH8I. MLH9R.Q [returns to a second pair of gates](#h9-returns-to-the-input-side-of-mh3) above MH3.

**Control evidence.** The [clock line](evidence/east-routes.csv) from MH4 at (18755,23645) meets both arms at (18759,24764). At raw x 6753 all 394 rows from y 8542 through 8935 exceed both flanks. The weakest 11-row average on native x 18756 is +9.18. The clear line from (18732,23490) has two pairs of [arms](evidence/block-branches.csv) at (18736,24236) and (18735,24560). The six clock and clear arms have 88–98% support against the average of the etched flanks. The strongest competing row three pixels away clears both flanks in under 3% of samples.

Below the cells the clear line reaches (18734,24986) on the first bus row. The clock stays at x 18758 until the double contact centered near (18765,25009) on the next row. Both lines are faint over the supply. In the [fixed-column check](src/audit.py), the weakest running averages against the brighter flank were +19.36 and +20.45 on native metal and +3.8 and +1.2 on 20× metal. The offset controls fail. This supports the local tracks. Assigning WAI and MK_d still depends on the [longer bus connections](#grounded-pins-10-12-and-14).

#### H8 to MH3 to H9 on alternating edges

**The two decoder groups can release half a cycle apart.** H8 and H9 appear to capture on falling pin 9, with MH3 capturing H8 on rising pin 9. Just after a falling edge, MH3 and H9 both hold the old H8 bit. Both groups see the OR of the old and new bits. On the next rising edge MH3 takes the new bit. If H8 fell, the four-way group turns off while the H9 pair stays enabled until the following falling edge. This assumes the proposed pin assignment and settled logic.

* **Data.** The H8 output at (18689,24174) turns at (18685,23908), crosses MLH9N and reaches (19220,23909). The [etched arms](evidence/block-branches.csv) clear both flanks on 55/67 and 33/47 columns, with zero on shifted controls. The 1,345-pixel north run to MH3.D passes 96.8% and 92.8% on metal. The worst fixed running margins at the two overlaps are only +0.75 and +2.0. Neither scan supports a continuation across the 14 measured rows to J1 at (19220,23940).
* **Clock.** From (19197,22703) the line goes south through (19200,24825), crosses clear and MK_d and reaches the third strap at (19200,25033). The partly obscured double contact and the exposed elbow favor MK_bar. The rail crossing has weakest running margins of +7.9 and +6.5 levels. The bus west to (17754,25034) passes over 99% on both views.
* **Check.** The [pin-driven test](test-results.txt) exercises 16 four-sample histories, both S4 values and all 32 fields. It finds 768 half-cycle extensions in 4,096 cycles. A separate transistor walk checks both OR functions with the two sets of stored values. The earlier independent-clock test remains a control experiment.

#### How S4 selects the input and steers the result

**The proposed H8 register remembers a selected phase of the byte controller.** With S4 clear, MLH8R samples F gated by a third signal. With S4 set it samples E gated by that same signal. S4 also selects which of two active-low outputs can assert after the edge. In the [switch model](switches.sv) these equations use the inferred polarities of the register outputs.

```
MLH8R.D = qual & ((E & S4) | (F & !S4))
MLH9R.D = MH3.Q
either  = MH3.Q | MLH8R.Q
MLHX_a  = !(either & !S4)
MLHX_b  = !(either &  S4)
```

**Input.** The reflected [MLH8O layout](evidence/east-cells.csv) matches PWCL at 0.931, 0.822 and 0.665 in the three photographs. The opposing orientation scores 0.346, 0.304 and 0.240. MLJL and MLJM already supply the two products to MLJB. Their upper taps at (19429,23607) and (19243,23575) reach MLH8O on separate [etched arms](evidence/block-branches.csv). The first steps up by nine native pixels. The drain at (18801,23622) feeds the inverter MLH8I. The OAI21 assignment depends on the receiver cell interpretation.

**Proposed Q1 input through MLJU.** The working circuit now predicts `H8.D = Q1 & (S4 ? E : F)`. The proposed route starts at MLB1R.hi (19872,22843), runs south to (19872,22914) and west to (19667,22914). The upper input of MLJU could carry it across to the H8 arm, now traced to (19530,22888). The dashed section on the [map](../views/PIF-coverage.png) passes through the projected p2 and n2 gate sites. Its [branch record](evidence/block-branches.csv) has zero measured samples inside the cell. The buried junction remains unconfirmed.

The [comparison](src/audit.py) measures the outer 30 pixels of each input approach on native metal and the corresponding 11 pixels at 20×. The west entry sits about 16 pixels below the top of an A3 NAND and the east entry about 40 pixels below it. On each side the interior of a 91-pixel strip sets the sampling row. A median contrast above 15 on native metal and 12 on raw metal counts as an approach.

* Among the 32 G and H gates in SA through SD, 31 routed sides and zero opposite sides pass. SC1H misses on native metal. The controls repeat related layouts and check side identification only.
* Thirteen more west-fed examples and five east-fed examples pass on the expected side alone. The top-fed MLJT passes on neither. MLJU passes on both. West contrast is 42 and 24.5, east contrast 39.75 and 29.5. Exchanging the heights tests the drain positions. Only the west side passes (26.5 and 16 versus 3 and −1), matching the separate U output toward (19428,22911).
* MLA4J also passes both entry tests. In the native scan its west arm ends before it reaches a routing track. I split the brightness test at the rail so the short bright stub could not mask a gap. On MLJU row 22888, all 57 samples immediately west of x 19473 and all 58 from there through x 19530 exceed the flanks' average by more than ten gray levels. MLA4J gives 34/57 and 58/58 at (17912,23376). Raw metal gives 16/20 and 21/21 for MLJU against 10/20 and 21/21. The etched upper edge gives 13/20 and 20/21 against 8/20 and 18/21. This supports the west approach as far as the stub. Entry shape alone cannot establish a connection.
* The etched interior at x 7030–7078, y 8281–8293 spans the projected p2 and n2 gates without either external approach. Allowing three pixels of registration drift, its correlation with the 32 G and H interiors ranges from 0.627 to 0.904. Every match beats all three reflections by over 0.25. This supports the orientation without resolving which layers touch.
* This makes Q1 the leading candidate because the two visible approaches meet the same input in the template. The controls do not establish that the two sides are electrically joined in MLJU. The separate H and U contacts and the missing northern stem weaken the alternatives. In 64 static switch settings the Q1 proposal produces 16 highs. Substituting H, U or lo4 changes 16, 20 or 16 results respectively.

**Separation from the adjacent wire.** A visible break separates the third stripe from the second at x 19243. Between the two contacts, native rows 23555–23566 peak at 79 and raw rows 8504–8509 peak at 101. The adjacent continuous lane stays at or above 183 and 160 respectively. The third stripe runs from (19243,23545) up to (19244,22888) with 99.4% and 97.8% support. It turns east toward MLJU. All 63 etched samples on row 8284 clear the average of the flanks, while the westward extension has little support. The turn is separated from MLB5 above and sits between the H and U routes. The [ledger](connections.csv) proposes Q1. The switch module retains a separate `qual` terminal so the bench can test all four candidate drivers.

On the native scan, the approach at x 19376–19445, y 22888 ±10 matches the west-fed MLJW (+695 rows, 0.821) better than MLJT (+232, 0.276). The inner part at x 19492–19530 matches both (0.974 and 0.978). The same inner comparison at x 7012–7025 around etched row 8284 gives 0.874 and 0.778, while x 7016–7029 at 20× row 8265 gives 0.936 and 0.948. Each score allows three pixels of registration error. The approach distinguishes the direction, but the interior comparisons do not distinguish a tap on Q1 from a local strap.

I also compared the rail itself, using x 19439–19491 within 14 rows of y 22888 and the corresponding 19 × 11 windows starting at x 6997 on raw row 8265 and x 6993 on etched row 8284, both vertically centered. The native and raw scores slightly favor MLJW over MLJT (0.832 versus 0.814 and 0.897 versus 0.842). The etched comparison favors MLJT (0.569 versus 0.697). The underpass therefore remains unresolved.

**No visible entry from above MLJU.** The center window at (19596,22883), 39 × 26 pixels, matches the side-fed MLJW better than the top-fed MLJT on native metal (0.961 versus 0.676) and 20× metal (0.901 versus 0.602). The etched window favors MLJT (0.899 versus 0.362). The [audit](src/audit.py) separately checks for the stem that would have to enter that window. In the etched image at x 7062, rows 8361–8367, the MLJT stem beats both flanks by at least 39 levels. No continuous stem passes over MLJU or MLJW even allowing four columns either way. The tab at (19612,22887), 9 × 10 pixels, averages 84 on MLJU, 156 at the corresponding MLJT site and 89 on MLJW. The 20× means are 75, 142 and 81. A direct entry like MLJT is unlikely. This weakens a direct connection from lo4 above without identifying the buried side connection.

**Two captures distinguish four possible sources.** I followed the qualifier east to the top of MLJU and compared four signals in its immediate vicinity. They are the first input Q1 at (19667,22914), the second input H near (19552,22935), the U drain at (19506,22912) and the neighboring lo4 route at (19651,22845). These are candidate sources for a test, with no confirmed junction to the qualifier. The [connected test](tb.sv) drives separate copies of MLH8O, MLH8I and MLH8R from the four signals. It assumes MLB and H8 sample on the same MK_d edge and checks 538 captures against the preceding controller state.

When E and F are both high, S4 can select either phase. Read H8.Q immediately after the edge leaving 101 and after the next edge leaving 111, in Q1 Q2 Q4 order. The expected pairs are **11 for Q1, 10 for H, 01 for U and 00 for lo4**. The simulation found 38 pairs with the selected phase high at both edges, including cases with only the selected phase high. This distinguishes the four models without probing under the rail. It does not exclude other drivers.

**Two readings on N7 also distinguish the four cases.** In the [connected controller simulation](tb.sv), hold MBR.hi high with a nonzero five-bit field. The selected phase (E if S4 is high, F otherwise) must stay high for the captures leaving 111, 011 and 001. Read WY_N7 at the [MLHRY output](#h9-and-mbr-converge-on-the-n7-line) near (19393,13633) after the edges leaving 011 and 001, in that order. The model samples after MH3 has caught up and before the next H9 update. This is an internal die location. No package pin assignment is implied.

| Candidate H8 input | H8 bits captured leaving 111, 011, 001 | N7 after 011 | N7 after 001 |
| --- | --- | --- | --- |
| Q1 | 100 | 1 | 0 |
| H | 001 | 0 | 1 |
| U | 111 | 1 | 1 |
| lo4 | 000 | 0 | 0 |

H9 supplies the preceding bit, so each N7 reading is the OR of two consecutive bits. All 38 eligible pairs matched these predictions. With the zero-field input forced, all four signatures collapse to 00. Forcing the MBR masking input instead gives 11 for every source. Either condition could falsely suggest a particular H8 connection.

A second check follows both ROM inverters under the proposed wiring. With S4 high and E and F high in the selected sweep, the restored output at (14980,20765) after 111 and 011 gives 01 for Q1, 10 for H and 00 for both U and lo4. The N7 reading after 111 separates those last two cases. All 15 tested sequences matched. These are predictions from the candidate circuits, with no measured chip readout yet.

**Output.** The OR from MLH9Y reaches (18778,23792) and (18778,23707) with full support on both metal scans. A break separates the next ring at (18778,23682). The upper NAND receives the complementary S4 arm at (19290,23700). The lower one receives S4 at (19943,23819), via an etched bend with 25/25 bright samples at x 6975 between two horizontal runs. The y 8622 arm stops before the separate MLB1 bottom contact.

| Proposed output | Contact and northern extent | Evidence for assigning the arm |
| --- | --- | --- |
| MLHXA, active when S4 is low | (18801,23599) to (18802,22943) | The inner etched border at x 6756 steps east at row 8561 to x 6765. All six intervening columns beat both flanks. Zero do on the westward alternative. |
| MLHXB, active when S4 is high | (18778,23682) to (18778,23343) | The outer border at x 6748 turns back toward the lower drain. The short approach beside the clock scores 6/7 against the mean but only 2/7 against both flanks. The interior at etched x 6750–6754, y 8565–8570 matches the vertically reflected lower elbow at 0.789, versus at most 0.647 on other rows. The dark border at (6747,8569) bends through (6747,8568) to (6750,8565), then runs east to (6755,8565). The weakest of ten samples across that contour clears the mean flank level by 10. The highest value one step to either side is 0.5. This supports a continuous elbow. |

The B return crosses the clock in projection. The fixed 20× profile at x 6760 remains above the average of the flanks by at least 14 levels over ten rows despite a weak patch in the registered track. Both return lines reach [pairs of NOR gates](#four-outputs-selected-by-s4-and-the-five-bit-field) above. Exchanging the drain assignments changes which northern contact goes low in 48 of the 64 [static switch cases](src/audit.py). It leaves the mutual exclusion intact.

The [two-edge test](tb.sv) preloads the selector and E/F, then uses MLSW and the actual hold gate on the next edge. Of 1,024 trials, S4 changes in 128 and holds in 896. H8 takes the pre-edge selection. The two outputs follow the settled selector. A useful constraint follows from the [write condition](#how-the-byte-selects-a-western-input). A selector change requires E and F both low, so H8 samples zero on that edge regardless of the qualifier source. In that case only live MH3 can assert a branch. This does not establish a protocol function or the physical order of the drains.

#### Four outputs selected by S4 and the five-bit field

**The two H branches appear to enable a four-way decoder.** The [five western latches](#five-latched-bits-and-a-zero-test) hold the complements of the low five shift bits. MLYQ goes high for a zero field and MLYP goes high for a nonzero field. Each reaches both halves of this column. With MH3.Q and MLH8R.Q both low, all four proposed outputs are high. With either high, exactly one goes low in the settled model.

| S4 | Captured field | NOR → inverter | Active-low output | Traced extent in the 50× scan |
| --- | --- | --- | --- | --- |
| 0 | nonzero | MLHAT → MLHAY | MLHA_upper | (18888,22743) west to (18821,22743) |
| 0 | zero | MLHAL → MLHAZ | MLHA_lower | (18685,23113) via (18686,22920) to (20345,9854) |
| 1 | nonzero | MLHBT → MLHBY | MLB6_track | (19065,23146) [across MLB6](#the-eastern-branch-of-mjy) toward (19997,19164) |
| 1 | zero | MLHBL → MLHBZ | MLHB_lower | (18887,23504) via (18615,23366) south to (18616,23970) |

**Two shared inputs.** On the [metal and etched photographs](src/audit.py), a short bridge joins the two inner stripes of each NOR pair. At (18964,22928) and (18964,23328) its center beats the brighter flank by more than 28 gray levels on all three scans. At the corresponding gap between MLJL and MLJM the difference stays within eight levels. The outer arms meet MLYQ at (19174,22866) and (19173,23273), and MLYP at (19151,22990) and (19150,23390). The four short NOR-to-inverter straps have paired contact scores above 0.87 and at least 91% support on both metal scans. The [eight cell fits](evidence/east-cells.csv) favor these orientations on all three photographs. One proposed device on MLHAY is weak.

**Limit of the interpretation.** The [short bend beside the clock](#how-s4-selects-the-input-and-steers-the-result) supports the B assignment. Interchanging the two NAND drains exchanges the S4 rows, preserving the zero test. A gap at x 18615 from y 23336 to 23366 rules against extending the B zero line farther north. Its lower bend at etched x 6758 has 37/37 bright samples. The B zero branch appears to [set MH4](#how-the-zero-branch-can-set-mh4). The A zero branch appears to [reach a NOR at the RAM edge](#a-zero-and-the-western-line). The [B nonzero branch](#b-nonzero-and-the-shared-western-line) appears to meet MBX. The A nonzero destination remains open.

**A nonzero stub.** The MLHAY drain at (18888,22743) has a short west spur to (18821,22743). The etched trace on row 8234 supports that spur. On native rows 22703–22732 and 22753–22812, x 18802 and 18821 never exceed 135 grayscale units. The nearby track x 18778 exceeds 135 in all 90 rows. The 20× scan gives the same split at x 6769 and 6776 against 6760 across 36 samples around y 8212. The horizontal gap also fails to reach the bright control level. The audit rejects a direct metal extension west or a turn onto either intervening lane. The opposite drain at (19065,22744) scores 0.877 against the contact template. I compared the east exit with the same window on MLHBY allowing ±4 rows. At x 19108–19215 the best horizontal support near y 22743 is under 4%, against 100% near y 23146. The 20× and etched comparisons also separate the two (at most 25% and 31% for A, over 83% for B). No direct east extension is evident. A short local load or an unused output remains possible.

**Three westward gaps.** I checked the channel 254–316 native pixels west of each east drain. The [port records](ports.csv) give both contact positions. In each photograph the [audit](src/audit.py) searches the same band of rows at the suspect output and its routed neighbor. The table gives the largest fraction of the width showing a dark line more than ten gray levels below its flanks.

| Output | Native metal | 20× metal | Etch | Control | Lowest control score |
|---|---:|---:|---:|---|---:|
| MH3R.lo (19064,22032) | 11% | 17% | 13% | MH3R.hi | 100% |
| MLH9R.lo (19069,24099) | 37% | 30% | 30% | MLH9R.hi | 91% |
| MLHAY (19065,22744) | 16% | 22% | 22% | MLHAZ | 87% |

These measurements exclude the straight west exits used by the controls. I left all three loads open. The n-side stripe of MLHAY is faint even in the etched image. Its local shape resembles MLHBY, but the inverter assignment still depends on the surrounding cell.

**A timing distinction at the ROM.** Could the HF output simply be the active-low AY signal inverted and enabled by the MBR sample? The [connected simulation](tb.sv) compares that shortcut with the longer path through H9, HR and HB. They agree in all 8,192 falling-phase trials per MBR order. They disagree in 1,488 of 16,384 rising-phase trials per order. With MBR high and a nonzero field, let H8 fall from one to zero. Once MH3 has copied zero, AY is inactive but H9 still holds one. HF stays high for either selector position. This distinguishes the two models under the proposed clock assignment. It cannot establish an electrical connection from AY.

The [transistor walk](src/audit.py) starts at the five latch outputs, both S4 polarities and the OR. Of 128 settings, 64 leave all outputs high. The individual low counts in table order are 31, 1, 31 and 1. The [clocked test](tb.sv) checks 1,024 transparent readings and 1,024 held readings while changing the latch inputs and allowing S4 to update. This tests the proposed connectivity after settling. It cannot rule out switching glitches or prove a physical join under a contact.

#### H9 returns to the input side of MH3

**The second pair uses the live MH3 input and H9's older sample.** MH3's stored bit goes to H9.D and the [H8 steering circuit](#how-s4-selects-the-input-and-steers-the-result). H8.Q drives both MH3.D and MLH9G. In the proposed model either the live input or H9.Q can enable the pair. The two polarities of the same captured five-bit test select the output.

```
MLH9_off     = !(MH3.D | H9.Q)
MLH9_nonzero = !MLH9_off & !zero
MLH9_zero    = !MLH9_off &  zero
```

| Path on the [scans](evidence/east-routes.csv) | Physical checks |
| --- | --- |
| H9.Q (18643,24197) → (18637,21961) | 99.6% and 99.1% support on metal along 2,236 rows. The [east arm](evidence/block-branches.csv) beats both flanks on 74/78 etched columns at y 7949. |
| MH3.D (19220,22564) → (19218,21945) | The refined ring is one pixel west and two north of the old estimate. The vertical has over 99% support on both scans. Its west arm beats both flanks on 42/47 etched columns at y 7943. The southern extension goes to H8.Q. |
| MLH9G drain (18800,21991) → MLH9L (18800,21914) → MLH9T (18802,21157) | The wire reaches two gates over 834 rows. The inner stripes at (18964,21930) have no bridge contrast, unlike the [two joined pairs](#four-outputs-selected-by-s4-and-the-five-bit-field). |
| MLYQ (19174,21111) and MLYP (19149,21868) | Both rings fall on the existing detector lines. The exposed arms beat both flanks in 22/22 and 9/10 etched samples. |

The three NOR2 fits favor their orientations on all three scans. The [static test](src/audit.py) has 32 idle, 93 nonzero and 3 zero cases. The [clocked test](tb.sv) independently varies the incoming bit, MH3.Q, H9.Q and all 32 fields. Substituting MH3.Q for its input changes the predicted result in 64 of 256 trials. This isolated test drives the two clocks independently. The [connected test](#h8-to-mh3-to-h9-on-alternating-edges) restricts the histories to the proposed pin 9 phases.

**Clock crossing.** The two outputs at (18879,21111) and (18877,21867) appear to feed [two of the four buffer pairs](#buffer-outputs-and-column-coverage-at-x-18850). The etched path from the right contact at (19063,21727) turns south near x 19195 and east near y 21904, then reaches the horizontal line at y 22098 toward (20037,22098). The metal track narrows directly above this lower route. The original broad profile on 20× metal passes no rows between y 21722 and 21904. The [fixed checks](evidence/east-routes.csv) at native x 19192 and 20× x 6910 run beyond both ends of the overlap, with minimum running margins of +24.5 and +3.4 versus the mean flanks. Moving either profile one edge width fails on both sides. A similar offset appears where the MH3 data track crosses the H turn. The model now connects MJ to the MH3 clock, keeping MLH21_out separate. The narrow ridge could include relief from the lower route, so the clock join remains provisional.

#### Two possible transition detectors

**The two shift pairs appear to detect changes on the same input.** Each NAND receives the first stage's stored bit and what looks like the second stage's complement. The first pair samples MH_src. With MH4 high, the second pair samples its inverse. Each NAND feeds two inverters, preserving the active-low result.

| Proposed output | Low condition | Interpretation after a pair has taken two samples |
| --- | --- | --- |
| MLH57_out | MH5.Q high and MH7.Q low | MH_src rose between samples on MH57_clk |
| MLH21_out | MH2.Q high and MH1.Q low | The gated inverse rose between samples on MG_phase |

With MH4 held high, the second condition corresponds to a fall of MH_src. If MH4 changes, enabling the inverted path while MH_src is low can also trigger it. Each indication persists until the next sample on its own clock or a clear. The [clocked test](tb.sv) drives the two clocks together as a controlled experiment. Over all 256 eight-bit sequences, it sees 448 rises, 448 falls and 896 unchanged pairs after the first sample. The scans have not established that these clocks run together.

**Physical evidence.** The [upper comb contacts](ports.csv) are (18517,19308) on MH7 and (18515,21484) on MH1. The same orientation of the two combs scores 0.779, 0.795 and 0.832 on the native metal, 20× and etched scans. Neither reflection exceeds 0.28. This identifies matching structures. The output polarities still depend on the C1 model. Swapping either comb would change eight of the sixteen independent [switch settings](src/audit.py).

* MH7's contact leads to (18617,19314), then south to (18616,21482). The [vertical measurement](evidence/east-routes.csv) covers all 2,168 rows with 100% and 99.4% support. The bend at etched x 6765 passes all six samples. The final gate arm is faint on the etched image. All 47 interior native samples and 14 on the other metal scan beat both flanks by over ten levels. The neighboring input meets the existing MH5.Q arm at (18709,21506).
* MH2.Q reaches the existing MH1.D track at (18591,22000). Its upper end at (18592,21591) leads east before turning south at x 18778. The lower [NAND](evidence/east-cells.csv) has its other gate near y 21567. The small east arm from MH1 beats both etched flanks on 9/13 samples. Both metal scans support the arm at fixed positions. At etched x 6682 the bend has a bright rim over 25/26 samples. Its weakest four-row average is +20.25 levels. Moving three pixels left or right gives minima below −18. Both pieces now have solid strokes.

#### Buffer outputs and column coverage at x 18850

**The four pairs of inverters preserve the polarity of their inputs.** The paired windows below match the counter's MLCLA and MLCLB together. The [audit](src/audit.py) also checks the continuous metal between each narrow inverter and its wider neighbor. The fixed three-row average stays more than nine levels above the mean of the flanks in both metal scans on all four stems. One individual 20× row on the MH2 branch fails. The small MLH57I fit alone favors the opposite orientation on that scan.

| Driver | Pair match on native metal, 20× and etched silicon | Traced output |
| --- | --- | --- |
| MLH9T → MLH9TI → MLH9TY | 0.937, 0.808, 0.788 | Nonzero branch from (19128,21281) via (19129,19307) to MLHRN at (19662,13712) |
| MLH57 → MLH57I → MLH57Y | 0.850, 0.695, 0.594 | From (19127,21327) south to y 21513, then east to (19758,21513) |
| MLH21 → MLH21I → MLH21Y | 0.870, 0.765, 0.720 | From (19063,21727) toward the clock crossing near (19195,21718) |
| MLH9L → MLH9LI → MLH9LY | 0.837, 0.649, 0.688 | Zero branch from (19125,21759) south to (19127,23219), then east and north toward MLHZA at (21250,7300) |

The two long exits are checked at fixed coordinates. On the y 21513 east arm the weakest running margins are +14.8 and +1.6 levels on the two metal scans. On the 1,460-row zero branch the corresponding values are +7.9 and +8.2. Moving the profiles by one edge width fails in both directions. The labels MLH9_busy and MLH9_idle denote the nonzero and zero outputs when enabled. No system busy or idle function has been established.

**Three exits through the north channel.** MLHAZ and MLH9TY take adjacent tracks for over 5,000 native rows. The [route checks](src/audit.py) walk 51 additional segments from three drivers. The modeled paths share no contacts.

* MLHAZ turns west at y 22920, north at x 18661 and west again at y 21513. Follow x 18592 north, crossing the MH1 arm, then east under the rail from (18765,19306). The short step at etched x 6860 leads to (19091,19277). The neck at the contact is faint on native metal. The 20× arm contrast is +34 and the native ring match is 0.84. The line reaches (19414,19276), turns east at y 18958 and follows the central channel to (20345,9854).
* MLH9TY crosses the previous arm at x 19129 between two contacts. Both etched verticals at x 6883 and 7001 pass every sampled row. The line turns east at y 18997, runs north beside the first line and turns west at (20360,13712). The exposed border on row 4966 passes 231 of 240 columns. The lower gate stripe at (19662,13712) lies within a pixel of the projected n-channel device. The [etched arm](evidence/block-branches.csv) beats both flanks on 18 of 25 samples, versus one on the strongest shifted row.

#### A-zero and the western line

**A-zero appears to be one input of an OR at the southern edge of RAM.** MLHARN and MLHARY form the proposed NOR and inverter. Their output at (20949,7273) can go low only when the western line is low, S4 is clear, the five-bit field is zero and either H8.Q or MH3.Q is high. The western source remains open. The inverter appears to feed the two AOI33 gates to its west. A specific memory operation cannot yet be assigned.

* **East input.** From (20345,9854) follow [AZ 17–21](evidence/east-routes.csv). Etched x 7327 passes 440/448 samples before the turn on row 3114. All 16 interior samples on that row pass. Etched x 7346 passes 405/405 to (20412,7452). The [metal arm](evidence/block-branches.csv) runs east to (21048,7452), then north to the second NOR input.
* **West input.** The 19 AS segments start at (15203,18304), cross east to x 18801, turn south to (18803,19532) and then east to (19292,19532). Extending south to MJX instead fails all 129 samples in both metal scans. The line heads north to y 18926 and east to the adjacent central track. Over the rail it stays on etched x 7313, passing 827/828 samples, then bends west toward (20242,7429). Follow y 7429 east to (21016,7428). The westward branch reaches the proposed MLHSA input at (19738,7427). The AS driver remains open.
* **Receiver.** At the last crossing the two fixed native centerlines x 21017 and 21048 beat their flanks on 115/116 and 139/139 rows. All four displaced controls score zero. Support is weaker on the etch at 24/39 and 39/47. The rotated F1/W1 pair matches at 0.876, 0.772 and 0.767 across the three scans. A separate comparison at the first gate scores at least 0.77 for NOR and at most 0.22 for NAND. The shared contact at (20996,7206) has a native ring score of 0.844.
* **Test.** The [switch walk](src/audit.py) predicts one low in 256 settings. Substituting A-nonzero changes 32 results. The [clocked bench](tb.sv) drives the five latches and S4 network with the western input independently held low and high. All 16 lows among 4,096 cases occur with the western input low. This tests the proposed logic independently of any assumed source for that input.

#### B nonzero and the shared western line

The active-low B nonzero output MLHBY runs east from (19997,19164), then north from (20456,19160) to (20450,13300). The long run passes over 99.8% on both metal scans. All 133 interior rows fail on the 20× extension north. Etched row 4818 supports the west turn to (19673,13300). The earlier 28-pixel stain near y 19553 still limits the end-to-end assignment.

* MLHBRN and MLHBRY resemble reflected NAND and inverter WAI/WAN (0.929, 0.787, 0.671 on native, 20× and etched) more than the NOR pair (0.442, 0.383, 0.202). MBX appears to reach the upper stripe at (19568,13269). The short neck from (19521,13227) is weaker on metal but all nine samples on etched x 7027 support it.
* The output turns south at (19368,13345) and forks at (19370,15966). One leg reaches (19556,15967) on MLHBUN. The other turns west at (19373,16864) to (14995,16858), one track below WY_N7. The two paths [meet beside the boot ROM](#where-the-two-returns-meet).
* MLHBUN and MLHBUY match the NOR and inverter pair (0.858, 0.918, 0.743 against 0.360, 0.370, 0.225). The second stripe at (19675,16000) reaches the contact at (20317,16000) on the same line as the A zero receiver. The output runs north from (19439,15920) to (19441,15774). The side driver remains unknown. The output continues to the [eight parallel NAND inputs](#shared-enable-and-the-western-byte).

With complementary MBR drains the proposed western signal is `MBR.hi & MLB6_track`. MLHBUY ORs that signal with MLHAR_side. A high side input forces both this output and MLHARY high. In tbMJControl, 16,384 cases per MBR feedback order gave 32 simultaneous lows and 5,088 western lows masked by the side input. These tests check consequences of the proposed connections. They cannot resolve the stain or establish which MBR feedback order the chip uses.

#### Where the two returns meet

The B path turns at (13998,16858) and runs south to (13998,20506). All 87 tested interior samples beyond the bend fail on each metal scan. It crosses west to (8813,20501), one pitch above WYZ7_in, and turns south at (8566,20501). The underpass between the rings at y 20802 and 20894 passes 33/33 on etched x 3067. WYZ7_in uses the adjacent x 3076. The B wire ends at (8567,23463), then goes east along etched row 8497 to the lower input of MLHFN. The N7 line continues from the eight S7 taps via (8813,23433) along etched row 8487 to the upper input. Support is 94.6% and 90.7% respectively. The audit keeps the N7/S7 overlap as a separate measurement.

The reflected NAND2 at (8866,23423) scores 0.849/0.728/0.665 against 0.228/0.139/0.310 for the opposite orientation. The inverter immediately above scores 0.832/0.536/0.815. Its n device is weak. The contact at (9010,23407) supports a local bridge and the proposed output reaches (9143,23368). The next contact at (9143,23530) scores 0.920. The vertical run to y 23529 passes 100% and 90.3% on the metal scans. The [next inverter](#the-line-around-the-boot-rom) receives this output at the upper contact.

With complementary MBR drains the proposed pair computes

```
MLHF_out = MBR.hi & nonzero & (H8.Q | H9.Q) & !(S4 & (H8.Q | MH3.Q))
```

An independent transistor traversal gives 217 highs in 1,024 combinations, including 31 with S4 high. With S4 low, either H8 or H9 can qualify a nonzero field. With S4 high, only Q9 high with Q8 and Q3 low survives. In the clocked model this happens after H8 falls and MH3 catches up while H9 still holds the old high. Per MBR order, tbMJControl saw 1,364 highs in 8,192 falling-edge checks and 3,472 in 16,384 rising-edge checks. The latter sweep repeats both side levels and includes 744 highs with S4 set. This predicts a half-cycle pulse under those conditions. The 28-pixel stain on the original B path still matters, and the protocol function is unknown.

#### The line around the boot ROM

**The contacts at (9143,23530) and (9143,23561) are separate.** A small registration window initially placed the 20× measurement over continuous metal. Holding x 3280 fixed through both contacts gives at most 5 gray levels of center contrast in rows 8506–8510, against minima of 74 above and 114 below. The native scan at x 9143 also loses the stripe at y 23542–23548. Etched rows 8523 and 8534 support two distinct horizontal arms (86.9% and 94.1%).

MLHFI resembles WR0 reflected vertically (0.892/0.748/0.742 against 0.341/0.379/0.398). The generic I2 comparison is weaker. The west and east rails continue from MLHFN and MLHFY. The projection preserves their tentative p and n order even though the I2 pattern fits best mirrored left to right. Swapping the two transistor positions would leave the logic unchanged.

The proposed inverter drives `MLHF_bus = !MLHF_out` from the lower contact. In the [clocked checks](test-results.txt) the line goes low in all 1,364 falling and 3,472 rising cases where the preceding stage is high, for each MBR order. The independent transistor traversal gives 807 highs and 217 lows in 1,024 settings. These tests establish the predicted polarity given the inverter assignment.

* The line steps east from x 9143 to 9175 near y 23980 and continues south. Opposing triple contacts at (9238,25124) and (9238,25193) suggest a crossing below the wide rail. Neither metal view shows a direct vertical conductor through the rail. The broad region at etched x 3306–3316 exceeds both flanks by over ten gray levels on 28/30 rows. The [100× ROM photograph](../rom/nintendo_pif-nus_mcmaster_2013-07-07_rom_mit100x.jpg) also shows an isolated patch around (6320,7765). Its layer and electrical continuity are uncertain, so this crossing remains dashed.
* The southern line steps down at x 9509. The 65 double contacts from (9616,25234) through (14104,25236) bound 64 intervals. Independent fits give pitches of 66–72 native and 25–26 raw pixels. The [branches](evidence/block-branches.csv) record both endpoints for every interval as HF contact 0–63. Each [boot ROM column pair](evidence/rom-select.csv) lies inside the corresponding interval, with the west site 3–9 pixels from its left boundary and the east site 21–26 from the right. This supports a shared line along the array. No individual ROM transistor loads or read timing are assumed.
* At (14171,25236) the wire turns north to (14170,21412). Four sections pass at least 99.7% in both metal images. Etched row 7751 follows the east arm to a northward bend near (14692,21412). No ring is evident where this crosses a metal track. The inverter input at (14693,20023) remains separate. The bright metal lane passes through both bends without a contact.

**Four turns at the ROM edge.** On the etched scan, the dark edges at x 5225, 5249, 5268 and 5285 pass 93%, 100%, 91% and 88% between the turns. Each passes 0% over the 19 control rows above and at most 16% below. The adjacent bright stripe at x 5283 continues past both bends. The [routes](evidence/east-routes.csv) and [arms](evidence/block-branches.csv) distinguish these four paths from the metal above.

* D turns at (14692,21412) and (14692,20790) toward MLHRI.in1 at (14915,20790). MLHRI matches WR0 at 0.921 native, 0.858 on 20× and 0.937 etched, versus at most 0.452 reflected. C leaves (14980,20765) via x 14639 to (14170,21378). The [SI output trace](evidence/rsp-outputs.csv) follows the partial collar provisionally north to the header at (14074,20962). D is separate, 34 pixels below. On the registered 285 × 583 crop at (14010,20904), the seven-pixel strip centered on x14167 from y20971 through 21363 exceeds the mean of the six-pixel flanks (offsets −14…−9 and +9…+14) by over 15 levels on 82.7%, 87.0% and 81.7% of the rows, respectively, on native metal, 20× metal and etch. The upright is clearer than its south contact. A vertically reflected 25 × 25 template from D, searched within ±5 pixels around C, peaks at only 0.252 and 0.318 on the two metals. This is why the header assignment remains provisional.
* Subject to the southern underpass, C restores MLHF_out. The switch model gives 217 highs in 1,024 trials, 31 with S4 high. The clocked bench gives 1,364 and 3,472 highs for the two MBR orders. These tests check polarity and circuit behavior, leaving the physical crossing conditional.
* A and B run between (14062,21307) and (14857,20704), and (14062,21339) and (14857,20735). Their east ends face the last of seven repeated bodies. Its vertically reflected layout matches all six above it better by over 0.15 on all three scans. The seven east contacts from (15426,20132) to (15242,20673) have strong metal northward on all 133 interior rows each and at most 26% southward. The gaps rule out a direct extension into the counter tracks immediately below them.

### Seven lines beside the boot ROM

The seven large inverters MLRI1–7 at x 14852–14855 each drive a separate line down to a smaller repeated body. Their upper drain and lower gate match the vertically reflected 01A4 on all three scans. Native correlations are 0.829–0.860 versus 0.199–0.247 for the opposite orientation. The etched comparison alone is close on some rows. The [arm measurements](evidence/block-branches.csv) use H north BI, and the [vertical measurements](evidence/east-routes.csv) use RI track and RI south.

| Inverter | Input contact | Proposed source | Contact by smaller body | Predicted level there |
| --- | --- | --- | --- | --- |
| MLRI1 | 16067,19465 | MLY2L.hi via 16066,19837 | 15426,20132 | Complement of Y2.hi |
| MLRI2 | 16182,19558 | MLY1L.hi via 16137,19728 | 15403,20240 | Complement of Y1.hi |
| MLRI3 | 15469,19652 | ML4R.lo at 15472,21203 | 15379,20334 | Counter bit 4 |
| MLRI4 | 14760,19742 | ML3R.lo via MLX3.in1 | 15334,20425 | Counter bit 3 |
| MLRI5 | 14737,19835 | ML1R.lo via MLX1.in1 | 15312,20518 | Counter bit 2 |
| MLRI6 | 14783,19928 | ML5R.lo via 15073,24773 | 15288,20611 | Counter bit 1 |
| MLRI7 | 14693,20023 | ML2R.lo via 16655,24799 | 15242,20673 | Counter bit 0 |

**Westward arms.** Each smaller body faces two distinct etched rows. In top-to-bottom order they are 7274/7286, 7308/7319, 7342/7353, 7375/7387, 7409/7420, 7442/7453 and 7498/7509. The [audit](src/audit.py) tests fixed windows up to x 5332. Over 92% of each row passes, versus less than 12% three pixels north or south. The last two arms are A and B above. The [paired inverter model](#candidate-paired-boot-drivers) assigns complementary levels to those tracks conditionally.

**The latch branches.** The line at x 16066 runs directly into the read 2 contact on both metal images. The second branch ends at (16183,19635), turns west on etched row 7112 and follows the edge at x 5801 toward the read 1 bend. All 14 interior rows between that turn and the separate feedback contact at (16182,19666) fail on both metal scans. The buried junction at read 1 remains inferred. Swapping the two sources changes 16 of 32 five-bit fields.

**The fifth counter tap.** The vertical stripe from ML4R.lo at (15472,21203) continues through the MLRI3 contact at (15469,19652). The [Q4 north segment](evidence/east-routes.csv) passes 100% and 99.28% on the metal scans. An independent fixed cut without peak searching passes 99.08% and 96.99%, with at most three consecutive misses. Moving the probes 11 native pixels or four 20× pixels either way gives under 0.5%. The same line continues north to (15469,19342) and appears to reach [a gate beside RAM](#five-gates-beside-ram). The original raw name `unassigned_19830` is retained under `east/ML4_qn`.

**The other counter branches.** The four west inputs run south for roughly 5,000 pixels before turning back into the counter. MLRI4 and MLRI5 return through the southern rail at etched x 5523 and 5548. MLRI6 turns east just below ML5R on etched row 8986 and follows the dark edge at x 5418 into the same ring as R5 lo. MLRI7 passes under the ROM approach, turns east near (14696,25185), steps north at x 15866 and returns through etched x 5990. The four short vertical profiles pass 98–100% of rows. Controls three pixels either side pass under 10%. Crossing the rail and assigning polarity to the drain contacts remain physical hypotheses.

**Functional interpretation.** The physical order of counter outputs from MSB to LSB is 6, 4, 3, 1, 5, 2. Inverting the last five complementary outputs gives bits 4 through 0 in descending order at MLRI3–7. This makes the bank a candidate for ROM selection. The [boot decoder](#boot-rom-column-selection) gives a candidate mapping to file offsets. Polarity through the smaller bodies remains open. The switch tests exercise all 128 inverter input combinations. The separate clocked test compares all five returns against the expected count before and after each of 128 seeds, including wrap.

#### H9 zero and a candidate RAM-edge receiver

The zero output appears to feed the second stripe from the east on **MLHZA**, a four-input AOI22 followed by inverter **MLHZY**. This projects one term of an AND-OR circuit onto H9. The east and inner west inputs appear complementary. The source of the far west input remains open. The inverter appears to drive the northern inputs of two AOI33 gates. Its position alone cannot identify a read or write control.

* Follow [9L 0–3](evidence/block-branches.csv) east below J, then around the J contact on the etched image. All eight samples at y 8386 pass on the short westward return. The [vertical break](evidence/east-routes.csv) between (19780,23169) and (19779,23201) fails all 15 interior samples on both metal scans. Joining these contacts would short two outputs.
* **The gap in the evidence is on x 19779.** Both metal photographs lose the track under a stain between y 22470 and 22730 for 133 and 127 consecutive native-scale samples. The aligned tracks on opposite sides support a continuation. The etch shows no clear landing there. The crossing of the S5 data step near y 21443 also lacks a clear via. The model keeps S5 separate and marks the stained segment dashed.
* At (19787,19271) the route crosses under the rail, goes east at y 19068 and runs north near x 20411 to (20415,9854). The five upright spans above y 19067 each pass over 99% on both metal scans. Etched x 7349 passes 312 of 321 samples. The east arm at y 8950 has poor native metal contrast but 87% support on etched row 3236 against zero on either displaced row. Etched x 7665 passes 495 of 496 samples before the short western jog to x 21250.
* The [rotated D2 and W7 fits](evidence/east-cells.csv) put the H9 input on MLHZA.in3 at x 21249 and 21250. The four input numbers run west to east. The proposed internal connection at (21149,7198) matches the [PHHA/B](ports.csv) pair. Whole-pair correlations are 0.724, 0.757 and 0.685 on native metal, 20× and etch. The smaller bridge gives 0.613, 0.578 and 0.718. All three other orientations stay below 0.39 for both windows. The output near (21087,7275) is a projected drain.

With the new inverter disconnected for comparison, `MLHZ_out = (MLHZ_f & MLHZ_w) | (MLHZ_e & (H8.Q | H9.Q) & five_bit_zero)`. The [switch audit](src/audit.py) finds 265 highs in 1,024 combinations. Nine require the H9 branch. Substituting its nonzero neighbor changes 288 results. The [clocked bench](tb.sv) independently varies the intermediate MH3 sample, giving 530 highs in 2,048 trials, 18 requiring the zero branch. Those tests check the model under the proposed connection. They cannot resolve the stain.

#### A shared select beside the RAM

The [metal measurements](evidence/ram-edge-select.csv) trace the same wire from (19761,7334) through (19854,7334) and (21281,7339) to (21342,7338). It reaches the east input of MLHZA and the proposed inverter MLHSI at (21304,7057). The inverter drain returns from (21311,7406) to (21218,7405), lining up with MLHZA.in2. The [etched leads](evidence/ram-edge-stems.csv) at x 7681, 7670, 7659 and 7637 pass 89–100% of their samples after rounding. The eight spans for MLHS and the select return pass over 97.5% on each metal scan. The buried landings are inferred.

This changes the interpretation of MLHZA and MLHZY. Together they select H9 idle when MLHZ_e is high and MLHZ_f when it is low. The switch walk gives 134 highs in 512 combinations through the detector. Exchanging the two data inputs changes 16 of 32 local cases. The Icarus bench checks all 32 independently. The [grant trace](evidence/sram-grant.csv) supports MLHZ_e sharing RIB_base with MLD6I.out through an inferred southern junction. MLHZ_f comes from JB15195_16142. Its precise timing role remains uncertain.

Two rotated A3 NAND gates at (19690,7056) and (19783,7056) appear to use the same select. The first takes AS from (20242,7429), the second A-zero from (20412,7452). The etched evidence is weaker at these two leads, with 73% and 80% support. When selected, the proposed gates invert AS and A-zero separately. Otherwise both outputs stay high. The north drain assignments are tentative. Their metal tracks run west to (18742,6887) and (18898,6913). The [south-edge paths](evidence/sram-outputs.csv) assign the first to RRTR1 and the second to RRTL1 provisionally.

#### Paired RAM-edge outputs

MLHTA and MLHVA at (20513,7059) and (20762,7059) match transposed 04U2 at 0.871/0.877/0.732 and 0.937/0.909/0.717. The two W1 inverters overlap their projected drain bridges at (20497,7204) and (20747,7205). The AOI33 function comes from the proposed 04U2 transistor arrangement. The layout match alone cannot establish that function.

Five of the six inputs appear shared. The two [northern taps](evidence/ram-edge-select.csv) at y 7006 and 7005 run east to the MLHZY drain. The southern line at y 7359 reaches MLHARY. The other common lines carry select, its inverse and MLHZ_f. Each added horizontal span passes at least 94.9% of the samples on each metal scan. The [etched leads](evidence/ram-edge-stems.csv) toward the two independent inputs at (20613,7498) and (20861,7477) have only partial support. The weakest connection is MLHVA.in6 at (20916,7405). Only 12 of 36 samples pass at etched x 7527. Its assignment relies on the repeated pattern.

With these joins, high select makes both outputs equal to H9 idle AND (AS OR A-zero). Low select gates the two separate inputs with MLHZ_f. Both the switch audit and the Icarus bench check 128 combinations. The outputs differ in 16, all with low select. The [SRAM survey](block-diagram.md#ram-sm5-periphery-and-rc-timing--stage-4) assigns the two inputs to the complementary S4S19595 and S4S19639 drains. The proposed MLHVY return turns at (20548,7005), west of the MLHZY arm starting at (20581,7006). The MLHTY return takes the next lower track at y7029. The strobe assignments at the RS lanes are provisional.

#### NOR returns to the RAM and boot-ROM wiring

Two B1e matches at (19897,7057) and (20176,7057) suggest a shared inhibit input. The first scores 0.901/0.778/0.761 on native metal, raw metal and etch. The second scores 0.887/0.810/0.795. The shared [metal arm](evidence/ram-edge-select.csv) between (19908,7381) and (20233,7381) passes 99.3% and 98.2% on the metal scans. The [terminal leads](evidence/ram-edge-stems.csv) are less certain, especially the first NOR's western input and the second NOR's northern jog.

* T reaches (20187,7499) from MLHTA.in4 and continues west to (19676,7497). The etched lead at x 7080 leads toward (19676,7274), with 63 of 77 samples above threshold. The proposed source there is S4S19639.out.
* V reaches (20366,7474) from MLHVA.in4. The straight extension toward (20311,7476) fails on both metal scans. A [buried connection](evidence/ram-edge-links.csv) at etched x 7329 passes 29 of 36 samples toward (20366,7360), where the upper arm continues west to (19955,7358).
* MLHDV at (19907,6934) turns west via (19866,6934) toward RRTL1. RAM_e2 runs between that elbow and (19907,6888), where RAM_e3 turns toward (19945,6911). RS5 has the companion connection to (8451,22612) on boot plane 6. The T NOR output runs west to (18657,6841). The [south-edge survey](evidence/sram-outputs.csv) lists the separate returns.

The extended switch walk and Icarus bench cover 256 input words. Both NOR returns are low with inhibit high. Otherwise they invert T and V. They differ in 64 cases. With select low, MLHZ_f high and inhibit low, the two returns complement the paired AOI33 paths. Their roles in the dynamic read and write phases are inferred.

#### H9 and MBR converge on the N7 line

**The proposed pair computes `N7 = !MBR.hi | ((H8.Q | H9.Q) & nonzero)`.** With MBR.hi low the line stays high. With MBR.hi high the line follows the H9 nonzero branch. This provides a possible path from the [pin 10 receiver](#clock-and-feedback-at-mbr) through the stored MBR bit. It does not establish a test mode, the polarity of a ROM enable or the package function of pin 10.

The [NOR2 and inverter](evidence/east-cells.csv) at (19483,13673) and (19485,13625) share a projected link at (19602,13656). A single window spanning both matches PV2R and PV2Y at 0.952, 0.936 and 0.758 on the native, 20× and etched photos. The competing NAND and inverter at WAN and WAI score 0.465, 0.399 and 0.278. The other input comes from MBY via the existing MBI tap at (19413,13408). Both metal scans support over 99% of the descent to (19417,13679). The output runs from (19393,13633) to (19394,16499). All 116 etched samples at x 6980 support the crossing to (19396,16841). Four westbound segments run over 4,401 native columns to the [N7 approach](#five-overlapping-tracks-above-the-roms) at (14995,16836), with gaps of at most three samples on either scan.

The output crosses MB_y near (19416,13633). Comparing that crossing with the WAC arm 40 pixels above gives 0.982 on native metal and 0.970 at 20×. Comparing it with the nearby turns on WAC, N7 and MB_y gives at most 0.506. This supports keeping MB_y separate from the N7 observation point.

The [static switch walk](src/audit.py) predicts 221 highs in 256 combinations. Replacing the NOR with a NAND changes 128 results. Using the H9 zero tap changes 96. The [clocked test](tb.sv) drives the five latches, H9 and both MBR feedback orders, flips MBR data during hold and checks both sides of the inverter. Each order produces 442 highs and 70 lows in 512 captures with both middle controls and the auxiliary input high. This is a controlled comparison, not a reconstruction of normal operating timing.

**Boundary of the reconstruction.** Between y 19344 and 24790 the [column](../views/PIF-coverage.png) contains 36 proposed gates, the two C1 registers MH3R and MLH9R, and partial MJR. All 72 modeled inputs have candidate drivers. The proposed Q1 connection to H8 has low confidence because the path inside MLJU is unresolved. MJR.mn is the weaker of the two proposed loads on the lower control drain. The lower control drain is now counted as an internal output. Three of 44 outputs lack a modeled load. These are MLHAY, MH3R.lo and MLH9R.lo.

**Two complementary outputs.** I examined the upper contacts at (19064,22032) on MH3 and (19069,24099) on H9. On all three scans, the best eastward stripe 35–65 native pixels beyond either ring passes at most 40% of samples. MH1, MH2, MH4 and MH6 pass at least 70% each. The northward branch present on MH4 passes over 90% on each scan, compared with at most 50% on MH3 and H9. The [audit](src/audit.py) uses local registration at each contact to keep the parallel bus above H9 out of the comparison. Neither output shows these standard exits. A local load remains possible.

**Local wire coverage.** Including both adjacent routing channels, 188 recorded segments on the column's nets now have solid strokes. This counts distinct endpoint pairs in [east-routes](evidence/east-routes.csv) and [block-branches](evidence/block-branches.csv) whose bounds intersect x 18745–19245, y 19344–24790 and whose raw net occurs on the 39 cells above. There are 127 ML, 44 MJ and 17 MH segments. The separate MJR_west line has no port assignment and is excluded. The 72 segments grouped under H edge, H rise, H fall and the three northeast pairs also pass the route checks. These counts overlap. Solid strokes indicate physical support for those traces. They say nothing about undiscovered wires, internal device polarity or untraced continuations such as the stain on the distant MLB6_track.

The [audit](src/audit.py) checks seven older MH arms on the etched image, including the two clear contacts, clock and data at MH3. Between 66% and 98% of samples clear both flanks, with fewer than 8% on displaced rows. Four vertical runs alongside the column carry MH46_clk, MH_src, MJ_d and MJR_upper_control. The weakest running margins at fixed coordinates are +5.60, +4.55, +10.50 and +57.10 levels on the native photograph, and +13.63, +6.75, +6.75 and +48.88 on 20× metal. Each displaced line clears ten levels in under 0.5% of the samples.

#### Two detector paths to the northeast

The transition detectors have separate [routes](evidence/east-routes.csv) to a group of three similar cells. The [horizontal spans](evidence/block-branches.csv) and vertical runs together contain 42 segments from the two earlier exits to the new entries.

| Signal | Distinguishing turns on the native photograph | Proposed load |
| --- | --- | --- |
| MLH57_out, low on a rise | (19758,21513) north to y 19042, east to x 20387, north to (20394,8845), across to x 24538, around the top through (25713,7025) | MLHERI at (25510,7100) |
| MLH21_out, low on a qualified fall | Under the clock tracks at x 19195, east to (20037,22098), back one lane at y 20486, north via x 20482, then (22791,8073) and (25430,8150) | MLHEFI at (25426,7690) |
| WT_other | Existing western track with branches toward WTB and PR0 | MLHETI at (25417,7100) |

The rise path turns one lane before x 20410. The intervening gap is visible at y 19044. The fall path follows etched x 6908 under the two clock ends. The ring scores at the two crossings are 0.636 and 0.594 against 0.963 at the nearby MJX contact. The clock appears to pass above this turn without a tap. The short westward step at y 20486 is weaker at 20×. Both straight continuations fail. The final east arm clears both etched flanks over 98% of the span on row 2951.

**Possible buffers.** Each group of two inverters fits a reflected example beneath the western array. In rise, fall and WT order the native scores are 0.830, 0.898 and 0.930. The 20× scores are 0.667, 0.717 and 0.707. The etched scores are 0.630, 0.748 and 0.831. All six vertical sections on the three center bars have four-row margins above 60 levels in both metal views. The rise pair's intermediate node also goes north to (25618,6955). That destination, the three second-stage loads and the driver of WT_other are open. Sharing this layout does not establish a test mode.

The [independent switch check](src/audit.py) distinguishes exchanging the two detector routes in 12 of 32 settings. With MH4 high and the two sample clocks driven together, the [clocked test](test-results.txt) checks both proposed buffer stages over 1,792 transitions. A common hardware clock and the absolute signal polarities remain unconfirmed.

#### MH6 and the second MJ control

**The two controls appear to come from opposite outputs of MH6.** The upper comb matches the complementary output of MLB2R on all three scans. Its contact at (18516,20759) leads east to (18805,20764), then north to y 20719. Measured on the actual step, 28/28 native rows and 10/10 etched rows have more than ten levels of contrast against both flanks. Neither displaced line passes. The etched scan also separates the turn from the adjacent vertical track.

The stripe reaches the west edge of MLNC. On the east side an arm on the same row runs to (19337,20719), south to MLB6 input 2 at (19336,22503), and onward toward MLUB input 1. The first stripe bends at x 18879, reaches y 20726 over the left devices and returns to y 20719 at x 18968. Following the bend gives positive contrast against the mean of the flanks across all 190 native columns. The weakest nine-column mean is +12.1 levels. On 20× metal the weakest four-column mean is only +0.5. At that scale 57/68 samples exceed ten levels versus at most 5/68 on either displaced path. This supports a continuous stripe while leaving device polarity open. The [ledger](ports.csv) uses `east/MH6_qn` for the joined hypothesis, retaining the local labels MLB6_mid and MLU_e.

| MLNC input | Proposed source | Contact or entry |
| --- | --- | --- |
| 1 | MH6R.lo | (18879,20719) from the west |
| 2 | L1 from [MLS4R.lo](#the-first-selector-bit-also-controls-two-nor-gates), shared with MLJL input 2 | (19290,20750) |
| 3 | top from [MLB0R.hi](#the-candidate-terminal-gate), shared with MLJH input 1 and MLBU input 2 | (19313,20779) |
| 4 | MLB3R.lo, ~F | (19266,20810) |

**Gate assignment.** Four successive stripes cross the device banks. The upper portion and inverter match the nearby three-input NOR MLJH and inverter MLJA at 0.934, 0.761 and 0.806 on native metal, 20× metal and etched silicon. Reflections stay below 0.40. The pitch on the right matches above 0.91 in all three views. The [device model](devices.csv) places four series p devices on the left and four parallel n devices on the right. This is a proposed NOR4. The rotated 02G01 NAND4 template is a geometric reference with the opposite electrical assignment. Its whole-cell fit is only 0.592, 0.648 and 0.554. The generic family comparison favors a different family, so the truth table depends on the rail assignment and the inferred local link at (18994,20695).

MLNY appears to invert that node. From its drain at (19066,20651) the arm turns at (19291,20657) and feeds both MJR control contacts. The vertical line passes on both metal scans. A break separates it from the L1 contact below. The two control arms and the drain pass 54/63, 62/63 and 64/67 columns respectively in the two-sided etched check. No displaced row exceeds four hits.

```
MJ_aux = MH_ctl & MH6.Q
MJ_ctl = ~MH6.Q | ~S4 | E | ~F
MLB6_n = MH6.Q & ~MH_src & ~MLB6_west    (if the crossing joins)
```

**What this changes.** With F low, MJ_ctl stays high. If MH6.Q is also high and MH_ctl is asserted high, the direct model gives MH_src equal to the sampled MJ bit while its clock is high. A zero in the five-bit field then lets MLB6 reproduce its inverse. Complementary transfer swaps the two polarities. With MH6.Q low the proposed MLB6 term stays low regardless of feedback order. With the two new branches, MJ_ctl can go low only in phase EF = 01, with S4 and MH6.Q high. Both southern NOR terms are then off. The order of MJ's internal connections can then change MLB6.

The [switch bench](tb.sv) drives MH6 through its own storage and tests 128 settings in both feedback orders with complementary transfer. The orders differ at MLB6 in four pairs. Giving the eastern arm an independent level changes 32 of 256 results. The [separate transistor walk](src/audit.py) also checks MLUB. Releasing the join changes each eastern gate in 64 of 512 static cases. These checks measure the consequences of the proposed connection. They do not prove a buried contact or a link to a test pin.

#### Five gates around R1

EP3 is a candidate NOR3 under the R1 strap. The flipped A2 template scores 0.622, 0.524 and 0.443 on native metal, lower magnification metal and etched silicon respectively. It beats the opposite orientation on each scan. EP2, EP4 and EP5 resemble flipped F2 NAND2 gates. EP1 resembles a flipped F1 NOR2. Their [device projections](devices.csv) account for 22 switches. The NOR3 has the weakest match of the five. The Stage 2b [PHV3I matches](evidence/joybus-matches.csv) place candidate inverters JBEP2, JBEP4 and JBEP5 between the raw NAND outputs and the three EP3 straps. Continuity to the buried inputs remains conditional.

| EP3 input | Nearby strap | Measured vertical section | Candidate logic before the strap |
| --- | --- | --- | --- |
| 1 | EP2 | (16350,10024) to (16351,10186) | NAND(e,f) |
| 2 | EP4 | (16346,10291) to (16345,10214) | NAND(a,c) |
| 3 | EP5 | (16323,10414) to (16322,10245) | NAND(b,d) |

All three vertical sections exceed 98% strong rows in each scan. Between inputs 1 and 2, all eleven interior samples are weak in both views. The short EP4 strap arm is less clear, with median 20× contrast 13.3. EP2 input e has no located turn. Input f is tentative with six weak 20× samples out of 32. The two EP1 inputs appear to share a and b with EP4 and EP5, respectively. A gap of fourteen weak samples on both photographs separates a from c.

The [switch test](tb.sv) drives six independent inputs under all eight possible strap polarities. With three extra inversions EP3 would produce `~((e & f) | (a & c) | (b & d))`. With none it would produce `a & b & c & d & e & f`. The test checks the transistor models and both extreme interpretations along with the six mixed cases. It cannot resolve which version reaches the R1 pad or whether the final strap also inverts.

**Supply order.** Eight [rail segments](evidence/pad-rails.csv) join the outer tracks at x 15199 and 16629 via y 9810 and 9776 and the inner tracks at x 15442 and 16372 via y 16544. Median brightness exceeds 193 on both metal scans for every segment. Assuming rail continuity and the EP supply convention, EQ and ER have the P bank on the right, opposite EP. Package polarity and individual contacts remain unverified. This changes 23 gate assignments across EQ, ER, WH5, EU, EV and EZ and repositions six inverter templates.

**Repeated logic west of R1.** EQ and ER lie near x 15200, separated by about 2,022 pixels. Each has two proposed NOR3 gates (1 and 3) and three NAND2 gates (2, 4 and 5). All ten reflected layouts beat their vertical reversals on all three scans. ER4_p1 and ER5_p1 remain weak on both metal photographs near a stain. Their etched contrast scores are 35.59 and 14.07. The surrounding etched banks match EQ4 and EQ5 at 0.925 and 0.913 versus reversed controls of 0.357 and 0.409. ER5 input 2 remains particularly uncertain with three of four arm samples weak at 20×.

| Proposed shared track | North contact | Last tap in ER | Northern candidate loads |
| --- | --- | --- | --- |
| EP_a | 15681,9849 | 15679,12025 | EP1, EP4, EQ1, EQ4, ER1, ER4 |
| EP_b | 15704,9849 | 15703,12057 | EP1, EP5, EQ1, EQ5, ER1, ER5 |
| EP_f | 15658,9849 | 15656,12181 | EP2, EQ1, EQ2, ER2 |

The nine [vertical segments](evidence/east-routes.csv) exceed 92% strong rows in each metal view. The [horizontal branches](evidence/block-branches.csv) have weaker readings at dense crossings, especially EP_b. The WJ bank below supplies candidate drivers for all three tracks. EQ1 and EQ2 share a local EP_f link from (15125,9974) to (15126,10159). ER2 has a corresponding arm to EP_f, but ER1 input 1 is unlocated. EP2 input 1 also remains open. At ER1 the expected turn near (15125,11996) scores only 0.62 against 0.92 at EQ1. A possible contact at (15201,11990) scores 0.71. The short approach has two weak samples out of three at 20×. Neither an EP_f branch nor a supply tie is assigned.

**SA1 state to EQ2.** The proposed route runs from SA1R.hi through the SA1G input tap (26670,19382) to EQI at (26672,18945). EQI and EQJ form a candidate noninverting buffer. Their shared contact at (26494,18923) matches the reflected reference at 0.933. The complete pair matches the nearby SA1Y/Z pair after vertical reflection at 0.939 on native metal, 0.654 on 20× metal and 0.802 on etched silicon. Unreflected controls score 0.431, 0.572 and 0.527. The two short arms each have one weak 20× sample. All 44 samples between the exterior contacts fail on both metal scans, ruling against a straight metal bypass.

EQJ.out at (26673,18884) runs north to (26674,18276). Follow the [channel measurements](evidence/channel-feeds.csv) labelled tap east and tap west via etched row 6364. Both metal stretches exceed 95% strong samples on both photographs. The exposed east leg, bridge and west leg score 88.6%, 92.2% and 99.7%. Eight [vertical sections](evidence/east-routes.csv) continue north from (15746,16497) to EQ2.in1 at (15751,10128), each over 99% strong. The layer transitions remain conditional. The feedback test drives both inverters with the modelled state and checks `EQ2_raw = ~(SA1_tap & EP_f)` across both state polarities and both feedback orderings. The [decoder test](#shared-enable-for-read-and-clock) drives EP_f from WJ1I.

**Read controls and ER2.** One track north, the read east and read west measurements follow a possible read_feed route from the shared SB1/SD1 fork at (27413,18946) via etched row 6355 to (15908,16498) and (15914,9849). The channel arms exceed 95% on each metal scan, and the exposed bridge scores 92.8%. Several neighboring tracks are equally bright. The ER2.in1 arm ends over this line at (15912,12150). Its [etched edge](evidence/block-branches.csv) at y 4403 has median contrast 49.75 inside and 1 beyond the endpoint. The contact score is only 0.552 compared with 0.960 at EQ2. The ledger keeps ER_e independent of read_feed. There is no established common driver with EP2.

**Upper pad beside the read route.** Four 93 × 91 windows match the four L pad positions at 0.931–0.977 on native metal. The numbers here refer to layout positions only. The [vertical measurements](evidence/east-routes.csv) use the slice name read_feed for this group of pad taps. Only position 2 carries that net name.

| Position | Pad contact | First turn | Candidate destination |
| --- | --- | --- | --- |
| 0 | 25397,4002 | 25397,4350 | Strap above ER1 via 15866,11950 |
| 1 | 25684,3978 | 25684,4513 | Strap above ER3 via 15889,12220 |
| 2 | 25777,4094 | 25776,4412 | Shared read controls via 15914,9849 |
| 3 | 25861,4142 | 25862,4412 | Candidate 01B3e input via 25458,11195 |

From position 2 the candidate wire turns west toward (22607,4408), heads south to (22614,8151), then turns west toward (15914,8143). The exposed line at x 5719 scores 96.9% heading south and 9.4% north of that turn. A straight continuation to position 3 has zero strong samples at 50× and one of six at 20×. The layer crossings and direction of the pad circuitry remain uncertain. The trace does not identify a package pin.

All six long [horizontal runs](evidence/channel-feeds.csv) from positions 0–2 exceed 99% strong samples on both photographs. For the three parallel vertical lanes between y 4686 and 7570, direct 20× measurements exceed 99.5% with at most one weak pixel in a row. Half-pitch offsets reach at most 54.2%. The aligned ER1 measurement has a 315-pixel weak run, inconsistent with the raw scan. Both readings are retained in the spine records. Equally strong adjacent tracks make the ordering of the bends important.

The [lateral approaches](evidence/block-branches.csv) to the ER1 and ER3 straps score 94.7% and 91.9% on the etched scan. Contrast falls to background beyond the turns. On both metal scans the next 19 interior samples below the ER1 turn and 36 below ER3 are weak, separating the latter from WM3_low. The two straps occupy the same relative positions as the EP1 and EP3 straps at the R pad. A drain connection or an inversion at either strap remains unverified, so neither has an electrical driver assignment.

**Six selector returns to column 01.** The same pad position as L3 matches three separate sites. The right edge site is rotated. The [channel table](evidence/channel-feeds.csv) follows each signal through return pad, return channel and return input. Use [vertical spans](evidence/east-routes.csv) with the matching ext number to connect the sections. The names ext1–6 and ret1–6 here refer to the 12/ region in the ledger.

| Signal | Pad contact or branch | Position 3 score | Channel turn | Column 01 contact | Select product |
| --- | --- | --- | --- | --- | --- |
| ext1 | 29627,10373 | 0.966 | 25390,9165 | 24573,10360 | s635 & s681 & s728 |
| ext2 | 30737,4146 | 0.980 | 25429,9188 | 24596,10777 | s612 & s681 & s728 |
| ext3 | 25861,4142 | 0.975 | 25459,9211 | 24619,11194 | s635 & s658 & s728 |
| ext4 | R3 12410,4134 | 0.980 | 13976,16580 | 24642,11611 | s612 & s658 & s728 |
| ext5 | L3 6436,4134 | 0.973 | 13558,16604 | 24666,12030 | s635 & s681 & s705 |
| ext6 | left branch 4032,6982 | unresolved | 13535,16627 | 24689,12449 | s612 & s681 & s705 |

The first three tracks keep their ordering at both ends of the channel and on exposed rows 3317, 3325 and 3334. At least 99.1% of the exposed crossings pass, compared with at most 37.2% four pixels away. The final horizontal arms into column 01 exceed 95% strong samples on both photographs. The return tracks to 01A1 exceed 99%. The gap between each input and the return immediately above it has no strong samples on native metal.

The largest uncertainty is the stain between native y 6760 and 7720. Both metal scans fall below 47% strong samples on the two paths there. The etched scan preserves two parallel stripes at x 10477 and 10490 with 99.4% and 93% strong samples. The assignment depends on lane order across the stain. The weaker 20× metal crossing near (25429,9188) scores 62.8%, with 98.6% on the exposed stripe. The right edge path shifts laterally near y 10285 and the etched descent scores 95.8%. These are candidate connections to pad circuitry. Package pin numbers, pad direction and the relation between pad voltage and internal polarity remain open.

For ext4–6 follow the column leg south to y 16424, then the channel entry, east arm and west arm. The entries are the weakest links. Etched stripes score 81%, 88% and 97% strong samples. The assignment across the central gap relies on preserved lane order. Etched rows 6004, 6012 and 6020 score 97.6%, 96.7% and 99.1% between x 7105 and 7456. Both offsets four pixels away score below 27%. The west turns lead north to (13979,4760), (13562,4759) and (13539,4759). Check the first two against pad R3 and pad L3 in the same channel table. All three lines to 01A2 exceed 99% on both scans. The three short gaps between each return and its corresponding input have zero strong native samples.

The sixth path turns west at (13540,4236), then south at (4300,4229). The left edge branch at (4032,6982) runs both up and down between two contacts. Its layout does not establish a sixth copy of the other five pad sites. M3 lands elsewhere at (14676,4759). Keep its destination and the left branch function open. The physical assignments remain conditional on the column 01 band associations and the unobserved layer transitions.

The [paired switch test](pair12_tb.sv) independently drives the six select lines and six external signals through all 4,096 combinations. Each return is active when its select product is high and its external input is low. A1 combines returns 1–3 and A2 combines 4–6. D1 is high if any selected input is low. This holds for simultaneous selections as well as single selections. The test establishes the proposed circuit behavior without assuming a physical source for ext4–6.

#### PHM selection of the six external paths

Three candidate state blocks appear to choose which of the six external paths feeds D1 and which output tap can respond to C2. Each block sends two signals north. The D output forks before I and J, so its value is also the proposed data copy at PV3, PV4 or PV5. X comes from the upper control loop. The [ledger](ports.csv) keeps the six column 01 names and the original PHM names in the raw field.

| Driver | Column 01 wire | West turn | East turn | NAND inputs |
| --- | --- | --- | --- | --- |
| PHM3X | s728 | 23023,16896 | 24833,16897 | B1–4 input 3 |
| PHM3D | s705 | 23001,16921 | 24810,16922 | B5–6 input 3 |
| PHM4X | s681 | 22978,16945 | 24787,16943 | B1, B2, B5, B6 input 2 |
| PHM4D | s658 | 22955,16968 | 24764,16967 | B3–4 input 2 |
| PHM5X | s635 | 22931,17013 | 24740,17012 | B1, B3, B5 input 1 |
| PHM5D | s612 | 22908,17038 | 24718,17038 | B2, B4, B6 input 1 |

**Physical evidence.** The six [horizontal crossings](evidence/block-branches.csv) exceed 95% strong samples on both metal scans. Each [vertical route](evidence/east-routes.csv) has separate measurements on either side of the photo seams. For the two channel legs, exposedTests lists native x, first row, exclusive last row and the counts for the center, 12 pixels left and 12 pixels right. The third window tests continuation past the turn. All 24 on-path windows exceed 89% at the center, with at most one strong row at either offset. The [audit](src/audit.py) also checks the unscaled 20× scan. Western etched support is much weaker at 36–52%, so the connections beneath the crossing remain tentative.

Above the north rail, all 18 spans between contacts exceed 98% on both metal scans. For s612 and s658, edge contrast alone suggests a possible continuation above the first tap. Across the six tracks, fixed center brightness exceeds 150 on at most 6 of 160 rows above each first tap and at least 126 of 160 below. The sampled contacts end there in this model.

**Conditional decoder.** Let D be the signal at the D inverter output. The partial control circuit gives `X = ~PJ_ctl | (~D & ctl_a)` for that lane. With PJ_ctl and all three ctl_a inputs high, the D outputs in PHM3, PHM4, PHM5 order form a binary index, most significant bit first. Values 0–5 select ext1–6 respectively. D1 is the inverse of that input and the corresponding tap follows C2 high. Values 6 and 7 leave all six products low. With PJ_ctl low, all three X signals are high and more than one product can assert. The control sources and actual operating sequence remain unverified.

The [paired switch test](pair12_tb.sv) checks both phases, all eight data values, all eight upper control patterns, both PJ control values and all 64 external words. It compares all six NAND outputs, the outgoing taps and D1 over 16,384 settled points. A separate transistor traversal checks both supply rails for all 64 free sense and upper-control combinations and the eight complementary codes. These tests establish the consequences of the proposed joins. They do not prove package pin assignments or an operating protocol.

**Possible fixed upper control.** The p-side rail has a dark feature level with each PHM ctl_a stripe. The same position at PH1–PH3, whose middle inputs have traced external approaches, looks different. The table gives rounded mean brightness for a 7 × 7 window in native metal and 3 × 3 windows in the other images. Each triplet samples above, on and below the stripe at offsets of 14 native pixels or five low-magnification pixels. The native x coordinate is 79 pixels left of the [upper p control probe](evidence/block-controls.csv).

| Block | Native metal | 20× metal | Etched |
| --- | --- | --- | --- |
| PHM3 | (23263,22442) 160/97/144 | (8385,8104) 165/111/166 | (8382,8123) 112/192/116 |
| PHM4 | (23266,23464) 130/107/137 | (8386,8472) 135/155/158 | (8381,8490) 121/191/114 |
| PHM5 | (23267,24484) 153/101/139 | (8386,8841) 144/107/138 | (8381,8859) 130/195/129 |
| PH1 | (24116,19990) 181/180/173 | (8690,7215) 151/161/156 | (8697,7230) 111/124/129 |
| PH2 | (23275,18523) 179/196/172 | (8383,6682) 167/176/161 | (8382,6702) 164/132/120 |
| PH3 | (26031,21257) 188/196/181 | (9381,7669) 168/161/182 | (9379,7690) 136/135/137 |

All three PHM native centers are darker than both flanks, with the opposite contrast in the etch. PHM4 lacks the expected dip at the registered 20× metal position. A connection to the positive supply could hold ctl_a high, but a gap or an unrelated rail feature could give similar contrast. No fixed supply connection is assigned. The connected test varies each ctl_a independently.

**Column 01 outgoing paths.** Each 01B group also gates the same selection product with the second register state, then buffers it through two inverters. Look up tap1–6 in [the channel table](evidence/channel-feeds.csv) and the matching slice in [the vertical measurements](evidence/east-routes.csv). Output assignments still rely on band associations.

| Net | Column turn | Etched crossing row | Candidate destination |
| --- | --- | --- | --- |
| tap1 | 24873,10266 | 3342 | Right edge 29643,14253 |
| tap2 | 24897,10684 | 3351 | Right edge 29644,6492 |
| tap3 | 24920,11101 | 3359 | Top edge 28418,4128 |
| tap4 | 24942,11519 | 3367 | Top edge 23553,4122 via step at x 27162 |
| tap5 | 24966,11938 | 6062 | SN2B input 16695,14266 |
| tap6 | 24989,12356 | 6070 | West bank turn 12186,6103 |

The first four head north. Their channel arms have at least 99.7% strong samples in both metal scans. Across the stain the last three depend on etched stripes with 97.8%, 96.2% and 100% strong samples. The four edge contacts repeat a layout. Using tap2 as the reference, a 201 × 1330 window scores 0.777, 0.893 and 0.837 at taps 1, 3 and 4 after rotating the top sites. Reversing the long axis gives 0.638, 0.706 and 0.694. The [larger pad windows and common decoder](#four-candidate-controller-channels) support a one-to-one pairing with ext1–4. The southward continuations below these first four turns are still open.

The last two have a gap immediately north and head south. At the central crossing, etched rows 6062 and 6070 have 98.2% and 92.8% strong samples. At offsets of four pixels the best rival has 27.9%. The tap5 turn at (16745,16744) leads north to the existing SN2_data endpoint at (16745,16499). The exposed stripe scores 98.7% and the south continuation has no strong samples on either metal scan. This proposed join is recorded as `12/tap5`. With SN2_select low, the SN2B and SN2M inversions cancel, so SN2_out follows tap5. With SN2_select high, SN2_out is the inverse of SN2_in1. The [paired test](pair12_tb.sv) exercises all eight combinations under that wiring hypothesis.

Tap6 runs north from (14252,16764). A short gap separates the turn at (14258,6104) from (14258,6081). Both metal scans also show a gap at the opposite end between (12301,6105) and (12300,6128). The arm continues west to (12186,6103). The proposed receiver is WTI, an inverter with projected device centers at (12185,6350) and (12186,6240).

**Western tap6 bank.** [WTI and WTJ](evidence/east-cells.csv) are side-by-side copies of the I2 layout, with the cell axes exchanged after reflecting both axes. WTA and WTB match F2 NAND2 gates and WTC matches the F1 NOR2. For these five rows the flip field uses bit 2 for transposition after the reflections. The end field is the physical bottom and the width is the reference band height. The coordinates of the projected transistors refer to the full photograph. All five windows scored higher than the reversed layout in all three scans. Their best same-family matches beat the best other-family matches by 0.245 to 0.575 in the [comparison table](evidence/competitors.csv).

* The neighboring input at (12264,6129) approaches from (12983,6127). The WTJ drain runs to (12232,6590) and appears to feed WTB input 1 and WTA input 2 across row 6590. Both [arms](evidence/block-branches.csv) have median contrast above 56 at 20×. The WTB second input comes from (14234,6519) via (12394,6521). The proposed WTJ driver is [WYV](#decoder-control-of-the-five-pad-returns). The WTB second input has no assigned driver.
* Only one transverse sample fits between (12123,6567) and the WTI drain turn at (12154,6567). WT_inv and WT_left stay separate. The short vertical gap at x 12154 has three of six strong native samples and none at 20×. A join to the shared row below would put two proposed inverter outputs on one net. The [paired test](pair12_tb.sv) drives WTA input 1 independently in one instance and from WTI in another. In the linked instance WTA produces `tap6 | WT_side`. Neither result establishes the physical join.
* WTC inputs approach from (12108,6613) and (12232,6636). The 46-pixel interval above the latter has no strong samples on either metal scan. Keep the two WTC inputs independent of the NAND outputs. The three local drain windows mark candidate outputs. The following devices are unresolved.

**Two tracks around the upper array.** The [horizontal measurements](evidence/channel-feeds.csv) use the prefix `rim`. The [vertical measurements](evidence/east-routes.csv) use slice `rim`. Both tracks pass around the array. There is no evidence here of a connection to its bit cells. Neither driver has been identified.

WT_side reaches WTJ via (12983,4281) and (12983,4889). Its western arm appears to continue around the array via (14724,4281), (14732,1702), (21460,1704) and (21460,4276) to (31683,4286). The weakest part is the crowded bend near (14724,4281). Between y 4079 and 4281 it has 85% strong samples on 50× metal and 75% on 20×. The eastern and western pad branches could be on separate nets if that bend is wrong.

| Group | Left branch | Right branch | Earlier contact inside the pair |
| --- | --- | --- | --- |
| 1 | 5523,4277 | 7379,4279 | ext5 via L3 |
| 2 | 11499,4282 | 13355,4280 | ext4 via R3 |
| 3 | 22740,4277 | 23863,4280 | tap4 |
| 4 | 24948,4280 | 26804,4280 | ext3 |
| 5 | 27604,4281 | 28728,4283 | tap3 |
| 6 | 29824,4284 | 31683,4286 | ext2 |

The contacts inside each pair locate the pad group. The table does not imply a short to the named signal. The wider pairs span 1856–1859 pixels and the narrower pairs span 1123–1124. The 170 × 290 metal windows above the branches match their same-side reference in group 1 or 3 with correlation above 0.92. The ncc1 and ncc2 fields compare the direct and reflected windows. All twelve branches show at least 76% strong samples in the etched scan and at most 7% on the continuation past the turn. At x 8276 and 10124, two superficially similar tracks continue through the row with over 97% strong samples in all three views. These are excluded. The repeated branches suggest a shared pad control. Enable, reset and electrical direction remain unassigned.

WT_other reaches WTB input 2 via (14235,4760). The second track passes through (14570,1678) and (21483,1680) before splitting at (27519,4250). One branch runs down to (27522,5347) and right toward (28097,5493). The other steps across the pad row to (29242,4307), then runs down to (29249,6732) and west toward (25417,7100). The last westward arm has a 66-pixel weak interval at 20× despite continuous native contrast. Both 50-pixel steps across the pad row have short etched spans. The first destination aligns with PR0’s proposed data input. The second destination is the proposed [MLHETI input](#two-detector-paths-to-the-northeast). All three sites appear to be loads. The driver of WT_other remains unknown.

Each group has three measured lines from straps near gates 2, 4 and 5 to gate 3. All six exceed 96% strong samples on both photographs. Two intervening gaps in each group score zero. Strap polarity remains conditional. For each group the switch test exercises 128 input combinations and eight polarities, including the extra independent ER1 input. Gates 2–5 match EP under shared inputs and the same strap mask.

The R0 line crosses EP1 and reaches (16706,9861) through (16706,9899). R1 crosses EP3 and reaches (16730,9861) through (16730,10140). Neither crossing proves a connection to a raw gate output.

### Four products feeding the pad logic and selectors

Four adjacent pairs near x 16372 repeat the NAND2 and inverter arrangement of 01F2 and 01W3 upside down. The full 224 × 140 patch scores 0.904–0.921 in that orientation and 0.134–0.175 upright. Each individual [gate](evidence/east-cells.csv) also favors the reflected placement on both metal scans and the etched scan. The internal bridge windows are reflected projections of (24400,14443). The local join and output polarity remain hypotheses.

| Pair | Proposed output | Output contact | Tap on long track | Ledger net | Local alias | Proposed loads |
| --- | --- | --- | --- | --- | --- | --- |
| WJ1 | a AND b | 16411,15179 | 15652,15181 | EP_f | WH_d, EIO3_ctl, EIO4_ctl | 8 |
| WJ2 | a AND d | 16411,15316 | 15675,14952 | EP_a | SN2_select | 11 |
| WJ3 | c AND b | 16411,15457 | 15699,15460 | EP_b | WH_b | 10 |
| WJ4 | c AND d | 16411,15596 | open | WJ4_out | — | unknown |

The letters denote WJ_a through WJ_d. Each of the four [input tracks](evidence/east-routes.csv) feeds two product gates. At x 16279 the WJ2 output and its second input are separated by a gap from y 15321 to 15413. At x 16256 the WJ3 output and its first input are separated from y 15460 to 15521. Neither gap exceeds 12% strong samples on either scan. A proposed WJ4 continuation toward SN1_in0 fails with median contrast below 6 in both views.

**Where the fourth output stops.** A short [arm](evidence/block-branches.csv) reaches (16325,15601) from WJ4I. On etched row 5651 the contrast is 77 along the arm and zero farther west. The tip matches the WYB arm at (16325,14784) at 0.900, versus at most 0.306 for five neighboring turns. Neither tip shows a clear ring. Joining WJ4 to the passing WJ_b wire would put the two drivers in conflict in three of four mode settings. Both arms have weak extensions on either side of the cell. The output loads stay open. EQ1 independently recreates the fourth selection from the other three tracks.

The three long lines run from the pad banks to y 16497. The links between ER and WH span 2,051–2,053 pixels. Both metal scans show at least 99.6% strong rows, with gaps of at most three pixels. Shifting the southern endpoint by one pitch in either direction gives gaps over 300 pixels. Adjacent parallel tracks are themselves strong. The [audit](src/audit.py) checks their spacing in the raw 20× image across the seam. Straight continuations south across the channel score below 3% on etched silicon.

The [branches](evidence/block-branches.csv) have weaker metal samples at crossings. Independent etched edge checks use raw (start x, end x, y) windows (5628,5902,5500), (5637,5855,5417) and (5645,5846,5600) for WJ1–3 respectively. Excluding six pixels at each end, 99%, 80% and 97% exceed ten gray levels. Median contrast just west of each tap is within one gray level of zero.

The [combined switch test](tb.sv) drives all 16 input words with 16 surrounding patterns each. It checks the raw NAND outputs, their inversions, the proposed shared inputs of EP, EQ, ER, WH and WXN, and the SN2 data selection. WH3 and EP1 yield the same NOR result under the proposed wiring. Exactly one product is high when c is the inverse of a and d is the inverse of b. The two inverters below support those relationships.

### Candidate two-bit decoder

WKA at (16373,15720) and WKB at (16370,15762) favor inverter templates I3 and I2 on all three scans. Their proposed gate electrodes fall at y 15756–15757 and 15788–15789. The two template windows overlap by five pixels at the boundary. Their transistor sites are distinct.

* WKA takes a at (16301,15753). Its output crossbar at (16402,15733) runs west to the c track at (16255,15722).
* WKB takes b at (16325,15788). Its crossbar at (16403,15812) reaches (16301,15818), then runs north to y 15777 and turns west to x 16279. The last 23 pixels north toward d at (16279,15754) are weak in the resized [metal measurements](evidence/east-routes.csv). In the raw etched image, all six samples at x 5855, y 5708–5713 pass a ten-level contrast test. Four of six pass in raw 20× metal. The return via x 5863, y 5714–5726 passes all 13 in both scans, versus zero on the straight alternative at x 5855, y 5716–5726. The [audit](src/audit.py) also checks the separate input stripes and the gap toward a. The 20× metal profiles lie 18 rows above the etched profiles.

The b branch at (16009,15553) appears to continue north to y 14170, east to x 16254, north to y 12004 and west to x 16142, then north past (16146,9850) to (16143,9116). The upper span is weakest at 91.6% strong rows in 20× metal. The proposed drivers are WIC for a and WIB for b. Their [outer contacts](#two-stages-at-the-bottom-pads) remain unassigned.

**Following b to the eastern edge.** At (16143,9116) a [proposed branch](evidence/block-branches.csv) runs east to (22236,9125), steps south to y 9310 and crosses under the wide stripe at x 24427–24538. It turns north at x 25156, then east at y 9095, one of four nested bends. The route reaches (29474,9099) and follows the right edge next to WT_side. At y 16614 it steps east from x 29468 to x 29560 and passes under a rail. The [measured extension](evidence/east-routes.csv) continues south from (29567,16770) in the third lane from the left. At y 24582 it steps west by two pitches. The trace then follows y 25723 west to (26725,25723) and crosses another rail to (26725,25970). This lands on a narrow horizontal strip in the bottom pad row. It appears to be the drain tap of WIB. Any connection to a bond remains open.

Across the six southern spans both metal scans support over 99% of samples. The shorter leg between the two bends at y 24582 and 25723 scores 100% but has weak overall registration of 0.513. For all seven spans the native trace has zero missing samples after smoothing. Moving only the southern endpoint by ±23 pixels creates gaps of 109–583 pixels. At the final rail crossing 96.2% of the etched samples pass at x 9628, y 9304–9393. The lower contact scores only 0.664 against the ring template. The dashed trace meets the proposed gate at this contact.

The nine horizontal sections exceed 97% strong samples on both photographs. The first two vertical crossings score 88.7% and 91.4% or better on metal. The etched tests at x 8002 and 10653 pass every interior sample. The latter crossing has weak registration at 0.667. Horizontal tests on the etched image at y 3371 and 3291 pass 95.2% and 97.2%.

**Why the apparent line to PN5 is excluded.** Between x 22236 and 22868 on y 9125, the borders of two adjacent tracks produce 98.6% strong contrast even in the flat space between them. The 20× metal image gives a median intensity of 116 on row 3283 across x 8016–8199. An adjacent gap reads 117, while the two neighboring wires and the proposed detour measure 171–175. The [audit](src/audit.py) checks this difference directly. The proposed b line and the PN5 return remain separate.

**Following a to the right edge.** At WJ2N.in1 (16301,15383) the wire goes west to x 16055. A short southern continuation fades at y 15797. The proposed source path goes north to (16054,14209), east to x 16278, and north to (16282,11973). The latter section has a 42-pixel weak interval at 50×. The longest weak interval on the corresponding 20× section is four pixels. The wire steps west to x 16165 and reaches (16167,9069). A further northern branch is possible.

The [27 sections](evidence/east-routes.csv) including the [horizontal arms](evidence/block-branches.csv) lead to the right edge. The wire steps south at x 22082, crosses the channel on y 9287 and turns north at x 25125. A straight line toward PN6 would cross a blank region. In the 20× photo the apparent continuation at y 3267 measures 117 gray levels versus 180 and 182 for the neighboring wire and proposed detour.

**Where a and b separate.** At (29514,16559) a appears to cross under the turn of b. Both routes continue under the rail. The registration score for a is only 0.630 and the metal support drops to 85% at 20×. The etched scan supports 97% at x 10637. South of the rail, a runs 46–47 pixels west of b. The [audit](src/audit.py) checks six spans on the original photograph. The proposed paths for a show no gaps after smoothing. Shifting each span's far endpoint by one pitch in either direction or two pitches toward b produces gaps of 50–733 pixels. At (29517,24479) a turns east to the [proposed WIC output](#two-stages-at-the-bottom-pads) at (29835,24479). The etched row y 8852 supports 99% of this last arm.

With these two candidate connections, the ten-gate [switch model](switches.sv) drives WJ4, WJ3, WJ2 and WJ1 respectively for (a,b) equal to 00, 01, 10 and 11. The [test](tb.sv) checks all four codes under 16 combinations of other inputs. EP1 behaves as XNOR.

**Fourth selection.** A 224 × 132 EP3 window reflected horizontally matches EQ1, ER1, EQ3 and ER3 at 0.909–0.952 on native metal, 0.805–0.856 on 20× metal and 0.736–0.843 on etched silicon. The unreflected controls are below 0.45. Together with the rail evidence this supports NOR3 over the earlier NAND3 interpretation, which gave two constant outputs. Across 64 integrated test patterns EQ1 computes `~(EP_a | EP_b | EP_f)`, equivalent to WJ4's fourth selection. This does not establish a wire from WJ4. ER1 computes `(a == b) & ~ER_g` with its first input ER_g left independent.

### Decoder control of the five pad returns

**If the decoder inputs differ, the proposed circuit forces all five X returns high.** This suppresses the five corresponding terms feeding D1 in column 01. The sixth return has its own path. The two Y paths for read and clock are also disabled in these two selections. The result depends on the [pad gate polarity](#two-gates-ahead-of-each-return-pair) and on continuity of the shared line at (14724,4281).

Five of the [ten WY gates](evidence/east-cells.csv) lie immediately above WJ1. The other five appear to drive inputs of ETX, EUX, EVX and EZX. Let `a` and `b` be WJ_a and WJ_b. The proposed circuit has two separate outputs.

```
WY_any  = a | b
WT_side = EP_a | EP_b | WY_third
        = (a ^ b) | WY_third
```

| a,b | WY_any at ETX.in4 | X returns 1–5 | Read and clock Y paths |
| --- | --- | --- | --- |
| 00 | Low | Follow sense if WY_third is low, otherwise high | Low |
| 01 or 10 | High | High | Low |
| 11 | High | Follow sense if WY_third is low, otherwise high | Follow sense |

**Layout and contacts.** WYN takes the a and b contacts at (16300,15105) and (16324,15135). It appears to feed WYI via (16519,15055). The 224 × 157 window matches PYHN and PYHV at 0.843, 0.738 and 0.746 in 50× metal, 20× metal and etched silicon respectively. The strongest reflected alternative scores 0.232. The separate WYH and WYV window matches PH2N and PH2I at 0.910, 0.874 and 0.761. The strongest reflected alternative scores 0.236. The [measured branches](evidence/block-branches.csv) retain both scores for each pair. WYH alone has a weaker 0.480 etched match. Its candidate output contact at (16517,14898) matches the PH2 bridge at 0.928 in native metal.

**The open input matters.** The EP_a and EP_b tracks turn into WYH at (16279,14954) and (16255,14982). The third contact at (16301,14923) reaches y 14761 and y 15044. Only 47% and 38% of the two metal profiles support a straight link from y 15044 into WYI. Both metal scans also show a gap south toward WJ_a. The [ledger](ports.csv) leaves WY_third independent. Assigning it a constant low changes the predicted D1 result in 1,582 of the 32,768 combinations tested by the [device audit](src/audit.py). Those combinations include all six independent select lines, so the count does not estimate the frequency of a hardware event.

**From WYV to the pads.** The proposed drain at (16412,14855) reaches (16325,14861), then a short vertical section leads to WYB.in1 at (16325,14815). The arm to (15931,14812) passes 133 of 134 etched samples on row 5367. There is a gap to the adjacent contact at y 14866. The [route](evidence/east-routes.csv) goes north past (15937,9849) to (15935,8096), west to (12982,8094) and north to the existing WT_side contact at (12983,6543). Across five vertical sections the longest weak interval is three native pixels. Shifting just the far end of each section by one track gives gaps of 162–716 pixels. The rail crossing passes 92.8% of the etched samples. WYB may supply the complement of WT_side, but its output load remains open.

**From WYI to ETX.** The other drain at (16412,15010) runs west to (16093,15012) and south to (16093,16885). The eastern arm crosses to (17215,16885), goes north and turns west at (17221,11242), the previously surveyed ETX.in4 contact. Rail crossings at etched x 5787 and 6193 score 98.5% and 100%. The last arm to (16610,11242) has 81% support at 20× and 197 of 210 etched samples on row 4073. A western continuation has been measured as far as x 14995. The internal ETX connection is unresolved and excluded from the modeled load count.

**Two inverter paths.** WY5 and WY7 appear to drive the next two data arms of ETX. Both favor the flipped 01W8 layout. Their 50×, 20× and etched fits are 0.856, 0.538, 0.804 and 0.833, 0.568, 0.833 respectively. No opposite orientation scores above 0.35. The adjacent routes run north in parallel. Across six vertical sections the longest gap is nine native pixels. Moving the far endpoint one pitch either way increases the gap to 130–719 pixels. The two short eastward output arms have only 72% and 74% support in the 20× metal. The corresponding etched rows pass 219 of 222 and 222 of 222 samples.

| Proposed gate | Input followed west to | Output contact | East turn | ETX approach |
| --- | --- | --- | --- | --- |
| WY5 | (14114,16974) via (16666,16978) | (16589,16307) | (17240,16313) | in5 via (17244,11273) |
| WY7 | (14091,17392) via (16689,17396) | (16589,16075) | (17263,16082) | in7 via (17268,11335) |

Both input wires cross the rail with over 99% etched support. Only 3% of samples pass on either straight continuation beyond the turn. The two westbound arms pass over 95% of samples in both metal scans. Both wires reach [matching processor windows](#four-selector-inputs-and-the-sm5-rom-edge). Their drivers remain unknown.

**The fourth approach stays separate from R1.** From ETX.in2 the wire runs east to (16727,11180) and north to (16730,10165). It steps east to x 16753 and reaches a contact at y 9861. The R1 strap ends just above the bend at (16730,10140). The apparent straight connection to R1 has 0% and 25% support. Both scans show a dark gap there and a bright bridge east. The measured ETX_d2 path stops at the contact by the rail. Its origin and the role of the transverse wire through ETX are still open. All four data arms remain outside the modeled input count.

**Tests.** The [switch tests](test-results.txt) drive the two decoder bits, independent third input and all five sense contacts through the paired gates for 256 combinations. They check the companion inverter, WTJ, both return paths and read copies. A separate 256-pattern test checks WY_any and the polarity of both inverter paths in the [conditional ETX selector](#possible-four-way-selection-on-ep_d). When ET_a is low and ET_b high, ET2 alone selects this arm regardless of SN1_in0. The selector result depends on the assumed internal gate arrangement.

### Four selector inputs and the SM5 ROM edge

**The same input position on ETX, EUX, EVX and EZX appears to receive four neighboring wires through inverters.** In the [branch measurements](evidence/block-branches.csv), the four in7 approaches run to the proposed outputs of WY7, WYU7, WYV7 and WYZ7. Their inputs reach adjacent long tracks that turn west above the ROM arrays. This provides a physical link between the selector bank and the processor region. The selector function, the drivers of these wires and the ROM address significance of each track remain unresolved.

| Approach | Inverter output | Inverter input | Southern contact | Westward bend | Contact beside SM5 ROM |
| --- | --- | --- | --- | --- | --- |
| EZX.in7 | WYZ7 (16412,15844) | (16712,15881) | (14019,18385) | (14021,20529) | (8590,24502) |
| EUX.in7 | WYU7 (16412,15921) | (16324,15957) | (14044,17345) | (14044,20552) | (8613,24502) |
| EVX.in7 | WYV7 (16412,15998) | (16302,16034) | (14068,17368) | (14067,20575) | (8636,24502) |
| ETX.in7 | WY7 (16589,16075) | (16690,16112) | (14091,17392) | (14091,20599) | (8659,24502) |

**Two more inverters.** WYU7 and WYV7 match the flipped W8 layout in all three scans. Their etched scores are 0.804 and 0.833 against 0.366 and 0.332 in the other orientation. The [vertical runs](evidence/east-routes.csv) from EUX and EVX end at (15839,15924) and (15559,16001). Each scores above 99% in both metal scans across all measured sections. Neither scan supports a straight connection from the latter point to (15559,16047). At the other end the short arm into EVX is weak at 20× with 36% support. It passes 95% at 50× and all 31 etched samples on row 4861. The EUX arm passes 97%, 73% and 115 of 132 etched samples. These connections remain proposals.

**The fourth path.** EZX.in7 traces south from (15050,15466), east at y 16393 and north to (15559,16047). A 46-pixel separation from the EVX wire at y 16001 has zero strong samples in either metal view. The arm from there east to (16255,16055) has 66% support in the second metal scan and 238 of 238 etched samples. The route turns north again before reaching WYZ7 on the west. Its layout matches W8 at 0.890, 0.538 and 0.865. The full width of the drain bar is poorly resolved at 37% and 0% contrast. Only the west contact is used. This is the least certain of the four inverter outputs.

**Processor branches.** From (14091,17392) the ETX path also goes north to (14091,17114) then west via (12611,17113) and (12611,16516) toward (12244,16515). The separate ETX.in5 path reaches (12244,14802) through (14112,14809). Both contact pairs occur at the same relative position in 224 × 445 windows. The comparison window starts at (12138,17054). The two native matches score 0.972 and 0.962, the etched matches 0.896 and 0.837. The reflected alternatives score below 0.17 in all scans. The internal contacts could still be separate from the transverse wires. Lavender outlines identify the windows on the map. Neither counts as a decoded gate.

The other three in7 paths appear to reach the next three copies south of (12244,16515). This gives a candidate four-bit group at the processor boundary in T, V, U, Z order from north to south. The inputs have no assigned drivers.

| Signal | Processor contact | Evidence for the junction |
| --- | --- | --- |
| WYV7_in | (12244,16964) | The contact at (12244,16964) steps down to y 16973. On the straight section, 183 of 187 samples pass the contrast test against 3 and 83 one pitch away. The turn at x 12477 leads to (14068,17322). Both metal traces pass to (14068,17368), but the short etched section passes only 14%. |
| WYU7_in | (12245,17415) | At (14044,17422) a horizontal arm ends against the vertical run. The etched approach to y 17345 is continuous, but there is no distinct contact dot at the lower end. |
| WYZ7_in | (12244,17861) | The arm reaches (14022,17870), then the southern contact at (14019,18385). A separate contact at (14022,17777) has a gap of 76 samples on both scans. The 0.709 etched layout score is weaker here. |

**Track order.** Across more than 5,200 pixels on each westward run, the longest contrast gap is four native pixels. Shifting the eastern endpoint by one pitch in either direction makes a gap of at least 253 pixels. The four vertical runs from y 20894 to 24502 have gaps of at most three pixels. Shifting the lower ends gives gaps of at least 749 pixels. All four cross the narrow rail from y 20802 to 20894 with continuous etched support.

**Below the contacts.** The final turns are less certain. The metal mosaic shifts near x 8690 and the image has a dark spot over the lower bank. The six etched tracks at x 3118, 3126, 3135, 3143, 3154 and 3168 turn west in that order. Their centers have continuous contrast through the measured intervals and none on the short probes beyond each turn. The four proposed tracks correspond by order to the first four bends toward native y 24665, 24726, 24803 and 24891. Straight continuity across the offset is especially weak at (8659,24502). The map shows these paths dashed. The six turns alone cannot establish polarity, address order or which gates generate the signals.

The [switch test](test-results.txt) drives the four inverters and their adjacent control gates independently through 1,024 combinations. Under the assumed adjacent enable arrangement, each in7 term contributes when its input, its local A and the common B are low. This tests the assigned polarities and control order. It cannot verify the obscured wire joins or the internal selector arrangement.

### Fifth inputs to the four selectors

**Three of the four wires pass through proposed inverters.** The fourth, EUX.in5, reaches a different contact in the processor region. The [measured horizontal runs](evidence/block-branches.csv) and [vertical runs](evidence/east-routes.csv) use the same local names. The selectors are still unclassified, so their approaches do not add loads to the port count.

| Approach | West contact in processor region | Route into the selector |
| --- | --- | --- |
| ETX.in5 | (12244,14802) | WY5, already traced via (17240,16313) |
| EVX.in5 | (12244,15250) | WYV5 from (16280,16266) to (16412,16229), then north at x 15583 |
| EUX.in5 | (12337,15459) | EUX_d5 via (14275,15458), (14274,16995) and (15815,17000), upstream polarity open |
| EZX.in5 | (12244,16066) | WYZ5 from (16257,16189) to (16412,16152), then around the adjacent EZX.in7 route |

**Inverter evidence.** WYZ5 and WYV5 match the flipped W8 layout at 0.858 and 0.856 in the native photograph, 0.568 in the second metal scan and 0.825 and 0.808 on etched silicon. The opposite orientation scores at most 0.347. Their drain bars each have continuous native contrast. On the westward returns the second metal view is weaker at 78% and 65%, while the etched edges pass 301/303 and 273/283 samples. EZX.in5 depends on a buried turn at (15536,16157) and another at (15536,16372). Etched x 5586 is continuous between the two, but a parallel stripe continues past the turns. EVX.in5 has a much clearer vertical approach with over 99% support on both metal scans and a 44-sample break below it.

**The crossing near (14091,17015).** WYV5_in steps 46 pixels east above WYZ5_in, then turns south to (14137,17601). The bright step stays above 155 on the native grayscale scan, with a dark gap to the left and a 47-sample break toward (14137,16951). The lower wire reaches the separate contact at (14068,17020) and heads east to (16255,17025). Its proposed branch south to (16255,17419) has continuous etched contrast. These two wires remain separate. The processor windows on WYV5_in and WYZ5_in match the WY7 window with etched scores of 0.865 and 0.867. The contact inside each window still needs a driver assignment.

**EUX.in5.** The wire from (12337,15459) reaches x 14275 with 100% and 97.5% support. Neither metal scan supports going north from there or south past (15815,17000). The etched run under the rail at x 5687 passes 99.4%. The route ends at the fifth selector approach via (15819,11330). Its processor contact lies 93 pixels farther east than the contacts on the other three routes. There is no matching inverter in this traced section.

**Five routes reach the SM5 ROM edge.** WYZ5_in turns west at (14114,20622), passes through (8682,20894) and appears to turn east again at (8682,24510). The last contact has weak shape agreement at 0.700. A sixth parallel wire, SM5_track6, runs from (14137,20645) through (8705,20894) to (8705,24478). Shifting one end of either long horizontal run by one pitch increases the longest gap from at most three pixels to at least 200. The last two offsets toward x 8805 and 8844 have 34/34 and 41/41 strong etched samples. The proposed ROM-side destinations are (8512,24969) and (8512,25046).

**The sixth wire remains separate from WYV5_in.** The vertical run from (14137,17601) ends near y 20077 where the etched bundle turns east. The 568-pixel interval down to y 20645 passes 0% and 3.6% of the two metal tests. The [color and neighboring track measurements](#five-overlapping-tracks-above-the-roms) provide partial evidence for a continuation. The incoming wire assignments remain tentative.

The [switch test](test-results.txt) exercises both in5 and in7 together for 16,384 combinations of eight data values and six controls, including simultaneous selections. EUX.in5 is driven at its contact. The test checks the three proposed inverter polarities and the combined contributions under the adjacent enable hypothesis. It cannot settle the internal selector logic or identify the signal sources.

### Five overlapping tracks above the ROMs

In the native metal photograph, five bright vertical stripes darken at successive heights. The etched scan shows a staircase of lower tracks turning east there. Below the dark region five bright metal rows turn west in the same order. The lower tracks continue to the south. The six other turns at the SM5 decoder are a separate feature much farther west.

| Northern segment | Last bright approach | Possible west turn | Southern segment and last traced point |
| --- | --- | --- | --- |
| WYV5_in from the selector and processor branch | 14137,20077 | 14137,20645 | SM5_track6 to the sixth SM5 turn |
| WY_N7 from [MLHRY](#h9-and-mbr-converge-on-the-n7-line) via 14160,16836 | 14160,20108 | 14160,20668 | WY_S7 via 8813,20664 and eight taps to 8813,23433 |
| WY_N8 from the upper memory area via 14187,6814 | 14183,20170 | 14183,20691 | WY_S8 to 8836,20687 |
| WY_N9 from 14995,17324 via 14205,17321 | 14206,20201 | 14206,20714 | WY_S9 to 8836,20710 |
| WY_N10 from 14995,17301 via 14228,17298 | 14229,20262 | 14229,20737 | WY_S10 via 9176,20734 and 9168,21154 to 8965,21154 |

The table describes geometry. Only N7 has a proposed driver among N7–N10. The N and S names keep the ends separate, including the two adjacent contacts at x 8836. Neither S8 nor S9 has a proven path below those contacts. S7 turns south at a bright corner without a convincing via. S10 has a lower crossing at etched x 3288 that passes 95% of the samples. The [vertical measurements](evidence/east-routes.csv) and [horizontal measurements](evidence/block-branches.csv) use slice WYROM for the new approaches and WY for the earlier sixth track.

**Evidence for a possible overlap.** The [color comparison](evidence/rom-overlap.csv) samples the native red channel from 15 pixels inside each end. It compares x − 1 through x + 4 with the outer four pixels on each side of a 25-pixel window. A difference above 5 counts as support. The candidate at x 14137 passes 92.4% of samples, with median contrast +19.9. Its longest failure runs from y 20401 through 20432. Farther south, where the lower stripes continue past the last metal turn, the median at the same x is −66.7. The other four candidate intervals pass 99.3–100%. The 20× metal photo also shows higher local contrast through each overlap than beyond the turns. Layer separation or surface damage could affect this test. The [coverage map](../views/PIF-coverage.png) leaves the failed stretch at x 14137 open. The additional checks below support tracks 7 through 10.

**N7 to S7.** At native x 14161 the red center stays brighter than the mean flanks from y 20090 through 20663. The original vertical test fails on the last two rows as the western flank reaches the outgoing wire. Measuring across that bend leaves a minimum margin of +4. The independent 20× grayscale test at x 5093 stays positive for all 209 rows through y 7463, with a minimum margin of +2.5. Moving either vertical profile one edge width to either side gives fewer than 1% positive samples. The last 33 pixels toward the bend on each image retain positive three-pixel averages, though the weakest 20× average is only +0.83. These checks support a continuous upper wire. The [overlap table](evidence/rom-overlap.csv) records the inferred electrical join and preserves the two names and the original negative measurements.

**N8 through N10.** Fixed cuts at native x 14185, 14209 and 14231 and 20× x 5101, 5110 and 5118 resolve the three upper stripes. All three-sample averages stay positive down to the last two pixels before each turn. The 33-pixel west arms also pass, with the smallest margin on N9 at 20× (+0.667). Displaced vertical probes pass at most 1.56% of samples. The raw point minima in the table include the elbow, where the west flank enters the wire. N8 and N9 end at distinct adjacent contacts (8836,20687) and (8836,20710). A straight descent from the latter to (8835,20930) fails over 146 native pixels. Leave it open. S10 reaches (9175,20930), then (9168,21154) and turns west toward x 8965 on the first arm of the second repeated row. The etched border passes 83.6% of samples. Its transistor connection and signal direction remain unresolved. In a separate switch-level simulation, driving west bits 0 and 1 from S9 and S10 respectively passed 2,048 byte captures and holds. Swapping the two inputs changed 640 results. This distinguishes the models but does not prove which signals the physical ROM supplies.

**Two more vertical lines.** The [bank L and R segments](evidence/east-routes.csv) each touch eight aligned rows. L continues from (8835,20930) to (8835,23201), R from (9145,20929) to (9144,23169). The ends below the eighth row differ. At the supply crossing between (9144,21277) and (9144,21348), the etched stripe at x 3276 passes all 14 interior samples with median contrast +51. Both displaced cuts have negative medians. The two nets remain distinct. A proposed NAND and inverter below the eighth row would drive them with opposite polarities.

**Bank control from the MH6 data path.** The [two input paths](evidence/boot-control.csv) run from the D6 junction at (18193,18904) and the AS line at (15203,18304) to (8520,23278) and (8544,23324). The branch leaves D6 above its weak neck to MH6R. The etched scan shows a vertical strip near x 6546 between rows 6583 and 6843. Both long routes have positive contrast on both metal scans up to the final arms. At the arms, etched rows 8430 and 8447 pass 98% and 100% of the samples from x 3065 through 3166. The second arm loses contrast in the native image. The rail crossings and final gate assignments remain inferred.

MLRCN at (8864,23261) matches a reflected A3 NAND at 0.816/0.685/0.707. MLRCY at (8866,23153) matches a reflected W3 inverter at 0.779/0.551/0.753 with one weak n site. The three contact centers per bank in the table are candidate sites, not a traced path between them. The 100× view leaves the connection between the NAND drain and inverter input ambiguous. The model assumes L carries the NAND output and R its inverse. Neither assignment establishes which devices conduct in the eight rows.

The independent switch walk and Icarus test use all 32 settings of the two MLD6 inputs, AS and two MX product inputs. R is high when both MLD6 inputs and AS are high. MX is enabled in all four such settings and in 16 of the 28 remaining settings. The two high levels therefore overlap. The source of AS, row polarity and any shared data direction remain open.

**Eight contacts alongside the boot ROM.** S7 turns south near (8813,20664). Its [vertical trace](evidence/east-routes.csv) reaches eight rings at y 21116, 21402, 21689, 21970, 22257, 22542, 22829 and 23115, then a different structure at (8813,23433). Each ring has a [side arm](evidence/block-branches.csv) traced east to x 8965. Contact scores exceed 0.90. The weakest repeated windows score 0.846, 0.775 and 0.599 on the three photographs, each beating its reflection by more than 0.15. Both 20× images show the same border at all eight positions. The [audit](src/audit.py) checks these against shifted rows. This makes a shared control for eight repeated cells plausible. It does not identify those cells as data drivers or establish a read or write function.

#### RAM lines beside the MX arms

The [companion table](evidence/boot-companions.csv) follows seven tracks from the RAM bundle into the repeated bank. Native coordinates below identify each turn. The two sides of each row are separate electrical nodes. The proposed function is a bank that selects or conditions ROM and RAM signals for MX. The route evidence alone cannot establish that function, read direction or polarity.

| Plane | MX approach | Companion | Northern point | Bank contact |
| --- | --- | --- | --- | --- |
| 0 | WY_S9 | WY_S8 from WY_N8 | 8836,20687 | inferred bend near 8741,20899 |
| 1 | WY_S10 | RAM_w2 | 13655,9125 | 8219,21186 |
| 2 | MXA4 | RAM_w4 | 13701,9164 | 8266,21473 |
| 3 | MXA6 | RAM_w6 | 13747,9420 | 8310,21756 |
| 4 | MXG1 | RAM_e7 | 15696,9440 | 8357,22043 |
| 5 | MXG2 | RAM_e5 | 15696,9394 | 8403,22329 |
| 6 | MXG3 | RAM_e3 | 15696,9347 | 8451,22612 |
| 7 | MXG4 | RAM_e1 | 15696,9301 | 8497,22898 |

**Pairing.** Each of the last seven arms is 31 or 32 native pixels south of one MX approach. Testing every pairing against a 30–33 pixel interval gives one match per row. The six west-facing pairs also have adjacent turns 23–24 pixels apart horizontally. S10 approaches from the opposite side. These are geometric pairings, excluded from the gate and driver counts. The short bend on RAM_e1 is inferred from the comparison below.

**Continuity.** The long north runs and westward spans were measured on both metal scans. Two contacts straddle the rail near x 8750. Their buried join remains inferred. At the second crossing near y 20802–20894 the seven etched stripes pass 31–33 of 33 samples. A blemish near (13651,14609) interrupts the native center contrast on RAM_w2. The 20× view supports the route across it. The arm measurements stop near x 8965.

**First row.** The straight descent below S9 still fails. On both metal scans two stripes run west of the contacts, at native x 8741 and 8766. The corresponding etched cuts at x 3128 and 3140 pass 33 and 47 of 47 samples. The projected returns at y 20899 and 20868 have the same separation as the other pairs. The map shows these as candidate bends because the shoulders near the rail and local gate joins remain ambiguous.

#### Eight paths at the west edge of the boot array

The [plane table](evidence/boot-plane-paths.csv) follows eight stepped lines from the repeated bank toward the array. Each ends on a separate vertical strip with 14 dark sites. The strip positions match the eight groups of 16 ROM rows. The sites are contact candidates, not individual word lines. Coordinates are native except for the metal20 paths. The table stores the weakest sliding contrast per long vertical leg in each metal photograph. The independent audit checks the two flanks separately and compares all 112 dark centers with samples 11 pixels above and below.

| Physical plane | First traced point | Turn onto strip | Candidate MX input |
| --- | --- | --- | --- |
| 0 | 9192,21052 | 9255,21472 | A1 via WY_N9 |
| 1 | 9175,21347 | 9255,21921 | A3 via WY_N10 |
| 2 | 9176,21625 | 9255,22373 | A4 |
| 3 | 9174,21915 | 9255,22844 | A6 |
| 4 | 9174,22194 | 9255,23299 | G1 |
| 5 | 9175,22480 | 9255,23755 | G2 |
| 6 | 9175,22913 | 9258,24222 | G3 |
| 7 | 9174,23376 | 9258,24680 | G4 |

The first path crosses a supply stripe between y 21277 and 21347. At etched x 3295, 16 of 17 samples from y 7710 through 7726 exceed eight levels of contrast, against three or fewer at either displaced control. At the final turns onto the eight strips, the center of each line exceeds the mean flanks by over 70 levels on both metal scans. The plane 2 contact has the lowest template score (0.634). At y 22890 and 23353 the short jogs sit directly above the next start rings. These joins remain tentative. Plane 6 and 7 starts are displaced south of the corresponding cell rows. No electrical join across the repeated cells is in the ledger. The two sides could be related through active logic. The photos alone do not establish which side drives the other.

The [MX trial](tb.sv) uses the bit-plane order from the saved file and assumes an inversion before the western MX inputs. The modeled HB-enabled path then inverts again. The test captures each byte, disables the bus and changes its inputs, then samples the last ML shift stage over eight clocks. A swap of any two lanes changes at least 433 bytes in the file, with bits 4 and 6 the closest pair. The file is test stimulus and cannot establish the polarity of a physical sense circuit.

**A route to the upper memory area.** N8 reaches (14187,6814) after eight vertical sections. All eight have over 98% support on both metal scans. From there it heads east to (15705,6814). The short metal connection to (15782,6814) ends before the next contact at x 15832. The etched stripe at x 5670 leads to a contact near (15782,6250) beside the repeated memory circuitry. It passes 94.8% of the fixed-window tests inside the segment and under 30% above and below. Moving one endpoint a single pitch sideways produces a gap of at least 95 pixels on each long vertical section and westward row, compared with at most seven along the selected paths. The endpoint alone cannot distinguish a data, address or control signal.

### Memory array and shared column selection

The [upper array on the die](../views/PIF-coverage.png) has 32 rows and eight groups of four physical columns. The [site table](evidence/ram-sites.csv) records the centers of the repeated patterns on both metal photographs and on the etched die. I inspected the alternating row shapes and the damaged patches, then used template matching to locate the repeats. Of 1,024 positions, 1,019 score above 0.70 on both metal scans. The other five are tentative. In particular, the bright blemish at 7114,768 in the 20× photo obscures a site that is clear at 19792,2162 in the 50× photo. These counts describe the layout. They give a possible 128 bytes at one bit per site. The photographs do not give volatile contents or establish the address map.

**Four shared lines.** At the bottom of the array, each line touches a pair of features in each group. The [64 contact positions](evidence/ram-columns.csv) select the same line in the independent 20× comparison against all three alternatives. The ends immediately above them have four distinct shapes. Comparing each end with all four shapes and their reflections gives the same order, with a minimum correlation margin of 0.14 over the next choice. Coordinates below are native 50× pixels. Column indices run left to right within a group.

| Line | Central contact | Column in groups 0–3 | Column in groups 4–7 |
| --- | --- | --- | --- |
| RAM_sel0 | 18281,5698 | 3 | 0 |
| RAM_sel1 | 18303,5721 | 2 | 1 |
| RAM_sel2 | 18327,5744 | 1 | 2 |
| RAM_sel3 | 18350,5768 | 0 | 3 |

If one line enables its pairs at a time, the 32 rows and four choices would each expose eight sites, one per group. The audit checks that those 128 selections visit every physical position exactly once. Switch type, polarity, bit order and the actual enable conditions remain open.

**Two local wires per group.** The [16 measured paths](evidence/ram-mux.csv) each collect four taps. A and B label the upper and lower tracks without assigning polarity. In group 4, A runs east on y 5790 to x 19353 and turns back toward (18951,5849). B runs west on y 5814 and steps toward (18830,5844). A dark interval separates the two ends in every group on both metal scans. The full-die map shows these metal paths and leaves out the inferred switches.

The tap and feed lists follow select order 0 through 3. Positions are estimates registered from group 4, mirrored for groups 0 through 3. On 50× metal each of the 64 tap centers is at least 37 gray levels darker than the same x on the neighboring track. On 20× the rows are independently centered within two pixels of the projection. Every path section has positive median contrast over its two flanks in both metal scans. The etched scan supports the repeated orientation. The A feed for select 3 bends outward, so its select contact falls outside the interval between feed and tap in all eight copies. Assigning the nearest wire alone would be unreliable there.

**Crossing the four tracks below the collectors.** A and B have separate vertical stripes in the etch. The metal profiles support all 16 descents. The centers on 20× and on the etch are allowed to shift by one and two pixels respectively. The endpoints are inferred. Group 4 has A at x 19098 from y 5849 to 5965 and B at x 18830 from y 5838 to 5989. The table records the two visible branches below each crossing. The short B return has a row of closely spaced contacts, particularly dark in group 5. Its continuity is less secure.

**Shared supply.** Two contact positions on each branch at the level of y 5989 align with a pair on the [lower rail](evidence/ram-rim.csv) 70 pixels above it. Each pair is spaced 32 pixels apart. The rail joins the upper strap at both ends of the bank. Its west feed leads to the broad strip at x 15610, then south to (15610,9776) within [outer leg 4](evidence/pad-rails.csv). Bright samples along that strip account for 90% on 50× and 82% on 20×. The longest dim runs are seven and four pixels. Both flanking controls have gaps over 400 pixels. This supports a shared supply with the ME region. Thresholding alone does not give a continuous path across the buried stripes, and the name “outer” here does not establish a bond to pin 14. The polarity and the control of the devices between the paired contacts remain open.

**Switch hypothesis.** The [test bench](tb.sv) drives the 64 array ends and 16 local wires separately under all 16 masks. The model assumes active-high bidirectional switches. A single select connects one pair per group, no selects isolates them, and overlapping selects can connect competing drivers. These checks cover isolation and the mirrored column order. The physical gate polarity and the paths through the circuitry between these wires and the latch or ROM terminals remain unresolved.

**Routes below the array.** The [vertical measurements](evidence/east-routes.csv) and [horizontal measurements](evidence/block-branches.csv) use slice `RAM`. The first west track reuses the `WYROM` trace `WY_N8` from 15782,6250 through 15782,6814. Seven additional tracks alternate between two sets of turns. Track 6 reaches the ring at (17475,6253). Its straight portion is centered near x 17473. The earlier x 17466 measurement followed an edge. Fixed cuts at x 6280 on the 20× metal and x 6283 on the etch support the extended route. Four tracks return east on the rows below. The visible breaks in the following table rule out a straight metal join. A connection on another layer remains possible.

| West track | Last western point | First eastern point | Eastern track |
| --- | --- | --- | --- |
| RAM_w7 | 20113,9285 | 20602,9285 | RAM_e0 |
| RAM_w5 | 20089,9331 | 20602,9332 | RAM_e2 |
| RAM_w3 | 19996,9378 | 20045,9378 | RAM_e4 |
| RAM_w1 | 19857,9424 | 19976,9425 | RAM_e6 |

**Sixteen eastern tracks.** The row of contacts at x=21153 turns into a vertical bundle visible on the etched die around x=7795–7920. The order reverses at the row of turns near y=9288 on the 50× scan. Twelve lower spans reach the contact bank at x=15696–15698. The 22-pixel step on RAM_e1 at x 21685 is a proposed join. The registered 20× test still reports zero of five strong samples. It samples the dark via rim on this shortest bend. At fixed distances from the upper contacts all 15 bends go from dark to bright on both intact scans. On raw 20×, e1 goes from 74 to 180 between y 3346 and 3349. The original measurement alone cannot establish a break.

**RAM groups and the lower-left latches.** [Terminal coordinates and scan comparisons](evidence/ram-terminals.csv) extend tap0 through tap7 to four bends and four contact windows under the eastern half. In each scan, horizontal reflection of the opposing western contact fits better than either the original or a 180° rotation. The e2 route changes layers near (19743,6885). The e3 jog at x 19945 also meets the [NOR return](#nor-returns-to-the-ram-and-boot-rom-wiring). These are visible routes to the terminal area. The switch connections inside the array remain open.

**The eight latch approaches continue around bends.** Each even eastern and odd western arm turns toward the center of the bank near y 6435. For example, RAM_e0 turns at (19044,6435), runs to (18952,6435) and continues north to the inspection boundary at (18952,6273). Its vertical stripe lies between the contacts at x 18929 and 18975 on both y 6296 and 6366. These flank contacts are not assigned to the stripe. The mirrored arm RAM_w7 runs from (17776,6435) through (17868,6435) to (17868,6273). All 16 sections beat both sideways shifts in each of the three images. The rows above the northern limit are too crowded to identify the next connection from the metal scan alone.

The [group table](evidence/ram-groups.csv) pairs each latch approach with its neighboring boot-ROM route. From left to right the latch numbers are 8, 7, 6, 5, 1, 2, 3, 4 and the proposed boot planes are 0, 1, 2, 3, 7, 6, 5, 4. Group 0 depends on the WY_N8 to WY_S8 crossing and group 4 on the short bend. The observation module ml_ram_arms projects the latch bank onto that physical order. The test checks the projection during load, hold and clear. It does not establish RAM direction, logical bit significance or a working memory interface.

**A rejected shortcut.** The 50× relative contrast test scored 97% across 18781,6818 to 21153,6817. The photograph shows three bare intervals between x=20303 and 21024. The saved `tap7` starts at 21037,6819. The audit now checks the brightness inside those gaps. The map distinguishes tracks supported on both scans from tentative joins and omits the unresolved step. No driver, gate or state element was added from this survey.

### Four returns from the memory area

The four tracks below pass the WA logic. Three jog west just beyond the supply rail. The [vertical measurements](evidence/east-routes.csv) and [crossings](evidence/block-branches.csv) use slice `RAMR`. Checking the actual bends changed all four earlier assignments. The earlier straight-line test trimmed the ends, so it could miss an error of one pitch at a corner. The [audit](src/audit.py) now checks west and north against east and south on both metal scans at eleven bends, including the four eastern tracks, the unassigned neighbor and both MC data lines. Each corresponding point one row pitch north fails the turn test.

| Track | Jog at 50× | Turn to the west | Next turn south | Last traced point |
| --- | --- | --- | --- | --- |
| [MLRI3 input](#seven-lines-beside-the-boot-rom) | 19835,9239 via 19834,9854 | 19830,18417 | 15814,18414 | 15469,19652 |
| RAM_w1 | Straight | 19853,18439 | 15861,18436 | 16764,24069 |
| RAM_w3 | 19996 → 19879 at y=10133 | 19876,18462 | 15885,18459 | 16762,23551 |
| MC1_d | Register data contact at 19902,11476 | 19899,18485 | 15907,18482 | 15904,20750 |
| RAM_w5 | 20089 → 19926 at y=10156 | 19922,18508 | 15930,18506 | 16760,23013 |
| RAM_w7 | 20113 → 19950 at y=10186 | 19945,18531 | 16511,18528 | 16759,22464 |

The wire previously assigned to RAM_w1 west of the turn has an uncertain step into (15813,18435). Its proposed driver is ML4R.lo south of MLRI3. The line once assigned to RAM_w5 there is [MC1_d](#two-registers-sharing-the-mbr-clock). A [branch from S5](#s5-selects-the-counter-load) reaches (15907,19110). The line appears to continue through the stain to the section labeled `MC1_south` and turns east at (15908,22659) toward [MLCL](#fifth-feedback-path-and-shared-controls). The four tracks reach [the four southern latch outputs](#eight-latch-outputs-toward-the-ram-area). The [RS lane survey](evidence/sram-feeds.csv) records the latch connections. Write direction is inferred.

### Five gates beside RAM

RIB1–5 at x 15827–16571, y 7052–7053 match transposed, reflected D2 cells. Correlations are 0.753–0.793 on the native metal, 0.676–0.720 on the second metal scan and 0.619–0.675 on the etched scan. Each orientation beats its rival on each scan. The [shared tracks](evidence/block-branches.csv) near y 7002 and 7332 each touch five contacts. The middle two inputs vary by cell. The [projected devices](devices.csv) give `result = ~((top & B) | (base & C))` per bit. Either shared line alone selects an inverted five-bit input. Both high give NOR and both low give all ones. S4S16720 supplies the complementary top rail. See the [address and strobe survey](block-diagram.md#ram-sm5-periphery-and-rc-timing--stage-4) for the adjacent restorers and the conditional row mapping.

**Alternative to the counter.** With top high and base low, RIB1–4 reproduce the four west inputs of RBI1–4. The inverter and the selector each invert once. With base high and top low, the known counter bits instead appear on RIB2–5. The groups overlap at RIB2–4. The four west inputs reach two pairs of core contacts near y12745. The measured decoder order appears in [sram-contacts](evidence/sram-contacts.csv).

| Driver | Drain lead and first turn | Long south track | Selector B contact |
| --- | --- | --- | --- |
| RBI1 | (15310,3370) to (15141,3370) | (15300,4196) to (15300,7447) | (15887,7449) |
| RBI2 | (15310,3455) to (15163,3455) | (15323,4165) to (15323,7400) | (16072,7402) |
| RBI3 | (15310,3540) to (15186,3540) | (15346,4134) to (15346,7377) | (16257,7379) |
| RBI4 | (15310,3625) to (15209,3625) | (15369,4111) to (15369,7354) | (16446,7356) |

All four match the 04G01 inverter better than its reflection on all three scans. The [long tracks](evidence/east-routes.csv) pass over 99.6% on both metal scans. The [crossings](evidence/block-branches.csv) under the supply pass 93.0%, 89.9%, 94.6% and 99.0% at etched rows 2700, 2684, 2676 and 2667. The gap at 2692 is intentional. The short RBI2 drain and RBI4 elbow are weaker on the second metal scan. Contact joins and gate assignments remain inferred.

B5 heads west from (16631,7472) through (15696,7472) to (12912,7469). The lower track passes 957 of 990 samples at etched row 2709. The arm continues via x7043 to (7323,17151). The local driver remains unidentified. The switch traversal and Verilog tests exercise all 4,096 settings including both controls, the four inverter inputs, the independent B5 line and five C inputs.

**Third C input.** From (16294,7275) the lower stripe at etched x 5856 runs toward (16294,9235). The return heads east to (19835,9239), crosses the rail at x 19834 and stays one pitch west of RAM_w1 until (19830,18417). The eight sections south of the rail each pass over 99.5% on both scans. The 21-pixel step at (15814,18414) and the buried connection to the gate are less certain than the direct ML4R to MLRI3 run. The two joins are recorded separately in [connections.csv](connections.csv).

**Counter connections.** With only the C side enabled, RIB2 through RIB5 should reproduce bits 5 through 2 of the six-register count in that order. The [ledger](connections.csv) joins the three additional C inputs to register complements. The raw names and original contact positions remain in [ports.csv](ports.csv). The [vertical measurements](evidence/east-routes.csv) and [horizontal measurements](evidence/block-branches.csv) use slice RAMR and labels C2, C4 and C5.

| Gate | Upper turn and west contact | Counter connection | Relative confidence |
| --- | --- | --- | --- |
| RIB2 | (16105,9230) via (15696,9230) to (14721,9232) | ML6R.lo at (15472,22434) via (14720,25155) and (15479,25161) | Conditional under the south supply. Etched x 5565 passes 89 of 96 samples and both contact scores exceed 0.90. |
| RIB4 | (16479,9259) via (15696,9254) to (14768,9255) | ML3R.lo via MLRI4 at (14760,19742) | Strong metal. The exposed ZC_in turn under x 14763 is a separate conductor. |
| RIB5 | (16667,9651) via (15698,9647) to (14747,9648) | ML1R.lo via MLRI5 at (14737,19835) | Strong metal. The upper contact is less distinct, scoring 0.799. |

Fixed native cuts along each metal section pass over 92% of samples. Probes displaced by 11 pixels pass under 2.5%. On the etched photo the western crossings pass 93.55%, 90.77% and 93.31% on rows 3346, 3354 and 3497. The ends at the transposed D2 gates are projected. The clocked test drives the C enable high and the B enable low. It checks the four outputs before and after the clock edge for all 128 seeds. Neither the enable timing nor the use of these bits as an address is established.

**First C input.** At etched x 5722 the stripe above the gate passes 16 of 16 samples on y 2534–2549. The corresponding position below passes only 2 of 80 on y 2650–2729. The other four C stripes show the opposite pattern. The short northern bend near y 2530 runs toward x 5688. It overlaps the region of the RAM_w7 strap on the other layer. The [upper arm](evidence/sram-feeds.csv) ends at the p-side stripe at (15828,7045). The proposed high tie forces RIB1 low on SI grant.

The [switch traversal](src/audit.py) and [Verilog bench](tb.sv) exercise 4,096 combinations. With only the base line high, the middle output agrees with MLRI3. These checks test the circuit consequence of the proposed shared input. They cannot establish its physical connection or identify a memory address.

### Eight latch outputs toward the RAM area

**One output from every latch reaches the wiring below the RAM.** Reading the [latches](#eight-latches-beside-the-shift-register) from north to south gives RAM_e0, e2, e4, e6, w7, w5, w3 and w1. These are physical track labels. In the proposed model they carry the complements of the eight shift stages at capture. An alternating selection from each bundle is consistent with paired signals at the memory end. The other member of each pair still needs tracing before assigning the roles of the lines. We have no identified memory write gate or sense circuit at the far end. The [ports](ports.csv) retain the track names and provisional joins without counting extra driven inputs.

| Track | Latch and proposed data source | Trace on the 50× scan |
| --- | --- | --- |
| RAM_e0 | MLV1L.hi from MLG4R.lo | West at (20106,18693) to (17162,18690), south to (17161,20344), west to (16935,20349) |
| RAM_e2 | MLV2L.hi from MLG3R.lo | West at (20083,18670) to (17115,18667), south to (17114,20692), step east to x 17139, south to y 20878 and west to (16937,20883) |
| RAM_e4 | MLV3L.hi from MLG2R.lo | West at (19991,18577) to (16650,18574), south to (16651,21412), east to (16762,21417) |
| RAM_e6 | MLV4L.hi from MLG1R.lo | West at (19968,18554) to (16535,18553), south to (16531,21939), east to (16758,21944) |
| RAM_w7 | MLV5L.hi from MLA6R.lo | South from (16509,19275) to (16510,22459), then east to (16759,22464) |
| RAM_w5 | MLV6L.hi from MLA4R.lo | South from (16555,22514) to (16556,23009), then east to (16760,23013) |
| RAM_w3 | MLV7L.hi from MLA3R.lo | South from (15881,19273) to (15888,23584), east to (16585,23584), north to y 23546, then east to (16762,23551) |
| RAM_w1 | MLV8L.hi from MLA1R.lo | East from (15863,23808), step south at x 16136, then east to (16584,23826), south to y 24068 and east to (16764,24069) |

**How the first two tracks cross.** At x 20602 the upper metal steps from y 9262 to 9285. Both intact photographs support the entire short step. The lower conductor passes underneath between y 9239 and 9332, visible at etched x 7414. This places e0 at (19952,9263) and e2 at (19929,9239). A second set of bends between y 10054 and 10267 routes the four lines around the western tracks. Their separate positions at y 10227 are x 20114, 20090, 19997 and 19974 respectively in e0 through e6 order. The three horizontal sections on etched rows 3642, 3718 and 3656 have both edges visible at every interior sample checked.

**Which wire continues south.** All 32 measured vertical sections from y 10227 to the four turns west have over 99% support on each metal scan. A first local alignment in the raw 20× view put e4 on the neighboring e6 arm. The turn is at (7197,6706), where the west and north arms beat east and south by 74 gray levels. Eight pixels farther north, that margin is negative. The audit checks each bend on both metal scans. At the ends of the long runs, the eight exposed vertical sections across the two supply rails have over 96% support on the etched image. Moving three pixels either way gives under 2%.

**At the latches.** For rows one and two the outside wire meets the eastern end of the inner comb. For rows three through eight it meets the western end. The corresponding contact coordinates are recorded on that side. The short detour to MLV2L uses etched x 6168 over 60 rows. Every sampled center is brighter than the average of its two flanks by over ten gray levels. The direct metal shortcut from the contact at (17114,20692) to the enable at (17114,20723) has zero strong native samples. The MLV4L approach runs at y 21939 until the drain window. At the six crossing centers the wire exceeds both edges by at least 88 gray levels on the native metal and 74 at y 7924 in the 20× photograph. At x 16533 the e6 descent overlaps another lower track between y 20140 and 20225. The original bright-track test gives 88% and 10%. A [fixed comparison with both edges](#dim-tracks-across-the-latch-column) supports the full path in the native scan, with a weak spot at the northern end on 20×. The layer assignment at the overlap remains provisional.

**The other eight output windows may be unused.** In each native 50× cell the audit examines a 21-pixel strip on each side at both drain heights. It checks for a horizontal stripe brighter than both flanks ten pixels above and below, allowing ten pixels of vertical displacement. All eight routed exits exceed 25 gray levels in mean contrast. The opposite side at each of those heights and all sixteen approaches to the outer combs score under eight. This rules against a second set of similar horizontal wires. Hidden connections and short internal loads remain possible. The model retains both output polarities.

**Western bundle.** RAM_w5 has a ring at each end of the last vertical stretch, scoring 0.932 and 0.964. Both photographs support the entire center. Extending it straight north to y 22464 or south to y 23071 fails across every interior sample checked at fixed x 16556 in the native scan. Both long sections of RAM_w7 have over 99% support in the two photographs. All seven horizontal arms across the four western routes have over 93% support on the etched image. Moving the sample six pixels up or down gives at most 60%.

**Two lower-layer bends.** RAM_w3 and RAM_w1 both use x 5967 on the etched image at different heights. Comparing the center to the brighter of its two edges at ±2 pixels gives a positive margin on all nine and 79 interior rows respectively. The same test does not continue below the RAM_w1 elbow. There is no resolved via to MLTF input 3 on the upper layer, so the two remain separate. The stained interval on RAM_w3 at y 20770–20990 has gaps of 28 and 24 samples in the two metal images. Its continuation remains tentative.

The [audit](src/audit.py) walks all eight tracks from the previous RAM survey to the exact drain coordinates in the [port ledger](ports.csv). The [vertical](evidence/east-routes.csv) and [horizontal](evidence/block-branches.csv) records use slice `RAMR`.

### SM5 and boot ROM column selection

**The repeating decoder geometry explains three bits of the byte offset in both arrays.** Moving across the array, the selected side of three pairs of rows changes every one, two and four column pairs. The result counts from 0 through 7 before repeating. The SM5 ROM has four such groups and the boot ROM has eight. These are physical measurements. Assigning each incoming wire to a bit still depends on the intervening cell and contact connections.

**Correction to the six turns.** The previous native mapping started one cell too low. The upper cell is flipped, with paired contacts near (8518,24644) and (8549,24644). The other six lie near x 8520 and 8551 at y 24751, 24838, 24915, 24992, 25069 and 25147. The 100× photo shows an east-side turn for the first six cells. At the seventh, the expected track at (5607,7700) is absent both above and below the supposed turn. I removed the old y 25123 destination. The etched coordinates were already in the right order.

| Proposed signal | Native bend | 100× bend | Candidate file bit | Basis |
| --- | --- | --- | --- | --- |
| WYZ7_in | 8705,24665 | 5356,6886 | A0 | Top pair beside the two facing sites. Weakest local routing evidence |
| WYU7_in | 8727,24726 | 5398,7000 | A1 | First alternating selection |
| WYV7_in | 8751,24803 | 5438,7140 | A2 | Second selection changes after two pairs |
| WY7_in | 8774,24891 | 5481,7280 | A3 | Third selection is shared by four pairs |
| WYZ5_in | 8805,24969 | 5537,7420 | A4 | Alternating groups of eight pairs |
| SM5_track6 | 8844,25046 | 5607,7560 | A6 | Two groups per choice. Northern connection remains open |

The [ten west-side turns](evidence/rom-turns.csv) describe the two tracks opposite each of inputs 2 through 6. These are separate conductors. The table names the candidate input to the adjoining cell, without shorting it to either track. At 50× the horizontal test spans run from x 8394 to the bend and from the bend toward x 8243. At 100× they run from x 4765 toward x 4526. Each vertical section has median center contrast above 30 gray levels in both scans. Moving the probe 9 native or 15 high-magnification pixels to either side gives a negative result. Two short western ends are weak and omitted from the drawing. The first four turns approach a change of layer. Their order alone cannot prove continuity through the contacts. The last four end at y 25031, 25054, 25077 and 25100, the heights of the four group rails.

**Measured contacts.** The [pair table](evidence/rom-select.csv) lists metal positions in native pixels and the two 100× probe positions for each choice. The three pairs of y fields are y10/y11, y20/y21 and y30/y31. The last pair uses sharedX100. A template from the first SM5 contact, vertically reflected for boot, found 191 of 192 metal sites above 0.80 normalized correlation. The missing east site of boot pair 49 at (13099,21411) is inferred from spacing and scores only 0.13. It has a hollow mark. The association between the two magnifications follows physical order.

The [SM5 group probes](evidence/rom-groups.csv) favor groups 0 and 2 on the first rail, 1 and 3 on the second, 0 and 1 on the third and 2 and 3 on the fourth. Both metal scans agree. For group 3 the first comparison is weak at 0.617 versus 0.567 in the 20× scan. A further contact at (7030,25080) lies just west of group 2 on the third rail. Its connection remains unresolved. The boot outer groups have independent measurements on both metal scans.

**Address check.** Let c be the physical column from the left and r the row from the top within a 16-row bit plane. For SM5 use C = 63 − c and R = r. For boot use C = c and R = 15 − r. With N equal to 64 or 128 columns, the byte offset is

    (R // 2) * (2 * N) + (C // 32) * 64 + (R % 2) * 32 + C % 32

A5 therefore comes from the row, which explains the jump from A4 to A6. These labels denote file offsets. The processor's address sequence and electrical polarity remain open.

The [audit](src/audit.py) rechecks the 100× source hash and compares a fixed-window median with the peak-strip measurement at 72 distinct SM5 choices and 144 boot choices. It reads the bit sites using the existing grid and places the bytes using the measured choices. With row, side, group and plane conventions fixed, just one of 48 permutations and inversions of the three inner choices reproduces each saved file. The same test checks the 64 unused FF bytes beyond the 1,984-byte boot file. This tests consistency with the [existing extraction](../rom/extract_pif.py) from the same photograph. It does not independently establish the six wire names, a gate truth table or a driver. The gate and connection counts are unchanged.

#### Boot ROM column selection

I followed twelve etched tracks from the first six small bodies west of MLRI1–6 to the staircase of contacts near native x 14145. The [turn table](evidence/boot-turns.csv) follows the contacts from north to south. It records the projected native bends separately from the directly sampled etched edges. Several unrelated SM5 conductors overlap these paths in the metal view. There is no inferred via to those conductors.

| Body facing | Approach rows on etched scan | Native contact rows | Candidate file bit | Input at body |
| --- | --- | --- | --- | --- |
| MLRI1 | 7274 / 7286 | 20984 / 21009 | A7 | inverted Y2.hi |
| MLRI2 | 7308 / 7319 | 21032 / 21054 | A6 | inverted Y1.hi |
| MLRI3 | 7342 / 7353 | 21079 / 21100 | A4 | count bit 4 |
| MLRI4 | 7375 / 7387 | 21125 / 21148 | A3 | count bit 3 |
| MLRI5 | 7409 / 7420 | 21169 / 21192 | A2 | count bit 2 |
| MLRI6 | 7442 / 7453 | 21217 / 21239 | A1 | count bit 1 |

**Physical evidence.** Every approach passes on at least 97% of the exposed samples. Ten exits have enough length to measure. Each beats both displaced controls by over 50 percentage points. The first two exits are too short. The first vertical is particularly uncertain at 67% support. The drawing marks weaker stretches separately. The seventh body is reflected. Its two arms reach y 21307 and 21339 and could choose the side of a pair (A0). The [side selector](#boot-rom-side-selector) has matching gate rows. The final short joins are inferred.

**Outer groups.** For each group of eight column pairs I compared the two possible contacts at each of three levels on the [metal scans](evidence/rom-groups.csv). The best contact in each pair agrees in both images for all 24 decisions. The first rail pair changes after four groups, the second after two and the third after one. The first pair moves west at group 1 and the last pair of group 7 lands at the far east end. Nearby extra contacts, including one at x 10721, remain unassigned. The weakest 20× decision is group 2 on rails 5/6 (0.793 versus 0.747). The three inner levels use the 100× measurements above.

#### Candidate paired boot drivers

The [seven bodies](evidence/boot-drivers.csv) each have two rows of paired contacts, two candidate gate stripes and two short horizontal drain bridges. The seventh is vertically reflected. Across all three photos the reversed orientation of the seventh fits the other six better than its original orientation. The 100× SM5 driver image shows a different contact layout, so I used the boot cells themselves as references. The fit scores on A and B describe their shared body.

For example, MLRO2A receives the MLRI2 approach at (15045,20240). Its proposed gate crosses the two channels at x 14925 and 15041. The bridge at y 20255 appears to return to the pair at (14957,20216) and (15011,20216). This node faces the lower western line and may drive the second gate at y 20209. The other bridge at y 20193 is beside the upper pair at y 20185. The middle stripe at y 20224 approaches the supply rails on opposite sides and lacks a center bridge. Across the seven bodies the two bridge centers exceed the middle gap by at least 52 gray levels. These observations support two inverters with a shared supply row. They do not prove the local contact joins. The first body's input is displaced 15 pixels from its predicted gate and has the weakest alignment.

**Predicted polarity.** In the [device model](devices.csv) stage A inverts MLRI and drives B. For bodies 1–6 the upper arm therefore repeats MLRI while the lower arm complements it. For body 7 the upper arm is MLHF_armA and complements MLRI7. The lower arm is MLHF_armB and repeats MLRI7. The [three-scan review](evidence/rsp-cells.csv) resolves the return legs and drain bars of all 14 stages. The last two arms feed a separate trial network for the ROM pass switches.

**Connected test.** The [switch bench](tb.sv) drives the five western latches, disturbs their inputs after capture and samples all fourteen arms through the seven MLRI and fourteen MLRO inverters while the six-bit counter decrements. With the candidate page and side conventions it reaches all 128 columns for each value of count bit 5. The [ROM audit](src/audit.py) separately tries all 48 outer and 48 inner permutations and inversions together. Only one reproduces the saved 1,984 bytes plus 64 padding bytes. The closest rival changes 770 bytes. This comparison uses the same photographed bit grid as the saved extraction. It checks consistency under the existing row and side conventions. The [independent switch audit](src/audit.py) also checks all 128 combinations of the seven source levels. A complementary pair alone cannot determine which arm selects an active ROM path. The electrical address sequence remains unverified.

#### From the shift register to the boot decoder

**The proposed active-high decoder selects the original two shifted bits.** An earlier test drove the latch data directly and used the lower arms for the two page bits. Following the source back to MLA1R.lo and MLA3R.lo changes that interpretation. The western latches store the complements of the two shifted bits. MLRI1 and MLRI2 invert the latch values and the upper arms of MLRO1 and MLRO2 repeat those inverter outputs. Thus the active-high page value is the complement of the latch field and equals the shift field. This remains conditional on latch polarity and the active level inside the ROM.

| Driver | Selected upper arm represents | Physical evidence |
| --- | --- | --- |
| MLRO1 | A7, captured MLA3R.hi | Outer group contacts 1 and 2 |
| MLRO2 | A6, captured MLA1R.hi | Outer group contacts 3 and 4 |
| MLRO3 | A4, count bit 4 | Outer group contacts 5 and 6 |
| MLRO4 | A3, count bit 3 | Rails 7 and 8, one tap per rail per group |
| MLRO5 | A2, count bit 2 | Rails 9 and 10, two taps per rail per group |
| MLRO6 | A1, count bit 1 | Rails 11 and 12, four taps per rail per group |

The [inner rail table](evidence/boot-rails.csv) records 112 contact positions in both metal photographs. Each was compared with the same site four groups away and with two shifted controls. All native sites beat both controls by over 0.1 in normalized correlation. Eleven sites fall short at 20× and have hollow marks. Of the 112 spans eastward to the next tap or entrance, 109 maintain positive center contrast over every 32-pixel native and 12-pixel low-magnification window. The three exceptions start at x 10448, 11571 and 12131 on rail 8. They remain dashed. The measurements stop at the westernmost contact on each rail.

The [decoder generator](src/netlist.py) connects each of the 64 common terminals to a six-input selection condition built from the outer contact scores and the inner 100× stripe choices. The conditions are a functional model. They do not imply 64 separate physical AND gates. The [bench](tb.sv) clocks five serial bits through the shift stages, holds the western latches, shifts in their opposites and checks the selection at all 64 counter values. Exactly one pair is selected per setting. The trial with just the two page polarities reversed selects a different pair for all 2,048 settings. That reversal changes 1,636 byte positions in the saved array comparison. The shift clock and latch hold were controlled separately to test all combinations at fixed counts. Normal read timing remains open. The next section covers A5 and the row inputs.

#### Boot ROM row selection

The [100× row measurements](evidence/boot-rows.csv) show three pairs of possible finger locations west of the bit grid. Reading west as zero, the occupied positions run from 000 to 111 in each of eight bit planes. Each strip faces two word lines. In the native scan, the six vertical tracks have 8, 8, 16, 16, 32 and 32 taps respectively. The audit checks the 106 spans between successive taps on each track. Three of the 192 finger assignments have weaker evidence. Two have low native contact scores at (9439,23215) and (9439,23333). One has low contrast between alternatives at (6522,7429) in the 100× scan.

The [four approaches](evidence/boot-entries.csv) run from x 12518 to turns at (9346,19067), (9408,19090), (9470,19114) and (9532,19136), then south to y 20856. The last horizontal trace shifts at the mosaic seam near x 11164. The map stops at the driver approaches. Five similar bodies are visible below them, but only four long stems above. Following the lines east connects the four approaches to existing tracks. The 50× and 20× metal photographs show the same ordering across the dense vertical bus. The native scan shows the lower three latch contacts at y 19287. The fourth horizontal line ends earlier, on the counter return that continues north to RIB2.

| West turn x | Eastern turn or tap | Existing terminal or track | Proposed file bit |
| --- | --- | --- | --- |
| 9346 | 15977,19087 | MLY5_hi at MLYK.in1 (15974,19713) | inverted A10 |
| 9408 | 16093,19133 | MLY4_hi at MLYK.in2 (16090,19758) | inverted A9 |
| 9470 | 16116,19156 | MLY3_hi at MLYN.in1 (16113,19806) | inverted A8 |
| 9532 | 14716,19138 | ML6_qn on RIB2_dataC segment C2 9 | inverted A5 |

The entry table records the bends on both metal scans. It gives minimum center contrast in sliding windows of 66 native or 24 low-magnification pixels on long runs. The audit checks each flank separately over longer windows. Short jogs at x 15011–15102 were inspected visually. The map follows the measured metal to the driver approaches. Local gate contacts inside the five bodies and their output polarities remain unresolved.

**Row driver bodies.** The [body measurements](evidence/boot-row-bodies.csv) cover five repeated structures on 62-pixel centers. Each row gives the source and matched windows independently for 50× metal, 20× metal, etched and 100× ROM photographs. Six contact centers repeat per body. Body 0 at the west edge has no matching long input. Its function is unresolved. The other four line up with the inputs above. Their pattern differs from the seven column driver bodies, so the model uses no transferred transistor coordinates.

The candidate west and east paths from bodies 1–3 reach rails (1,0), (3,2) and (5,4). The thin tracks pass the bright turns near y 21347. In particular the middle thin line appears to pass behind the contact at (9407,21347). The table distinguishes the measured vias from visually traced elbows. The audit checks the final runs to the first array taps with sliding 12-pixel windows. Rail 5 has low contrast at the edges of its two contact rings. The final two paths stop near (9510,21441) and (9541,21441). Their half-select roles remain provisional.

**Conditional circuit test.** The switch model tests an east inverter feeding a second inverter on the west in each driven body. It checks all eight output levels before checking the selected lines. This tests whether the proposed polarity works with the observed crossings. It cannot distinguish an electrically equivalent circuit inside the bodies. Taking the three upper complemented latch outputs in descending order as the strip code, and a low ML6R.lo as the even physical line select, gives line `15 - 2*A[10:8] - A[5]` from the top of each plane. The bench shifts through the four lower stages and first extension stage, holds the latches, disturbs the serial data and checks all eight one-hot row outputs alongside the column network at every address. The bench uses the actual complementary counter tap and the entry table order. The internal driver functions are trial assignments, excluded from the physical gate totals.

The independent byte check tries six permutations, eight inversions and two half choices. One of the 96 matches all 1,984 saved bytes plus 64 padding bytes. Reversing the half changes 1,606 positions. The closest alternative changes 916. Allowing the counter tap to exchange places with any latch increases the search to 384 mappings. Only the recorded order with all four levels complemented relative to file address bits matches. The file came from this array, so this checks the extraction convention. The physical source assignments rely on the metal routes.

#### Boot ROM side selector

The [switch table](evidence/boot-switches.csv) records a candidate two-way selector for each of the 64 column pairs. The west lead runs north past both gate stripes. The east lead stops south of them. A third lead from between the stripes turns toward the decoder. On pair 63, the projected gate centers at (14058,21310) and (14058,21341) lie within five native pixels of the ends of MLHF_armA and MLHF_armB. I kept those final joins tentative. The contact coordinates inside each selector are projections from the local metal pattern, not individually resolved vias.

**Physical check.** The center lead moves west relative to the column contacts over each group of eight. Matching each site against the same position four groups away avoids confusing this shift with a missing lead. Every site beats the horizontally reflected comparison by over 0.45 correlation on native metal and 0.27 on 20× metal. The 100× ROM photograph shows two bright stripes across each of the 64 bodies. The lower stripe at pair 40 has the weakest fixed-window median margin at ten gray levels. On etched metal, the lower edge at pair 45 falls to 4.94 levels when averaged over a pitch. The east landing of pair 49 remains unresolved at (13099,21411), despite the lead above it.

**Switch behavior.** The [generated network](switches.sv) connects each middle terminal to the west lead when A is active and to the east lead when B is active. These 128 conditional pass switches are tracked separately from the CMOS gate and transistor totals. The [bench](tb.sv) runs both active levels from the actual modeled MLRO7 outputs. Across 2,048 latch and counter settings it selects each side of every pair with distinguishable test data. Assuming active-high switches, an even count selects west and an odd count selects east. Active-low switches reverse that assignment. Swapping the two sides in the physical ROM grid changes 1,730 of 2,048 byte positions, affecting all 64 pairs. This distinguishes file conventions. It does not independently establish the active level or analog read timing.

### Possible four-way selection on EP_d

EP5 input 2 at (16301,10491) reaches a transverse line at (16300,11101) and another contact at (16305,11918). Both sections score over 98% in each metal view. The first line crosses the top of a large cell, ETX. The second runs into the next bank. The driver is unresolved.

[Three mirrored copies](evidence/four-way.csv) match the 230 × 284 window at (16382,11106). Their native scores are 0.937–0.952, with at least 0.819 on 20× metal and 0.844 on etched silicon. The same windows without reflection score below 0.25. The [Joybus survey](evidence/joybus-sites.csv) includes these as conditional PWQ1M-like AOI2222 cells. ETX.in1 through ETX.in8 in the [branch table](evidence/block-branches.csv) identify approaches in physical order. They are provisional input roles.

| Gate | Candidate raw output | Nearby strap approaches ETX input |
| --- | --- | --- |
| ET1 | NAND(A, B) | 1 |
| ET2 | NAND(~A, B) | 3 |
| ET3 | NAND(SN1_in0, ~B) | 6 |
| ET4 | NAND(~A, ~B) | 8 |

ETI and ETJ are flipped I2 inverter candidates. The proposed ~A track steps left at y 11433 and back at y 11485 to bypass ET3 input 1. Each short lateral bend has only one sample per photograph. The B link from (16657,11403) to (16680,11612) depends on a buried turn. At etched x 6005 between y 4130 and 4206 every interior sample has positive contrast above threshold. The straight top-metal alternative scores 52% and 65%. The [route table](evidence/east-routes.csv) retains both measurements. SN1_in0 passes through (15726,11454) toward ET3 and reaches SN1M at (15721,14070). No join to ET_a is established.

All four vertical strap runs have strong contrast throughout both views, but their short connections to the NAND banks score only 6.3–13.8 median contrast on 20× metal. The Stage 2b model inserts an inverter between each raw NAND drain and its strap based on the PHV3I layout. The direct connection remains a rival. The [testbench](tb.sv) checks eight control patterns. If SN1_in0 equals A, exactly one NAND output is low. Under an assumed AND-OR combination of active-high enables and adjacent data arms, all 64 data and select cases agree with a four-way selector. With independent signals, one combination enables no arm and one enables two. Neither the signal equality nor the internal AND-OR topology has been established from the photographs.

The mirrored banks EU, EV and EZ each have four proposed NAND2 gates and two inverters. All 18 placements favor the proposed orientation across the three scans. ET_b reaches 12 candidate loads across the four banks. SN1_in0 branches to gate 3 in each bank and to SN1M. Both lines reach the contact row at y 16497. ET_b has no assigned driver. WD1 is a candidate driver for SN1_in0.

The lower B links follow etched x 5435 near y 4153, 4885 and 5627. At least 90.8% of each exposed run has strong contrast, compared with at most 60.7% along the direct metal alternatives. Nine gaps separate adjacent runs, each with at least 11 consecutive weak samples. The [branch table](evidence/block-branches.csv) records 24 approaches to the three central blocks. EZX.in4 ends at a bend near (15520,15375). The NAND outputs remain separate from the straps.

The mirrored model passes 32 patterns with three independent local A inputs, common B and SN1_in0. When a bank’s A equals SN1_in0, one NAND output goes low in the same order as ET’s active-low selection. The tests establish this property of the proposed gates. The scans leave the A relationships, strap polarity and central switching function unresolved.

### Logic below the western taps

The [pin records](evidence/east-pins.csv) and [switch model](switches.sv) use SW for the strip near x 24128 and SX for the strip near x 25021. Their nets use the east/ namespace so the register and its proposed loads share the same identifiers.

* SA3 reaches the proposed second input of SW1 at (24839,18411). SW1 and SW2 together give `SW1_in1 & (SA3_parallel | SW1_in3)`. The inverter output at (24079,18533) runs south to (24080,18673), the upper input of SW4.
* SW5 drives the next SW4 input from (24057,18796) to (24057,18696). The same SA3 line runs from (24839,18411) to (24839,18952), turning west twice. Both etched arms end at x 8945. SW6 is flipped relative to SW1, placing SA3 on the single input of the OAI21. SW5 therefore gives `SA3_parallel & (SW6_in1 | SW6_in2)`. The neighboring vertical tracks are also strong, so the two contact turns are essential to this assignment.
* SW8 and SW7 form a proposed three-input AND. The output runs from (24080,19006) to (24079,18727). SW4 and SW3 together appear to OR the SW2, SW5 and SW7 outputs with SW4_in4. The last pin aligns with the SA1 probe, but the etched leg has only 70% support. The PH1 model tentatively connects SW4_in4 to PH1Y via this turn. The local SW test drives it independently.
* SA4 reaches the proposed second input of SX2 at (24884,18404). SX3 appears to drive the third input through the short run between (24977,18496) and (24976,18435). SX2 and SX1 together give `SX2_in1 & SA4_parallel & ~SX3_in1`. The projected SX1 drain appears to feed PH4N.in2 through the arm ending at (25966,18303).

All nine local vertical runs labeled `western local` have at least 90% strong samples in each metal view. The [horizontal arms](evidence/block-branches.csv) are weaker, especially where many lanes cross. SW1 input 3 has 13 weak samples out of 26 at 20×. An independent etched scan check favors all twelve input arms of SW1, SW6, SW8 and SX2. For each dark trace the audit uses the recorded row and the mean of rows three pixels above and below. The median contrast is 37.5–55 levels inside, falling to within eight levels of zero in the 21 pixels beyond the turn after a four-pixel margin. The SA3 and SA4 inputs have strong samples across the full measured span. Their etched ends at x 8945 and 8962 agree with the SA3 and SA4 stripes at the channel crossing. The projected drain endpoints and the buried joins remain hypotheses. The testbench exercises all eleven outputs over 4,096 combinations of twelve inputs, including independent levels for the two parallel lines. This checks switch polarity and internal wiring against the Boolean expressions. The [PST output pair](#candidate-driver-of-the-sa4-parallel-line) provides a candidate driver for SA4.

### Nine candidate parallel drivers

Thirteen of sixteen parallel inputs have a proposed inverter driver. PH1Y, PH2Y, PH3Y and PSTY appear to supply SA1 through SA4 respectively. The table covers the other nine candidates. In six cases the output feeds both the input gates H and V of a register stage and the third input of a northern AOI22 gate. This gives the same bit two uses. It can be loaded into the shift path and gated independently by the fourth AOI terminal. The source candidates are described below. The destination of the northern logic remains open.

| Stage | Candidate driver | Additional load | Evidence |
| --- | --- | --- | --- |
| SB2 | EW1Y | Possible PWQ4M input 4 through (22404,18005) | From (27065,11127) to (27064,16427), then east at y 16576 |
| SB3 | EW0Y | EW2A.in3 | From (27158,9628) to (27157,16427). EW0R.hi drives the inverter through (27468,9653) |
| SB4 | EM0Y | EW1A.in3 | From (27639,9628) to (27638,16428), then west at y 17504 |
| SC1–SC3 | EM1Y–EM3Y | EM1A–EM3A | Three continuous vertical tracks from the return turns |
| SD2–SD3 | EE2Y–EE3Y | EE2A–EE3A | Two corresponding vertical tracks |
| SD4 | EM4Y | EE4A | The output at (28369,15623) also runs east to (28811,15623) |
| SD1 | Unassigned | Unresolved | EE1Y reaches EE1A. A dark patch around (28510,14390) interrupts the proposed continuation in both metal scans. The etched scan has no usable metal trace there. |

SB2 has a west arm at (27296,18008). The etched stripe at x 9834 appears to continue through that tap up to y 5997. The second arm runs from (27296,16575) to (27066,16576). SB3 has a shorter arm from (27320,16552) to (27159,16553). Both crossings are tentative. Their median 20× contrasts are 26 and 34 levels, weaker than the other crossings. The EW1Y arm at the driver is also weak at 20×. The [bend records](evidence/channel-bends.csv) preserve the first turn and the extra tap separately.

EE0Y reaches (28414,16427) from (28419,9628). Its track is offset from the projected SC4 route. The southern trunk ends at the pair. A proposed branch at (28419,12503) runs west to the PS gates. The northern test uses spare stimulus bit d[6] to observe this inverter independently. It uses a separate stimulus for EW0Y because only 68% of its central route passes the 20× contrast test. The [stepped EW0Y input](evidence/polling-gen-feeds.csv) connects eight of the nine drivers to a sense node. A stain obscures the EM1Y input between (28215,11143) and (28224,11186).

The seven AOI pairs have an X inverter facing a Y inverter. X appears to drive AOI input 1 and Y input 3. Their output turns and horizontal arms are in [block-branches.csv](evidence/block-branches.csv). The 90 vertical segments labeled `northern load` in [east-routes.csv](evidence/east-routes.csv) meet the channel coordinates without a sampled gap over 14 pixels. The isolated EE1 route has gaps of 92 and 108 native-scale pixels. Dense neighboring wires limit the confidence of individual joins.

The W1 template margins overlap, with distinct proposed gate stripes about 31 pixels apart. Ten of 14 n-channel point samples are weak. Comparing the n-side strip alone with W1 gives a stronger match than the opposite orientation in all three photographs for every candidate. See nStrip and nReverse in [east-cells.csv](evidence/east-cells.csv). The input coordinates now mark contacts on the proposed paths to the gate stripes.

The [switch test](tb.sv) drives the complements of the requested data values into the inverter gates. Six shared lines have only one driver each. Sixteen walking patterns check the AOI and stage responses with EE1 isolated. This checks the proposed bit mapping and polarity under simulation. Physical connectivity still depends on the optical traces.

### Northern transfer paths and returning register data

The X/Y pairs coincide with the output ends of seven longer blocks, EE1R–EE3R and EM1R–EM4R. EE0R, EM0R, EW0R and EW1R also have X and Y inverters. All four Y outputs have proposed loads, including EE0Y at PSRL, PS3L, PS4K and PSQL. All eleven models include 22 devices beyond the eight clock and input devices described below. X and Y remain separate inverters. Four switches select between two internal data nodes, two invert the selected value, twelve implement two candidate AOI21 control gates, two invert their auxiliary input, and two form the lower inverter. The clock distribution is visible. The [feedback paths](evidence/polling-gen-registers.csv) connect mx to the lower inverter, its drain to mf and mn, and lo to sn.

| Southern stage | Northern block | G to control | J to auxiliary | Y back to load |
| --- | --- | --- | --- | --- |
| SB2 | EW1R | Candidate | Candidate | Tentative via second arm |
| SB3 | EW0R | Candidate | Candidate | Y input follows EW0R.hi |
| SB4 | EM0R | Candidate | Candidate | Candidate |
| SC1 | EM1R | Candidate | Candidate | Y reaches SC1. Its input has a gap |
| SC2 | EM2R | Candidate | Inferred across PYH_a | Candidate |
| SC3 | EM3R | Candidate | Candidate | Candidate |
| SC4 | EE0R | Obscured | Traced on 50× metal | Open |
| SD1 | EE1R | Obscured | Obscured | Obscured |
| SD2 | EE2R | Candidate | Candidate | Candidate |
| SD3 | EE3R | Candidate | Candidate | Candidate |
| SD4 | EM4R | Both arms via y16095 | Tentative offset | Candidate through EM4Y |

Follow each output in [channel bends](evidence/channel-bends.csv) to the far ring and the next contact pair. The first seventeen proposed connections continue along 152 segments marked `northern return path` in [east routes](evidence/east-routes.csv). SC2 J loses contrast over more than 280 pixels. The two SD1 tracks cross the same damaged region as the SD1 load candidate. SC4 G has 55 and 72 pixel gaps near (28462,14400). SC4 J is continuous there in the 50× scan, but has a 72-pixel gap in the 20× scan and only 68% strong rows along etched x 10247. The [narrow SC2 J crest](evidence/polling-gen-overlaps.csv) over PYH_a and the continuous SC4 J stripe now bring the return count to nineteen. Both SD1 signals and SC4 G remain separate from the proposed loads under the stain.

SB4 G and J reach the paired contacts at (27684,16428) and (27661,16428) after bending east across the channel. The respective etched legs at x 9974 and 9965 show 92.5% and 89.5% strong rows. The G wire continues to both EM0 control arms. The J wire reaches (27662,9984).

SD4 G and J turn west to (27987,17661) and (28034,18151). The two vertical channel legs at etched x 10083 and 10100 reach paired contacts at (27986,16427) and (28032,16427). The G track continues to EM4's upper control and reaches the lower control by turning east at (27986,16095) and north at (28055,16095). The J track reaches (28033,16072) with over 99% strong rows in both views. The segment immediately above that turn has gaps of 15 and 12 pixels, excluding a direct continuation to the auxiliary inverter drain. A proposed westward step reaches (28001,16072), then turns north toward the auxiliary gate at y 15978. The etched scan has a narrow stripe at x 10088, y 5780–5814, with all interior samples above threshold and no support in the extensions. The short west arm is weak in both metal views. The J assignment is tentative.

SB2 and SB3 each have a pair of eastward steps on the exposed lower tracks. In etched coordinates SB2 G steps from x 9759 to 9767 at y 6028 next to the J step at y 6022. SB3 G steps from x 9784 to 9801 near y 6288 beside J at y 6281. The weakest G leg has 88.6% strong rows. The [bend records](evidence/channel-bends.csv) give the step endpoints and median center contrast against rows three pixels above and below. The short G steps and the J bends under crossing metal remain tentative. All 54 sections above the four contact pairs have at least 94% strong rows in each metal view.

| Block | X gate contact | Lower turn of X loop | Proposed control output | Control input | Auxiliary input |
|---|---|---|---|---|---|
| EE0 | 28907,9568 | 28908,9660 | 29060,9668 | 28465,9721 | 28442,9984 |
| EM0 | 28033,9567 | 28033,9660 | 28185,9667 | 27685,9721 | 27662,9984 |
| EW0 | 27274,9567 | 27275,9659 | 27429,9667 | 27204,9721 | 27181,9984 |
| EW1 | 27274,11068 | 27276,11157 | 27430,11165 | 27114,11219 | 27090,11483 |

These are native 50× coordinates. Both views show at least 91% strong rows inside each loop and at most 5.2% on either continuation. EE0's upper contact match is weaker at 0.782, with continuous metal in both views. The central EW0 N probe finds peaks at offsets 32, 53 and 86 across four sampling positions. Its offset probe sees only 32 and 70 near the supply arm. The EW0 central route is weak in the 20× view. The step at (27468,9653) accounts for the EW0Y straight-line miss. SC4J drives EE0R.aux. The two control inputs remain open across the SC4G stain.

The west loop runs from the X stripe to a contact at the upper control bank. Both ends have a contrast break outside the loop. The central Y route reaches the sense stripe in nine copies. EM1 has only 42% and 30% strong rows in the two metal views, so EM1Y stays independent. The [bank comparisons](evidence/block-banks.csv) favor the transfer and sense orientation over a reversed strip and a one-pitch displacement. Reversing the paired output window scores higher in 11 of 14 banks. That symmetry leaves the output assignment open. The [control measurements](evidence/block-controls.csv) favor AOI21 by stripe spacing in both sample sets for the seven paired blocks. The lower EM2 n-bank comparison is ambiguous on the etched scan and remains a weak part of the lower control hypothesis.

Let T be the value selected by the transfer switches and Q the southern stage tap. With allow high the candidate control output is `J & (T | ~G)`. In SB2–SB4, SC1, SC3 and SD2–SD4 this reduces to T with read low and Q with read high. Thus the eight paired paths could select local data or a returning register bit. The [testbench](tb.sv) drives G and J from the southern gates, checks that prediction and exercises both assignments of the buffer inputs. Which signal reaches which inverter, the physical meaning of read, and the timing of the transfer switches remain unresolved.

### Clock drivers above the SM5 ROM

**Three wide inverters appear to drive one clock wire in parallel.** WZA and WZB form two preceding stages. The proposed output is the inverse of the signal at WZA. The [input stripe](#two-clock-inputs-west-of-wza) at (7569,20382) appears to extend to (7477,20435). Its proposed driver is [WVZ](#shared-control-above-the-sm5-rom). The wire passes over the ROM region and continues to the left edge and the eastern logic. Its location does not establish a connection to a ROM bit or a particular package pin.

**Evidence for the parallel connection.** Five [transposed W8 candidates](evidence/east-cells.csv) match the reference on all three scans, including a reflected WZA. The projected gate stripes of WZC, WZD and WZE land within one pixel of x 7907, 7984 and 8062. The proposed WZB output strap runs from (7861,20445) across these three stripes. Strong samples cover 94% on 50× metal, 82% on 20× metal and 80% on the etched image. The opposite bar at y 20251–20253 contains three contact rings at x 7938, 8015 and 8093. The two metal scans give 99% and 98% there. The buried connections to the input stripes and the short arms to the three drains are less certain. WZE's arm gives 15/22 strong etched samples.

| Portion of the route | 50× coordinates | Distinguishing evidence |
| --- | --- | --- |
| Output to fork | (8147,20253) → (8147,20129) → (9956,20131) → (9955,19548) | Etched x 3569 passes 200/200 rows. Both metals have at least 192 blank samples past the lower turn. |
| To the central channel | (13046,19551) → (13049,18156) → (15203,18156) | Two metals support 99% or more of the north run. A 39-sample break separates the next contact above it. Etched row 6574 passes 96% under the crossing. |
| To the [register clock taps](#pwq-capture-and-shared-clear) | (17717,18160) → (19738,18166) → (20710,18168) → (21205,18170) | The etched crossing at row 6573 passes 99%. The x 17717 branch reaches WZG near PV. |
| To the left pad circuitry | (9955,19548) → (4649,19551) → (4230,19551) → (4230,19410) → (4029,19410) | The stepped path is inferred from etched rows 7080 and 7030 and column 1499. Above and below the junction the metal reaches (4029,19168) and (4031,20158). The pad function remains open. |

The [horizontal measurements](evidence/block-branches.csv) include fixed 20× coordinates because a small window on the bus can register one wire away. On nine long spans, the center of the predicted track passes over 95% of samples while both half-pitch controls pass under 5%. The [audit](src/audit.py) also checks the direction of three bends in both metal photographs. The [vertical measurements](evidence/east-routes.csv) preserve failed continuations. In particular WZG's drain and the wire beneath it have a 62-sample break in both metal views. WZF uses separate contacts at (17693,16793) and (17747,16909).

**Circuit checks and counting.** The audit evaluates each of WZC–E separately through PQI and the PWQ and PK buffers. The [switch bench](pair12_tb.sv) drives all three together through 768 same-bank transitions. Removing WZD and WZE in a temporary comparison left all 768 cases unchanged. Driving WZE from the opposite phase failed the first clock check. The claim that all three drivers participate therefore rests on the visible straps. The ledger records 75 proposed driver–load pairs for 25 distinct inputs on `12/clk`. Three drivers on the same wire make the unique input count more useful for tracking connectivity. These tests establish consistent digital polarity under the proposed wiring. They do not measure drive strength, skew or clock frequency.

### Two clock inputs west of WZA

**A two-input NOR appears to qualify the clock of the eastern block.** WUA and WUE invert two internal signals. Their outputs meet at WUN, whose output reaches a pair of inverters WUG and WUH. With L and M denoting the inputs of WUA and WUE, the proposal gives `WUN = WUH = L & M` and `WUG = ~(L & M)`. A separate inverter WUB drives the other clock pair WUC and WUD. This would give each block both polarities of its local timing signal. The interior connections and any division ratio remain unknown.

| Proposed connection | Endpoints on the 50× metal image | Evidence and limits |
| --- | --- | --- |
| WUA → WUN input 1 | (5615,20164) → (6663,20162) | Both metal scans pass across the full sampled span. The etched horizontal line passes 99%, but the arm under the rail at WUN passes only 49%. |
| WUE → WUN input 2 | (6528,20236) → (6685,20232) | Both metal scans pass across the sampled span. The etched line passes 85%. |
| WUB → WUC → WUD | (5706,20235) → (5752,20235), bridge (5776,20427) | The short link passes 100% and 89% on metal, 56% on the etch. The bridge matches the corresponding 01C1 contact at 0.88. |
| WUN → WUG → WUH | (6712,20256) → (6763,20255), bridge (6787,20424) | Both metals pass across the short link. Only 36% passes on the etch. The bridge scores 0.83. |

WUN matches the transposed 01B3e NOR layout at 0.94, 0.83 and 0.77 in the [three scans](evidence/east-cells.csv). The best different-family comparison in the [audit](audit.csv) averages 0.25. For the two clock pairs the layout scores apply to each pair as a unit. The etch slightly favors the reflected eastern pair (0.505 versus 0.485). Both metal images favor the modeled orientation. All eight local transistor windows match their corresponding 01C1 sites above 0.90 on native metal. The two central contacts in each pair sit about 23 pixels closer to the p strip than a rigid projection would predict.

The two blocks repeat 1,012 pixels apart with a three-pixel rise to the east. Nine consecutive 90 × 222 windows starting at (5728,20316) each score above 0.96 at that fixed displacement. There is also evidence against connecting the two return wires to the NOR output between them. On the centerline from x 6712 to 6763, 81% and 73% of samples exceed 50 gray levels of contrast in the metal scans. No samples reach that threshold in the gaps to x 6588 and x 6920.

**Where the trace stops.** A [short line](evidence/block-branches.csv) from (7477,20435) appears to reach the WZA input stripe at x 7569. The corresponding WUE line starts at (6465,20438). Two separate tracks run from x 5909 to 6588 and x 6920 to 7600, with [intermediate taps](evidence/east-routes.csv) at x 6450 and 7461. They appear to reach the neighboring inverters WUF and WUJ. The [terminal gate proposal](#shared-control-above-the-sm5-rom) places one gate between each return and the corresponding buffer input. Establishing feedback requires identifying the devices on both sides of those taps and finding which nodes the clock phases switch.

The [switch bench](pair12_tb.sv) and an independent traversal of the [22 proposed transistors](devices.csv) check all 32 patterns on five independent inputs. This tests the equations conditional on the wiring. Neither block counts as a recovered register.

### Candidate source of the shared control

**A two-input AND is the best fit so far.** At (19494,10717) the [complete cell pair](evidence/east-cells.csv) matches the ET2 arrangement with correlations 0.929, 0.903 and 0.853 in 50× metal, 20× metal and the etched view. The upside-down comparisons score 0.171, 0.180 and 0.215. The reflected F2 NAND2 independently fits the lower portion at y 10765. In this interpretation WAN drives WAI through the short internal strap. The [ledger](ports.csv) uses (19616,10748) as a window between two contacts, with the proposed WAI output at (19355,10726). The observable alternatives are the raw NAND and the inverted result. The layout favors the latter. The internal connection is inferred.

* The [upper route](evidence/east-routes.csv) runs north from WAI, through (19356,9861), to (19355,8262). On the etch, 98% of samples pass along x 6963. The [two horizontal spans](evidence/block-branches.csv) run west through (15696,8257) to the WC junction (14628,8257). On the second metal scan the fixed centers pass 99% and 96% respectively. Both half-pitch offsets pass 0%.
* The row 140 pixels below looks like a connection to PV1 data. Even the second metal scan gives 92% support using the windowed test. But the etched center passes only 31% against 89% on the proposed route, and the expected contact at (15696,8397) is missing. The evidence tables keep this rival separate.
* The same WAI output runs south to WAB at (19345,13531). WAB and WAC fit an inverter pair, with a bridge near (19624,13557). Their proposed copy leaves at (19390,13593) and runs back up the column to taps at y 12121, 11808, 11412 and 11097. Those four taps align with both control rows of the [two adjacent registers](#two-registers-sharing-the-mbr-clock). A fifth tap at (19393,12776) appears to reach [MBR.aux](#clock-and-feedback-at-mbr). A gap of 23 interior samples on both metal scans separates the output from the next strap at (19393,13633).
* The two WAN inputs turn at (19333,10772) and (19309,10804). Both have tracks running north to y 9861–9862. On the other side of the rail, the [fixed-center test](src/audit.py) passes on just 11 of 90 etched rows for each input (x 6946 and 6955, y 3430–3519). The adjacent tracks at x 6938 and 6963 pass on 90 and 87 rows. This favors the southern traces below. A has a [candidate pad driver](#two-pad-routes-for-the-shared-control).
* **A** may continue on the opposite side at (19786,10773). There is a gap in the evidence between x 19568 and 19670 inside the gate. The eastern track turns west at (19785,18348), crosses x 16711 and passes through (15204,18343) toward (14576,18341). The vertical track at x 16711 has a contact farther down at y 18389. The model leaves that track separate.
* **B** steps west at y 10959 and east again from (19255,15032) to (19348,15032). The second step has full contrast in all three views. The straight continuation has zero support in both metal images over the 14 interior samples. The track turns west at (19350,18186), steps down one row at x 18228, then runs to (15203,18203). Extrapolating straight west would falsely pick up (18189,18182). A separate check samples both sides of this step in both metal images. The vertical crossing above the westward turn is weaker in the metal views (95% each) but has 97% support in the etch.

The [switch bench](pair12_tb.sv) and a separate [walk through the transistor rows](src/audit.py) compare the AND interpretation with sampling the raw NAND. Of 128 input words, 16 give different predictions on the clock branch. These require both other WV inputs and the second return high. They are useful test conditions if a timing trace becomes available. The agreement between models tests the consequences of the proposed circuit, without resolving the buried contacts.

### Two pad routes for the shared control

**The proposed control is B AND the inverse of the WIA input.** This depends on the supply connections of WIA and an unresolved span inside WAN. WIP may drive WIA. B has no assigned driver. The [route table](evidence/east-routes.csv) and [branch table](evidence/block-branches.csv) use slice WA. Coordinates below are 50× metal unless stated otherwise.

| Wire | From the core to the west edge | Ends in the left pad circuit |
| --- | --- | --- |
| A | (14576,18341) → (13071,18341) → (13069,19574) → (4279,19576) | Turns at (4279,21686) toward (4053,21684). Narrow arms end at (4003,20943) and (4003,21923). |
| B | (15203,18203) → (13600,18204) → (13600,18180) → (13094,18179) → (13092,19597) → (4301,19599) | Turns at (4303,21585) toward (4101,21585). Bright arms end at (4004,20768) and (4023,22250). |

The two tracks run one and two pitches below the [clock route](#clock-drivers-above-the-sm5-rom). On eight spans the fixed centers in the second metal scan pass over 94% of samples and both half-pitch offsets pass under 5%. All six exposed rail crossings pass throughout. The [audit](src/audit.py) also checks the direction of the four bends in both metal scans. A's upper terminal is less clear, with only 55% support at 20× and 53% on the etch. The shapes suggest A controls pad devices and B may return a sensed level. Neither endpoint has been traced to a bond.

**A also branches to the bottom edge.** At (14576,18341) the vertical track runs north to (14583,4760) and south to (14580,25630). The lower arm runs east to (19502,25637). A shadow interrupts 196 samples at 50× and 76 at 20×, but all 1,762 fixed samples on etched row 9274 pass. The turn reaches (19502,25969), on the strap between two [candidate device sites](devices.csv) at x 19069 and 19817. A separate input stripe links them at y 26000–26001.

The [WIA layout](evidence/east-cells.csv) compares both sites with a finger in the adjacent pad at (22304,25975). The weaker matches give 0.871, 0.735 and 0.581 across the three views. The strongest upside-down matches give 0.153, 0.092 and 0.061. One etched center is weak. The inverter model assumes the left device pulls down and the right pulls up. The [ledger](ports.csv) carries a proposed WIA.out → WAN.in1 connection, conditional on continuity across the gap at x 19568–19670 inside WAN.

The [switch bench](pair12_tb.sv) and the [transistor traversal](src/audit.py) predict different clock levels for an inverter and a straight wire in 8 of 128 cases. B, both other WV inputs and the second return must all be high. This is a discriminating test for a future trace. It does not settle the polarity from the photographs.

### Two stages at the bottom pads

**Two signals entering the decoder appear to pass through similar pairs of inverters.** A third pair may feed the shared clock control. The working names below identify locations on the die. The external sources and supply connections are unresolved.

| Outer contact at 50× | First stage | Second stage | Proposed destination |
| --- | --- | --- | --- |
| (18946,26023) | WIP | WIA at (19502,25969) | WAN input A, conditional on the break inside WAN |
| (26167,26024) | WIQ | WIB at (26725,25970) | WJ_b to WKB, WJ1N, WJ3N and WYN |
| (29885,25030) | WIR | WIC at (29835,24479) | WJ_a to WKA, WJ1N, WJ2N and WYN |

The [bottom structures](evidence/block-branches.csv) have three long parallel strips. The inner strip carries the proposed output. The middle strip links the two gate contacts and reaches an outer device at each end. The outside strip folds 39 pixels inward at the left, then 29 pixels to the right. All nine long spans measured for WIP, WIQ and WIB pass the metal tests in both scans. The 29-pixel section at WIQ passes only half the 20× samples. At the opposite end the 23-pixel interval between the proposed gate and contact fails the through-wire test in both copies. The native contrast changes from positive to strongly negative over the interval. This is compatible with a contact at the end of a narrow finger. It leaves the electrical connection uncertain.

Two 77 × 77 windows at WIQ match the reflected pad at (23178,25984) and (22226,26005) with correlations of 0.755 and 0.939 versus 0.289 and 0.783 without reflection. WIB's etched match to the single reference finger is weak at 0.392 versus 0.342 upside down.

**A quarter turn at the right edge.** Rotating the WIQ and WIB windows counterclockwise places the four [candidate devices](devices.csv) at (29845,25000), (29864,24084), (29830,24907) and (29834,24162). The weakest [layout correlation](evidence/east-cells.csv) across the four is 0.845 at 50×, 0.637 at 20× and 0.757 on etched silicon. Each orientation beats the two alternatives tested. The middle strip between (29867,24162) and (29862,24907) passes over 99% of samples on both metal scans. A [short contact](evidence/block-branches.csv) at (29888,24084) remains weak with one of four native samples, zero of two 20× samples and six of eight etched samples. Individual etched transistor centers are also weak. The repeated geometry supports the placement more strongly than the gate polarity.

**Consequences for the register.** If the two inversions hold, WJ_a follows WIR_sense and WJ_b follows WIQ_sense. Both must be high to enable the proposed [read and clock paths](#shared-enable-for-read-and-clock). The [device audit](src/audit.py) computes all four decoder products and both banks for all 16 combinations of these contacts, read and clock. Omitting either first inverter changes a bank input for six combinations. The [feedback bench](tb.sv) drives the outer contacts through all four proposed stages, checking the intermediate inversions and register contents. Separately, the [paired-column bench](pair12_tb.sv) checks the WIP and WIQ paths over 128 patterns. These checks test the circuit interpretation. They cannot establish package pin assignments.

### Grounded pins 10, 12 and 14

**Pins 10 and 12 are likely mode inputs strapped low. Pin 14 is the ground supply.** The [U6 board schematic](../references/pif/board-u6.png) ties all three to ground. The [REcon die assignment on slide 66](../references/pif/recon.pdf#page=66) and the [N64brew pinout table](../references/pif/pif-nus.html#Pinout) call 10 and 12 TEST0 and TEST1. The [other die diagram](../references/pif/reference-pads.png) reverses the order. The REcon orientation fits the eight alternating [controller pad circuits](#four-candidate-controller-channels) and places the following three structures where expected. This alignment is inferred. The photographs end at the bonds.

| Package hypothesis | Exposed bond edge at 50× | Next structure | Proposed internal connection |
| --- | --- | --- | --- |
| 10 · TEST0 | 26961,28320 | Folded strip and a contact at 27124,26792 | WIQ → WIB → WJ_b |
| 12 · TEST1 | 32212,24284 | Rotated strip and a contact at 30662,24076 | WIR → WIC → WJ_a |
| 14 · GND | 31770,16693 and 32620,16693 | Wide conductor into core and perimeter rails | VSS |

**Physical evidence.** I followed each exposed metal lip to the pad-side contacts. On the etched photo the narrow strip doubles back twice. Both edges can be followed along five straight portions on each pad. The opposite contacts lead to a separate narrow path crossing the supply metal toward the [paired inverters](#two-stages-at-the-bottom-pads). The strip looks consistent with series protection. Its material and resistance are undetermined. Seven landmark windows from pin 10 match pin 12 after a quarter turn on all three scans. Minimum correlations are 0.877 on native metal, 0.861 on 20× metal and 0.679 on etched silicon. The next best orientation trails by more than 0.19 in all 21 comparisons. At pin 14 the broad paths on both sides of the bond exceed 95% bright support in both metal photographs. The [coordinate table](evidence/grounded-pads.csv) keeps the measured contacts and estimated outline points separate. The audit checks the two exposed sections independently and skips the opaque bond.

**Where the pad wire meets the receiver.** Each narrow line ends at a row of three apparent contacts. Pin 10 has centers at x 27114, 27132 and 27146 along y 26024. Pin 12 has centers at y 24083, 24066 and 24053 along x 29888. The [landing rows](evidence/grounded-pads.csv) distinguish these from the larger sense-end comparison windows. All six centers are darker than both flanks on native metal. At 20× the first pin 10 center and middle pin 12 center are weaker, with minimum flank contrasts of 5.3 and 19.7 gray levels. On the etched scan a bright strip runs under each group, from (9769,9413) to (9780,9413) and from (10770,8708) to (10770,8697). The minimum levels along those strips are 208 and 187 on a scale of 0–255. Parallel samples five pixels away average below 165. This supports a repeated pad landing. The short approach to the neighboring transistor remains uncertain. Neither the contact pattern nor the board ground tie establishes what a factory tester did.

**Comparison with pins 9 and 11.** On the bottom edge the neighboring PIF clock input has a narrow metal strip with five short branches on one side. The proposed address input on the right repeats this layout after a quarter turn. The two rail contacts and two receiver windows match at 0.728 or better on all three scans. Pins 10 and 12 lack the five-branch pattern. That distinguishes the pad designs. The function of the additional metal remains unknown.

The [probe locations](evidence/grounded-pads.csv) start at the first branch or its corresponding position on the other design. The [audit](src/audit.py) subtracts the median brightness in the four intervening gaps from the median on the five branches, in gray levels out of 255. It uses a 120-pixel pitch on the native photograph and 43.6 pixels at 20×. The etched probes sit at the branch tips.

| Proposed pin | First 50× sample | Metal 50× | Metal 20× | Etched 20× |
| --- | --- | ---: | ---: | ---: |
| 9 · clock | (22536,26913) | 85.7 | 94.2 | 28.4 |
| 11 · address | (30779,27386) | 71.9 | 69.0 | 12.3 |
| 10 · TEST0 | (26803,26906) | 0.8 | 1.1 | 3.2 |
| 12 · TEST1 | (30776,24397) | 0.0 | −1.8 | 0.2 |

**A separate clock candidate.** The inner strip of the proposed pin 9 receiver has a contact at (22621,25975). Its line turns west at (22616,25552). A bond wire obscures the middle in the metal photographs. On etched row 9243, 2,871 of 2,874 samples pass the contrast test across the same span. At (14603,25542) the line turns north across the rail and continues beside the boot ROM. Over 99% of samples pass on both metal scans between (14603,25215) and (14598,21681). Neither displaced track passes 1%. A double contact turns east toward (14952,21666). The [map](../views/PIF-coverage.png) now follows this candidate route to MKA. Only 4% of native samples pass immediately above that turn, so the [test-controlled clock](#shared-enable-for-read-and-clock) farther north on the same alignment remains separate.

**Pin 9 receiver and distribution.** The [pad windows](evidence/east-cells.csv) MKP and MKQ resemble a left-to-right reflection of the two stages at pin 10. The sense row runs from (22227,26028) to (23207,26028). The middle row lies at y 26005. Two sections of the inner row meet at the contact at (22621,25975). Each inner section has at least 97% support in both metal scans. The outer turn is weak, especially at 20× (14%). The etched image of the western MKQ contact also fits the unreflected pad about as well. The proposed two inversions and supply assignments are provisional.

At the other end, the gate of MKA aligns with the arm at (14952,21666). A double contact at (14992,21635) feeds the gates at x 15005. The short vertical link between their input stripes is clear on both metal scans. The original straight crossing to the double contact scores 74% and 32%. The [SI review](evidence/rsp-segments.csv) follows MK_pre around the west step at y21614–21625.

On the [vertical wire](evidence/east-routes.csv) near x 15240 I see six contacts. The upper four line up with gate stripes and the lower two with drain rows. All five intervening spans have over 96% support on both metal scans. The continuation above the first contact has zero support, even though both adjacent lanes remain bright. The wire continues south of the sixth contact. The [six arms](evidence/block-branches.csv) have corresponding dark edges in the etch. The last contact sits on a stitch in the native photo. Its inverter MKC matches better in both 20× images. The model treats MKB and MKC as parallel drivers of MK_bar feeding MKD through MKI. Four arms approach MKD through MKG directly. At x 15004 short bridges appear to tie the inputs of MKE and MKH together and those of MKF and MKI together. Those six inputs account for twelve proposed driver-to-load pairs. The proposed southern taps to [MLTR](#bottom-register-and-the-other-clock-phase) and [MLUR](#the-third-branch-of-g) add four pairs on two clock inputs. The [output review](evidence/rsp-outputs.csv) places both MKE and MKG on isolated drain bars. I compared the seven output rows using identical strips on both sides of the cell bank. Allowing a half-pitch vertical adjustment, the best eastward track at MKE or MKG supports less than 23% of samples on each scan. MKD, MKH, MKI, MKF and MKJ all exceed 82%. None has a comparable westward track. The newer collar measurements also locate both ends of each short bar.

**Four possible spare sites.** The [clock layout survey](evidence/clock-layouts.csv) records W8 footprints at native y 20829, 20882, 20960 and 21664. The first pair has two distinct central contacts. Each of the other two has one near a wired neighbor. On both sides of the rails, fewer than 30% of samples support a straight route at either projected terminal on any scan. The same test exceeds 82% east of MKD, MKH, MKI, MKF and MKJ. The [SI input review](evidence/rsp-feeds.csv) follows all four MKgap gate insets to the local source rows. Absolute rail polarity remains uncertain. All four drains stop inside their banks.

**A third inverter on MK_pre.** The lower half beside MKG matches the W8 inverter template at (14858,21408). Scores are 0.803 on native metal, 0.686 on 20× and 0.778 on the etch. The vertically reversed template scores at most 0.247. The two projected transistors of [MKJ](devices.csv) are centered at (14937,21440) and (15047,21440). The [input stripe](evidence/east-routes.csv) runs south from (15004,21435) toward MKB at (15005,21540). On fixed cuts at native x 15004, raw x 5397 and etched x 5394, respectively 94/95, 25/28 and 28/28 interior samples clear both edges on average by more than ten levels. Neither displaced control has a hit. This supports a shared input independently of the MKA crossing.

The [MKJ drain arm](evidence/block-branches.csv) runs east from (15055,21469) to (15356,21465). The intermediate crossing of MK_bar scores 0.411 against a contact template, compared with 0.935 at the next bar contact and 0.861 at the eastern endpoint. MK_j ends at the eastern contact with no vertical exit. It should have the same polarity as MK_bar and the opposite polarity to MK_d. Correct polarity alone cannot distinguish the two same-phase wires. As an isolation check, I disconnected just the two MKJ gate inputs from MK_pre in a temporary simulation and drove them together from a separate bit. In all four combinations MK_j inverted that bit and the other clock outputs followed pin 9 with their original polarities. This checks separation in the model. The physical case for separation comes from the crossing comparison.

The [switch test](tb.sv) varies the five proposed pad inputs independently. For all 32 combinations, the model predicts MK_bar and MK_j follow pin 9 and the six MK_bar loads invert it. Only the high/high mode passes the proposed pin 20 and 22 senses to the register read and clock paths. This tests the consequences of the proposed wiring. Neither the order of the mode pins nor a physical separation of all downstream clock networks follows from simulation.

**What the two inputs could control.** The [four-product decoder](#four-products-feeding-the-pad-logic-and-selectors) has a specific interpretation under this mapping. The table assumes that both input chains preserve polarity through two inversions. The sense terminals stay independent in the netlist so that the other selections can be tested.

| TEST1 · pin 12 | TEST0 · pin 10 | Selected product | Predicted effect |
| --- | --- | --- | --- |
| 0 | 0 | WJ4 | Board setting. Both proposed bank clock and read paths are disabled. The destination of WJ4 itself is open. |
| 0 | 1 | WJ3 | EP_b asserted. Five proposed return paths are masked. |
| 1 | 0 | WJ2 | EP_a asserted. The same five paths are masked. |
| 1 | 1 | WJ1 | EP_f asserted. The proposed [read and clock paths](#shared-enable-for-read-and-clock) into the 16-stage register are enabled. |

The [M0 branch](#middle-pad-return-and-pin-10) may carry the inverse of pin 10 for either value of pin 12. Two contacts in the [upper receiver](#upper-mode-receiver) suggest a separate path from pin 10 to the [MBR data input](#clock-and-feedback-at-mbr). The WXY → WXI connection and the input contact still need confirmation. The transistor audit exercises all 16 combinations of both input contacts and both sense lines. Four feedback simulations cover the two stage orders and the two feedback choices. This supports a mode selector. The short gate contacts remain uncertain, particularly the northern one at WIR. Package continuity, actual polarity, mode timing and the factory purpose are unverified.

**Comparison with ordinary inputs.** The [same table](evidence/grounded-pads.csv) includes the proposed controller 3 and 4 inputs as controls. With pin 10 reflected vertically, the two inner contact windows at each pad match above 0.81 on all three scans. The outer contacts sit about 45 native pixels farther west than a rigid reflection predicts. The isolated rail contacts give weaker matches of 0.57–0.63. These folds support an input structure. They do not identify a special test function.

| Proposed package input | Single contact at 50× | Three-contact landing, east end | Etched crossing x | Proposed use when both test inputs are high |
| --- | --- | --- | --- | --- |
| 20 · controller 3 data | 26390,3106 | 26409,3886 | 9505 | EIO3B → EIO3Y → read_feed |
| 22 · controller 4 data | 12938,3100 | 12957,3880 | 4642 | EIO4B → EIO4Y → clock_feed |

The etched paths pass a 20-level contrast test at 201/210 and 200/210 positions respectively. Both alternatives 21 pixels to either side pass at most 13/210. The landing groups meet the recorded outer tracks at their eastern ends. Each track also feeds the ordinary controller selector through a separate gate. Under the [shared enable](#shared-enable-for-read-and-clock) hypothesis, the two high test inputs allow the controller 3 and 4 signals to reach read and clock together. Both are suppressed at the board setting. This is a plausible way to reuse existing pins for testing. The register's factory purpose and the external behavior have not been demonstrated.

### Six registers on the proposed pin 9 clock

**Four candidate clock taps beside the boot ROM line up with a return wire from the bottom edge.** The [pin 9 receiver](#grounded-pins-10-12-and-14) could drive these four and two registers west of the clock drivers. This is a separate hypothesis from the path through the controller inputs when pins 10 and 12 are high. Nothing here identifies these registers as part of that test circuit.

| Cell | Clock turn at 50× | First control turn | Data turn | Proposed source of data |
| --- | --- | --- | --- | --- |
| ML4R | 15999,20543 | 16161,20759 | 15449,20697 | MLN |
| ML3R | 15998,22023 | 16160,22240 | 15448,22177 | ML3N |
| ML1R | 16004,23298 | 16167,23515 | 15454,23452 | ML1N |
| ML2R | 16004,23895 | 16168,24111 | 16562,24048 | ML2N |
| ML5R | 15266,24103 | 15410,24327 | 15151,24257 | MLB |
| ML6R | 15264,23101 | 15403,22868 | 15265,22946 | ML6N |

**Clock path.** The [arms](evidence/block-branches.csv) of MKD, MKH, MKI and MKF meet the line at x 15495 on rows 21071, 21172, 21242 and 21327. The MKH step at x 15425 has only 14% contrast support at 20×, but full support at 50× and 12 of 13 samples on the etched image. The MKF step spans just eleven native pixels. The two nearby rings at (15519,21171) and (15472,21203) appear to belong to ML4R. They are excluded from the clock line.

The [line](evidence/east-routes.csv) runs south to (15502,24845), crosses the rail and turns east at y 25008. Over 97% of the horizontal span passes on both metal scans. All 150 central samples pass on etched row 9049. The return across the rail at x 16005 is weaker at 61% and 50%, with 37 of 50 samples passing at etched x 5755. The narrower etched measurement below resolves the apparent gap. North of the rail the four clock contacts agree with the prior [register markers](evidence/sites.csv) to within two rows. The route beyond ML4R remains open.

**Western clock branch.** A line heads west from (15502,25008) to (15291,25001). On etched row 9048, 62 of 64 samples pass. The crossing back north near x 15290 has weak contrast at the original sampling width. Only 40% and 49% pass on metal, and 36 of 50 on etched x 5498. A 25-pixel jog at y 24582 takes the line to the ML5R clock. A short gap below this jog separates the clock from a return on the other output of ML5R. The track continues north to (15264,23101), at the [ML6R clock arm](#sixth-register-and-the-upper-count-bit).

**Clock crossing check.** The etched image shows dark edges two pixels from the center of the thin returns. Sampling those edges on rows 8995–9044 gives the following results. The [route table](evidence/east-routes.csv) retains the original three-pixel measurements for comparison. The landing coordinates are centers of horizontal pairs, about ten native pixels east of the vertical wire.

| Branch | Etched x | Rows above 10 gray levels | Lowest five-row mean | Lower contact pair | Template correlation |
| --- | ---: | ---: | ---: | --- | ---: |
| Driver | 5573 | 48/50 | 14.9 | (15511,25008) | 0.772 |
| ML1R–ML4R | 5755 | 46/50 | 9.6 | (16015,25008) | 0.833 |
| ML5R–ML6R | 5498 | 48/50 | 17.3 | (15300,25000) | 0.857 |

All 150 centers exceed the mean of their edges. Moving two pixels sideways in either direction gives median contrast below four levels on every branch. The [switch test](tb.sv) independently suppresses one capture at the first inverter of each affected register after reaching each count through normal decrements. The eastern return clocks bits 0, 2, 3 and 4 (mask 0x1D). Losing it changes every decrement. The western return clocks bits 1 and 5 (0x22). Losing it changes exactly the 32 decrements from even counts. This tests the consequences of the physical grouping. Only the photographs establish the route.

**Control and data.** A second line near x 16160 reaches two control rows per register. The ML1R branch at (15407,23832) runs south to the two ML5R contacts at y 24327 and 24644. Both spans have at least 98% contrast support on both metal scans. WAI is a possible source through the lower bond shadow. All twelve [feedback spans](evidence/dual-loops.csv) exceed 90% support on both metal scans. The four-input gate MLN resembles a reflected 04G02. Its output at (15448,21983) has 99% and 98% support north to ML4R. Less than 3% passes south to ML3R, and another gap separates ML3R from ML1R. The model keeps these nets separate. The ML2R output near (16185,24482) is an elbow with an unresolved offset to the inner contact.

**Three nearby data gates.** ML3N at (15567,23073) and ML1N at (15572,24384) resemble MLN. Their outputs run north to ML3R and ML1R respectively. The two metal images give 99% and 97% support for the first run, 100% and 99% for the second. A competing horizontal join from (15381,23217) to the ML3N output scores 4% and zero. The [tap coordinates](evidence/east-pins.csv) put MLN_2 on the second stripe and MLN_3 on the third stripe of all three gates. Each intervening span between the three gates exceeds 98% in both metal images. This gives `D = ~((A & MLN_2) | (MLN_3 & W))` with different A and W inputs per gate. The [proposed control gates](#fifth-feedback-path-and-shared-controls) also allow both controls to be high or low together.

MLN_3 appears to continue to MLB at (16123,24628). A candidate NAND output at (16146,24652) turns north and then west at (16146,24551) toward ML5R. Of 348 samples along etched row 8885, 344 pass. The corresponding arm scores 95% and 67% on metal. The center output assignment and the western input to MLB are tentative.

The first five-register test in the [switch bench](tb.sv) assumes a falling pin 9 edge and an active-low clear. It exercises all 32 initial states, both levels of the [proposed MLFD output](#how-the-sequencer-may-step-the-six-bit-counter) at MLP and 1,024 data and control combinations. It checks the four detectors, capture, hold and clear. The [audit](src/audit.py) separately checks the contact sequence, etched crossings, register landmarks and gaps.

#### Five-input zero detector beside ML4R

Between ML4R and MLN, four [cell layouts](evidence/east-cells.csv) repeat the [PSR circuit](#northern-y-branches-and-the-second-zero-detector). MLL and MLK appear to be a two-input NOR and a three-input NOR. MLJ combines the two results with a NAND. MLV inverts that result. The proposed output is high only when all five inputs are low. Four inputs appear to come from register outputs. A candidate inverter feeds the first input. The source before that inverter remains open. MLV appears to feed MLX4.

| Proposed test | Inputs, in order of inclusion | Physical evidence |
| --- | --- | --- |
| MLZ2 | ML_z1 and ML2_q | Arms at (16099,24737) and (16030,24760) |
| MLZ3 | Same two plus ML5_q | Third arm at (15386,24087) |
| MLZ4 | Same three plus ML1_q | Fourth arm at (15427,22815) |
| MLV | Same four plus ML3_q | Additional arm at (15333,21350) |
| ML6V | Same five plus ML4_q | Additional arm at (15285,22175) |

The nineteen [vertical segments](evidence/east-routes.csv) on the first five tracks exceed 94% support in both metal images. ML2_q is the least certain assignment. Etched row 8860 supports the 48 sampled positions along the outer arm, but its offset at the inner end is unresolved. The other three output contacts are (15386,24683), (15430,23871) and (15334,22598). The first wire runs the full distance from (16092,21250) to (16099,24737).

**First input.** Two rings on that wire line up with an apparent inverter pair. At (16097,23476) the east arm approaches the drain of MLS, which matches 01W3. At (16097,23538) the next arm reaches the gate row of MLT, which matches 01I1. All sampled positions on the short vertical link pass on both metals. On the [etched scan](evidence/block-branches.csv), 38/38 and 32/38 samples pass along rows 8496 and 8519. The upper arm is weaker on 20× metal at 46%. The proposed source is MLS. Its input near (16378,23438) appears to come from [MLP](#fifth-feedback-path-and-shared-controls). MLT appears to supply the opposite polarity to MLX2.

Another line at x 16144 runs from y 23268 to 23638 and turns east into the same neighborhood. Its metal support exceeds 98% on both scans and falls to zero immediately above and below. I kept it separate from the ML2 complementary output and the first detector input. Farther west an upright 04U1 match at (14850,21748) has an arm toward (15402,21760). The trace continues north for at least 328 pixels. A proposed continuation straight east toward ML4 has only 28% and 30% support. The northward trace now reaches [ML6N](#sixth-register-and-the-upper-count-bit).

**Possible counter.** Each test includes one more bit. This is the pattern a binary down counter would use to decide when to toggle the next bit. The [feedback model](#switch-evidence-for-xor) tests five candidate XOR gates. All five have [proposed returns through inverting gates](#fifth-feedback-path-and-shared-controls). The source of the lowest lane remains unresolved.

The whole group matches the PSR strip at 0.910 on native metal, 0.866 on the other metal image and 0.710 on the etch. The [western return](evidence/east-routes.csv) from (15526,21296) to (15527,21520) reaches the lower NAND input. The central return at x 15705 from y 21325 to 21467 reaches the upper one. Both have over 92% support in both metal images. On the etched scan 65/79 and 36/52 samples pass respectively. The short MLJ to MLV bridge is inferred at (15713,21560). The opposing arms at y 21296 remain separate, following the PSR interpretation. Both eastern input tracks have visible breaks immediately north of their contacts.

**The neighboring register output passes these gates.** The line from (15472,21203) runs south to (15472,21667), then appears to turn east below MLV. The metal scans give 99% and 98% support down to that turn, then zero in both for the next 224 pixels. The [ledger](ports.csv) assigns MLX4 as a tentative load. The [switch tests](test-results.txt) check the two NOR values and the final output over all 32 input patterns. They cannot establish the purpose of this detector.

#### Five repeated layouts on the proposed feedback paths

I traced each proposed complementary register output to the edge of a reflected 04U1 layout. A second arm at each layout runs toward the data logic. The [arm measurements](evidence/block-branches.csv) agree with the [independent layout survey](evidence/family-native.csv). The lowest match scores across the five windows are 0.865 on 50× metal, 0.757 on 20× metal and 0.645 on the etch. The opposite orientation scores at most 0.216, 0.201 and 0.209 respectively. These scores compare shapes. MLX1 through MLX5 now count as proposed gates. One upright window is now modeled as MLX6. The other two remain comparison windows.

| Register | 04U1 window origin at 50× | Q̅ arm turn | Second arm turn | Proposed destination |
| --- | --- | --- | --- | --- |
| ML4R | 15560,21621 | 15472,21667 | 15517,21829 | MLN input 4 |
| ML3R | 15563,22854 | 15357,22900 | 15520,23062 | ML3N input 4 |
| ML1R | 15569,24134 | 15433,24180 | 15526,24342 | ML1N input 4 |
| ML5R | 15569,24568 | 15270,24613 | 16053,24784 | MLB western input |
| ML2R | 16231,23594 | 16651,23671 | 16190,23801 | ML2N input 2 |

**ML3 contact correction.** The ring at (15358,22683) faces west. The lower ring at (15358,22706) faces east toward ML3R. Its wire steps north near x 15517 to y 22690. The lower arm has a dark center at 46 of 47 samples on etched row 8221, versus zero on row 8213 along the previous straight extension. At ML2 the second arm reaches (16185,23078). The data arm reaches (16556,23071) on the opposite side of the logic strip. The [proposed ML2N NAND](#fifth-feedback-path-and-shared-controls) sits between these two distinct wires.

**What would make this count down?** The [conditional test](tb.sv) orders the bits from high to low as ML4_q, ML3_q, ML1_q, ML5_q, ML2_q and ML_z1. It sets MLN_2 low and MLN_3 high and supplies each open feedback input with a function of its own Q̅ and the next smaller zero test. Of all 16 two-input functions, only XOR gives the upper four bits of the decremented value in all 64 states. None gives the incremented value under these polarity assumptions. This is a prediction to check on the die. The experiment supplies the feedback externally and makes no prediction about how the two low bits change.

#### Switch evidence for XOR

**The proposed cell computes XOR in two stages.** The close P pair in rows 4–5 and the more widely spaced N pair form a candidate NOR, `u = ~(A | B)`. Rows 1–3 then give `Y = ~((A & B) | u)`. A is the proposed complementary register output. B tests whether all lower bits are zero. With the next data gate inverting Y, the stored bit would toggle precisely when B is high.

I compared the five reflected cells with the original 04U1 and the two upright copies at (14850,21748) and (28946,15506). The [probe table](evidence/feedback-probes.csv) gives native coordinates, the origins of the aligned 20× windows and local contrast in each image. The p1–p5 and n1–n5 rows are stripe centers. The remaining rows compare line segments with their flanks seven native pixels away. The six ML copies use the following proposed [transistor paths](devices.csv). Coordinates in this table are offsets from the upright window. For a reflected cell use 217 minus the listed y offset.

| Row | Gate | P site | P ends | N site | N ends |
| --- | --- | --- | --- | --- | --- |
| 1 | A | 79,40 | Y to branch | 197,40 | Y to N midpoint |
| 2 | B | 79,71 | branch to Y | 197,63 | N midpoint to ground |
| 3 | u | 34,101 | branch to VDD | 197,94 | ground to Y |
| 4 | A | 79,164 | u to P midpoint | 197,156 | ground to u |
| 5 | B | 79,186 | P midpoint to VDD | 197,187 | u to ground |

**The decisive uncertainty is row 3.** A bright horizontal segment at offset 55 turns toward a narrow western strip. In all eight copies it exceeds the straight extension toward VDD by over 30 gray levels on both metal scans. A direct bypass of the proposed third P device scores below 10 on both. Both proposed Y returns are visible. The apparent gap between Y and u scores below 5 on both metals but above 20 on every etch. The etch leaves open whether a buried connection exists. The second N stripe is also weak on the etched image. The [SI review](evidence/rsp-cells.csv) resolves the separate feedback and split p branch in all six MLX copies by comparison with 04U1.

The [switch audit](src/audit.py) varies both ends of each row 3 device among four nodes per side, keeping the other eight switches fixed. Six of 36 choices drive u and Y for every input under the ideal switch model. Their outputs include constant zero, NOR, NAND and XOR. The only surviving choice with both proposed row 3 rail connections gives XOR. Omitting any of the ten switches changes or loses a driven result. A direct Y to u short fails as well. This narrows the interpretation under the stated constraints. It does not exclude other layouts.

**Connections to B.** The western approach into MLX4, MLX3 and MLX1 at x 15594, 15597 and 15603 clears 15 gray levels on all three scans. The same probe in MLX2 and MLX5 stays within four levels of its flanks. MLX2 instead has a strong central bridge at x 16349 from y 23559 to 23624 under MLT. MLX5 has the east-facing arm from MLZ2. The lower stripe runs just below the projected gate edge at (15794,24590) to the north end of the drain upright at (16192,24599). The [counter decoder](#counter-tests-behind-the-four-western-inputs) uses the second branch on the A side of MLX2.

#### Fifth feedback path and shared controls

**The fifth feedback path reaches ML2R.** For ML2R the [return from MLX2](evidence/east-routes.csv) ends at (16185,23078). Across the cell, the data wire runs from (16556,23071) to (16562,24048). Both vertical wires exceed 99% support on each metal scan. The track between the return and the neighboring contact at (16186,22946) scores zero on both. That upper contact belongs to a different gate.

The intervening gate ML2N matches the 01A3 NAND at 0.845, 0.810 and 0.732 on 50× metal, 20× metal and the etched image. Reversing the layout scores 0.465, 0.418 and 0.331. I also compared its two contact neighborhoods with MLB, which drives the other low register. The western and eastern windows match at 0.957 and 0.941 on native metal, 0.919 and 0.888 on 20× metal, and 0.790 and 0.762 on the etch. The eastern arm has only 44% support on 20× metal. On etched row 8352, the west arm passes 22 of 22 samples and the east arm 31 of 32. The western bend at the supply rail remains uncertain. The [model](devices.csv) assigns separate input and output nets with `ML2_d = ~(MLN_3 & ML2_return)`.

**Two shared wires.** MLCLB appears to drive MLN_2 at (16070,22791) and MLCHB appears to drive MLN_3 at (16116,22831). The [audit](src/audit.py) walks the former past all four AOI22 inputs and the latter past all four AOI22 and both NAND inputs. The last stretch from (16122,24460) to (16123,24628) crosses several horizontal lines. The smoothed measurement falls to 93% and 90%. At fixed x=16122 on native metal and x=5800 on raw 20× metal, the track center remains brighter than the average of both flanks on all 149 and 53 interior rows. It clears 10 gray levels on 147 and 51 rows. At the neighboring MLN_2 extension only 65 and 38 rows clear that margin. MLN_2 stops at the higher tap.

All twelve [etched arms](evidence/block-branches.csv) have at least 93% support, beating each comparison row six pixels away by over 28 percentage points. The two buffer arms pass all 64 and 48 samples on rows 8251 and 8265. The final MLB arm passes 47 of 47 on row 8913. The [coverage map](../views/PIF-coverage.png) marks all twelve branches solid. The [MLN_2 run](evidence/east-routes.csv) between ML6N (16069,20395) and MLN (16068,21891) is now solid. The resampled trace reported a ten-pixel gap. The original metal shows a pair of crossings near y 21217 and 21250. At fixed x 16068–16069 and 20× x 5781–5782 the center exceeds the mean of both flanks on all 1477 and 535 interior rows respectively. It clears ten levels on 1464 and 529 rows. Both shifted controls stay negative. This supports continuity across the crossing without assigning a junction there. The two short buffer straps also pass the fixed-column metal checks.

**Local buffer evidence.** The [pin ledger](ports.csv) locates the MLCI feed at (16371,22598), the proposed MLCL and MLCH output contacts at (16370,22692) and (16355,22931), and the second inverter inputs at (16376,22752) and (16376,22868). All five match metal rings with scores of 0.756–0.919. Internal diffusion assignments remain provisional. MLCHA alone scores only 0.493 against the etched I3 template. Comparing the complete first-stage device rows and center strap directly against vertically reflected MLCLA gives 0.826 on native metal, 0.671 on 20× metal and 0.693 on etch. The unreflected controls score at most 0.274.

The [tbMLBuffers test](tb.sv) drives the extracted switches through all 896 directed single-bit transitions of the four flags, S, Z and ML2_return. It checks both flag polarities, the two stages on each branch, both selects and ML2_d. The load select is high for F and low S. The count select is low for F and high Z. These are settled logic checks, with no timing claim.

The first input of MLCF appears to come from [MLJR](#source-of-the-first-flag). The second [shares a track with the shift register](#shared-shift-and-counter-control). The second source is still open. The third appears to be [inverted Q1](#inverted-q1-and-two-open-q4-approaches) and the fourth may come from MLB2R. Both routes cross the obscured southern bus. The proposed NOR output F runs from (16183,22363) through the MLCI tap at (16183,22411) to MLCH at (16186,22946). MLCI drives the opposite polarity down the center of the strip. MLCL receives a second input from (15908,22659). The [MC1 trace](#two-registers-sharing-the-mbr-clock) lines up with this input. The [stain check](#s5-selects-the-counter-load) supports S5 as the source of S. Rows with F high and Z low are independent test settings. The proposed [E and S4 returns](#e-and-s4-at-the-count-gate) exclude them.

| F | S | Lowest lane Z | MLN_2 | MLN_3 | Predicted action |
| --- | --- | --- | --- | --- | --- |
| 0 | either | either | 0 | 1 | Feedback alone |
| 1 | 0 | 1 | 1 | 0 | Load the inverted four upper inputs and set both low registers |
| 1 | 1 | 1 | 0 | 0 | Set all six registers |
| 1 | 0 | 0 | 1 | 1 | Apply inverted load inputs as a mask to the upper feedback bits |
| 1 | 1 | 0 | 0 | 1 | Feedback alone |

**Lowest lane.** MLP at (16235,23378) matches inverter 01I3. Its drain at (16372,23400) runs to MLS at (16378,23438) with full support on both metal scans. The MLP and MLS window matches the MLCLA and MLCLB pair at 0.887, 0.823 and 0.853, and the reflected MLCHA and MLCHB pair at 0.886, 0.674 and 0.815. MLP's west-facing input passes 20 of 22 samples on etched row 8474. I found no clear contact where it approaches the MLX2 return at (16188,23415). The two wires remain separate. The etched scan shows a narrow stripe under the feedback wire. [MLFD](#how-the-sequencer-may-step-the-six-bit-counter) is the candidate source on a lower layer. MLP and MLS would preserve the input polarity on Z. MLT would supply its inverse to MLX2.

**Feedback simulation.** The [switch tests](test-results.txt) exercise 128 combinations at the selector and ML2N inputs, then connect the generated switches for the six feedback paths. With F low, the stored bits in order ML6R, ML4R, ML3R, ML1R, ML5R, ML2R hold when Z is high and decrement modulo 64 when Z is low. All 128 starting combinations and 128 consecutive alternating hold and decrement edges pass, including wraparound. Another 4,096 combinations exercise the alternate inputs with F high. Driving the shared clear from WAI gives the expected clear and release for all four pairs of WAI inputs. This behavior depends on the proposed XOR internals, gate assignments and polarities. It does not show that Z toggles on its own.

### Sixth register and the upper count bit

**The clock branch reaches ML6R.** The [register survey](evidence/sites.csv) places a reflected register at (14850,22412). All 34 landmarks match, and both feedback loops have over 97% support in the two metal images. The ring at (15264,23101) shares the ML5R clock line. The line from ML6N at (15265,20487) to the data contact at (15265,22946) passes 99.8% and 99.1% of the two metal tests. Neither scan supports extending it above ML6N. A second break separates it from the clock below.

**Which output feeds back?** The contact at (15472,22434) runs north to (15470,21891), where the arm turns west to MLX6. The break above that turn separates it from ML4R. The opposite contact at (15311,22528) runs south to (15313,24011) at the [western decoder](#counter-tests-behind-the-four-western-inputs). The upright MLX6 output turns north at (15402,21760) and reaches the fourth input of ML6N at (15402,20457). Two adjacent lines from (16069,20395) and (16115,20426) continue south to the second and third inputs of MLN. Both have over 99% support on both metal scans, with no support for the tested extensions north. The first input has a candidate source outside the bank.

**Load input from the east.** The line at (16022,20365) reaches (16020,19341) with full support in both metal scans and stops there. Its east arm crosses the top of the intervening logic, steps south near x 17042 and ends at (17269,19393). Etched row 7005 passes 325 of 355 samples, compared with fewer than 6% six rows either side. The step at etched x 6131 passes all 13 central samples. Row 7025 passes 69 of 70.

That last contact sits on the upper edge of [R17225_19383](evidence/registers.csv). Its two output contacts together match the complementary end of ML4R, ML6R and 01C1 at 0.753, 0.764 and 0.748. Applying the same comparison to the opposite end gives 0.663, 0.608 and 0.631. The [check](src/audit.py) uses 208 by 90 native pixels. Narrowing the window to 65 pixels reverses the preference in two cases. The complementary output is a plausible source. The model now tests ML6N_1 with the proposed MLA6R drain alongside an independently driven input test.

The same wire runs south to (16022,21226) with at least 99.7% support in both metal scans. A break separates it from ML2_q at y 21296. The east arm appears to pass under MLN_3 toward (16272,21498). A bright etched stripe at x 5796 clears the average of its two flanks along all 90 interior samples. The projected overlap alone cannot establish a via, so the two signals remain separate.

**A six-input zero test.** ML6K and ML6L resemble reflected three-input NOR gates. The [arm measurements](evidence/block-branches.csv) identify two groups of three. Each etched row beats both displaced rows six pixels away by at least 45 percentage points.

| Proposed gate | Input | Turn on 50× metal | Etched row | Samples passing |
| --- | --- | --- | --- | --- |
| ML6K | ML4_q | 15285,22175 | 8031 | 55/55 |
| ML6K | ML3_q | 15331,22208 | 8042 | 73/73 |
| ML6K | ML1_q | 15425,22240 | 8053 | 106/106 |
| ML6L | ML5_q | 15378,22309 | 8078 | 88/89 |
| ML6L | ML2_q | 15401,22340 | 8089 | 97/97 |
| ML6L | ML_z1 | 15356,22370 | 8101 | 81/81 |

The first four connect to existing output tracks. The two lower lanes approach MLZ4 from the west. The Z arm has a short offset from (15358,22683) toward (15330,22683). The vertical leg at etched x 5511 passes all 16 samples and the east arm at y 8229 passes all 64. The short top join and both connections inside MLZ4 are still inferred. The separate ML3R complementary output begins at (15358,22706).

The ML6L return is visible from (14808,22399) to (14807,22066). The ML6K return into ML6J and the ML6J to ML6V bridge follow the mirrored layout of the five-input detector. They are less certain. The [probe](evidence/feedback-probes.csv) at x 14884 entering MLX6 from below clears the flanks by 36 and 24 gray levels on metal but only 4 on the etch. The switch model tests the proposed connection from ML6V here.

**Clear remains provisional.** From (15407,23832) the control track reaches (15403,22868). The short step near x 15264 is inferred. Etched x 5472 supports the buried branch between the two register control arms on 91/107 rows, compared with at most 5/107 at nearby x 5470 and 5475.

At the bottom edge, the [proposed WAI path](#candidate-source-of-the-shared-control) continues from (14627,25230) down to y 25449, east to (19587,25459), then north to (19581,24979). The lower route has a bright stripe on etched row 9210. The westward return passes under a bond wire. In the 515-pixel interval between x 19581 and 19066, both metal scans support the outside portions to (19536,24979) and (19224,24984). Each visible portion clears both flanks on average in six successive windows. The middle 312 pixels remain unconfirmed. Etched row 9039 is brighter than the average of its flanks but rarely clears the lower flank alone. The crossing back up through the rail to ML2R is also weak, with only 27/40 samples passing at etched x 5813. The [ledger](ports.csv) groups ML_ctl with WAI conditionally. The simulation tests direct control separately from the WAI hypothesis.

### Four candidate parallel load registers

**The counter appears to load its upper four bits from a second register bank.** The proposed lanes in descending bit order are MLA6R, MLA4R, MLA3R and MLA1R. These names follow the destination cells, not literal bit numbers. The complemented outputs enter the four AOI22 gates. With the load arm enabled and the feedback arm disabled, the second inversion restores the original word and both low counter registers take a one.

| Source | Upper contact | Counter gate | Main uncertainty |
| --- | --- | --- | --- |
| MLA6R | 17269,19393 | ML6N | Short buried step and drain polarity as described above |
| MLA4R | 17866,19736 | MLN | Two rail crossings on the long northern route |
| MLA3R | 17820,20688 | ML3N | Approaches to rings at (16775,23748) and (16938,23748) |
| MLA1R | 17585,21636 | ML1N | Ring approaches at y 24264 and offset near y 23987 |

[Register landmarks](evidence/sites.csv) match at 33 of 34 sites or better for all four candidates. Both feedback paths in each register exceed 96% support on both metal scans. The [clock and control tracks](evidence/east-routes.csv) near x 17773 and 17796 exceed 98% on all nine segments. The two control arms at (17796,19851) and (17796,19867) are visible. All tested samples of their etched stripes at y 7187 and 7192 pass, against 15% and 23% on displaced rows. The single proposed contact joining the arms remains provisional. On the strongest fixed column through the middle 13 rows of the ring at (17796,19859), the minimum intensity is 105. Six nearby single contacts give 129–152, while two separated pairs give 65 and 68. The saved port anchor at (17796,19861) is the ring template position. The [southern taps](#the-third-branch-of-g) now suggest shared drivers with the counter. The [switch model](switches.sv) retains separate ports so both timing hypotheses can be tested.

**Checks on competing paths.** The route from MLA4R runs north, crosses west at y 18902 and returns south near x 15950. At the two rail crossings the etched image supports 38/46 and 52/61 rows. A 31-pixel interruption at x 16533 separates its south branch from the next return. Both metal scans also show a break between (17093,23965) and (17096,23987). At the lower turn of ML1N_1, the bright line bends from (16238,24574) to (16242,24590). Every row exceeds the flank average by at least 97.5 levels at 50× and 124 at 20×. The [audit](src/audit.py) measures this short bend without trimming its ends.

The two interior paths share a stepped shape. A 201 by 60 pixel strip centered near (16860,23748) matches seven more locations with correlation above 0.89. Moving the comparison 21 pixels above or below gives less than 0.12. This identifies a repeated layout. A direct test between the rings favors a bend seven pixels north. At (16855,23741) and (16858,24257), respectively, 50 and 49 of 55 samples exceed the flank average by 20 levels. Straight through the ring rows only 6 and 9 pass. In the second metal scan the corresponding stripes pass 17/20 and 18/20. Both scans lose contrast near the same eastern notch, at x 16862 and 16865 in the native image and x 6069 in the second. The paired dips are consistent with metal crossing a lower stripe. The unresolved portions are the approaches to the contacts on the two sides.

**How the crossings were checked.** In the native scan both dips flank a bright plateau. Between them the etched scan shows a vertical stripe near x 6062 at y 8590 and 8777. Along the proposed metal, 33-pixel profiles at (16854,23741) and (16856,24257) correlate at 0.811–0.957 with 14 neighboring tracks crossing the same two rows. Four separate breaks at (17095,23976), (17724,22134), (16533,23202) and (18215,20673) score at most 0.182. Eleven comparisons in the second metal scan give 0.696–0.866. All four sloping sides stay bright along their length. The [branch table](evidence/block-branches.csv) preserves the straight comparison and gives the six points of each supported middle section in `visiblePath50`. Only the approaches between those points and the outer rings remain dashed. The comparisons support the route geometry but leave the electrical connections at the rings conditional.

Small output-pair windows also give mixed polarity results for MLA3R and MLA1R. Including both drivers gives correlations of 0.859 and 0.848 against MLA4R, compared with 0.202 and 0.206 for the reflected alternative. One site in the MLA3R high buffer is weak.

#### Gate pairs feeding the load registers

**The fourth data wire comes from below.** The contact at (17724,22146) leads to (17726,22440). All sampled rows pass in both metal images. From the lower contact toward MLA1Y, six consecutive crossings exceed the flank average by over 50 levels on both scans. The stripe at y 8122 passes all 51 etched samples. None of the twelve nearby rows from y 8116 to 8128 pass all 51. The line at y 21813 that appeared to be its northern continuation is a separate wire. It turns east from (17724,22122) to (17748,22125) and continues south to (17750,22968). The bend beats its flanks by at least 82 gray levels on the native image. Both metal scans show zero support for a direct continuation across the 24-pixel interval between the bend and the D contact. The [route table](evidence/east-routes.csv) identifies the other line as MLA_side, now traced to [MLG3A input 4](#eight-stages-and-the-sequencer-start-input).

All four inputs now have a candidate AOI22 and inverter pair. The [gate arms](evidence/block-branches.csv) show two shared tracks, L near x 17680 and R near x 17703. The top three pairs implement `(first & L) | (last & R)` under the proposed wiring. With L alone high, MLA4R can shift into MLA6R and MLA1R into MLA3R. Driving both high in isolation combines inputs. The [proposed return](#how-the-shift-and-parallel-controls-interact) rules out that combination in settled logic.

| Destination | AOI22 to inverter | Inverter output to D | First input |
| --- | --- | --- | --- |
| MLA6R | 18052,19550 | (17656,19496) to (17656,19915) | MLA4R high at (17749,19829) |
| MLA4R | 18053,20526 | (17867,20471) to (17866,20246) | Proposed MLA4F output via (17864,22054) |
| MLA3R | 18053,21476 | (17867,21421) to (17866,21197) | MLA1R high at (17725,21728) |
| MLA1R | 18052,22496 | (17726,22440) to (17724,22146) | Proposed MLA1I output at (18212,22348) |

**The lowest of these four selectors uses a separate enable.** Its second input S at (17726,22565) runs to the proposed inverter MLA1B at (17726,23328). The vertical run stops there and the arm continues east to a proposed NAND driver. The 210-pixel interval to the next turn has zero support in both images. The opposite contact at (17703,23299) follows R to input 3 of all four gates. The 04G06 layout with its output above the gate scores 0.846, 0.606 and 0.764 on native metal, second metal and etch. The opposite orientation scores 0.180, 0.362 and 0.295. This favors `R = ~S`. The separate return predicts L differs from S when J is high and k0 is low.

**Possible pin 11 input.** The line behind MLA1I reaches an outer receiver between the proposed pin 10 and 12 structures. The [board drawing](../references/pif/board-u6.png) labels pin 11 ADR PIF. The [saved pinout](../references/pif/pif-nus.html#Pinout) calls it PChCmd, the serial command input. The die assignment follows pad order. No package connection or protocol timing was measured.

| From MLA1I toward the rim | Native metal coordinates | Evidence |
| --- | --- | --- |
| Northern approach | (18189,22380) up to (18189,19378), west to (18136,19378) | The short west turn overlaps a lower conductor. The 50× trace passes but only 1 of 11 samples passes on 20×. This is the weakest join. |
| Between A6 and A4 | (18136,19294) to (18140,18833), then east to (20249,18834) | 138 of 148 samples pass at etched x 6526. Contact pairing beneath the supply remains conditional. |
| Upper channel | (20249,17222) through (20711,17216) to (22147,17220) | At etched row 6229 the lower stripe passes 152 of 166 samples. |
| Eastbound jog | (22148,17842) to (23563,17844), down to (23563,17937) and on to (29587,17950) | The first section after the jog has weaker 20× contrast. The long horizontal is one pitch below the PSQ_first line. |
| Perimeter | (29587,17950) to (29586,27293), then (29834,27295) | The rightmost lane passes over 99% of fixed native cuts in each section after accounting for a common image seam. Controls 11 pixels away pass below 4%. |

The [two modeled stages](devices.csv) are WIS and WID. The end windows favor the reflected order of the adjacent pin 12 pair. WID barely distinguishes the two orders on the lower magnification metal (0.495 versus 0.493). Its additional contact at y 26831 is grouped with the inner bank. The model uses one effective p and n switch per stage. The assignment of the supplies and the number of parallel devices are provisional. The model starts at the outer sense line, with no assertion of a bonded connection.

The [switch traversal](src/audit.py) checks all eight combinations of sense, S and the alternative MXA1 input. The [clocked bench](tb.sv) drives the receiver ahead of the four source selectors through 4,096 settings. When S is high the predicted first register input is the inverse of sense, otherwise it follows MXA1. This is the bit that reaches counter bit 2 on parallel load. With the serial path enabled, driving the inverted bits of each byte most significant first reproduced all 256 bytes across the eight stages. The test drives the select and clock levels explicitly.

MLA1I appears to invert the line at x 18189. The line enters at (18189,22380). Its proposed output goes south at x 18212, then continues on x 18191 toward (18191,22534). The transition between y 22396 and 22410 remains inferred at the crossing with L. With that interpretation the first register selects the inverted northern input when S is high. Otherwise it takes the line from (17563,19279) to (17564,22626). This latter run passes all native and 99.4% of second-metal samples. A break separates it from the MLA3R return farther south.

Both adjacent shift wires have full 50× support and over 97% at 20×. The first input of MLA4A runs from (17750,20541) through the relay to the proposed MLA4F output at (17866,23089). Its fourth input turns north at (18215,20657). The MH6R line begins on the same x coordinate at y 20690. The 33-pixel interval between them has zero support on both metal scans, so these nets stay separate. The first two arms of MLA4A still have unresolved offsets near their gate stripes.

#### Conditional four-bit shift path

The connection between the two pairs of registers appears to pass through two NAND gates. Under the proposed terminal assignments, MLA4K produces `~(k0 & k1 & k2)` and MLA4F combines that with the low output of MLA3R. This gives `MLA4_first = Q3 | (k0 & k1 & k2)`.

| Assumed controls | Result on the next source clock |
| --- | --- |
| S and L high, any k input low | The inverted northern bit enters MLA1R. The previous bits move from MLA1R to MLA3R, MLA3R to MLA4R and MLA4R to MLA6R. |
| S and L high, all k inputs high | MLA4R takes a one regardless of MLA3R. The other three transfers are unchanged. |
| S and L low | The four registers capture their respective last inputs in parallel if R is the complement of S. |

The photos support a long return from MLA3R at (17820,20688) to (17820,23068). The proposed path back to MLA4A has at least 98.7% support on both vertical legs in both metal images. The short relay at y 22054 is weaker, with 89.6% and 50% support. At y 7983 the etched stripe scores 92% against 56% on a displaced line. The short central metal between (18036,23123) and (18035,23176) passes every sampled row on both scans.

**The main ambiguity is which contact drives the wire.** The reflected NAND2 at (17912,23052) matches 01A3 better than the opposite orientation on all three scans. The west side matches both an input at PHWT and a drain at PWQ0A with correlations of 0.911 and 0.934. Reversing them vertically gives 0.353 and 0.423. The upper landing is 16 pixels below the top, close to PHWT's input at 15. The lower one at 37 is closer to PWQ0A's drain at 31. This favors the proposed assignment, but the window similarity alone cannot prove direction. The reflected NAND3 at (17912,23164) matches 01B1a with scores of 0.896, 0.827 and 0.755 against 0.450, 0.384 and 0.366 reversed.

The [three control tracks](evidence/east-routes.csv) each pass at least 97% of sampled rows on both scans. Follow k0 from (17865,23206) south through (17865,23422) to (17866,23468), k1 from (17610,23236) north to the west turn at (17610,22998) and k2 from (18207,23268) south through (18208,23466) to a tap at (18212,25175). The 115 pixels immediately north of k2 show no continuation. The proposed NOR driver of k0 appears to [combine E and S4](#e-and-s4-at-the-count-gate). The [western F return](#the-western-return-from-f) appears to supply k1. The source of k2 and the combinations that occur on silicon remain open.

**What the tests establish.** The [switch tests](tb.sv) run all 256 ordered pairs of four-bit words through the source and counter clocks, including a decrement after loading. A second check covers 2,048 settings with MLA1R D and R independently driven. A third connects the proposed inverters and fourth pair, checks all 4,096 settings of the four previous bits and eight external inputs, captures the result and loads the six counter registers. A fourth check connects both NAND gates, exercises 16,384 settings and shifts each of the 16 words in most significant bit first over four clock edges. A separate load transfers each word into the upper counter bits with both low bits set. The tests verify the consequences of the proposed connections. They cannot establish hidden joins.

#### Shared shift and counter control

**A bit can be forced into the shift register before it is loaded into the counter.** The third MLA4K input, k2, appears to share a wire with MLCF input 2. When all three k inputs are high, the proposed shift path puts a one into MLA4R. The same high k2 makes the four-input NOR output low, selecting feedback for the counter. A later load can transfer the altered word. The photos do not establish which events drive these clocks.

The [port ledger](ports.csv) uses `east/ML_flag2` for both observations while retaining the local `MLA4_k2` label. Both are inputs. Merging their nets adds no driver. The join lies entirely west of the bond shadow.

| Path from the contact | Observations in the 50× and 20× metal scans |
| --- | --- |
| MLCF.in2 (15974,22286) to (15983,24854) | 99.2% and 98.1% support. The separate line to the north stops at y 21813. Only 4.6% and 3.5% support a continuation across that gap. |
| (15984,25170) to (18212,25175) | 99.8% and 99.9% across 2,228 pixels. The tap matches the western landing at 0.847 and 0.834 correlation. Six neighboring rows score below 0.57 in each image. |
| MLA4K.in3 (18207,23268) through (18208,23466) to (18212,24857) | The longer section passes all native samples and 98.3% on the second scan. |

The two short underpasses between those metal runs are visible after etching. The center exceeds the average of the two edges by more than ten intensity levels on 102 of 106 rows at x 5746 and 105 of 107 at x 6551. The [scan audit](src/audit.py) also compares each edge separately. These underpasses are shown solid.

**Other control branches.** Input 1 runs north past (16624,21816) to (16625,19398). Both east-facing arms have visible etched stripes, with a weaker metal approach at y 21816. Inputs 3 and 4 descend separately to (16632,24854) and (16609,24855). The [lower tracks](evidence/block-branches.csv) for 2, 3 and 4 appear again on the east side at (20082,25165), (20012,25116) and (19966,25093). All exposed horizontal runs pass more than 98% of samples on each scan. The bond crosses the three tracks diagonally. The eastern arms reach the vicinity of x 19685 at y 24589, 24743 and 24527 respectively. The [southern selector](#q2-selects-between-two-southern-inputs) gives input 4 a possible source in MLB2R. Inputs 2 and 3 remain open.

**Where the visible metal ends.** The [branch table](evidence/block-branches.csv) retains the full x 18930–19565 measurements. For the three bond crossings, `visiblePath50` gives the last clear points on either side. The [audit](src/audit.py) divides each approach into six equal sections. The stripe exceeds the brighter of its two flanks by over 20 grayscale levels on average in every section on both photographs. The map draws the approaches solid. Only the intervening sections remain dashed. The proposed joins follow lane order.

| Flag | West limit at 50× | East limit at 50× | Unresolved width | Raw 20× rows west / east |
| --- | --- | --- | --- | --- |
| 2 | (19050,25169) | (19470,25166) | 420 px | 9088 / 9087 |
| 3 | (19120,25122) | (19470,25118) | 350 px | 9072 / 9071 |
| 4 | (19140,25098) | (19490,25095) | 350 px | 9064 / 9063 |

The apparently high 20× support across flag 2 includes glare on the bond. The etched image lacks the horizontal metal in the gap. These measurements establish the approaches only.

**Independent circuit check.** The earlier 16,384 settings exercise independent ports. The [shared-line test](tb.sv) drives the two inputs together for 4,096 combinations of the stored word, four flags, two other k inputs, southern control and lowest bit. It checks the shift, the counter response and a later load without another shift. Driving the isolated k2 input to the opposite level changes the predicted transfer bit in 512 cases. Those differences distinguish the models. The evidence for choosing the shared version comes from the photographs.

#### One wire controls both the override and parallel inputs

**The proposed NOR output k0 allows two actions.** It can enable the forced one at MLA4R and it can let the four parallel inputs through. Either high NOR input disables both actions. A serial shift still requires L. The two actions also depend on different additional inputs.

| Observed path | Proposed function |
| --- | --- |
| MLA4O to MLA4K input 1 and MLA4J input 2 | `k0 = NOR(o1, o2)` |
| MLJX through MLJY and MLJZ to MLA4J input 1 | `J = ~(j1 & j2 & j3)` |
| MLA4J to MLA1A and MLA1B | `S = ~(k0 & J)` |
| MLA1B to the four parallel gates | `R = k0 & J` |
| MLA4K through MLA4F | A forced one can reach MLA4R when `L & k0 & k1 & k2` is high. |

**Physical evidence for k0.** The [vertical measurements](evidence/east-routes.csv) show one wire from (17865,23206) through (17865,23422) to (17866,23468). Both metal photographs support every sample on the last 46 pixels. Continuing south gives 0% and 1.9% support. At the three contacts, the [horizontal measurements](evidence/block-branches.csv) compare the same 20 etched columns from x 6428 through 6447. The center is darker than both flanks by over ten intensity levels at 20, 17 and 17 columns respectively. These three short arms and the connecting wire are solid on the map. The lower contact is ten pixels below the top of the NOR, matching two western output contacts on EE1B and EW1B. Their contact windows score 0.906 and 0.859 against 0.227 and 0.246 when reversed. The drain assignment remains an interpretation.

**Sources of the NOR inputs.** Trace o1 from (17609,23500) via y 23724 to (16649,23148). Trace o2 from (17842,23522) via the third lane near y 24002 and the 1,146-pixel northbound run to (16649,23117). The native scan shows a break between these last two contacts. The lower-resolution image is ambiguous over those 31 pixels. The lower arm heads west, while the upper arm appears to head east. The proposed shortcut from (16579,23117) to the upper contact has just 2% native support. The [proposed drivers](#e-and-s4-at-the-count-gate) are MLB0R.lo and MLS4R.lo. Several short turns remain uncertain.

**Eastern driver of J.** The 1,130-pixel line above MH4R runs from (18229,23014) to (19359,23013) with 96% and 69% metal support and 93% etched support. It turns south to (19359,23204), then east to (19779,23201) and south to the proposed MLJZ output at (19780,23470). The direct path from (19359,23204) down to MLJX input 2 at (19359,23320) fails every sample on both scans. MLJI taps J at (19780,23532) and appears to send its complement west via (19428,23375). J itself continues south at least to y 24032.

The two inverter stages MLJY and MLJZ together match MLCLA and MLCLB at 0.716, 0.748 and 0.805 across the native, second metal and etched views. The reversed pair scores 0.406, 0.510 and 0.492. The original ring-to-ring line at x 19616 scored only 38% on the registered 20× view. The actual short stem is five pixels west, at x 19611. Its fixed center clears both flanks on all 27 interior rows at 50×, ten rows at raw x 7064 and eight at etched x 7058. The displaced columns give zero hits. MLJZ_n1 still has weak contrast.

**Electrical checks.** The [switch tests](tb.sv) first drive J independently. They check the result against a direct expression for the four captured bits and a later counter load for all 32,768 combinations of the old word and eleven inputs. There are 1,024 settings with both R and the override request high. The count describes the chosen stimuli. The frequency on silicon is unknown.

A second test connects the eastern driver and varies the three MLJX inputs, both NOR inputs, k1, k2, L and the old word. All 4,096 captures and delayed counter loads match the expected values. With the parallel bit held high and the inverted northern input low, substituting the complement of J changes the predicted low bit in 1,024 cases. These [simulation results](test-results.txt) distinguish the two interpretations. They cannot resolve the physical buffer connection.

#### How the third input selects a parallel load

**MLJT appears to supply j3.** Its output at (19428,23136) runs 215 pixels to (19429,23351) at MLJX. Both metal scans support every sampled row. They show no continuation to the contact above at y 23074 or below at y 23375. The contact and cell edge match PWQ0A at 0.876 versus 0.460 reflected. At etched row 8375, 20 of the 22 columns from x 6990 through 7011 are darker than both flanks by over ten levels. The short output arm passes the same check as the k0 arms.

| Proposed cells | Signal | Evidence and limits |
| --- | --- | --- |
| MLJU → MLJV → MLJT | `u = ~(a & h)`, then `v = ~u` | U runs from (19428,22911) to (19429,23074). The central V strap runs from (19617,23061) to (19617,23099). The U drain is offset from the line between ring centers. The bright arm at y 22904 matches row 8269 at 20× and 8287 on the etch. |
| MLJD and MLJU | `d = ~(b & h)` | The etched return at x 6913 links rows 8276 and 8301. The native arms turn at x 19220. Both approach a common gate stripe near (19552,22935). The shared input is inferred. MLJU_p1 has weak metal contrast. D stops short of the MH wire at x 19359 between y 22472 and 22503. |
| MLJN → MLJW | `n = ~(e \| f)`, then `w = ~(g & n)` | From (19313,23947) the raw output runs 317 pixels north to the lower JW input. Both metal views show the full run and a break to the upper input at y 23583. The NOR contact side matches MLA4O, EW1B and EE1B at 0.820 to 0.865 against 0.484 to 0.530 reflected. |
| MLJN → MLJP → MLJQ | `c = n` if both inverter connections hold | The straight-line test from (19616,24055) to (19623,24091) scores only 58% and 63%. The offset contact matches two other buffers in all three views. |
| MLJQ → MLJR and MLJT | `r = ~c`, `j3 = ~(v & c)` | The buffered line runs from (19386,24129) via (19382,23886) to (19382,23167). Both stretches have over 99% support on both metal scans. |

**Two alignment checks.** A narrow crop on the B wire near x 20012 picked the next lane east. A wider window includes the cell edges. At raw 20× x 7209, all 64 rows from 8486 through 8549 exceed both flanks by at least 91 levels. The adjacent lane at x 7217 breaks between two contacts. The upper j1 run also needed a wider alignment. Where a stain hides j1 at native y 22575–22610, raw 20× columns 7141 and 7142 show an uninterrupted line across rows 8128–8179. The [audit](src/audit.py) checks those rows directly.

**Effect on the register.** With the proposed buffers, `J = ~j1 | ~j2 | (a & h & ~e & ~f)`. If k0 is low the parallel inputs are blocked. If k0 is high and either j1 or j2 is low they are enabled regardless of the new branch. With all three high, a and h must be high and e and f low. The [test](tb.sv) drives eight independent input bits and all sixteen initial words, with shifting and the override disabled. All 4,096 captures and later counter loads agree with the reduced expression. Reversing C changes the predicted selection in 256 cases. The simulation tests the logic of the proposed connections. It cannot settle the short straps or establish which inputs can occur together on hardware.

#### How the other two inputs select a parallel load

**The first input appears to be a buffered copy of W.** The drain arm at (19506,23607) runs east to x 19610, then south to the MLJF input ring at y 23686. The inverter pair MLJF and MLJG matches MLJY and MLJZ at 0.853 on native metal, against 0.311 reversed. The pair also matches MLJP and MLJQ at 0.874 on 20× metal and 0.830 after etching, against 0.442 and 0.413 reversed. The short connection from (19610,23714) to (19616,23749) scores 61% and 78% on the straight-line test. The interpretation `j1 = w = ~(g & n)` depends on that connection.

**Rechecking the two short contacts.** MLJP → MLJQ and MLJF → MLJG have the same offset between a bright stem and the center of the next ring. On the original 50× scan the stems are at x 19616 and 19610, while the rings are six or seven pixels east. Comparing just the contact region with MLTI → MLTG and MLCLA → MLCLB gives correlations above 0.95 on native metal, 0.90 on the second metal scan and 0.79 on the etch. The dim interval alone, measured over 29 × 17 native pixels or 11 × 7 lower-resolution pixels with no realignment, scores above 0.91, 0.88 and 0.76 respectively. Reversed and sideways displaced controls stay below 0.54. The [route table](evidence/east-routes.csv) retains both the straight-line and contact measurements. These two shapes now have solid traces. The separate MLJY → MLJZ contact farther north has a measured offset of five pixels.

**From MLJG to MLJX.** The drain and turn at (19688,23793) and (19827,23788) match the contact template at 0.929 and 0.938. Interpolating directly between them gives just 55% support on the 20× scan. The horizontal stripe crosses the rail and three narrower lines at native x 19717, 19756, 19780 and 19803. At y 23788 the signal beats both flanks by over 50 intensity levels at all four crossings. The same holds at raw 20× row 8590 and x 7103, 7117, 7125 and 7133. The etched stripe at y 8610 passes 26 of 29 samples against at most two on either displaced row. Both metal scans support every sample north along x 19827 to MLJX input 1 at y 23285. The map shows this arm and the 503-pixel run solid.

The line extends south at least to y 24032 and north through (19831,20420) to y 19361. The next 71 pixels toward y 19290 have gaps of 49 and 51 samples. The apparent west arm at y 20420 scores 92% and 73% across the two metal views. The etched scan shows a bend before the J1 contact. The [three-selector model](#three-selectors-between-the-registers) follows that bend to a separate control at (19924,20442).

**The second input appears to combine two conditions.** MLJL and MLJM look like opposed NOR gates. Each output leads to a different group of three inputs on MLJB. The etched image of the six-input AOI33 and its inverter MLJK near (7014,8847) matches the exposed PH1U and PH1B pair near (8694,7495) at 0.839 against 0.270 reversed. The following NAND2 at (19473,24695) matches A3 on the etch at 0.726 against 0.332 reversed. Metal scores fall to 0.277 and 0.227 under the bond. MLJB_n5 and MLJO_p1 have weak contrast.

| Proposed path | Observation |
| --- | --- |
| MLJL → MLJB input 1 | The run from (19432,24298) to (19432,24468) has 94% and 93% support, with a short loss of contrast near y 24342. Fixed centers x 19432 and x 6997 clear the mean of their flanks by at least 5.5 and 10.5 levels across 146 native and 53 raw rows. None of the four displaced checks gives a positive sample. At its northern extension the 77-pixel arm toward MLJW scores only 49% and 35%. The two outputs remain separate. |
| MLJM → MLJB input 4 | From (19247,24430) the wire turns east at (19248,24530), then south at x 19430 and east at y 24559. The etch shows the bend at x 6991 between rows 8876 and 8888. Neither metal scan supports the apparent vertical shortcut between inputs 1 and 4 over 45 samples. |
| MLJK → MLJO input 1 | The bond hides the metal from (19615,24677) to (19614,24720). The etched tab at x 7057 leads into a dark line at x 7056. All 12 rows beat both flanks by at least 16 levels before the bright contact at y 8945. The full window matches three exposed top-fed NAND entries at 0.855–0.882 and four side-fed examples at 0.078–0.307. The [audit](src/audit.py) checks the tab and both entry windows. The map shows the etched route solid. The buried contact remains inferred. |
| MLJO → MLJX input 2 | At (19363,24754), the east-facing arm passes all 33 samples at etched y 8960. Metal support is only 64% and 70% near the bond. The run north to (19359,23320) passes over 98% on both scans. |

The contacts at (19969,24527), (20085,24589) and (20015,24743) are proposed loads on flags 4, 2 and 3 respectively. All three crossings under the bond remain conditional. [Q2 reaches the eastern end of flag 4](#q2-selects-between-two-southern-inputs). The eastern tap at (19922,24340) appears to extend the [second stripe of MLJL](#the-first-selector-bit-also-controls-two-nor-gates) west to y 24352. The etched view carries MLJM’s upper input through the weak metal interval. Its lower arm steps north near x 19420.

**Predicted behavior.** With the proposed buffers and the three lower tracks in lane order, the four parallel inputs are enabled when `k0 & J` is high.

```
n   = ~(e | f)
m0  = ~(l0 | l1)
m1  = ~(l2 | l3)
sum = (m0 & s0 & flag4) | (m1 & flag2 & s1)
j2  = ~(flag3 & sum)
J   = (n & (g | (a & h))) | (flag3 & sum)
```

To isolate the J network, the [switch test](tb.sv) drives 15 independent bits, holds k0 high and forces shifting and override off. The initial word shares the four NOR inputs in this test. All 32,768 captures and subsequent counter loads agree with the expression, with 6,794 parallel enables. Omitting the southern term changes 1,674 selections. Swapping flags 2 and 4 changes 1,512. Omitting W changes 2,886. These are differences between hypotheses under test stimuli. The test cannot establish which wires cross the shadow.

#### How the shift and parallel controls interact

**One proposed return selects the three upper shift inputs.** MLJI appears to drive L at MLA3A, MLA4A and MLA6A. The [connection table](connections.csv) joins the observed MLA_left line to MLJ_inv. This predicts `L = ~J` and `R = k0 & J`, so L and R cannot both be high after settling. The lowest bit has a different enable, `S = ~R`.

| J | k0 | Upper three registers on capture | MLA1R |
| --- | --- | --- | --- |
| 0 | either | Shift the previous three lower bits. Force MLA4R high if all three k inputs are high. | Inverted northern bit |
| 1 | 1 | Load the three parallel inputs | Parallel bit |
| 1 | 0 | All three capture zero | Inverted northern bit |

**The physical distinction from J.** From (19429,23506), follow the contact at (19428,23375) west to (19305,23375). The lower track turns north here, east of the long L1 track near x 19290. At etched x 6947 all 44 rows from 8415 through 8458 are darker than the average of their flanks by over ten levels. At x 6941 none pass. The west arm from (19305,23242) reaches a ring at (18778,23242). Native support is 94.5% and etched support is 90.4%, against 24.6% on the stronger displaced row. The line rises to (18778,22989).

The proposed path steps through y 22998 and y 22983. The central etched stripe at y 8324 has a strong neighbor, so the two steps and the assignment across the rail remain conditional. The two rings at (18230,22983) and (18229,23014) score 0.940 and 0.942. Between them only 0% and 14% of samples pass on the two metal images. The lower ring takes J south. The upper one goes north to (18230,22431) with 100% and 99.6% support. The bend east is visible on both metal photographs and the etch. The last approach to the L contact at (18252,22410) remains uncertain.

**Circuit check.** The [switch tests](tb.sv) exercise all old words, the three MLJX inputs, both NOR inputs, k1, k2, the northern bit and the three upper parallel bits. The parallel low bit follows the previous high bit in this check. All 32,768 captures and subsequent six-bit loads match the table. The 4,096 shifts include 128 changed bits from the override. There are 7,168 parallel loads and 21,504 captures with the upper three cleared. Substituting S for L changes 18,816 predicted words. Substituting J changes 26,828. These comparisons show why the return matters. They cannot resolve the two physical steps or establish operating frequencies.

#### The upper L3 tap and the D return

The proposed MLJH and MLJA pair predicts `dec = E | ~F | D` with the [E branch](#the-candidate-terminal-gate). This output goes low only in phase EF = 01 with the three Gray bits at 001. The proposed [MJ feedback path](#the-mj-feedback-path) uses this signal at MLHJN. The [cell fits](evidence/east-cells.csv) favor a three-input NOR at (18848,20973) with an inverter above it. The complete pair matches PH4I and PH4N at 0.875 on native metal, 0.796 on the second metal scan and 0.805 on the etched image. Reflected scores are 0.188, 0.363 and 0.221. The shared contact at (18994,20978) is inferred. The three input turns are one pitch apart vertically.

| Input | Trace in native coordinates | Check |
| --- | --- | --- |
| top | (19313,20779) through (19313,21003) to (19312,21953) | Both runs pass every sample on both metal scans. A gap of 277 sampled rows separates the lower end from the MLJW input g at y 22247. |
| l3 | (19268,19307) south through (19266,20810), (19266,21034) and (19264,21636) to (19271,24406) | The middle branch meets MLJH. All 57 etched columns at y 7615 beat both flanks. The upper tap reaches MLNC. The lower arm to MLJM steps north near x 19420. |
| d | (19382,21065) through (19381,22070) to (19382,22488), then (19359,22503) to MLJD at (19359,22989) | The first two runs have at least 99.7% support on each scan. The diagonal is tentative. The straight continuation toward (19359,22472) fails on both metal scans. |

**Why the neighboring track matters.** The line from (19404,21783) steps west at y 22519 to x 19382, then back east at y 23145 to x 19405. It appears to be l0. It continues south to MLJL input 1 at (19409,24330). The upper bend exceeds 150 gray levels across all 24 native columns and 110 across ten raw 20× columns. The lower bend exceeds 170 and 180 respectively. Two short intervals cross the routes from H and D. The [fixed measurements](evidence/east-routes.csv) now support continuity through both.

At y 22866–22888 the center of L0 is brighter than the average of its flanks by at least 12.5 levels on all 23 native rows and 6.5 on all nine 20× rows. The parallel U wire at x 19428 also clears this test on 97 native and 35 raw rows. The minimum differences are 7.5 and 13. Moving the center one flank in either direction gives no positive samples on either wire. At both crossings of the H8 qualifier and both crossings of the H line, 21 × 21 patches match the nearby plain crossings at (19290,22888) and (19313,22888) above 0.94. Neither the qualifier turn nor the U contact at (19428,22911) scores above 0.42. The corresponding 9 × 9 tests on raw metal give above 0.78 versus below 0.63. This argues against a tap here. A connection inside MLJU remains possible.

At y 22989–23013 three native rows on L0 have less contrast. The minimum falls to three levels, but the center stays brighter than its flanks on average throughout both images. I compared the darkest part at (19382,23001) against MJX at (19221,20460) and the counter control at (15408,23951). Both pass beside a pair of opposed contacts. Using only the central 15 × 19 pixels, the matches are 0.883 and 0.836. On the 20× scan the corresponding 5 × 7 patch gives 0.898 and 0.863. Neither of the nearby breaks below exceeds 0.674. The [audit](src/audit.py) repeats the comparison with longer strips. This supports the physical route, with less confidence than at H.

The tempting straight continuation into MLJT input 2 at (19382,23167) is a different signal, c. On the native image at y 23153 the lane at x 19382 drops below 65 while the bright stripe continues to the east. Both metal scans show a gap between the bend and the c contact. At x 19405 both scans also show a gap from y 23114 to 23145. The [audit](src/audit.py) checks both breaks, both bends and the D arm separately. In 512 simulated combinations of the six southern gate inputs, top, l3 and l0, substituting c for d changes 80 results and substituting l0 changes 64.

**Additional branches.** The second MLJL input reaches MLNC at (19290,20750). Both metal scans show a break toward (19291,20657). The first MLJM input continues through the shadow to the [first selector bit](#the-first-selector-bit-also-controls-two-nor-gates). The MLJW input g branches west at (19313,22843) and east at (19312,22247). No driver is assigned from an arm ending inside a cell window alone.

#### Two registers feeding the J controls

**Two stored bits can explain four of the J inputs.** MLB0R and MLB3R match the reflected C1 register layout. Both have at least 33 of 34 [landmarks](evidence/sites.csv) above 0.65 correlation. Each has two [feedback loops](evidence/dual-loops.csv) with more than 98% support in both metal scans. The drain polarities below follow the C1 model. The two numbers in the names refer to the L0 and L3 lines, not a known bit order.

| Register and output | Turn on the 50× scan | Proposed loads |
|---|---|---|
| MLB0R true, E | (19898,20817) | MLJN input 1, MLB0A inputs 2 and 5, MLBU input 2, MLJH input 1, MLNC input 3 and possibly MLB3A input 1 |
| MLB0R complement, L0 | (19406,20727) | MLB4 input 1 and MLJL input 1 via the two lane changes |
| MLB3R true, F | (19810,19457) | MLB4 input 2, MLBU input 3, MLB3A input 4 and possibly MLJN input 2 |
| MLB3R complement, L3 | (19268,19361) | MLNC input 4, MLJH input 2, MLB0A input 4 and MLJM input 2 |

The control track runs down x 20159–20153. Both registers have a master and a slave arm on it. The upper slave arm is faint in the native scan. The neighboring clock track runs from (20179,20071) to (20177,21420). Both upper-metal views also contain long parallel stripes here. On the exposed layer the two clock arms step at x 7246 and x 7137 with median contrasts of 58 and 30.75. The aligned data turn at (20182,19875) is separated from the clock by gaps of at least 91 sampled rows. The [southern tracks](#shared-timing-for-the-byte-and-the-sequencer) suggest WAI and MK_d as the common drivers.

**Where the traces are reliable.** The [route table](evidence/east-routes.csv) splits F at two obstructions along x 19804. The tap to MLB4 lies above both. From y 23169 to 23233, the narrow track stays visible beside two contacts. The fixed center clears both edges in 58 of 64 native rows and all 25 raw rows at x 7133, y 8365–8389. Moving either way by one edge width gives no hits on either scan. The minimum smoothed margins of 3.13 and 10.00 gray levels support the lower crossing. The native margin and median exceed both maxima from 435 gap controls. In the stained section from y 22455 to 22654 the same test fails on both photographs. Only the approaches to y 22566 and from y 22641 are solid. The 75 pixels between them still lack a clear trace. E reaches MLJN without either obstruction. The 20× crops of E and the next control at x 19943 originally aligned to the same repeated stripe. Registering short bands against nearby gate edges separated those tracks and resolved an older apparent break on the clock return at x 15999. The [audit](src/audit.py) also checks the fixed approach rows of five [short branches](evidence/block-branches.csv) against blank rows in all three images. A visible branch can still have an uncertain assignment inside a gate.

**What the bits do in the model.** MLJN detects both stored bits low. MLJL requires E and S4 high. MLJM requires F high and S4 low. If the proposed connections hold, the local and southern terms of J cannot be active together. The reflected NOR4 at (19473,21734) appears to require E high, F low, T low and G high. Its fourth input follows the [complement of the eighth shift bit](#a-second-candidate-falling-edge-detector-above-the-latches). Its output runs down x 19427 from y 21753 to 22193, isolated by gaps of 285 and 231 rows. The west input at (19243,21860) remains separate from the counter wire MLB_w.

**Two adjacent NOR gates.** The third input of MLB5 at (19471,22101) appears to take the MLB4 output at (19427,22193). The short arm is weak in the etched view. Between its contact and the rail, 29 of 29 native columns and eight of twelve raw columns clear both flanks by ten levels. Moving one edge width either way gives zero. The rail entrance matches the third input of MLB6 at 0.950, 0.935 and 0.863 on the two metal images and the etched image. Reflected comparisons remain below 0.60 and shifted windows below 0.40. The first input leaves (19242,22131) and runs south to (19244,22711). A gap of 160 sampled rows separates the next turn. The fourth input to MLB4 runs south from (19245,19307) to (19243,21860). Two breaks of 19 and 16 sampled rows in both metal scans separate these signals from an intervening bend visible at x 6924 on the etched image.

The other measured branch at (19381,22070) taps D on its way from MLJD to MLJH. Across 512 patterns, connecting the middle input to MLB2 changes 120 results compared with an independent input. Extending the west wire across both gaps also changes 120. The [drain comparison](#how-the-selector-and-the-nor-gates-write-e) supports the first connection. The measured breaks rule against the second.

**Lower data path.** MLB0A matches the six-input 04M5 layout. The [device model](devices.csv) places the n-side gates in order 1 through 6 and the p-side gates in order 1, 6, 3, 4, 5, 2. A central contact at (19611,21490) leads to the proposed inverter MLB0I. Its output reaches MLB0R via the isolated track at x 19428. The proposed next bit is `(a & E) | (b & L3) | (c & z)`. The first and third arms end at (19874,21559) and (20059,21603). The fourth arm reaches L3, with a weak n4 site. The sixth reaches (19968,21537) via an isolated segment on x 19758. The fifth gate appears to share E via a [local contact](#how-e-and-f-advance) at (19619,21669). The E feedback arm ends at (19897,21580). Its visible section runs along y 21589. The two metal scans and the etched image all show the stripe ending at the E contact. Across the next twelve edge widths, under 5% of columns pass the same contrast test on each image. The stronger alternative at etched row 7820 continues east past that contact on 35 of 36 columns toward the third arm. At fixed y 21604, raw y 7799 and etched y 7820, the third arm clears both flanks across 261 of 321, 77 of 112 and 104 of 112 columns. The two displaced rows on each image give no hits. The stop distinguishes the feedback path from this neighbor. The gate assignment remains conditional. The [buffered return and selector](#how-the-selector-and-the-nor-gates-write-e) now supply proposed sources for a and z.

The [switch tests](tb.sv) cover all 16 ordered state transitions and 32,768 input patterns. The local path asserts J for 5,120 patterns and the southern path for 1,984. The NOR4 asserts for 2,048. Of 128 captures through MLB0A, removing feedback changes 18 and reversing L3 changes 36. These comparisons test the consequences of the wiring hypotheses. They cannot resolve a hidden contact.

#### Three selectors between the registers

Three pairs repeat at a 217-pixel pitch. Each matches a reflected 02G67 gate and 02G68 inverter. The AOI22 scores range from 0.880 to 0.900 at 50×, 0.762 to 0.822 at 20× and 0.648 to 0.738 after etching. All six cells favor the proposed orientation on all three scans. The center contacts are at x 19614 and y 20133, 20350 and 20567.

| Pair | Contact for the inverted gate output after buffering | Proposed use |
|---|---|---|
| MLS1A and MLS1Y | (19429,20079) | MLS3A input 3 at (19429,20665). The original tracking test loses 34 rows beside the rail. Fixed centers x 19429 and raw x 6994 keep positive smoothed margins of 1.41 and 8.73 throughout the interior. Moving one edge either way gives median margins below −80. |
| MLS2A and MLS2Y | (19337,20293) | MLS3A input 1 at (19337,20603). Both metal scans support the entire run. The intervening gaps above and below it measure 45 and 99 sampled rows. |
| MLS3A and MLS3Y | (19971,20513) | Returns south to MLB0A input 6 via (19968,21537). |

The first two pairs appear to use the same controls. MLS_right runs from (19924,20202) to (19924,20442). MLS_even runs from (19947,20265) to (19947,20459). The middle pair's second and fourth arms change rows before reaching those contacts. The [audit](src/audit.py) verifies the etched elbows at x 7129 and 7137 and a longer step at x 6958 on the first pair. The metal-only projection to J1 is retained as a rejected comparison in the [arm table](evidence/block-branches.csv).

The [switch tests](tb.sv) cover 512 settings of the isolated tree including an independent J1 signal. Swapping the two intermediate outputs changes 88 results. Replacing the middle pair's second input with J1 changes 39.

#### Two stored bits select one of four western signals

**The selector has a two-bit memory.** MLS4R drives the first two pairs with both polarities. MLS5R selects between their results. Both appear to share the state clock and clear. The selected bit reaches the write path to E. With the proposed comb polarities, the inputs sort as follows. Coordinates refer to the native metal photograph.

| MLS5R, MLS4R | Western inverter output | West turn → east turn across the top | Selector contact |
|---|---|---|---|
| 00 | MLSD2L (15150,23291) | (15151,19062) → (19380,19066) | MLS2A input 1 (19384,20386) |
| 01 | MLSD2O (15172,23459) | (15173,19036) → (19195,19043) | MLS2A input 3 (19198,20448) |
| 10 | MLSD1L (15219,23670) | (15220,19015) → (19311,19019) | MLS1A input 1 (19314,20061) |
| 11 | MLSD1O (15196,23709) | (15197,18992) → (19335,18996) | MLS1A input 3 (19337,20231) |

**Trace evidence.** Each [horizontal run](evidence/block-branches.csv) exceeds 97% support in both metal scans. The raw 20× rows slope slightly north toward the east. Anchoring MLSD2O at y 6875 and 6873 avoids an earlier one-lane error. Without any row search between the turns, the minimum contrast over a pitch exceeds 20 levels at 50× and five at 20× on all four lines. Each [vertical run](evidence/east-routes.csv) from an inverter to the rail exceeds 98% in both. The eight rail crossings are weaker in the ordinary test. The [audit](src/audit.py) checks fixed centers across the rail against both sides on both metal scans, adjacent centers and the etched tracks. MLSD1L passes over the buried ML6R clear. A separate contact template scores below 0.40 at both clear bends, versus above 0.60 at the eight ends of the western runs. The two signals remain separate. The break from MLSD2L to the input of MLSD2O lasts 122 samples on both photographs. Their inputs lead to the [counter tests](#counter-tests-behind-the-four-western-inputs).

**Coverage.** The [full-die map](../views/PIF-coverage.png) includes 55 segments traced across the four data lines, two stored controls and their gate arms. I also revisited the earlier selector paths. Across the two bends at etched y 7260 and x 7137, all seven and six interior samples respectively clear both sides by more than ten levels. Moving the paths three pixels either way reverses the contrast. The four nearby arms pass 16/21, 40/50, 20/22 and 34/37 two-sided samples, with at most one hit on either shifted comparison. The map shows all 106 original ML segments in the selector and index paths as solid. That includes the new branches off the clock, clear and J1. The upstream timing gaps are still unresolved.

**Control evidence.** [MLS4R and MLS5R](evidence/east-cells.csv) match 34 and 33 of 34 survey sites above 0.65. Each has two [feedback loops](evidence/dual-loops.csv) with more than 95% support on both metal scans. Two projected devices in MLS4R are weak. The four output contacts at (19949,19697), (19926,19597), (20110,20629) and (20087,20536) reach all six select inputs. The MLS4R clock arm matches the MLS5R and MLB2R arms above 0.80 on the etch. Moving either comparison six pixels vertically scores below 0.23. The lower data line steps up at etched x 7277. All four interior rows separate from both sides by over ten levels. Three pixels either way gives zero. The same check on its two horizontal arms passes 133 of 143 and 15 of 21 samples. Extending them straight gives one and six.

**Feedback.** J1 reaches the eastern arms at (19831,20420) and (19827,21366). The neighboring write track has separate contacts at (19854,20489) and (19851,21397). For either bit the proposed equation is `Q_next = (Q & J1) | (input & write)` with clear inactive. Since `J1 = E | F | !G`, the old selection drops out when G is high with E and F low. At that time the two registers take the new inputs if write is high, or select 00 if it is low. When J1 and write are both high, each bit takes the OR of its old and incoming values. The [write inverter and two shift taps](#how-the-byte-selects-a-western-input) constrain which of those cases occur during normal operation in the proposed model.

The [switch simulation](test-results.txt) loads each old value and checks 4,096 transitions through the J1 gates, both stored bits, all four inverters and the selector. A separate [transistor walk](src/audit.py) checks both supply networks under the same combinations. They test what follows from the proposed wiring. These tests cannot establish the hardware timing, the signal names at the western inputs or the register polarities.

#### How the byte selects a western input

**The proposed write condition is `G & !E & !F`.** G is bit 7 of the [shift register](#eight-stages-and-the-sequencer-start-input). When this condition is true, the next common clock edge copies bit 6 into S5 and the complement of bit 5 into S4. Otherwise both bits hold with clear inactive. Read the byte immediately before that edge. A further shift on the same edge changes the live byte. It leaves the captured choice intact until the next qualifying edge.

| Bits 6,5 | Stored S5,S4 | Selected inverter | Later upper counter load |
|---|---|---|---|
| 00 | 01 | MLSD2O | Four-bit word |
| 01 | 00 | MLSD2L | Four-bit word |
| 10 | 11 | MLSD1O | All ones |
| 11 | 10 | MLSD1L | All ones |

The last column assumes the [separate load condition](#s5-selects-the-counter-load) occurs after the write. A simultaneous load still sees the previous S5. These connections account for the two bits between the leading G and the [five captured low bits](#five-latched-bits-and-a-zero-test). The two banks use different strobes. The [western decoder](#counter-tests-behind-the-four-western-inputs) uses the live count.

**S4.** Follow MLG2R.lo at (17139,21118) north to (17138,19085), then east to (20039,19090) and south to MLS4A input 3 at (20040,20458). The [channel](evidence/block-branches.csv) has over 98% support in both metal photographs. The two rail crossings have positive fixed margins in both, though the eastern one falls to 0.13 on the 20× scan. RAM_e2 bends along the same projection between y 20692 and 20878. The fixed upper ridge beats both flanks on 180/186 native rows and 63/67 raw rows. Both shifted controls score zero in both scans. Its profile correlates at 0.832 with the F overlap, versus at most 0.756 across 435 gap measurements. Neither bend has a clear via. The [ledger](ports.csv) keeps the layers separate. Their order remains inferred.

**S5.** MLG3R.hi at (17655,22162) branches north to (17657,21390). The route crosses four columns and reaches MLS5A input 4 via (19780,21443). The [four steps](evidence/east-routes.csv) at etched x 6570, 6759, 6894 and 7126 pass 21/21, 5/6, 4/5 and 6/8 samples. Each shifted comparison passes at most one. These turns keep the data arm separate from the clock. The second step disappears in the broad 20× test but is clear in the native photo and on the etch.

**Write inverter.** The J1 and write tracks enter the shadow together. At native x 19830 and 19853 the centers exceed both edges on all 215 and 186 rows respectively. Neither displaced control passes a single row. The etched gate at y 8776 and drain at y 8764 run separately toward (19830,24247) and (19853,24218). The reflected inverter MLSW matches the [MLB5I](#the-complementary-inhibit-branch) drain pattern at 0.799, 0.845 and 0.665 in the three views. Reflections score below 0.33. Its n-device is weak in the metal photographs. The gate assignment is a proposal supported by the repeated layout and the two contacts. The westward J1 branch reaches (19224,24258) with its next load unresolved.

**Checks.** The [switch bench](tb.sv) first exercises the two enables independently over 4,096 transitions. It then shifts all 256 byte values with each of four E/F phases and four previous selections. The connected inverter gives 512 writes and 3,584 holds. Four one-hot western patterns check the selected input after every write. The [separate transistor walk](src/audit.py) finds 16 writes in 128 static states. These tests check settled behavior under the proposed wiring. They cannot establish actual clock skew, the protocol or the register polarities.

#### Counter tests behind the four western inputs

**Bits 6 and 5 appear to select when the phase pair can leave 11.** Seven gates between ML6R and ML5R connect the counter to all four western inverters. In the proposed [E/F feedback circuit](#the-complementary-inhibit-branch), when E and F are both high and inhibit is asserted, a high selector output z holds 11. A low z lets the next edge take the pair to 01. With inhibit low the phase holds either way.

| Byte bits 6,5 | z goes low when the live count is | Depends on the MLX2 west branch |
|---|---|---|
| 00 | 0, 4, 8, …, 60 | No |
| 01 | 1, 5, 9, …, 61 | Yes |
| 10 | 0 | No |
| 11 | 1 | Yes |

**Following the low bits.** ML2R is bit 0 and ML5R is bit 1. The ML5R track has two contacts at (15381,23217) and (15384,23391) feeding MLSE2L and MLSE2O. The true bit 0 track branches at (16027,23238) and steps south at x 15523 into MLSE2O. That NOR and its inverter MLSD2O give a low output for low bits 00. At (14994,23391) the short drain to the east-facing inverter looks broken in the wide test. The fixed center beats both sides over every five-row window on 20× metal. The bright etched tab at x 5391 passes all nine rows. The track continues south from (15150,23430) into MLSE1O.

**Bit 0 branch.** MLSE2L takes the opposite bit 0 polarity. Its input runs east on etched row 8388, bends under the clear near x 15405 and continues along etched row 8422 to (16143,23268). The metal photographs show the clear itself through this overlap. The [SI review](evidence/rsp-segments.csv) follows the two lower edges beneath the crossing. From there the route reaches (16144,23638) and turns toward the A input of MLX2 at (16280,23638). The 117 × 27 window starting 40 pixels west and 33 pixels below the top of MLX2 matches the A approaches on MLX1, MLX3, MLX4 and MLX5 at 0.878–0.919 on native metal and 0.797–0.840 on the other metal scan. Etched scores vary from 0.349 to 0.806. The opposite ML2R.lo arm arrives at (16444,23671). The [XOR comparison](evidence/rsp-cells.csv) supports the common A stripe, separate from the NOR return. The [ledger](ports.csv) retains the raw name ML2_side and the [switch module](src/netlist.py) exposes it separately.

**The upper four bits.** MLSEZ is a candidate four-input NOR. The [arms](evidence/block-branches.csv) end at (15431,23941), (15339,23972), (15289,23988) and (15313,24011) on ML1R, ML3R, ML4R and ML6R respectively. The last two contacts are close and weak. Their order has no effect on the NOR. Its output at (14819,24040) feeds both NANDs MLSE1O and MLSE1L. A gap of 38 native samples separates the upper input at (14817,23561) from the neighboring MLSE2L line at (14817,23506). Each NAND combines the upper zero test with one low-bit test. Two inverters per path preserve its polarity. MLSEIO is the weakest layout match, 0.611 versus 0.570 reversed in the 20× metal view.

**Checks.** The [switch tests](test-results.txt) shift in each mode and exercise all 64 counts. The [transistor audit](src/audit.py) independently finds 34 low outputs among 256 cases. Allowing the west arm to differ from ML2R.lo changes 34 of 512 comparisons. A second simulation feeds the actual counter outputs through the selector and back into E/F, starting with one load at 00 and holding the inhibit request high. Across all four modes and 16 load words, 11 repeats twice in the low-bit modes and 62 times in the full-count modes before exit. These are enabled transitions under a controlled stimulus. Real elapsed time depends on the inhibit sequence.

**Column coverage.** Between y 21748 and 24790 at x ≈ 14855, the [model](evidence/east-cells.csv) contains 16 gates and two registers. All 35 inputs have candidate drivers and all 20 outputs have candidate loads. The [map](../views/PIF-coverage.png) shows all 48 recorded ML/MJ segments intersecting x 14810–15151 on the strip’s raw port nets as solid. This measures visible paths within the strip. The conditional ML2_side bend and the interior of MLX2 are farther east. It does not establish completeness of hidden wiring.

#### Receiving column at x 20245

Between y 19344 and 24790, 18 gates and five registers have 59 modeled inputs with proposed drivers and 28 outputs with proposed loads. All 87 ML or MJ segments on their raw nets whose bounding boxes intersect x 20240–20500 in that interval have optical support. This is local coverage. It excludes the [two unbridged Q4 approaches](#inverted-q1-and-two-open-q4-approaches) farther west and does not establish that every device is modeled.

* **MLB2Y → MLB2X.** A narrow ridge crosses the X drain. At native x 20345 all 55 rows from 22521 through 22575 beat the two flanks. At 20×, x 7328 passes 17/17. The shifted tracks pass none. The corresponding position on MLB1S, where the second input comes from the west, passes only 12/55 and 5/17. The narrower etched test passes 14/15. The last few pixels inside the contacts and the assignment to the second gate are inferred.
* **MLB1F → MLB1T.** The western arm runs through y 23695 below the contact centers. The native, 20× and etched rows pass 51/61, 22/24 and 24/25 samples. The six etched positions around the step at x 7325–7330 clear both offset paths by at least 34 levels. The NOR4 drain also matches SW4 in the metal scans and PS3F on the etch above 0.60, versus below 0.45 reflected.
* **MLB4R.lo.** The exposed arm to (20082,24097) passes all 50 tested columns on etched row 8722 and all 21 columns of the overlapping eastern span on raw metal row 8701. The four shifted tests give zero. This confirms the visible arm only. The proposed continuation south under the bond is still open.

#### The first selector bit also controls two NOR gates

**The two polarities of S4 select between E and F.** The line previously named T at MLB4 and L2 at MLJM appears to be the same line as MLS4R.hi. The [port table](ports.csv) preserves all three raw names under `east/MLS_even`. With the proposed polarities and S4 = MLS4R.Q,

```
MLB4.out = E & ~F & G & ~S4
MLJL.out = E & S4
MLJM.out = F & ~S4
```

When S4 is high, only MLJL can assert. When S4 is low, F selects between MLB4 and MLJM. With F low, E and G together can contribute to the inhibit that clears the three-bit sequencer. With F high, the other NOR can contribute to the southern J2 path when Q2 is low. Neither term by itself determines the next state or the pad output.

**Trace.** The existing feedback path from (19949,19697) passes both selectors. From the last selector contact at (19947,20459) the wire continues south to MLB4 input 3 at (19943,21826). This span passes 99.7% and 98.96% of the two metal images. Its lowest moving-average margins above the brighter flank are 32.65 and 25.71 gray levels. The wire passes contacts at (19943,21920) and (19943,23819), then reaches MLJM input 1 at (19945,24371).

**Across the shadow.** On the native scan, x 19945 is brighter than both flanks at ±11 pixels on all 402 rows from y 23830 through 24231. Its smallest margin is eight gray levels. The raw 20× view has an interruption in the middle, with positive margins on the upper 84 rows and a median of 60 on the last 16. The solid line through the shadow relies on the native photograph. Both measurements are in [east-routes.csv](evidence/east-routes.csv) as `S4 to T` and `T to L2`.

**The opposite wire.** MLS4R.lo at (19926,19597) reaches both selectors and continues from (19924,20442) to (19922,24340). The long run passes 97.76% on 50× metal and 95.41% on 20×. Across the same 402 shadow rows, fixed x 19922 clears both flanks on every row by at least eight levels. At x 7175 the second metal scan passes only 129 of 144. The endpoint matches a contact at 0.922.

**Why L1 is the second input.** I previously left this turn unassigned. On the [etched scan](../inputs/scans/nintendo_pif-nus_mcmaster_2013-07-06_etched_04_00_mit20x.jpg), row 8809 continues west through the second MLJL gate. Across x 7011–7172, 133 of 162 columns are darker than both flanks by over ten levels. Three rows up and down the counts are zero and two. The upper input row at 8803 gets only 34. The separate MLJM approach is at 8820. The assignment across MLJL still depends on the gate layout. The [four measured arms](evidence/block-branches.csv) include a short branch from (19290,23700) to a possible NAND pair near (19060,23693). It stops at the cell edge. No extra load is assigned there. South of (19294,24352), the next 301 samples fail on both metal scans.

**Independent check.** The [switch bench](tb.sv) drives the selector and both E/F registers on the same clock, checks all three NOR outputs, J2 and MJ control, then changes the data with the clock held high. All 1,024 settings pass. Giving L2 an independent level changes the MLJM result in eight of 32 static combinations in the [transistor audit](src/audit.py). Earlier isolated tests that vary T or L2 independently remain useful as comparisons.

The next input east, MLJB input 2 at (20108,24495), lines up with a possible Q4 branch at (20106,24144). Here the native center at x 20107 falls below its flanks in the shadow, and glare also obscures the 20× view. The straight trace fails for 129 consecutive native samples and 43 at lower magnification. This input stays open.

#### How the selector and the NOR gates write E

**The selector appears to keep E high at one point in a cycle.** The [fifth gate contact](#how-e-and-f-advance) changes the earlier interpretation. If this input shares E, a low E can rise only with inhibit high and F low. The western input to MLB5 has no effect through the direct E feedback term. With the [complementary inhibit branch](#the-complementary-inhibit-branch) connected, it can set E through input 3 while F is low.

The [device model](devices.csv) gives the following equation. Here U is the tentative [MLBU output](#the-candidate-terminal-gate) at MLB2 input 1, T is the third input of MLB4 and appears to be MLS4R.Q, D is the MLJD output, and G is the final shift bit. The lower-case letters are inputs 3, 5 and 6 of MLB0A. The proposed internal strap gives c = E. This assumes the two proposed register polarities and a settled combinational circuit.

```
hold   = (U | D) & (F | T | !G)
E_next = (E & hold) | (b & !F) | (c & z)
z      = (MLS1_q & MLS3_even) | (MLS2_q & MLS3_right)
```

**MLB2 → MLB5.** The middle input of MLB5 runs north from (19588,22159), steps east at y 22082, then reaches the drain stripe of MLB2 at (19610,22028). The turn is visible in both metal scans. Comparing the complete T junction with MLJN gives correlations of 0.765, 0.839 and 0.862 in the 50×, 20× and etched scans. The separate horizontal and vertical windows each exceed 0.67 in all three images. Reflected or displaced comparisons stay below 0.43. The identification of the drain depends on the repeated NOR layout.

**MLB5 → MLB5P → MLB5Q → MLB0A.** The old projected drain at (19617,22106) was on the north side. The output ends of the proposed p and n networks are on the south side. A contact at (19505,22224) connects across G to (19504,22270). The inverter pair matches MLJP and MLJQ at 0.739, 0.824 and 0.766 against at most 0.508 reflected. The first inverter alone is a weak match. The [short connection](evidence/east-routes.csv) from (19611,22264) to (19618,22301) has an eight-pixel gap in the native test and a 0.730 contact score. Its upper drain ends in a T. The earlier reference continued north through the contact and gave an ambiguous result. Against two other T ends at MLYJ and MLP, the complete contact scores at least 0.921, 0.923 and 0.892 in the two metal scans and the etched scan. With the registration fixed, the dim neck alone scores at least 0.881, 0.873 and 0.789. Reversed and displaced necks stay below 0.623, 0.472 and 0.414. The map now shows this link solid.

The [return wire](evidence/block-branches.csv) leaves (19688,22343) and rises one lane near x 19790 to (19874,22308), just above the separate Q1 contact. On etched rows 8086 and 8075 the two sides pass 27 of 29 and 16 of 20 two-sided checks. Continuing straight gives five and one. At x 7129 all eight central rows are at least 50 levels brighter than both flanks. Moving three pixels either way reverses the contrast. From there the wire goes north to (19874,21559), the first input of MLB0A.

**MLS3Y → MLB0A.** The upper contact (19971,20513) leads down to (19968,21537), west to (19758,21536) and south to (19758,21696). Over the 1,024-pixel descent, the two metal scans give 99.1% and 98.7% strong samples. The fixed centers at x 19968 and raw x 7190 retain minimum smoothed margins of 9.44 and 18.67. Both displaced controls have negative median margins on both images. Blank runs of 26 samples above and ten below distinguish this track from nearby contacts including Q2. The three horizontal sections pass 74 of 79, 60 of 64 and 15 of 15 checks against both etched flanks. Shifting by one edge width gives no hits.

**Isolated checks with b and c driven separately.** In the [switch simulation](test-results.txt), removing the feedback term changes 132 of 1,024 captures. Inverting the buffered path changes 288. With MLB2 connected, grounding the middle input instead changes 66 of 2,048 captures. The [independent transistor walk](src/audit.py) joins the three selectors and the NOR and buffer paths through the ledger. It checks all 262,144 combinations with E and F paired to their complements. Dropping the selected bit changes 23,940 results and swapping the final two selected branches changes 11,088. These counts describe the Boolean model. They do not measure error rates or the frequency of these conditions on hardware.

#### The complementary inhibit branch

**MLB5I appears to invert the E feedback signal and drive six inhibit inputs.** This changes the [timing prediction](#shared-timing-for-the-byte-and-the-sequencer). A captured nonzero field can restart the sequence at 101, two edges before the previously predicted transition from 111 to 011.

**Where to look.** On the [native scan](../inputs/scans/nintendo_pif-nus_mcmaster_mz_ns50xu_2.jpg), the contact at (19688,22343) feeds MLB0A input 1 to the east. A second arm goes west to (19612,22346), then down to (19612,22402). The lower contact at (19687,22384) has its own east arm ending at (20060,22377). This reaches MLB0A input 3 and MLB3A input 2 to the north and MLB2W, MLB1N and MLB1P to the south. The southern bus also reaches [MLFD](#how-the-sequencer-may-step-the-six-bit-counter) in the counter column. The nearby track from (19428,22441) remains separate in the model.

* The [reflected I2 layout](evidence/east-cells.csv) scores 0.771, 0.672 and 0.708 against 0.388, 0.290 and 0.537 upright. Both projected [device sites](devices.csv) pass the metal checks. The assignment of the lower stripe to the gate and the upper pair of contacts to its drains depends on that layout.
* In the etched view the bright L runs along y 8086 and down x 7059. All 21 horizontal samples exceed both sides by ten levels. At fixed centers, 41/49, 15/17 and 12/17 samples of the stem pass in the native, other metal and etched photographs. Displacing the stem one edge in either direction gives zero in all three. The proposed lower output crosses the stem on a separate layer. At etched y 8100, 106 of 120 columns clear both sides against zero and one on displaced rows. The [contacts](evidence/east-pins.csv) at either end of this output arm score 0.881 and 0.923.
* The [switch audit](src/audit.py) joins the three state bits, E, F, the two G polarities, both western returns and seven independent inputs, including a split fifth input and a free U. Inhibit is high in 2,720 of 16,384 combinations. Every one sends the three state bits to 000 on capture. F low then sets E. With the fifth gate tied to E, both bits hold while inhibit is low. When F and inhibit are high, the new E equals the old E AND the selected bit.

Using the names above, the combined equations are

```
b       = MLB5_west | !(U | D) | (E & !F & !T & G)
E_next  = (b ? !F : E) | (E & z)
F_next  = b ? E : F
```

**Test from clear.** The [pad simulation](test-results.txt) drives each byte through the serial path for both k0 values and both levels of MLB6 input 2. U and T are held high. The selected bit, MLB6 input 1 and the fourth wait input are low. Both E and F use their own feedback. This isolates the two western paths. No state bit or inhibit value is injected during the run.

| Serial input and conditions | Trials | Predicted result |
|---|---:|---|
| First bit zero | 512 | Still at 000 after edge 9 |
| First bit one, low five nonzero | 496 | At 101 on edge 12, then 000 with E set on edge 13. R starts 010 on edge 14, followed by 110. |
| First bit one, low five zero, MLB6 input 2 high | 8 | At 111 on edge 13 and still there on edge 15 |
| First bit one, low five zero, MLB6 input 2 low | 8 | MLB6 inhibits the start on edge 9 and sets E at 000 |

These outcomes depend on the proposed MLY polarities, the short MLB6 → MLBJ crossing and the pin assignments inside the gates. The first two inputs of MLB6 need only both be low for the early inhibit with a zero sample and R low. The test does not identify a protocol command. Under the [MH6 hypothesis](#mh6-and-the-second-mj-control), the high and low stimulus levels correspond to MH6.Q low and high respectively. The byte experiment forces MH_src low. The linked MJ test checks when that assumption holds.

#### How E and F advance

**The same pulse that sends Q1 Q2 Q4 back to 000 appears to advance a second pair of state bits.** In E F order the cycle is `00 → 10 → 11 → 01 → 00`. Without a pulse both bits hold. With a pulse, F takes the old E. E takes the complement of the old F, except that a selected one at MLS3Y keeps 11 at 11. The three Gray bits still restart on that edge. This is consistent with a two-bit Johnson counter with an extra hold condition. The state names and protocol remain unknown.

**F data.** [MLB3A and MLB3I](evidence/east-cells.csv) occupy (20250,19427) and (20250,19357) immediately above MLS4R. They match the same reflected AOI22 and inverter as MLS4A and MLS4Y. The shared contact at (20391,19419) scores 0.922. The output turns south at (20182,19363) to F data at (20182,19875). The following [arms](evidence/block-branches.csv) are in physical order. The etched checks require ten gray levels against both flanks.

| Signal | 50× turn | Etched row | Hits | Best displaced row |
|---|---|---:|---:|---:|
| E | (19903,19456) | 7042 | 103/138 | 3 |
| Inhibit | (20065,19488) | 7053 | 58/75 | 2 |
| Hold | (19878,19534) | 7069 | 104/117 | 0 |
| F | (19809,19557) | 7078 | 122/139 | 2 |

The opposing F and E contacts near y 19457 look aligned. Between them **zero of 22** etched columns support a join. The last two arms step up near the rail and pass 22/25 and 19/23 further columns. The hold arm runs below the separate clear at etched y 7061. On the [long tracks](evidence/east-routes.csv) the fixed centers beat both sides in over 96% of rows on both metal photographs. Neither displacement passes anywhere. The upper parts of E and hold are obscured before y 19615. The native scan loses 70 and 28 consecutive samples there. The hold contact scores only 0.653. Both joins remain tentative.

**E input 5.** The central strip on x 19619 connects the second input contact at y 21583 to an extra ring at y 21669. In the 50× and 20× photographs, 58/65 and 21/22 rows clear both edges by over ten levels. Moving one edge either way gives no hits. The etched arms to the second gate and the east and west halves of the fifth gate pass 15/18, 16/18 and 19/25 columns. A separate reference contact at (19809,19557) matches the extra ring at 0.895 versus 0.363 at the corresponding site in 04M5 and 0.378 in PHZM. Both comparison cells have separate fifth inputs. The [ledger](ports.csv) retains the raw name MLB0_c and joins it to MLJ_e. The proposed layer assignment could still be wrong.

**Independent checks.** Of 8,192 [switch combinations](src/audit.py) with the fifth input tied, 64 have an inhibit event that holds 11. In [tbEF](tb.sv), starting from clear and reaching each state by feedback gives 1,024 test transitions. There are 86 instances of holding 11 on inhibit. Replacing the tie with an independent input changes 131 E data values under those stimuli. The tests validate the consequences of the proposed wiring.

#### The candidate terminal gate

**A three-input gate may control when the Gray sequencer leaves 001.** The gap between MLB4 and MLB2 contains a repeated cell at (19473,21888). Three [traces](evidence/block-branches.csv) reach the T contact at (19943,21920), the top control at (19312,21953) and F at (19804,21982). They pass 85/91, 62/72 and 31/41 etched columns against both sides. A displaced test never passes more than one column. The top line also reaches MLJH and MLNC. The proposed source is now E.

**How E reaches the three gates.** Follow MLB0R.hi at (19898,20817) past the feedback contact at (19897,21580) to (19897,21951). The last contact matches at 0.940. The two vertical stretches pass over 98% on both scans. Turning west, the entire 54-column etched window at y 7946 clears both flanks by ten levels. Neither displaced control has a hit. Inside MLBU the stripe moves to y 7943, where 40 of 41 columns pass. A straight check fails at the rail. The bend and rail each match the corresponding window of the second copy better than either adjacent row or a reflection.

| Window | Native metal | 20× metal | Etched |
| --- | --- | --- | --- |
| Middle bend, match / best alternative | 0.896 / 0.461 | 0.887 / 0.529 | 0.739 / 0.280 |
| Rail entry, match / best alternative | 0.948 / 0.690 | 0.911 / 0.764 | 0.512 / 0.307 |

At (19312,21953) the run turns north to MLJH and MLNC. Both legs pass every sample on both metal scans. Beyond MLNC the two metal scans lose 104 and 161 consecutive samples before MJ_aux. South of MLBU they lose 277 before G. These breaks distinguish the two neighboring signals. The map shows the repeated geometry as solid. Continuity through the gate remains inferred. The [ledger](ports.csv) keeps MLJ_top as a raw name for this branch of east/MLJ_e.

**What is visible.** A repeat at (20782,18757) between PWCI and PWCN matches the 221 × 115 interior at 0.839 on the native photograph, 0.879 on the other metal photograph and 0.869 on the etch. The vertically reversed comparisons are below 0.28. The assignment as a reflected AOI21 is weaker. The 02G09 reference scores 0.535, 0.526 and 0.422. Its proposed six device sites pass the metal checks. The output contact at (19602,21996) scores 0.815, but the path under the next drain to MLB2 input 1 is unresolved. The [map](../views/PIF-coverage.png) shows the short [visible stem](#two-short-stems-beside-the-drains) west of the ring center.

**What follows if the connection holds.** With the proposed device order, `U = !(F | (S4 & E))`. The MLB2 term in inhibit becomes `!D & (F | (S4 & E))`. The three Gray bits in Q1, Q2, Q4 order reach D low only at 001. In phase EF = 10, S4 high then causes an immediate restart on the next edge. With S4 and G low, the model can wait at 001. Other inhibit sources can still act earlier.

The [five-register simulation](tb.sv) starts from clear with a western input pulse. Eight runs tie the two branches to E and inverted S4. Eight control runs keep the inputs separate. Only the split model can hold phase 10 at 001 with S4 high under these conditions. With F high and the selected bit high, the Gray bits can run another complete cycle while E and F stay at 11. Taking the selected bit low allows 11 → 01 on the next terminal event, then 01 → 00 after one more sweep.

The [transistor audit](src/audit.py) separately checks 256 combinations through both write gates. It also checks 64 combinations with top tied to E and 64 with opposite levels. Cutting that wire and driving the opposite level changes eight terminal results, sixteen MLJA results and eight MJ control results. These predictions depend on the buried joins and have no assigned console operation.

#### The eastern branch of MJY

The [reflected NOR3 candidate](evidence/east-cells.csv) MLB6 at (19473,22443) scores 0.846, 0.706 and 0.657 on the two metal images and the etched image. The opposite orientation scores 0.345, 0.203 and 0.445. MJY's eastern track ends at (19359,22472), one pixel from the measured ring at (19359,22471). Both metal images show a 14-row break before the next ring on D. The short approach from MJY to the gate is less clear than the long track. The other two inputs at (19336,22503) and (19150,22533) lead to western tracks. The second appears to come from [MH6](#mh6-and-the-second-mj-control). The third input now has a [proposed driver in the five-bit detector](#five-stored-bits-control-the-wait-at-111).

**A nearby wire changes lanes at y 22557.** It starts at the contact (19428,22441) and runs down x 19428. The [scan checks](src/audit.py) follow the bright step through all 24 columns at 50× and ten columns at 20×. The wire runs south at x 19405 between the two stretches of L0. Both metal scans show gaps to L0 at each end. At (19405,23114) the line goes west. On the exposed layer the two horizontal arms are on rows 8365 and 8379 with a bend at x 6919. The lower contact at (19065,23146) fits this path. The upper contact at (19065,23120) is separated by nine blank samples in both metal scans. The [comparison arm](evidence/block-branches.csv) to the upper contact has less than 40% support in either metal view. The lower ring matches the vertically reflected upper ring at 0.964 versus 0.472 upright.

**Why the northern contact is disputed.** I initially assigned the (19428,22441) contact to MLB6. Following the wire revealed a conflict. The west end faces the likely drain of a W3 inverter at (18850,23136). That layout matches 04G15 at 0.886, 0.744 and 0.676 versus 0.170, 0.328 and 0.238 reflected. A second inverter immediately above matches 02G04 at 0.930, 0.882 and 0.769. Treating the lower contact as a load could therefore tie two outputs together.

The [decoder](#four-outputs-selected-by-s4-and-the-five-bit-field) now supplies a proposed driver at MLHBY. The straight stretch above MLB6 from x 19487 to 19695 follows native row 22441, 20× row 8101 and etched row 8122. Across the NOR the minimum running contrast exceeds +17, +7 and +14 levels respectively. The displaced rows fail. The [route table](evidence/east-routes.csv) follows `MLB6_track` east to (20012,22434) and north to (19997,19164). Both metal views lose the line at x 19996 from y 19539 to 19567 under a stain. Continuity across those 28 pixels remains a hypothesis. The [port table](ports.csv) places `MLB6_n` tentatively at the southern central contact (19598,22557), 114 pixels below the top of the gate. That matches the relative height of the proposed central output of the reflected A2 in PY4K to three pixels. The two signals remain separate. The southern contact has one [possible load at MLBJ](#a-three-bit-gray-sequencer).

The [switch tests](test-results.txt) check the proposed NOR function with both MJ feedback orders. When either western input is high, the NOR suppresses the signal. With both low, it inverts MJY. The tests establish this prediction under the proposed wiring. They do not determine the actual MJ feedback order.

#### A third stored bit controls the J path

**A and B appear to be opposite outputs of the same bit.** The reflected C1 register MLB1R at (20244,22725) matches all 34 [survey landmarks](evidence/sites.csv) above 0.77 correlation. Each of its two [feedback loops](evidence/dual-loops.csv) has over 99% strong rows in each metal view. The whole-cell scores are 0.838, 0.681 and 0.703 across 50× metal, 20× metal and the etched scan. Reversing the layout gives 0.116, 0.070 and 0.129. The polarity assignment follows the C1 layout.

| Trace in the 50× scan | Proposed use | Cross-check |
|---|---|---|
| (20177,21420) → (20175,23408) | Clock shared with E and F | Both sections exceed 98% in each metal view. The final landing lies two pixels from the clock landmark in y. |
| (20153,21603) → (20151,22875) → (20151,23193) | Clear at both stages | The taps align with landmarks 30 and 15 within one pixel in y. The source and active level remain inferred. |
| (19872,22843) → (19872,22914) | A to MLJU input 1 | Etched row 8268 supports the output arm. A 12-row gap separates this track from MLB0_a above it. |
| (20012,22751) → (20012,22976) → (20013,23732) → (20013,23904) | B to MLJD and two feedback gates | The first section passes in both metal views on every sampled row. The two lower arms leave at different heights. |
| (20199,23454) → (20199,23253) | MLB1N output back to the data contact | Over 99% in both metal views. Both ends of each short arm have a ring. The next ring at y 23479 starts a separate wire from MLB1T. |

**The disputed track stops above B.** The wire across MLB6 runs north from (20012,22434), changes lanes at y 20513 and reaches (19997,19164), with a stain on the upper section. Continuing straight south at x 19994 instead leaves gaps of 829 and 944 sampled rows. Between the southern end at y 22434 and the B segment starting at y 22612, both scans show 161 consecutive missing rows. This rules out a continuous upper metal connection there. The wire's driver is still unknown.

**What writes the bit.** Let Q be A, so B is its complement. The same wire, `MLB0_b`, connects MLB0A input 3 to inputs of MLB1N and MLB1P. Its proposed source is [MLB5I](#the-complementary-inhibit-branch). In the proposed circuit it inhibits both outputs. The two other terms feed the middle and bottom inputs of MLB1T. The [next section](#a-fourth-bit-feeds-back-into-the-third) traces the top and side inputs to the register above.

```text
R       = E | F                         if the MLJP–MLJQ buffer holds
lower   = Q & ~MLB1_side                MLB1L
hold    = Q & ~R & ~MLB6_west & ~MLB1_fourth    MLB1F
Q_next  = ~MLB0_b & (MLB1_top | lower | hold)   MLB1T then MLB1N
P       = ~MLB0_b & (MLB1_aux | lower)          MLB1S then MLB1P
```

With the inhibit low, only the top input can set a previously clear Q. Either feedback path can preserve a high Q. When H is high, the proposed MLJD output follows Q and MLJT goes low only for Q high with E and F both low. P shares one feedback term. It appears to drive [MLB4R](#a-three-bit-gray-sequencer).

**Where the wire assignment matters.** The [etched image measurements](evidence/block-branches.csv) show two short rises at x 7263 and 7271. They place the side input from (19966,23881) alongside B from (20013,23904). The side input passes below the R contact at (20129,23856). At the rail, the [scan checks](src/audit.py) require two separate peaks. The intensity between the arms falls at least 48 levels below both peaks at 50×, 29 at 20× and 81 after etching. A separate contact at (20129,23927) belongs to P, with a gap of at least 51 sampled rows between them. The MLB1L output branches to MLB1T and MLB1S at (20036,23819). The proposed continuation west to (19943,23819) fails in both metal scans.

The [L-shaped connection](evidence/east-routes.csv) from MLB1T at (20362,23602) turns east to (20461,23680). All 22 etched samples on its vertical leg exceed both flanks by over 20 levels. The [offset western drain arm](#receiving-column-at-x-20245) reaches (20277,23687) below the straight path through the contact centers. The west input of MLB1F has a faint bend near (19850,23655). Its fourth input runs north into a shadow at x 19757. [MJX](#the-fourth-input-of-the-wait-gate) is now the proposed driver across that interval.

**Reading the map.** Of the 60 segments in the original MLB1 pass, 55 had solid strokes. A [comparison of the etched bends](#five-stored-bits-control-the-wait-at-111) now supports the western bend into MLB1F. The western arm of the MLB1F drain also has support at its measured bend. The two northern extensions of `MLB6_track` have since been rechecked, leaving only the 28-pixel stain on that run. The extension of Q above its output turn also remains tentative. The extension of Q is separate from the short run to MLJU, which is solid. These strokes rate how clearly the track is visible. A visible wire can still have an unknown driver.

**Validation.** The [transistor audit](src/audit.py) walks the pull-up and pull-down networks for all 256 independent input combinations across the six gates. The [switch bench](test-results.txt) checks 8,192 three-register captures with the lower input independently driven. Swapping the feedback polarity changes 64 predictions and omitting R changes 96. With all six gates connected, 512 further cases include 30 where substituting R for the side input changes the captured bit. Omitting the lower branch changes 30 results and omitting the four-input NOR changes two. These differences identify which wires matter. They do not prove which circuit the silicon implements.

#### A fourth bit feeds back into the third

**MLB2R supplies both the set and hold paths of MLB1R.** The two registers appear to update each other on the same edge. In this interpretation, with the shared inhibit low, a clear Q2 makes Q1 hold. A high Q2 lets a low AUX set Q1. In the other direction, a high Q1 makes Q2 sample the inverse of the eastern input to MLB2Y, labeled lo4 below.

The reflected register at (20245,21453) matches all 34 [C1 landmarks](evidence/sites.csv) above 0.77. Both [feedback loops](evidence/dual-loops.csv) exceed 95% strong rows in both metal photographs. Its clock and two clear contacts land on the tracks already traced through MLB0R, MLB1R and MLB3R. The clock driver, clear driver and register polarities remain inferred.

| Path in the 50× scan | Proposed connection | Evidence and limits |
|---|---|---|
| (19966,21564) → (19966,22246) → (19965,22813) → (19966,23881) | Q2 to MLB2U and MLB1L | All three stretches exceed 98% in each metal view. The existing net name is `MLB1_side`. |
| (19991,21474) → (19988,22667) | Complement of Q2 to MLB2Z | Over 99% in both metal views. The adjacent track at x 20012 ends above the input. |
| (20106,22369) → (20105,22652) → (20106,23998) | AUX to MLB2V, MLB2Z and MLB1S | An 83-row gap in both scans separates G above from AUX below. |
| (20276,22706) → (20198,22706) → (20198,22688) → (20035,22697) → (20036,23570) | MLB2Z to MLB1T, the set term | The direct line fails. The etched arms at rows 8221 and 8214 meet via a short bend at x 7271. All six samples exceed the mean flank level by over 30. |
| (20081,22418) → (20083,21981) | MLB2W back to the data input of MLB2R | Over 97% in each metal view. Gaps of at least 74 and 199 sampled rows separate the lines above and below. |

The [three-scan layout comparisons](evidence/east-cells.csv) favor two NOR3s and four NOR2s. The set gate matches the upright NOR2 template at 0.911, 0.869 and 0.853, versus 0.360, 0.325 and 0.319 reversed. The [arm measurements](evidence/block-branches.csv) and [track measurements](evidence/east-routes.csv) retain the turns, the displaced alternatives and the crossing assumptions.

**Predicted behavior.** Q1 is A, Q2 is `MLB1_side`, AUX is `MLB1_aux`, and inhibit is `MLB0_b`. R is E OR F under the proposed J buffer wiring. These equations use the old state with clear inactive. A question mark selects the first expression when the condition is true.

```text
allow   = ~R & ~MLB6_west & ~MLB1_fourth
set     = Q2 & ~AUX                                    MLB2Z
Q1_next = ~inhibit & (Q2 ? (~AUX | (Q1 & allow)) : Q1)
Q2_next = ~inhibit & (Q1 ? ~lo4 : (~AUX & (G | Q2 | R)))
P       = ~inhibit & (AUX | (Q1 & ~Q2))
```

For example, hold inhibit low, AUX and R high, and lo4 low. Starting from Q1 Q2 = 10 the model goes through 11 and 01 to 00, then stays there. This assumes R stays high throughout. The proposed [F write gate](#how-e-and-f-advance) holds F with inhibit low.

**Which wires remain tentative.** Of 51 segments in the MLB2 pass, 46 were solid on the [map](../views/PIF-coverage.png). A split at the new inhibit tap accounts for two of the revised segments. The [audit](src/audit.py) checks 15 departures against the rows on either side at fixed coordinates in all three scans. Five segments remain dashed.

* G crosses a western cell, bends near (19918,22246) and reaches MLB2U via a short rise at x 20107. The western assignment and these two short stretches need more evidence.
* The eastern lo4 arm was initially grouped with H at the western drain (19506,22866). The [MLBH interpretation](#a-three-bit-gray-sequencer) separates them. A straight continuation east from (20081,22875) onto the clear wire at x 20151 fails in both metal views.
* Y may pass underneath the output of X to its second gate stripe. The southern part at x 20345 is visible in both metal scans. On etched x 7325, rows 8161–8168 exceed both flanks by over 20 levels. The equivalent window on MLB1S differs by at most two levels above the stronger flank. At the crossing itself, rows 8150–8160 fail this broad test. A [narrower check on all three scans](#receiving-column-at-x-20245) resolves the ridge. The internal endpoint at (20345,22518) is a projection.

**Validation and limits.** The [transistor audit](src/audit.py) checks both supply paths through the twelve gates for 512 combinations of Q1, Q2 and seven controls. The [switch tests](test-results.txt) check 16,384 four-register cases including capture and hold. Using the opposite Q2 polarity at the set gate changes 3,008 results, dropping the Y branch changes 2,048 and removing G changes 128. These are predictions of the candidate circuit. No independent hardware responses were available for comparison.

#### A three-bit Gray sequencer

**MLB1R, MLB2R and the candidate MLB4R form an eight-step controller in the model.** The proposed third feedback path gives P a destination and AUX a source. The controller can wait for a start, pause in the middle and hold at the end. Its normal forward transitions each change one bit. This suggests timing or phase control. The chip operation it controls is still unknown.

Read the bits in **Q1 Q2 Q4** order. The model uses `AUX = Q4`, `lo4 = ~Q4` and `Q4_next = P` in the preceding equations. R is the OR of the other two register outputs E and F. With clear inactive and inhibit low, the proposed sequence is

| State | Next | Condition |
|---|---|---|
| 000 | 010 | Wait at 000 until G or R is high |
| 010 | 110 | Always |
| 110 | 100 | Always |
| 100 | 101 | Always |
| 101 | 111 | Always. J3 goes low in 101 if R is low |
| 111 | 011 | Wait at 111 until R, `MLB6_west` ([stored nonzero](#five-stored-bits-control-the-wait-at-111)) or `MLB1_fourth` is high |
| 011 | 001 | Always |
| 001 | 001 | Hold. D is low only here |

A high inhibit on a capture edge sends these three bits to 000 from any state. That jump can change multiple bits. Inhibit also participates in the E input logic. The separate active-low clear resets all five modeled registers.

**Evidence for MLB4R.** At (20243,24083) a bond wire hides part of the register in both metal photographs. In the [etched scan comparisons](evidence/registers.csv), the reflected C1 template scores 0.721 versus 0.218 in the opposite direction. Six smaller etched sections match the nearby MLB2R at 0.716–0.841. Of 34 [landmarks](evidence/sites.csv), 24 exceed 0.65 in native metal. The [master feedback](evidence/dual-loops.csv) is clear in both views. The slave loop has only 15% strong rows at 50× and 87% at 20×. The register type is better supported than its hidden contacts.

| Path in the 50× photograph | What the scans show |
|---|---|
| P (20129,23927) → (20132,24611) → (20279,24619) | Both ends of the final arm have contact scores over 0.83. All 44 interior samples on etched row 8907 pass. The long vertical wire has gaps of 187 and 77 samples in the two metal views. P driving this register remains a hypothesis. |
| Q4 (20285,24187) → (20178,24189) → (20178,24144) → (20106,24144) | Etched rows 8756 and 8739 meet at x 7264. The bend passes 16 of 17 samples. The last contact and the connection north to AUX at (20106,23998) are partly obscured. |
| lo4 (20285,24091) → (20082,24097) → (20081,22875) → (20081,22635) | Both contact rings and 60 of 61 samples on etched row 8722 support the short arm. The [20× metal and etched spans](#receiving-column-at-x-20245) overlap across the weak section. The northbound track to MLB2Y is much clearer. |
| Clock (20178,24767) and clear (20155,24550) | Both lower contacts score above 0.95. The exposed layer resolves the clear arm near (20154,24231). Its junction and the neighboring clock track remain partly obscured. |

**The two sides of H.** The [four NOR2 layouts](evidence/east-cells.csv) just above MLJU help distinguish the two arms. Q2 approaches MLBH from (19965,22813) along etched row 8259. The eastern lo4 arm appears to reach a second gate at (19651,22845). The western drain at (19506,22866) feeds MLJU and MLJD. This would give `H = Q4 & ~Q2`, high only at 101 and 001. The neighboring track at x 19174 has a separate contact. A gap on etched row 8276 separates it from the arm at x 19220.

There is a specific competing interpretation. If lo4 continues straight through to MLJU and MLJD, the sequence can still work. At 000 the through wire predicts D low, while the NOR interpretation predicts D high. With R low at 101 the through wire predicts J3 high, while the NOR predicts J3 low. A measurement of either internal decode in the specified state would distinguish them. The etched image alone does not settle the crossing.

**Western return.** MLBI combines the MLJU output and the western line at (19174,22773). Its output at (19429,22742) runs north to MLBJ. The first input of MLBJ may be the disputed MLB6 drain at (19598,22557). The wide test passes only 15 of 22 etched samples on x 7053. A [narrower comparison](#two-short-stems-beside-the-drains) resolves the upper stem. All 22 samples at x 7059 support the next link from MLBJ to MLBK. The R input of MLBK crosses the stained area on its way to the step at (19930,22703). The visible stripe runs along y 22706. The etched scan resolves the dark bend between rows 8220 and 8225 at x 7177 for the first three interior rows and x 7178 for the fourth. All four samples are at least 20 levels darker than both flanks. Moving the test two pixels either way reverses the contrast. The earlier bright stripe at x 7174 lies inside the turn. The hidden terminal at the gate remains inferred. Its output goes north from (19244,22711) to MLB5 at (19242,22131), with all sampled rows strong in both metal images. Together these gates predict `MLB5_west = ~R & (MLB6_n | (Q1 & H & ~MLBI_w))`.

**Checks.** The [device audit](src/audit.py) walks both supply paths for 4,096 combinations. The [switch tests](test-results.txt) compare 65,536 captures against the reduced equations and the state table. Using the decoded H in place of lo4 at MLB2Y changes 12,288 Q2 captures. Holding Q4 instead of setting it from Q1 and Q2 changes 4,096 captures. Omitting MLB6 changes 1,920 western outputs. A separate 12-edge run starts from clear, pulses G, pauses twice at 111, releases with the western input, holds at 001 and returns to 000 by inhibit. It checks D and J3 without forcing register states after clear. These checks test the circuit interpretation. No silicon measurements of the sequence are available.

**Coverage.** This pass adds four gates, one state candidate and 18 proposed driver-to-load pairs. Of 38 new or revised track segments, 23 are solid and 15 dashed. See the [vertical measurements](evidence/east-routes.csv) and [horizontal measurements](evidence/block-branches.csv). At this point 193 of 260 ML inputs had proposed drivers, including six conditional WAI loads. The other 67 shared 43 signals.

#### Q2 selects between two southern inputs

**Both sides of MLB2R reach the selector beside the bond.** The 50× photograph shows two pale stripes through the shadow. The true wire continues from MLB1L at (19966,23881) to MLJB input 3 at (19969,24527). The inverted wire continues from (19990,23966) through (19992,24350) to MLJB input 6 at (19992,24611). These are the earlier flag4 and s1 observations. The [ledger](ports.csv) preserves both local names under `MLB1_side` and `MLB2_lo`.

**Why both vertical runs are solid.** The usual contrast cutoff loses rows in the shadow. For each of the two stretches I compared a five-pixel band centered on the line between the endpoints against bands ten pixels to either side. The [audit](src/audit.py) uses the same fixed coordinates for every row, with no search for a brighter track. All 629 and 367 interior rows beat both flanks, by at least 9.4 and 3.8 gray levels respectively. In raw 20× metal, x 7192 and 7201 both beat their flanks by at least 25 levels on all 85 rows outside the glare at y 8660–8699 and 8745–8789. The intervening 45 rows are unreliable in that view.

Three other tracks fail the same native grayscale test. [Overlapping photographs](#inverted-q1-and-two-open-q4-approaches) support the inverted Q1 track. The Q4 pair remains open. The separate lower bus from flag4 to MLCF input 4 still includes a 350-pixel gap at y 25098. The evidence for that longer connection is weaker than for the two local tracks.

**Function.** Substitution into the [southern selector](#how-the-other-two-inputs-select-a-parallel-load) gives `sum = Q2 ? (m0 & s0) : (m1 & flag2)`. Q2 selects which input can affect J2. The two paths exclude one another even if E and F are both high. With the proposed lower bus, high Q2 also prevents MLCF from detecting all zeroes. The [switch bench](tb.sv) drives the two physical register outputs into the selector and zero test for 1,024 combinations. Reversing the selector polarity changes the result in 224 cases. J2 goes low in 64 cases and MLCF reports zero in 64 other cases.

#### Inverted Q1 and two open Q4 approaches

**Q1 high blocks the southern load request.** The [ledger](connections.csv) now takes flag3 from MLB1R.lo through MLB1L input 2 at (20013,23904) to MLJO input 2 at (20015,24743). The longer continuation south and west to MLCF input 3 still crosses an obscured section. A high Q1 can still enable the other branch of J.

**Why the local track is solid.** The grayscale test fails on 21 rows. The [route measurements](evidence/east-routes.csv) and [audit](src/audit.py) cover this interval in two overlapping views. At native x 20014 the red channel beats both five-pixel flanks on all 300 rows from 23916 through 24215. The weakest row clears by only 0.2 intensity levels, so confidence here is lower than for Q2. The weakest nine-row average is +2.18. Neither control at x 20003 or 20025 passes a single row in the last 108.

Both endpoint contacts register at x 7209 on 20× metal, at y 8632 and 8934. Three nearby contacts agree with the row mapping within 1.6 pixels. Rows 8742–8755 cover approximately native y 24210–24246. All 14 beat both flanks two pixels away by at least seven levels. Four displaced controls have zero hits. From y 8756 through 8929 the center beats both flanks four pixels away by at least four levels. The overlapping native run from y 24237 through 24730 has a minimum nine-row average margin above 30.

| MLJB input | Candidate source | Exposed southern segment | Unbridged vertical distance | Full grayscale test failures |
| --- | --- | --- | ---: | ---: |
| 2, s0 | Q4 near (20106,24144) | (20108,24250) to (20108,24495) | 106 px | 70 |
| 5, flag2 | ~Q4 at (20082,24097) | (20084,24255) to (20085,24589) | 158 px | 103 |

The exposed parts pass 234/234 and 323/323 native rows before the contact rims, and 83/83 and 115/115 rows in 20× metal. The map stops each track at the edge of the measured section. The red-channel test that helped with Q1 fails here. At fixed x 20107 the center fails to clear both flanks on 79 of 106 rows from y 24144 through 24249, including 76 in succession. At x 20083 it fails on 110 of 158 rows from y 24097 through 24254, including 63 in succession. Neither the green nor blue channel fills those gaps.

**The crossing under the bond.** A horizontal stripe passes both projected tracks at etched y 8753. Between x 7149 and 7251 it clears both flanks by over ten levels at 93 of 103 positions. The displaced rows give 2 and 0 hits. The stripe continues through x 7230 and 7238 with margins of 34 and 31. Its eastern end near x 7255 resembles the adjacent clear contact more than either crossing does. The [comparison](src/audit.py) favors a separate crossing. It gives no direct evidence for either hidden vertical connection.

**Where S can pick up a driver.** The [source checks](evidence/east-routes.csv) find two visible gaps at the western taps. The latch 8 feedback contact at (16678,24303) and MLTN input 2 at (16678,24582) share an x coordinate. Only 9% and 14% of the intervening run pass on the two metal photographs. At x 17847, the MLUK drain at y 24516 stops above its own input at y 24578. The brown gap between the rings is visible on the native photograph. Both contact matches exceed 0.92 and only 11% of the run passes at 20×. This disfavors two possible straight extensions. The other end of the bus is still the best place to look for a source. Unlike these gaps, the Q4 and lo4 intervals have poor image registration under the bond. The [map](../views/PIF-coverage.png) leaves all four intervals unconnected.

**A test for the seven loads.** In [tbPhases](tb.sv), take S and flag2 independently from either polarity of each sequencer bit. S feeds MLTN, MLTF, MLUK and MLJB. Flag2 feeds MLCF, MLA4K and MLJB. The test compares the combined J2 output for all 36 pairs against the expected state transitions, and separately checks the latch strobe, pad term, counter load and shift mask. Changing the probes does not alter the reference state trajectory.

| Tap | Previous state when S allows byte capture | State when flag2 allows counter load | States when flag2 asserts the active-low shift mask |
|---|---|---|---|
| Q4 | 001 | 100 | 001, 011, 101, 111 |
| Q2 | 011, 110 | 100, 101 | 010, 011, 110, 111 |
| Q1 | 111 | none | 100, 101, 110, 111 |
| lo4 | 100 | 101 | 000, 010, 100, 110 |
| lo2 | 000, 101 | none | 000, 001, 100, 101 |
| lo1 | 010 | 100, 101 | 000, 001, 010, 011 |

Each column lists states observed across the simulated sweeps, in Q1 Q2 Q4 order. The straight projection predicts byte capture leaving 001 and counter load at 101 but never 100. Only S = Q4 and flag2 = lo4 give that combination among these sources. No hardware observation establishes that the chip exhibits it. The two nets stay open in the ledger.

**With both MLJB inputs free**, the E and S4 term can request a load only in states 010 and 011. The F and inverted S4 term can do so only in 000 and 001. If the lower bus joins hold, MLCF can assert only at 100 or 101 with E, F and flag2 low. Over all 128 combinations of E, F, S4, Q1, Q2, s0 and flag2, reversing the Q1 connection changes 16 J2 and 8 MLCF results. The [clocked test](tb.sv) also exercises independent s0 and flag2 during the phase sweeps.

**If both Q4 projections hold**, the southern load request goes active in just two of the eight Gray states. With S4 high it requires E high and state 011. With S4 low it requires F high and state 000. The separate MLCF zero test goes high only at 101 with E and F both low, regardless of S4. That last prediction additionally requires the lower bus connections across the bond. The simulation observes these outputs without feeding them back into the sequencer.

The [independent switch calculation](src/audit.py) checks all 64 settings of E, F, S4, Q1, Q2 and Q4 for each of the eight possible polarity choices. They give eight distinct pairs of output truth tables. The proposed assignment predicts four active J2 requests and two MLCF assertions across the 64 settings. This gives a way to distinguish the alternatives if internal state observations become available. The logic alone cannot settle the masked tracks.

Solid tracks on the [coverage map](../views/PIF-coverage.png) indicate visible wiring. Gate functions and internal contact assignments are separate hypotheses.

#### The fourth input of the wait gate

**MJX may release a wait at 111 even when all five sampled bits are zero.** This is the second inverter beside the long register MJR. The other inverter, MJY, already appears to reach MLB6. The switch model treats the two MJR nodes separately because some clock and control combinations give outputs that are not complements.

**Trace.** MJX at (19222,19647) reaches the previously recorded tap (19220,20879). Both metal views show the vertical continuing to (19219,21728). From there a lower track runs east between the MLB0A and MLB4 rows to (19757,21726). The two turns score 0.963 and 0.926. Along etched row 7865, 171 of 185 samples clear the flanks by over ten levels. Moving six rows up or down gives 21 or 7 hits. The [vertical measurements](evidence/east-routes.csv) distinguish this contact from the selector output immediately above at (19758,21696). The next run down x 19757 passes every native sample and over 99% at 20× before a stain interrupts the track from y 22508 to 22768. The lower section reaches MLB1F input 4 at (19757,23757). The connection through that stain is inferred.

**Wait test.** At EF = 00 in state 111, isolate the proposed return by setting the five-bit sample to zero and keeping the MJ control high. With MH6.Q high, the direct model retains Q1 for high MJ data and activates MLB6 for low data. Complementary transfer swaps those two outcomes. Low MH6.Q makes MJX high and drops Q1 even though MLB6 is inactive. In the [clocked test](tb.sv) direct transfer in order 1 and complementary transfer in both orders each change 32 of 120 enabled wait decisions when the fourth input is cut and held low. The test seeds Q1 and supplies the other inputs for 111. It does not establish how often the console reaches that state.

#### The western return from F

**One phase bit appears to control both an override and byte capture.** The complementary output of MLB3R reaches the second input of MLA4K and the upper input of a proposed OAI21 at (16231,23092). It may continue to MLTF input 3. This last branch is less certain.

**Trace from the register.** Start at (19268,19361) and follow the [route measurements](evidence/east-routes.csv) north through (19268,19307), then west from (19265,19135) to (16581,19133). The horizontal scores 97.6% and 98.0% on the two metal images. At each end the fixed center wins against both edges after averaging over one pitch, even across the supply rail. The minimum margins are 18.09 west and 11.96 east on the native image and 4.42 and 4.50 on the other metal image. The western vertical from y 19314 to 22893 passes every native sample and 99.7% at 20×.

At (16579,22893) the path splits. The eastern arm takes etched rows 8287 and 8285, turns at x 6149 and continues along row 8324 to the known k1 arm at (17519,22998). The [checks](src/audit.py) compare both flanks on all 33 interior rows of the step. The two displaced profiles have zero hits. The other branch reaches (16580,23118), where the gate arm heads west. The eastern contact on that same row belongs to o2. The 70-pixel shortcut between the contacts fails.

**Three-input gate.** MLFO matches the reflected PWCL layout at 0.727, 0.748 and 0.687 on native metal, 20× metal and etch. The vertically flipped alternative scores at most 0.290. At fixed offsets PU1L, PU2L, PU3L and PU1Q each match above 0.64 on all three scans. All other flips score below 0.36. The separate comparison against the older column library favors a different family at 0.286 over 0.249. Neither older reference matches well. The [receiver cuts](evidence/rsp-cells.csv) resolve the center return and the separate n spur in MLFO, MLH4O and MLH8O. The middle stripe approaches o1. The bottom stripe appears to turn back toward o2 beneath the sixth latch feedback line. The [SI segment review](evidence/rsp-segments.csv) locates the elbow beneath the mask contact. Under the [receiver gate](evidence/east-cells.csv) interpretation, the output is `!((o1 | o2) & !F) = k0 | F`. The output reaches (16451,23269). The inhibit line reaches (16266,23321) from the west on etched row 8441, where 99 of 106 columns beat both flanks. The two contacts appear to feed separate inputs of MLFD.

**Two overlaps.** The track toward MLTF is visible above, between and below the lower-layer bends of RAM_w3 and RAM_w1. It loses contrast from y 23546 to 23584 and again from y 23826 to 24084. Neither overlap has a clear contact to the RAM line. The [SI review](evidence/rsp-segments.csv) follows the upper track across both lower-layer bends to MLTF. The lower paths remain separate. The [map](../views/PIF-coverage.png) projects both layers into the same space here.

**Testable consequence.** With that continuation, the byte enable requires `MLTR.Q & !S & F & !W`. The shift override requires `k0 & !F & k2`. They cannot coincide at settled inputs. Reversing the proposed F connections changes 32 of 256 enable decisions and 32 override decisions in the independent switch calculation. In the [clocked test](tb.sv), an independent S fall with E high and W low is blocked at EF = 10 and passed at 11. With S tied to the trial Q4 track, all 34 captures still occur. Ten start at 10 and depend on F rising at the transition. These tests use settled levels. They cannot resolve propagation delays or prove a connection across the overlaps.

#### How the sequencer may step the six-bit counter

**The proposed count enable is `b & (F | k0)`, with [k0 = E & S4](#e-and-s4-at-the-count-gate).** Here b is the shared sequencer inhibit from MLB5I, F is the phase bit in MLB3R and k0 is high when both o1 and o2 are low. The earlier [counter table](#fifth-feedback-path-and-shared-controls) uses F for a different signal, the output of MLCF. With MLCF low, each high count enable decrements the six-bit word on the next active edge. With the enable low it holds. A high MLCF can select a load instead.

**One output or two?** At (16235,23229), the diffusion pattern resembles the two NAND gates immediately north, MLCH and ML2N. Whole-pair correlations are 0.622, 0.572 and 0.591 on 50× metal, 20× metal and etch. Reflecting left to right gives at most 0.256. The similarity alone cannot choose the circuit. Two vertical wires distinguish the layouts.

* The center stripe at x 16358 runs between the outer drains from y 23244 to 23368. It has 98.1% and 97.2% support on the two metal scans. Excluding the end contacts, the weakest 11-row average is 29.3 gray levels above its flanks. The same test on the separate gates above drops to −3.0.
* The other stripe joins (16381,23269) to (16382,23345). Both metals support the entire span. All 28 samples at etched x 5892 pass. The corresponding 11-row minima are 39.1 here and 0.4 above. This connects the two outer gate rows to MLFO. The shorter return between the inner rows is clearest on the etched image at x 5931. It passes 13/13 rows and disappears past both ends. The lower inner row receives b.

The [eight proposed switches](devices.csv) in MLFD therefore model two pull-down stacks in parallel with separate intermediate nodes and one common output. This gives `ML_zin = !(b & MLFO_n)`. MLP and MLS invert twice, preserving that polarity at Z. The [fixed cuts](evidence/rsp-cells.csv) distinguish the center drain return from the outer gate return. The [full-die map](../views/PIF-coverage.png) shows both gates as modeled.

**Under the MLX2 feedback wire.** The drain contact at (16268,23346) scores 0.921. The proposed 69-pixel return toward MLP at (16188,23415) overlaps ML2_return in both metal photographs. In the etched scan a wide comparison also picks up the bright background past both ends. A narrower check separates a thin ridge at x 5821 from that background. All 18 rows at y 8452–8469 exceed both immediate neighbors by at least nine levels. None of the 62 samples above, below or one column either side do so. The lower horizontal arm clears both flanks on 21/21 columns. The upper arm clears them on 22/24. Only x 5823–5824 at the upper bend fail. Both endpoint ring scores are below 0.65. The [SI review](evidence/rsp-segments.csv) follows the upper finger at y23353 below the original chord, then down the [vertical](evidence/east-routes.csv) to the lower arm. The model keeps ML2_return electrically separate.

**Column coverage.** In the strip from MLWI through MLZ2 there are 29 gates, five latches and one register. Of 64 modeled inputs, 63 have candidate drivers. The last open input is MLCF.in2, on [ML_flag2](#inverted-q1-and-two-open-q4-approaches). The five opposite latch drains have no traced load. Of the 86 recorded ML or MJ segments on this column’s raw port nets intersecting x 16180–16500 and y 19500–24795, 85 have scan support throughout and one has a short gap at the upper bend. This includes 12 arms checked against fixed etched edges and three wires checked on fixed columns in both metals. The blank interval between MLCI and MLCL contains two horizontal crossings and a vertical connection. The count excludes unresolved routes outside the strip, including the eastern o2 bend.

#### E and S4 at the count gate

**Loading and decrementing exclude each other in the proposed circuit.** The [two mask inputs](evidence/block-branches.csv) appear to be the opposite drains of MLB0R and MLS4R. This makes MLA4O compute `k0 = E & S4`, the same function that MLJL computes separately. MLFO gives `F | (E & S4)`, the inverse of the proposed MLBU result. The six-bit count enable is then `b & (F | (E & S4))`. The load decoder MLCF requires both E and F low. The exclusion therefore holds even if the remaining flag2 source is wrong.

| EF at a sequencer restart | Count action with load inactive |
| --- | --- |
| 00 | Hold |
| 10 | Decrement only if S4 is high |
| 11, including a repeat | Decrement |
| 01 | Decrement |

**E route.** The MLB0R.lo spine has a branch at (19409,24059). Following the middle etched lane around the step near x 18633 leads to (18233,24059). The vertical run to (18230,23469) has 99.8% and 100% support on the two metal scans. The 25 pixels below its lower contact give 0% and 37.5%. The eastern gate arm clears both flanks on all 18 exposed etched columns. The upper entry window matches two other east-fed NORs, MLJN and MHB, above 0.96 in 50× metal. Four other copies score below 0.89. The join through the gate to the west arm remains inferred.

**S4 route.** Follow MLS4R.lo north from (19926,19597) to (19926,19332). The center loses contrast at y 19490–19498. The three western runs turn at x 18656 and x 18229 before descending from (17842,19372) to (17842,23522). Both vertical turns have dark edges in the etch. The long descent has 100% and 99.2% support. Two individual rows near y 21644 lose contrast, but the weakest nine-row mean still clears both flanks by 29.5 levels. The [map](../views/PIF-coverage.png) marks the nine-pixel stain, the inferred E crossing and the separate hook toward MLFO as uncertain.

**Checks.** With load disabled, the [switch bench](tb.sv) covers every count with all 16 combinations of b, F, o1 and o2. It finds 704 holds and 320 decrements. With the two mask inputs independent, two of 16 phase trials combine a load and a decrement, giving 27 instead of 31. Connecting E and S4 removes both conflicts. Across 538 edges there are 50 decrements and all 16 loads give 31 with S5 held low and upper word 0111. The [transistor audit](src/audit.py) also finds zero conflicts in 128 settings with the three other flags free. Reversing either mask input changes 16 count decisions. The shared S4 branch predicts MLUR.D equal to S4 at all 34 conditional byte captures with W low. This tests the proposed logic at settled levels. It does not establish a pad waveform.

#### S5 selects the counter load

**S5 appears to drive MLCL and MC1R.d.** From MLS5R.hi at (20110,20629), follow the [northbound wire](evidence/east-routes.csv) to (20112,19309), across the rail and west from (20108,19114) to (15907,19110). The 4,201-pixel west run has 97.7% and 98.1% support. On the rail, fixed centers clear both flanks for 171 native rows and 61 raw 20× rows. The exposed vertical at etched x 5721 clears both flanks on 235 of 237 rows spanning the western junction. The upper branch leads to [MC1R](#two-registers-sharing-the-mbr-clock). The lower branch reaches (15908,22659) and turns east into MLCL.

**Stain check.** The center shifts from x 15906 to 15910 for y 20828–20941, then back. Three-pixel bands at the measured positions clear both flanks eight pixels away on 301 of 301 native rows, with a minimum margin of 1.67 levels. The independent 20× image passes on 106 of 106 rows at a single x of 5724, with a minimum margin of one level. Shifting the whole test to either flank gives zero passes in both images. This is weaker than an unobscured run. Its optical continuity is supported across the previous gap.

**S4 appears to drive MC2R.d.** Its high drain at (19949,19697) approaches a ring at (19949,19286), then crosses the rail to (19946,19136). The rail passes 126/126 native rows, 41/44 raw metal rows and 41/43 etched rows. On the approach, 36 of the 47 rows at y 19513–19559 fail the fixed native test. The opposite drain has a different stain on x 19926. The S4 to MC2R connection remains tentative.

**Prediction.** On load, S5 low takes the four upper bits from the shift register and sets the low two bits. S5 high sets all six bits, giving 63. The [clocked checks](test-results.txt) cover 512 loads of each kind with all 16 upper words. They also check MC1R sampling S5 and MC2R sampling S4 after the selector settles. With the proposed shared clock, the counter uses the previous S5 value even when the selector changes on that edge. The copy holds until the separate MBC clock runs again. Under the [MD4 readout model](#four-wires-from-the-row-bank-to-the-processor), the sampled S5 and S4 bits would gate ME2 and ME3 respectively. The tests do not establish the relative timing of MBC or whether a test pin selects the row.

#### Five southern returns

The [lower tracks](evidence/block-branches.csv) run between the three flag lines and the bottom edge of the routing area. The ledger assigns the connections by contact position and lane order. Of 35 new or revised segments, 24 have solid traces in the [full-die map](../views/PIF-coverage.png). The five lines cross a diagonal bond. No claim of uninterrupted optical continuity is made across it.

| Register-side signal | Western contact | Eastern contact | Proposed destination or source | 20× row west of bond |
| --- | --- | --- | --- | ---: |
| X | (17098,25055) | (19896,25047) | MLB0R.hi through MLJN input 1 to MLTN input 1 | 9046 |
| Inhibit | (15960,25076) | (20058,25069) | MLB1P input 2 toward (15958,23321) then east to (16266,23321) at MLFD input 2 | 9054 |
| S | (17847,25150) | (20105,25142) | MLJB input 2 shared with MLUK, MLTN and MLTF, driver open | 9080 |
| R at MLUK and MLUB | (17708,25196) | (19756,25185) | Proposed MJX via MLB1F input 4 | 9096 |
| T | (17662,25220) | (19386,25218) | MLJQ output to MLUK input 3, weakest turn | 9105 |

**How the paths were checked.** The 15 horizontal segments outside the five bond intervals each exceed 97% support in both metal views. The [audit](src/audit.py) also checks each exposed shoulder in six sections and compares the six etched crossings with both flanks. At x 19897 the five-pixel band carrying E clears both flanks on all 865 rows from y 23955 through 24819, with a minimum margin of 4.8 levels. On S the leg south from (20108,24495) passes every sampled row on both metal scans. All 99 rows of its supply crossing at etched x 7238 clear the flank mean by more than ten levels. X and the eastern inhibit crossing have positive five-row margins against the stronger flank, with four and two individual exceptions. R and T remain weak. T has a dim end contact at the edge of the bond. The R and inhibit descents also cross the bond higher up. The map leaves those intervals dashed.

**Effect on byte capture.** The proposed connections give `MLTR.D = E & S`, where E is MLB0R.hi. If the remaining projection from Q4 to S holds, MLTR samples E and Q4 on the rising pin 9 edge. A subsequent fall of Q4 with W and the third input low opens the eight latches until the next sample. In the [phase sweeps](test-results.txt) the 34 observed captures all followed 001 → 000. Ten followed phase 10, sixteen followed phase 11 advancing to 01 and eight followed phase 11 repeating. The baseline runs hold both qualifiers low and change the byte between edges. A [second run](#the-western-return-from-f) connects the third input to the proposed F complement. A reset from another state with Q4 high could also cause a fall. The simulation tests the consequence of the Q4 projection, which remains open in the ledger.

**Effect on the proposed pin 13 register.** The local labels T and R at MLUK would be `!(E | F)` and MJX. With W low and O high this gives `MLUR.D = S & !(E | F) & MJX & (MH6.Q | stored_nonzero)`. Here stored_nonzero is MLB6_west. The other input path qualifies G with E or F high. Thus the proposed paths select different phases. The [switch audit](src/audit.py) lets the two MJR nodes vary independently. Reversing the proposed MJX return changes 128 hold terms and 48 pad register inputs over 2,048 settings. Neither result assigns a protocol to the pad.

#### Eight stages and the sequencer start input

**The shift path appears to run for eight bits.** The four stages supplying the counter continue into four more registers. The eighth output is the best candidate so far for G. In the proposed circuit that bit can both launch the [Gray sequencer](#a-three-bit-gray-sequencer) and change what the same bank captures on its next clock. The byte bank has a [candidate clock from pin 9](#the-third-branch-of-g). The [southern clock row](#shared-timing-for-the-byte-and-the-sequencer) suggests the sequencer runs on that same edge.

Read the shift order from the incoming bit toward G.

```
MLA1R → MLA3R → MLA4R → MLA6R → MLG1R → MLG2R → MLG3R → MLG4R
                                 bit 4   bit 5   bit 6   bit 7 = G
```

| Register origin in 50× metal | Previous Q → selector input 1 | Parallel input contact | Inverter output → D |
|---|---|---|---|
| MLG1R (17225,20125) | (17633,19496) → (17634,20949) | (17047,21040) | (17185,20855) → (17184,20653) |
| MLG2R (17226,21099) | (17611,20239) → (17609,21938) | (16997,22025) | (17182,21839) → (17182,21623) |
| MLG3R (17224,22047) | (17633,21212) → (17633,22875) | (17750,22968) | (17184,22776) → (17183,22576) |
| MLG4R (17227,23010) | (17655,22162) → (17657,23849) | (17518,23941) | (17727,23756) → (17726,23538) |

**What the scans support.** All 136 [register landmarks](evidence/sites.csv) exceed 0.65 correlation. Each of the eight [local feedback traces](evidence/dual-loops.csv) has at least 98% strong rows in each metal view. The eight combinational cells favor their fitted orientation over its reflection by more than 0.09 in each image. All four central selector contacts score above 0.88. Each AOI22 and inverter pair gives `D = (previous Q & L) | (parallel & R)` for all 16 inputs when solving both transistor networks. Three weak device sites cluster at the second stage. The first three D contacts match the same short leftward arm. The fourth faces east. The [map](../views/PIF-coverage.png) distinguishes the four continuous vertical data wires from their less certain final approaches.

Clock and clear follow x ≈ 17773 and 17796. At MLG2R the clear arm leaves the register at y 21566, steps down near x 17672 and reaches the contact at (17794,21597). The step is visible at etched x 6361. The four selectors also tap the earlier L and R lines near x 17680 and 17703. Parallel inputs 1, 2 and 4 run north to (17044,19274), (16997,19275) and (17517,19279). Input 3 reaches MLA_side through the bend above MLA1R. All four have [candidate northern drivers](#eight-parallel-inputs-to-the-eight-bit-shift-path).

**A break and a faint crossing on the same lane.** At x 17633 the MLA6R wire stops above MLG2R. The opposing contacts at y 20949 and 21212 have long blank stretches between them. Below that, the MLG2R wire to MLG3A loses contrast at y 21611–21620. I checked the fixed centerline against the two neighboring troughs with a three-row mean. The center stays brighter over all 1,646 interior positions at 50× and all 586 checked at raw 20× x 6347. Minimum margins are only 1.4 and 5.67 gray levels. Applying the same test to the break above loses 71 and 39 positions. This supports a continuous lower track while leaving the two outputs electrically separate.

**Where G goes.** The contact at (17819,23122) branches south to (17823,24431) and appears to turn east between MLA4F and MLA4K. Follow the [arms](evidence/block-branches.csv) and [vertical turns](evidence/east-routes.csv) through x 18207 to (19313,22843). The southern fork reaches MLJW input 1. The northern fork reaches MLB2U input 1. At etched y 8052, 41 of 46 columns clear both flanks by over ten levels between the neighboring contacts. The earlier drop at etched x 6428 and turn at x 6756 also clear both flanks on every interior row. **The short step at x 18591 remains provisional.** It only clears the flank average. Some horizontal arms and the last bend toward MLB2U also remain partial. The G assignment depends on these joins.

**Feedback check.** The [switch tests](tb.sv) first exercise all 256 serial bytes and all 256 parallel bytes with direct selector control. Then they reconnect G to both loads and return J through MLJI and MLA4J. Starting with both banks clear, E and F low, the override disabled and no other start request, the first eight serial edges fill the bank. The sequencer samples before the ninth serial edge. Across 512 byte and control combinations the model predicts the following.

| Stored bit 7 | k0 | Sequencer after sampling | Next capture of the eight stages |
|---|---|---|---|
| 0 | either | 000 | Shift again |
| 1 | 1 | 010 | Replace the byte with parallel inputs |
| 1 | 0 | 010 | Clear the upper seven bits and take the inverted northern input in bit 0 |

This tests a possible end-of-shift condition. No byte boundary, packet format or external port assignment follows from it alone. The hold and MLBI inputs trace north to separate contacts at (19152,19307) and (19175,19307). The [southern G branch](#the-third-branch-of-g) reaches MLUN. The [neighboring register](#bottom-register-and-the-other-clock-phase) has a separate clock route.

**Coverage.** Eight gates, four registers, 152 proposed transistor sites and 22 driver-to-load pairs were added. Of 76 new or revised segments, 61 are solid and 15 remain dashed. At this stage 215 of 292 ML inputs had proposed drivers. The other 77 shared 46 nets.

#### Shared timing for the byte and the sequencer

**The byte, the five state registers and the two selector registers appear to run on the same falling edge of pin 9.** That puts a full half cycle between the change in G and the closing of the [five latches](#five-latched-bits-and-a-zero-test). The sequencer can use the new G on the next falling edge. This conclusion depends on the obscured contacts below and on the proposed pad assignment.

The [vertical measurements](evidence/east-routes.csv) separate the clear and clock below MLB4R. The track at (20155,24835) turns west at (20151,24979) onto the WAI branch at x 19581. Its neighbor at (20176,24835) turns at (20175,25000) onto the next row. On etched columns 7255 and 7263, 33 of 44 and 41 of 53 rows clear both flanks by over ten gray levels. Moving three pixels either way gives at most five hits. Both lower corners match two other turns at over 0.92 correlation. At the top, the data contact at y 19875 stops before the clock at y 20071.

Follow the [clock row](evidence/block-branches.csv) west through (18765,25009) to (17778,25011). The paired contact matches the byte clock at 0.958 versus 0.674 for the opposite phase one track below. Six windows on each side of the bond show the stripe on both intact photographs. **The 304 pixels between x 19232 and 19536 are hidden.** The clear already joins the WAI branch east of that gap. The four parallel MK_d drivers now each reach 21 modeled inputs. WAI reaches 59.

**What the etch resolves.** The upper clear arm bends near (19895,19495). On etched row 7055 the western section passes 47 of 53 two-sided checks versus zero on row 7061. East of the turn, row 7061 passes 73 of 80 versus six on 7055. The clock tip on row 7265 passes 13 of 15, and the lower clear arm on row 8770 passes 37 of 44. Both vertical tracks beside MLB4R remain visible to y 24120 and from y 24260 on both intact scans. The 140 pixels between those points include the clear junction at y 24231. Its horizontal arm is visible, but the join beneath the bond is inferred. The [coverage map](../views/PIF-coverage.png) shows 54 of the 58 bank timing segments fully solid. The other four contain these three gaps, with the clear split at its branch.

**Control test with inhibit held low.** See the [closed feedback test](#the-complementary-inhibit-branch) for the different result when MLB5I drives inhibit. The [shared-clock tests](test-results.txt) drive the pin receiver and WAI without forcing latch or sequencer edges. With both flags low, inhibit low, the other start and release inputs inactive and the first serial bit high, the model gives the following sequence.

| Falling edge after clear | Predicted event |
|---|---|
| 8 | G rises, the sequencer stays at 000 and the five latches sample the complemented low bits. The next rising edge closes them. |
| 9 | State changes to 010 while the shift bank takes its replacement value. |
| 10–13 | State advances through 110, 100 and 101 to 111. |
| 14–15 | A nonzero stored low field releases the wait through 011 to 001. Zero holds at 111. |

All 256 bytes were tested at both k0 levels. With the leading bit low the bank shifts again on edge nine. Of the 256 leading-high trials, eight hold at 111. In 12 further tests, loading either E or F high on edge seven starts the sequencer on edge eight and suppresses the five-bit sample. With W high and O low the proposed pad output then goes low on the next rising edge. This tests the wiring hypothesis under settled inputs. The sources of the early flags and the response to simultaneous changes still need tracing.

#### Bottom register and the other clock phase

**The last register in the x 17230 column has a different input circuit.** In the [50× image](../inputs/scans/nintendo_pif-nus_mcmaster_mz_ns50xu_2.jpg), MLTR sits below MLG4A at (17230,24031). All 34 C1 landmarks exceed 0.65 correlation and both feedback loops have at least 99% support on each metal scan. Its clock and clear both leave on the west side. It lacks the repeated pair of shift and parallel enable taps. There is no evidence here of a ninth shift stage.

**Clock.** The proposed [MK_bar](#grounded-pins-10-12-and-14) extension runs south from MKC at (15240,21599) to (15244,24838). Over 3,239 pixels the native profile has no gaps and the 20× view has 98.7% strong rows. The western rail crossing has 67 of 67 strong rows in the etched view. The lower bus runs from (15244,25028) to (17027,25034) with over 97% support in both metal photographs. The counter clock runs one pitch above. The last rise at x 17027 is the weak link, with 66% and 51% metal support and 66% on the etched center at x 6124. The clear has a similar crossing at x 17166 to the [WAI line](#candidate-source-of-the-shared-control). Its two taps at y 24180 and 24497 share an uninterrupted vertical track. The paired clock landing at (17036,25032) matches the horizontal contact template at 0.826. At two pixels either side of etched x 6124, 58/62 rows exceed ten levels and only the last row reverses contrast, at the rim of that landing. The MLTR clear crossing has 42/43 strong centers with positive contrast throughout. The local crossings are supported. The upstream WAI assignment remains conditional.

**Data.** The [cell fits](evidence/east-cells.csv) favor a reflected NAND2 (MLTN) and inverter (MLTY) just west of MLTR on all three scans. Their proposed common contact is at (16870,24527). The two NAND inputs at (17096,24551) and (16678,24582) continue south. The western input appears to be shared with [MLTF and MLUK](#shared-control-beside-the-output-register). Its landing is offset from the exposed stripe. The [southern returns](#five-southern-returns) suggest MLB0R.hi drives the eastern input. The western input shares S with MLJB and still lacks a confirmed source. The candidate inverter drain at (16941,24484) approaches the register through a short lower-layer step, then turns east at y 24558. A straight line from the east NAND input to D would miss the step. At etched x 6166 all 24 interior samples beat the flank average but four do not beat both flanks by ten levels. The native vertical over the step belongs to the proposed complementary output, from (17142,24049) to (17143,24651). The [route table](evidence/east-routes.csv) keeps those signals separate. The complementary output reaches MLTF. The high output still has only a local drain window.

**Prediction.** If the two clock crossings and the local gate assignments hold, MLTR captures the AND of its two inputs on a rising pin 9 edge and holds it on the falling edge when the six-bit counter advances. The [bench](tb.sv) drives the pin receiver, both candidate data inputs and both WAI inputs for all 16 combinations. The bench starts the open NAND inputs low to prevent a zero-time loop with unknown data in the switch simulator. It then tests all four input pairs, changes data after capture and checks both polarities through the counter edge. The initial test values do not imply a hardware reset value. This gives a way to distinguish the two clock interpretations. The chip has not been measured electrically.

Together with the preceding eight-stage analysis this added 10 gates and five state candidates. The 27 additional driver-to-load pairs reached 26 distinct inputs because MKB and MKC share the clock. All six surveyed C1 sites in this vertical strip now have models. Several input sources and output destinations remain open.

#### The third branch of G

**G reaches another register through a NAND and an AOI22.** The contact at (17823,24431) is the upper input of MLUN. Its second input shares a track with the first input of the counter detector MLCF. The NAND result at (17870,24453) goes north to (17870,24322) on MLUA. The output of MLUA at (17870,24260) returns to the data contact at (17869,24075) on MLUR. The two vertical runs have an intervening 45-pixel gap with zero support on both metal scans. Treating them as one wire would short the NAND and AOI outputs.

**Which path is the flag?** From MLCF, follow [flag 1 south and tap](evidence/east-routes.csv) to the [continuation across y 21816](evidence/block-branches.csv), then down from (17135,21816) to (17142,24024). Both metal views support every sampled row of that run. It turns east below the separate o2 track to (17707,24021), then down to MLUN at (17707,24477). The 20× image has a 160-pixel equivalent gap above the first turn. The native scan has a break before MLTR.lo at (17142,24049). The flag continues east and appears to turn north at (18664,24792). The last eastward approach dips below the contact centers. The [lower contact](#source-of-the-first-flag) leads back to MLJR.

**Three rechecked stretches.** The input to MLCF at (16625,22257), the tap at (16624,21816) and the southern return from (18265,24795) to (18664,24792) each have a visible stripe on all three scans. The return follows y 24804 to 24801 between contacts, recorded in `visiblePath50`. At raw 20× the stripe follows row 8954. The etched image separates it at row 8975 from the two neighbors at rows 8981 and 8986. Across the three stretches, more than 70% of the samples on each scan exceed both edges by over ten gray levels. Shifting the measurement by one edge width either way brings that below 5%. The two turns on the return score 0.930 and 0.903. The northern end at (18665,24050) sits close to another contact at (18663,24025). Their contact correlations are 0.887 and 0.923. The two contacts lead to separate tracks.

#### Source of the first flag

**The first flag appears to be R, the output of MLJR.** The [ledger](connections.csv) joins the three inputs MLWN.in1, MLCF.in1 and MLUN.in2 to `east/MLJ_r`. This is a proposed physical connection. The separate input called R in the local MLUR equation below is `MLU_r`.

From the lower contact at (18665,24050), follow the short east arm to x 18712 and the step north to y 24035. The run passes above the register at (18847,24086) on the northernmost of three tracks, apart from y 24058 and 24074. At x 19267 it turns north under the crossing tracks and reaches the drain arm at y 23853, leading east to (19687,23844). The etched photograph separates the two bends at x 6731 and 6933. The centers clear both sides by ten gray levels on 5 of 7 and 52 of 57 rows. Moving three pixels either way gives zero hits. The three horizontal sections at etched rows 8702, 8697 and 8633 each pass on over 70% of columns against both sides, compared with under 5% one edge away. The brief step and the drain identification carry more uncertainty than the long straight runs.

**Column scope.** The strip at x ≈ 19474 from y 19344 through 24790 contains 41 modeled gates and two registers. All 45 outputs have at least one proposed load. Of 90 inputs, 88 have a proposed source, including the tentative MH6 crossing and MLBU → MLB2. The [two remaining inputs](#inverted-q1-and-two-open-q4-approaches) are MLJB inputs 2 and 5. The [selector control paths](#how-the-byte-selects-a-western-input) extend beyond the strip to the [counter decoder](#counter-tests-behind-the-four-western-inputs). 31 of 32 measured segments on the MLB2 to MLB5 return, the buffer, the inhibit branch and the MLS3Y path (raw names MLB2_n, MLB5_mid, MLB5_n, MLB5_p, MLB0_a, MLB0_b, MLS3_q and MLB0_z) have solid traces. The exception is the upper hold track under the stain. These are counts of the current model, not an inventory of every device on silicon. MLJR now has six proposed loads, the three first-flag loads above plus MLB1F, MLB2U and MLBK.

**Extent of the trace.** The route tables contain 93 segments on E including the top branch, F, the MLJN output, the two inverter outputs, R, its first-flag extension, the intermediate MLJF output and the proposed southern extensions to MLTN and MLUK. The [map](../views/PIF-coverage.png) displays 85 as solid. Two segments cross stains on F and E. Six have uncertain sections on the southern extensions. This count includes side branches and excludes the gates beyond these nets. The F input, N gate arm and R output reach the routing channel on distinct horizontal stripes. The exposed R output runs at y 23850, six pixels below the contact center. On the N drain stem at etched x 7059, 18 of 22 rows clear both flanks by over ten levels. Moving three pixels either way gives zero hits. The [audit](src/audit.py) checks these contacts, the E feedback stop and the bend leading to MLBK. A solid line records optical support for the route. It does not prove continuity inside a gate.

**Effect on the circuit.** With the proposed MLJN → MLJP → MLJQ → MLJR chain, `R = E | F`. A rise of G can therefore open the five western latches only with E and F both low. Either high bit holds the four-input NOR MLCF low and allows G to pass to MLUR.D when W is high and O is low. When E and F are both low, MLCF still needs flags 2, 3 and 4 low to assert. The [switch audit](src/audit.py) checks 128 combinations. The [simulation](test-results.txt) drives the two source registers and checks all three branches over 4,096 cases, including the next pad capture. These establish the consequences of the proposed wiring. The F route under the stain and the local inverter contacts still affect the interpretation.

**Visibility inside the column.** In x 19470–19720, y 19344–24790, 128 of 132 ML route segments on raw signals at modeled ports in this strip pass the optical checks. Counts use intersecting bounding boxes and exclude three unrelated traces. Four segments still have uncertain sections. The two stained input tracks to MLB3A are outside this strip.

| Remaining section | What limits the trace |
| --- | --- |
| MLBU → MLB2, vertical | A possible contact at (19602,21996) lies above the MLB2 drain. The vertical to y 22037 loses 17 native samples and 19 in the other metal view. |
| MLBU → MLB2, gate tip | The etched row supports a short stripe but the bend into the first gate at (19651,22037) is unresolved. |
| MLB6 → MLBJ | The central neck is visible south of (19598,22557). Near the first gate at y 22613 the stripe is difficult to separate from the adjacent drain. Only 15/22 etched samples pass on x 7053. |
| MLB4R.lo → MLBH | The exposed arm at y 22860 passes 119/119 native columns and 41/44 on 20× metal. The last bend toward (19651,22845) is inferred. The inner 73 × 35 window matches 01B1e at 0.968 on native metal, but MLB2Z and MLZ2 with west-facing inputs match at least as well. The competing through route remains open. |

**Cross-check with the new counter gates.** In a 123 × 40 window starting at (19625,22835), including the east arm, MLBH matches MLSE2L and MLSE2O at 0.900 and 0.927 on native metal. The west-fed MLB2Z and MLZ2 score 0.782 and 0.744. Restricting the comparison to the inner 79 × 29 window at (19631,22842) gives 0.933 and 0.976 for the east-fed examples and 0.973 and 0.970 for the west-fed examples. The extra match comes from the already visible arm. The gate tip remains dashed.

#### Two short stems beside the drains

The [stored paths](evidence/east-routes.csv) retain the failed full-length measurements. A narrow bright stripe below each contact approaches the next drain. For U the stripe runs six pixels west of the ring center at (19602,21996). For B6 the offset is one pixel west of (19598,22557). Both end near a bend where the next drain obscures the proposed connection. The map marks only the measured middle of each stem solid.

| Source | Native center and inclusive rows | 20× metal | Etched | Weakest margins in scan order |
| --- | --- | --- | --- | --- |
| MLBU | x 19596, y 22011–22026 | x 7057, y 7947–7952 | x 7053, y 7965–7973 | 9, 8, 7 |
| MLB6 | x 19597, y 22571–22597 | x 7057, y 8149–8158 | x 7053, y 8167–8177 | 9, 17, 7 |

Every row is brighter than both flanks six native pixels or two smaller-scan pixels away. Moving the test onto either flank gives zero hits. The [audit](src/audit.py) also checks four gates with side inputs, MLJN, MLJL, MLB2Y and MLA4O. Allowing one pixel of lateral adjustment, none exceeds three of seven rows in 20× metal or four of nine on the etch. The two vertical features therefore support local feeds. They do not establish which gate each feed enters.

The original straight profiles remain in [block-branches.csv](evidence/block-branches.csv). The new `exposedTests` entries for these arms give start, exclusive stop, center, polarity, hits and best displaced count for each scan. Bright centers use +1, dark centers −1. A hit exceeds both adjacent flanks by more than ten gray levels in the stated direction. The comparison uses offsets of eight native pixels or three lower-resolution pixels. L3 has separate tests on either side of the bend. The J buffer uses the same convention down the vertical in [east-routes.csv](evidence/east-routes.csv).

| Exposed segment | Native hits | 20× metal hits | Etched hits |
| --- | ---: | ---: | ---: |
| MLJY → MLJZ | 27/27 | 10/10 | 8/8 |
| MLJI input | 85/86 | 26/32 | 11/24 |
| MLJI output | 48/54 | 14/20 | 13/20 |
| MLJU output | 47/54 | 17/20 | 13/19 |
| MLJD output after the bend | 92/94 | 28/35 | 23/26 |
| MLJO output | 87/115 | 29/43 | 40/48 |
| L2 → MLJM | 127/161 | 38/57 | 85/92 |
| L3 → MLJM, west and east | 130/147 and 72/77 | 41/52 and 23/29 | 44/52 and 12/23 |

**How the alternatives were checked.** The MLJD arm begins at y 22989 then shifts to y 22997. Extending the first row straight gives zero hits in the 94-column window. L3 changes from y 24406 to y 24392. The second row gives zero hits across the western 147 columns. Etched x 6992 to 6991 shows the step over four rows, with neither displaced path passing. At the bond edge, the exposed MLJO drain area matches MLJD at 0.719 and the MLJM entrance matches MLBH at 0.865. The strongest reflected matches are 0.332 and 0.564. A solid mark records a visible track. The gate function, terminal assignment and any separate hidden connection remain hypotheses.

For 20 short [arms](evidence/block-branches.csv) the fixed bright and dark arm rows record the fraction of columns with more than ten levels of contrast against both sides. The reverse fields measure the better of two displaced rows. Fourteen pass on all three scans. The center of the JW return at (19610,23607) also passes. From the drain to the ring at (19610,23686), 63/69 native rows, 20/24 other metal rows and 18/24 etched rows clear both sides. The displaced columns give at most four, two and zero hits respectively.

**The early inhibit path.** MLB6 input 2 at (19336,22503) goes north to (19337,20719), then west beside MLJL input 2 on y 20750. The [MH6 crossing](#mh6-and-the-second-mj-control) is the remaining gap on the path back to the proposed source. The adjacent L1 track appears to come from [MLS4R.lo](#the-first-selector-bit-also-controls-two-nor-gates).

#### Inputs to the pad register

**Local circuit.** All four C1 sites in this strip at x ≈ 17910 now have models. MLUR has 34 [landmarks](evidence/sites.csv) over 0.78 and two [feedback loops](evidence/dual-loops.csv) with uninterrupted support in both metal images. The space between MLA1A and MLA4F is blank on the native and etched scans. The four gates below MLUR favor their proposed orientations on all three scans. The NAND4 has the smallest margin at 0.113 in the etched image. Gate pin assignments remain inferred from layout. The [upper output](#a-possible-serial-response-output-from-mlur) appears to reach a pad circuit.

| Term | Proposed source or contact |
|---|---|
| W | Proposed MLS4R.hi via (19945,24160) and (18233,24084), through MLUA input 1 at (17730,24291) to MLTF |
| O | [MLS4R.lo](#e-and-s4-at-the-count-gate) via MLA4O input 2, continuing from (17842,23988) to (17847,24353) |
| S, T, R | [Southern returns](#five-southern-returns) toward MLJB input 2, MLJQ and MJX. R taps both MLUK and MLUB. |
| E | MLUB input 1 at (18234,24710), possibly shared with MLB6 input 2 via (19340,24802) |
| L | MLUB input 3 near (18133,24772), possibly shared with MLBI input 1 via (19176,24832) |

The three eastbound lines have distinct etched rows at 8975, 8981 and 8986. Across etched x 6580–6705, respectively 121, 111 and 112 of 126 samples separate from both flanks. E moves up a lane near x 18703 after the flag turns north. L stays below it. The L elbow at x 18212 overlaps the flag 2 conductor in both metal views. The exposed stripe at etched x 6551 supports 14 of 15 rows. The model keeps the underpass tentative.

```
MLUN = !(G & flag1)
MLUB = !(E & R & L)
MLUK = !(MLUB & S & T & R)
MLUR.D = !((W & MLUN) | (O & MLUK))
```

**S4 appears to select between two sources.** The [etched track](evidence/block-branches.csv) from the eastern side of MLUA reaches (18234,24299). The [vertical wire](evidence/east-routes.csv) ends at (18233,24084), just below the separate E turn at y 24059. It passes 100% and 99% of the two metal tests. Following the lower of the parallel etched tracks east gives rows 8712, 8720, 8712 and 8711. Their contrasts pass 115/128, 49/49, 102/105 and 67/68 samples. At the step near native x 19267 the dark edge at etched x 6930 continues south. All 237 samples on etched row 8742 from x 6938 through 7174 pass. The endpoint near x 7179 is seven pitches west of the S approach, in line with MLS4R.hi. The bond hides the metal contact. The transfer across the first MLUA gate stripe is also inferred. The p and n gate centers differ by nine native rows, consistent with the offset between the two leads.

Under this assignment W is S4 and O is its complement. The [clocked test](tb.sv) drives both from MLS4R across 2,048 settings. Independent [switch traversal](src/audit.py) finds 128 settings that enable all eight latch inputs. In every one, MLUR.D is low. The tests below that drive W and O independently include combinations excluded by this hypothesis.

With W high and O low this stores G qualified by flag 1. With W low and O high it stores `S & T & R & !(E & L)`. If both selects are low it stores one. If both are high it requires both conditions. No signal name or protocol role follows yet.

**Timing prediction.** The three adjacent contacts at (17754,25034), (17778,25011) and (17801,24989) appear to carry MK_bar to MLUR, MK_d to the eight byte stages, and the WAI clear to both. The two clock buses have over 98% support in both metal views. The crossings have 61/61, 46/53 and 33/42 strong samples on fixed etched columns. The metal evidence weakens over the supply rail, especially on the second and third crossings. The narrower etched check gives 60/61, 53/53 and 38/42 strong samples. The clock landings at (17747,25034) and (17786,25011) match paired contacts at 0.860 and 0.875. The clear has a weaker single landing (0.675) and two reversed rows. It remains tentative. Of the five nearby decoder crossings, the eastern S return at x 17848 and the E return at x 17097 have positive contrast throughout. The western S, T and R crossings still have interruptions. If correct, the byte bank advances on a falling pin 9 edge and MLUR samples its result on the next rising edge, alongside MLTR. The byte bank and six-bit counter would advance together. Earlier tests that drove those clocks independently check their separate logic only.

**Checks and coverage.** The [switch bench](tb.sv) drives the modeled pad chain, byte bank and MLUR through all 512 input combinations, changes data after capture, and checks hold and clear. The [transistor audit](src/audit.py) also checks the proposed E and L links together with MLB6 and MLBI. Swapping E and L leaves MLUR.D unchanged because MLUB is symmetric, but changes MLB5_west in 1,024 of 8,192 combinations. Both high force MLB5_west low and, if O is high, also force MLUR.D low. These are predictions of the wiring hypothesis.

The input circuit and register account for four gates, one register and 62 segments, 51 solid and 11 dashed. The same three-scan test used on earlier gates distinguishes seven adjacent approaches from parallel stripes. A solid line records a visible run. Its electrical interpretation can still depend on a tentative junction. The 48 additional driver-to-load pairs reach 23 distinct inputs because several clock drivers are parallel. Across the ML cells, 552 of 568 inputs have proposed drivers. The other 16 share nine nets.

### A possible serial response output from MLUR

**MLUR appears to feed the pad circuit between TEST1 and ground.** The [board drawing](../references/pif/board-u6.png) calls pin 13 DAT PIF. The [pinout table](../references/pif/pif-nus.html#Pinout) calls it PChRsp. This assignment depends on the [pad order](#grounded-pins-10-12-and-14). On the [full die](../views/PIF-coverage.png) the route continues through a [candidate inverter](#the-first-inverter-at-the-probable-pin-13-pad) to the [two larger banks](#the-two-driver-banks-at-the-probable-pin-13-pad). The package assignment and pad polarity remain conditional.

**What it would send.** When W and flag 1 are high and O is low, the input to MLUR follows G, the last bit of the eight-stage shift chain. With the proposed clocks and clear released, the wire toward the pad would carry the inverse of that bit after the next rising pin 9 edge and hold it while the bank advances. With both selects low the same internal wire would be low after capture. The [512-case test](tb.sv) checks both MLUR polarities across capture and hold. It also checks both proposed pad stages.

**Register end.** The upper comb is a closer match to the three C1 cells above it than to their vertically flipped images (0.916–0.942 versus 0.800–0.816 at 50×). The [drain arm](evidence/block-branches.csv) runs from (17954,23554) to (17540,23562). All 140 sampled columns at etched y 8527 separate from the average of the flanks. Fewer than 55% pass on each competing row. The second comb has local feedback and no traced external load. The [spine](evidence/east-routes.csv) runs between MLG4_last and MLA1_last for the shared portion of their routes. Its support is 100% and 99.67% on the metal scans, falling below 7% and to zero south of the lower turn.

**Across the die.** Follow `east/MLU_lo` through (17540,18741), (20155,18741) and (20155,17198). The wire changes rows at x 22218 and 23735. The [audit](src/audit.py) checks the handedness of the contact pairs and the etched legs at x 7998 and 8546. At x 25222–25292 y 17294 both metal scans lose contrast at the same crossing. The pattern matches the seven through tracks below it with correlations above 0.85 on both scans, versus below 0.51 for the empty row above. The [three-layer review](evidence/polling-gen-segments.csv) follows the line straight through the two vertical etched lanes with no intervening contact.

**Pad end.** The middle of three tracks begins at (29544,17297) and turns east at (29531,21765). Absolute brightness changes at both ends in both metal photographs. Its neighbors WJ_a and WJ_b continue past both turns. The [pad fork](evidence/east-routes.csv) at (29717,21766) reaches (29718,21576) and (29716,22507). All 332 samples of the etched vertical at x 10712 pass. The [ledger](ports.csv) assigns MLUP.in1 as the proposed load. The 22 segments through this fork include 21 solid stretches and the single obscured interval.

**Column status.** For the 22 modeled cells at x 17890–17938 below y 19200, the ledger assigns a proposed driver to 54 of 56 input ports. The two remaining nets are MLU_s and ML_flag2. Flag 1 has a proposed source at MLJR. Two of the 26 outputs lack modeled loads (MLA3R.hi and MLUR.hi). Both pad stages are outside this column.

### The first inverter at the probable pin 13 pad

**The proposed pad circuit restores the polarity of MLUR.Q.** The line from MLUR.lo forks at (29717,21766) to two short stripes between rows of contacts. Their opposite terminals appear to share a second conductor at x 29847. I modeled the two stripes as the complementary transistors of [MLUP](devices.csv). The upper device has six clear contacts per row. The lower has fewer. Each stripe counts as one effective device, independent of the number of contacts. The upper p-channel and lower n-channel assignments depend on the assumed supply order.

**Check against a different pad.** The [measurement code](src/east.py) compares both strips to reflected windows at (4050,23562) and (4040,24543) on the opposite edge. The contacts differ in number, so each 153 × 77 window includes both ends. In a narrower crop the lower strip scores almost equally well unreflected. The full windows give the following normalized correlations. Each rival is the best of the other three orientations for that same strip.

| Strip | 50× / rival | 20× / rival | Etched / rival |
|---|---|---|---|
| Upper (29804,21529) | 0.713 / 0.354 | 0.698 / 0.355 | 0.575 / 0.546 |
| Lower (29809,22507) | 0.623 / 0.315 | 0.591 / 0.284 | 0.455 / 0.301 |

The etched orientation evidence is weak, especially for the upper strip. The [cell table](evidence/east-cells.csv) stores the weaker fit and the strongest rival across both devices, which can come from different strips. The [audit](src/audit.py) checks each comparison separately. The [gate arms](evidence/block-branches.csv) have only 52% and 46% support at 20× over their full lengths. All ten exposed columns on each approach are brighter than both flanks at 20×. The native center stripes pass 58/58 samples each and the etched dark lines pass 26/26 each at y 7789 and 8144. The thin line continuing north near x 29874 is separate from the proposed drain route via x 29897.

**Shared output.** The [vertical trace](evidence/east-routes.csv) from (29847,21547) to (29847,22461) passes 100% and 99.67% of sampled rows on the metal scans and 318/318 at etched x 10759. The upper branch turns at (29897,20971) and reaches the edge of a bank at (30824,20974). The lower branch turns at (30455,22462) and (30455,22628) before meeting the second bank at (30590,22628). All eight runs out to those banks have at least 90% support in both metal scans. Two stretches along the banks remain tentative. The upper end is partly obscured near y 20680 and the lower bank loses contrast near y 23038.

**Electrical check.** The [transistor traversal](src/audit.py) gives opposite results for the two possible register output assignments. The [switch bench](test-results.txt) checks all 512 patterns through MLUR and MLUP at capture, hold and clear. The predicted internal signal is `MLU_drive = !MLU_lo = MLUR.Q`. Both sides of the larger pad circuit appear to receive it. The route to these banks includes 33 solid segments and three dashed.

### The two driver banks at the probable pin 13 pad

**The twelve visible metal fingers reach one bond.** I followed eight upper fingers from x 31452 and four lower fingers from x 31476 to the exposed west lip at (31776,21776). The upper spine is at x 31555, the lower at x 31718. The [measured paths](evidence/pad-rails.csv) follow the perimeter of the bond so they never have to cross its opaque center. The [audit](src/audit.py) requires a continuous path of edge-adjacent bright pixels in each original metal scan at three gray thresholds (135, 140 and 145 out of 255). No gap filling is allowed. All twelve reach the lip at all three settings. The perimeter ground rail and inner supply stay separate from the lip. This confirms visible top-metal continuity up to the finger mouths. It does not resolve every diffusion contact.

**Supplies.** The lower bank’s west side at (30554,22712) and (30554,23011) reaches the outer rail via y 23260 and the pin 14 reference at (33250,16693). The upper bank’s west side reaches the inner rail at (30100,20340) above the drive line. The crossing near (30755,20975) breaks the brightness mask. The wire center there is bright like the section at x 30130 under the broad rail, over 50 gray levels brighter than in the gap at x 30530 in both metal photographs. The etched scan shows a narrow stripe across all three positions. This favors a continuous supply over a passing gate wire. I left the two visible supply sections separate on the map. The VDD assignment remains inferred.

**Driver interpretation.** The inner ends at (30869,20566) and (30631,22668) match the reflected west-side fingers at (2996,23049) and (3224,24700). The weaker of the two reflected correlations is 0.904 on native metal, 0.844 on 20× metal and 0.667 on the etched image. All beat the other three orientations. Both banks appear to receive the same signal from MLUP. With opposite supplies this favors a push-pull stage. I found no separate enable on those two approaches. A high-impedance mode elsewhere remains possible.

[MLUD](ports.csv) represents the eight upper and four lower fingers as parallel switches within each bank. The [smaller output banks](evidence/rim-fingers.csv) have four upper and two lower fingers each. The two inversions predict `MLU_pad = !MLU_drive = MLUR.lo`. With W and flag 1 high and O low, the proposed pin therefore sends the inverse of G after capture. Clearing MLUR predicts a high pad. The transistor traversal checks both possible register polarities. The switch bench checks capture, hold and clear for all 512 patterns. Those checks establish the consequences of the proposed wiring. No package voltage or timing was measured.

**W control.** The westward run from (17730,24764) turns at x 17183. Both metal scans support the entire sampled vertical there. The former x 17174 projection has zero strong samples on the native photograph. At etched x 6178 all 11 samples are darker than the mean of their flanks by more than 10 gray levels. The wire then reaches (16939,24729) at the fourth input of the reflected four-input NOR below MLTN. Its proposed source is MLS4R.hi, conditional at the eastern bond.

#### Shared control beside the output register

**What the circuit appears to do.** A register remembers whether X and S were high together. If S then goes low while W and a third input are low, a common line goes high. It drops on the next active clock edge if S stays low. A change of W or the third input can end the interval earlier. This looks like a qualified transition detector. The eight branches appear to control [a bank of latches](#eight-latches-beside-the-shift-register).

| Signal | Evidence in the [metal scan](../inputs/scans/nintendo_pif-nus_mcmaster_mz_ns50xu_2.jpg) |
|---|---|
| X (`MLT_e`) | MLTN input 1 runs south from (17096,24551) toward (17098,25055). The [southern bus](#five-southern-returns) suggests MLB0R.hi. X is distinct from E at MLUB. |
| S (`MLU_s`) | MLTN input 2 at (16678,24582) reaches MLTF input 2 at (16678,24674). The track continues to (16679,24855). The proposed crossing to y 25148 has 93 of 101 strong etched samples. The horizontal to (17847,25150) beneath MLUK exceeds 99% support on both metal scans. The connection across the rails is conditional. |
| Third (`MLT_third`) | MLTF input 3 at (16585,24698) goes north to (16584,24084). Both metal views exceed 99% over the vertical. The [proposed continuation to MLB3R.lo](#the-western-return-from-f) overlaps two RAM routes. |
| W (`MLU_w`) | The arm from MLUA reaches MLTF input 4 on the right, one gate pitch below input 3. Both gates have a proposed source at MLS4R.hi. |
| Stored complement (`MLT_lo`) | From MLTR at (17143,24651) west to MLTF input 1 at (16939,24651). The opposite drain would give a different result in four of 32 cases. |

**Which way does W go?** The reflected NOR4 layout at (16726,24605) scores 0.883, 0.742 and 0.730 across the three scans, versus 0.435, 0.483 and 0.404 for its reversed rival. The drain at (16756,24629) steps to a stripe at y 24637 and turns down at x 16865 to the center contact at y 24753. The separate W arm enters from the east at y 24729. Two inverters, MLTI and MLTG, restore the NOR polarity. The output at (16941,24861) turns north near x 17002. The bend is weak on the raw 20× metal scan but all twelve interior etched samples support it. The arm at y 24814 reaches the base of the common line at x 17120. The [arm measurements](evidence/block-branches.csv) distinguish the exposed metal from the two offset landings at S and the drain.

```
MLTR.D = X & S
MLT_g  = MLTR.Q & !S & !MLT_third & !W
MLV1_y … MLV8_y = MLT_g
```

**Enable reaches all eight rows.** Starting at the bottom, the [vertical runs](evidence/east-routes.csv) through taps 8 to 2 each have at least 98% support on both metal photographs. At y 21070–21196 only 19% of the raw 20× samples support the proposed continuation to tap 1, compared with 86% at 50×. The dim track to the upper arm at (17114,20723) is visible against both edges on both scans. See the [contrast test](#dim-tracks-across-the-latch-column).

All eight pairs of inverters match the bottom pair in orientation on all three scans. The third pair's narrow central link at (16857,21733) is dark in the native photograph. Measuring the stem against both edges at ±7 pixels, the weakest three-row mean still clears both by 27 gray levels. The corresponding 20× margin at ±3 pixels is 8.33. All four displaced comparisons in each photograph have negative median contrast, and 10 of 11 etched samples support the stem. The [audit](src/audit.py) repeats the same measurement for all eight copies.

**Connection to the proposed pin 13 output.** A high common line requires W and S low. This forces `MLUR.D = !O`. If those levels persist until capture and the proposed clock and pad polarity hold, pin 13 will then carry O. Independent traversal of both transistor networks gives this result in all 256 active cases out of 4,096. Replacing the stored value with present D would prevent the common line ever going high. The [switch bench](tb.sv) checks 256 transitions, including eight active cases, both clock phases and clear. These tests check implications of the wiring model. The pin assignment and timing still need hardware confirmation.

This adds 19 proposed gates and 44 transistor sites. Of 39 added route segments, 35 are solid, two have measured centers with tentative ends, and two remain dashed throughout. X now has a proposed source. S and W still need drivers. The third input may take the complement of F. The internal polarity of the latch controls remains tentative.

### Eight latches beside the shift register

**The proposed circuit can copy a whole byte and hold it while the shift register changes.** Each of the eight branches from MLT_g reaches a pair of opposed controls at a repeated storage cell. The data contacts lead to the complementary outputs of the [eight shift stages](#eight-stages-and-the-sequencer-start-input) in order, with the last stage at the north end. The fifth return passes through [a second latch bank](#five-latched-bits-and-a-zero-test). One output per latch has a [candidate route toward the RAM area](#eight-latch-outputs-toward-the-ram-area). The opposite outputs show no comparable lateral wires. The byte’s use remains open.

| Latch | Proposed source | D contact | Route from the latch |
| --- | --- | --- | --- |
| MLV1L | MLG4R.lo | (16935,20545) | Via (17091,20545) south to (17091,23024) |
| MLV2L | MLG3R.lo | (16938,21079) | Via (17046,21079) south to (17043,22064) |
| MLV3L | MLG2R.lo | (16934,21607) | Via (17135,21607) north to (17139,21118) |
| MLV4L | MLG1R.lo | (16934,22141) | Via (17066,22142) north to (17068,20142) |
| MLV5L | MLA6R.lo | (16773,22660) | Via (16649,22660) north to (16651,21505), west to (16272,21498) through MLY4L into the proposed ML6N_1 branch |
| MLV6L | MLA4R.lo | (16776,23214) | MLN_1 via the step at x 16595 to (16533,23187), above the break separating ML3N_1 |
| MLV7L | MLA3R.lo | (16938,23748) | ML3N_1 via (17093,23748) |
| MLV8L | MLA1R.lo | (16941,24264) | ML1N_1 via (17097,24265) |

**Where the traces separate.** The five new data runs have over 99% vertical support in both metal views. Extending the second straight north to MLG1A.in4 at (17047,21040) would join two different bits. The proposed extension has zero support at 50× and only 27% at 20×, with a continuous gap in both. The fifth path has visible metal on both sides of the neighboring cell but a step inside it and a buried continuation near x 16114 make the source provisional. The last three paths reuse previously traced branches.

**Storage and controls.** All eight copies have one visible return loop. Three arms meet a western strap at x 16670–16678. All sixteen vertical sections have at least 97% support in both photographs. A proposed transmission gate admits data, its opposite admits feedback, and a NAND with an inverter restores the stored level. The [DMG latch schematic](../references/dmg/img/cells/drlatch_ee_sch.png) is a useful comparison. The [layout](../references/dmg/img/cells/drlatch_ee_layout.png) differs. Comparing the comb, feedback and transfer areas separately against another PIF copy gives minimum correlations of 0.8157, 0.8216 and 0.7124 on 50×, 20× and etched views. Some reflected alternatives approach or exceed the weakest etched score.

At MLV8L the proposed enable comes from (16864,24357) and its complement from (16864,24389). Their assignment inside the transfer pair remains conditional. With the proposed polarity, MLT_g high passes D, low recirculates the stored bit, and ML_ctl low clears the high output regardless of enable. The clear branch for row four takes a short step at x 17021 between y 22080 and 22103. All seven interior etched samples support the step. The upper clear crossing at x 17162 from y 21187 to 21551 has only 56% and 8% support in the metal photographs. A separate stepped track is visible beneath it and the nearby enable. There is no clear contact joining those two signals. The [cross-section comparison](#dim-tracks-across-the-latch-column) supports the same local track to rows one and two. The upstream connection to WAI remains conditional.

**What the tests establish.** The [switch audit](src/audit.py) checks 512 assignments across eight proposed 14-transistor cells. Clear permits only zero, transparent mode permits only the applied data, and hold admits both stored levels. The [bench](tb.sv) drives all 256 bytes through the shift bank and checks transparency, retention and clear against a second copy with reversed controls. For example, start with 0xA5 and load 0x5A while MLT_g is high. Before it falls, the proposed high outputs read 0xA5 and the reversed model reads 0x5A. This distinguishes the predictions in simulation. The photographs alone do not settle which phase the chip uses.

**Local wire checks.** I compared the short feedback arms across all eight copies and the step into the fourth clear input. The image of each arm includes part of the end contact. Sampling only the wire between the contact and the gate gives a positive median against both edges in all three views for all 17 arms. The same test one wire width above and below gives a negative median. The fourth clear arm runs at raw row 7974, one row above the projected contact. The [arm measurements](evidence/block-branches.csv) retain the original wide tests. For these rows the layout and reverse fields record the fractions clearing both edges by over ten gray levels on the wire and on the stronger displaced control.

The [vertical](evidence/east-routes.csv) and [horizontal](evidence/block-branches.csv) measurements for the latch bank now show all 71 original segments and the additional fourth-row crossing solid. The upper clear crossing required a separate check of the contact and wire. The fifth data path passes through MLY4L. MLY4L has a weak western contact near (16285,21496) and a stronger eastern contact at (16450,21505). The stepped shape between them is visible. Its internal continuity remains provisional. The rejected connection above row two is recorded separately and excluded from the map. The [port ledger](ports.csv) adds 32 proposed inputs and 16 output locations.

### Dim tracks across the latch column

An intact wire can look faint where a second stripe follows the same direction underneath. The [fixed-track check](src/register_check.py) holds x constant and compares a center band against the brighter of its two edges. It averages over nine consecutive rows at 50× and five at 20×. The original measurements remain in the [route table](evidence/east-routes.csv). The [audit](src/audit.py) repeats the native test on 83 previously rejected runs in ML, excluding 12 pixels at each end and trying five offsets from −2 to +2. The largest minimum in those 415 comparisons is 2.45 gray levels. These are comparison samples from this die. They do not measure the probability of electrical continuity.

| Track | Native x and y interval | Minimum 50× | Raw 20× x and y interval, end excluded | Minimum 20× | Median 20× |
| --- | --- | ---: | --- | ---: | ---: |
| RAM_e6 | 16533, 20140–20225 | 8.41 | 5949, 7269–7300 | −1.67 | 8.27 |
| MLT_g enable | 17114, 21070–21196 | 12.63 | 6159, 7609–7654 | 4.33 | 13.67 |
| ML_ctl clear | 17162, 21187–21551 | 2.43 | 6176, 7652–7784 | −21.40 | 9.53 |

Both RAM_e6 and enable clear the native gap comparisons. RAM_e6 has a weak spot near raw row 7274. The clear line falls inside the gap range at 50×. The weakest 20× reading lies on the contact ring near row 7779. The ring matches the preceding clear contact at 0.889 in raw metal, versus less than 0.50 one pitch either side. Stopping at the ring edge gives a minimum of +0.40, too weak to decide by itself.

**Why the clear line is solid.** The two dark edges and the narrow bright strip between them are visible in the original photographs. I compared the median brightness profile across the wire with both other dim tracks, using the fixed center and excluding the contact margins. At 50× the correlations are 0.874 with enable and 0.911 with RAM_e6. The best of 415 displaced gap comparisons scores 0.716 and 0.731 respectively. The 20× correlations are 0.964 and 0.805. The [route table](evidence/east-routes.csv) retains the weak full-length contrast readings alongside these measurements on `latch clear 2.1`. Solid indicates visible routing. Electrical contact to another layer still requires a separate check.

### A second candidate falling-edge detector above the latches

**A rising eighth shift bit appears to open the five western latches when [ML_flag1](#source-of-the-first-flag) is low, corresponding to E and F both low.** The detector sees the falling complement of G. The same live wire reaches MLWR.D at (17091,20042) and the middle input of a NOR3, MLWN, at (17090,19430). The first NOR input is the shared ML_flag1 line through (16625,19398) to MLCF and MLUN. The third comes from the adjacent register comb. In the proposed C1 polarity the NOR output is high when the stored bit is one, the live input is zero and ML_flag1 is zero. The next sampling edge replaces the stored bit. A change in the live input or flag can end the assertion sooner. This distinguishes the circuit from the detector that opens the eight latches. The output appears to control [the five western latches](#five-latched-bits-and-a-zero-test).

**Where G goes.** The common net `east/MLG4_qn` connects the low comb of MLG4R at (17091,23024) to the byte latch MLV1L at y 20545, MLWR.D, MLWN.in2 and MLB4.in4. Between MLV1L and MLWR the fixed center exceeds the brighter edge by at least 34 gray levels on both metal scans. From (17090,19313) the upper wire turns east at (17093,18926), one track above the two detector returns. Over 99% of that span passes on each metal scan. It turns south at (19242,18926) and reaches MLB4 at (19243,21860). The weaker eastern rail crossing has margins of 7.19 and 1.21 levels after averaging over one pitch. Its stripe matches both neighboring detector crossings on all three scans above 0.79, beating either displaced edge by over 0.12. The two metal turns and the local similarity support the route. The gate polarity still depends on the register model.

**What changes in the model.** If the proposed pin 9 timing holds, the rising clock edge samples the complement of G. The following falling edge updates the shift bank. When G goes from zero to one with ML_flag1 low, the western latches pass the complements of bits 0–4 until the next sample or a change of qualifier. With ML_flag1 high, G instead makes the NAND output MLUN low on the [pad data path](#the-third-branch-of-g). MLB4 sees the level of G independently of the flag. The [device audit](src/audit.py) checks 64 combinations. The [simulation](test-results.txt) checks 2,048 transitions across old and new G, the five data bits, flag, E, F and T, plus clear during an open transfer. The sequencer can therefore respond to the stored five bits even after the live shift data changes. These tests assume settled values and do not establish silicon timing.

| Trace | Physical evidence |
| --- | --- |
| Clock | From (17021,20196) to MLTR at (17027,24707), 99.87% and 99.27% support on the two metal photographs. This puts both registers on the same local track. The more distant pin 9 assignment depends on the southern crossing. |
| Live input | The two turns are connected with full support on both metal scans. The trace continues north to (17090,19313). All nine crossings on the data, NOR and clock arms exceed both shoulders by over 25 gray levels in each photo. |
| Stored complement | The short connection from (16758,19523) to (16757,19460) is much narrower than a routing track. It clears both shoulders in all 15 etched rows at x 6028. In the exposed part of the neck the weakest margin is 35 at 50× and 23 at 20×. |
| NOR output | From (16749,19367) west to x 16602 and south to y 19537, then west toward the proposed MLWI inverter. All 55 interior rows at etched x 5972 have both edges. The output meets the proposed MLWY input. |
| Clear | Two local arms at y 19655 and 19978 meet the lower wire at etched x 5980. In 103 of 106 rows the center exceeds both edges by over ten gray levels. ML_flag1 passes above at the same projected x 16625. There is no resolved via to it. A lower T toward MLY1L supports a shared clear. The remote connection to WAI remains conditional. |

**Shared clear at MLY1L.** A horizontal branch runs from the right-hand clear input region of MLY1L at (16447,19869) to the vertical strap at (16625,19869). The etched center at row 7195 is darker than the mean of both edges by more than ten levels in all 46 sampled columns from x 5931 through 5976. The latch exit matches the corresponding right-hand clear arm on each of the eight byte latches, above 0.69 correlation on all three scans. The four western latches below it lack this extension. The model joins MLWR to the same provisional control as MLY1L. No via to the overlying ML_flag1 is assumed.

The two lower turns are located from the bright centers in the etch. The neighboring dark edges are about four etched pixels farther east. Moving two pixels in either direction from any of the three measured centers gives no passing samples. The [route table](evidence/east-routes.csv) and [arm table](evidence/block-branches.csv) use the prefix `sample` within ML.

**Limits of the identification.** The register has two distinct feedback loops. Of 34 landmarks, 33 exceed 0.65 correlation. Its internal inverted-clock contact scores only 0.341. Comparing the complete clock region with MLTR independently gives 0.892 etched and 0.721 on the 20× metal, versus 0.516 and 0.376 when reflected. The [switch audit](src/audit.py) checks all eight combinations. Choosing the other comb changes two predictions, including the idle state with both the stored and live bits low. The [bench](tb.sv) also exercises both clock edges, changes in the flag between samples and asynchronous clear. Neither test establishes physical polarity independently of the layout.

### Five latched bits and a zero test

**The detector on the complement of G appears to save five bits and test them together.** The inverter MLWI shares its central contact at (16375,19561) with a second inverter, MLWY. From (16602,19600) its output runs south through five taps to (16601,22196). The five spans each have at least 99.4% support in both metal scans. Two local inverters per row supply the proposed transfer and hold phases. The clear arms at x 16159–16161 reach the counter control track. This local connection is visible even though the remote WAI assignment remains conditional.

The same shift stages feed both banks. Reading north to south, the first five stages in shift order run down the western bank and up the byte bank. The shared input wires do not imply simultaneous capture. In the proposed model the western detector can update the five-bit value independently of the byte.

| Western latch | D contact | Source | Same input as | Inner output route to the test |
| --- | --- | --- | --- | --- |
| MLY1L | (16282,19929) | MLA1R.lo | MLV8L | West to (16137,19728), south on etched x 5804, west at y 19868 to MLYN.in3 |
| MLY2L | (16285,20465) | MLA3R.lo | MLV7L | West to (16069,20263), north to (16066,19837) and west to MLYN.in2 |
| MLY3L | (16286,20979) | MLA4R.lo | MLV6L | East to (16557,20785), north to (16556,20220), jog below RAM_e6, west at y 20140 to x 16115 and north to MLYN.in1 at (16113,19806) |
| MLY4L | (16272,21498) | MLA6R.lo | MLV5L | West to (16137,21296), north to y 21195 and west to x 16092, then north to (16090,19758) and west through the step at x 15898 to MLYK.in2 |
| MLY5L | (16445,22017) | MLG1R.lo | MLV4L | West to (15975,21813), north to (15974,19713) and west to MLYK.in1 |

**Two crossings carry the shared data.** The stepped strap inside MLY4L joins the approaches to the fifth byte latch. Its western ring alone is weak. The complete pair of contacts and the step match the corresponding region in MLV4L with correlations of 0.888, 0.920 and 0.674 on 50×, 20× and etch. The [audit](src/audit.py) checks all thirteen sites against another copy. All displaced comparisons score below 0.23. The fifth western input follows etched x 5989 from y 7974 through 8012 under the other data line. All 39 samples exceed the mean of the two edges by more than ten gray levels. These are separate signals. The map shows the repeated physical shapes as solid and the model assumes the local contacts conduct.

**The output routes also separate.** MLY3L passes beneath RAM_e6 at x 16532. The lower jog has 22 of 22 positive samples at etched x 5948 using the same contrast test. At y 21296 the fourth output turns north instead of joining ML2_q. Across the intervening gap no sample from x 5772 through 5790 at etched y 7712 clears the threshold. On the fourth vertical the resampled 20× score drops for 113 native-equivalent rows. Testing raw x 5790 directly from y 7146 through 7647 gives a minimum five-row margin of 27.93 gray levels and a median of 91.2. Both displaced medians are negative.

MLYK and MLYN are candidate NAND gates with two and three inputs. MLYK reaches MLYF by a separate wire from (15524,19738) to (15525,19952). The adjoining MLYN and MLYF resemble the complete NAND3 and NOR2 pairs 01B4a/b and 01B5a/b, scoring 0.888 and 0.892 at 50× against 0.180 and 0.162 reflected. The internal bridge near (15688,19928) is inferred. With the proposed polarities, only five high latch outputs assert MLYF. That corresponds to five zeros in the sampled shift stages. The test says nothing about the three remaining bits. The [following stages](#five-stored-bits-control-the-wait-at-111) appear to connect the detector to the sequencer.

The [switch model](switches.sv) and [bench](tb.sv) exercise both banks over 256 byte patterns, including separate and simultaneous updates, retention and clear. The audit evaluates all 32 detector inputs and 832 internal assignments across thirteen latches. Four new device sites have weak metal support. The middle of MLY3L matches its western neighbor better than the byte-bank example, and some etched reflections score higher than the weakest upright subregion. The circuit and capture polarity remain hypotheses. See the [ports](ports.csv), [vertical runs](evidence/east-routes.csv) and [horizontal arms](evidence/block-branches.csv) under MLY, `latch west`, `decode west` and `read`.

#### Five stored bits control the wait at 111

**The stored bits affect two different states.** The [inhibit branch](#the-complementary-inhibit-branch) can send the controller back to 000 at 101, before it reaches the wait. With R, the fourth input of MLB1F and the shared inhibit low, the [three-bit sequencer](#a-three-bit-gray-sequencer) stays at 111 if the sampled five bits are zero. Any other stored value advances it to 011 on the next active edge. Changing the live shift register while the five latches hold has no effect. R or the fourth input can also release that wait, and the shared inhibit can reset the sequencer. Which protocol field these bits represent remains unknown.

| Driver | 50× track through the channel | Loads |
|---|---|---|
| MLYP, proposed nonzero | (15449,20163) north to (15451,18972), east to (19149,18973), south through (19152,19307) | MLB6.in3, MLB1F.in1 and the local MLYQ gate |
| MLYQ, proposed zero | (15496,20247) north to (15497,18946), east to (19172,18950), south through (19175,19307) | MLBI.in1 and possibly MLUB.in3 through the [southern underpass](#the-third-branch-of-g) |

**Evidence for the two wires.** Both long horizontal tracks exceed 98.5% support on each metal scan. Each of the four turns scores above 0.73 against the reference contact. Moving one pitch north, south, east or west scores below 0.58. At the supply rail the four fixed centerlines stay brighter than either edge over each pitch in both photographs. The smallest margins are 5.55 and 2.75 gray levels at 50× and 20×. Every displaced control has a negative median. Continuing south through either output toward ML4R or MKD fails. The bend at (19850,23655) into MLB1F matches the two turns on the adjacent fourth input at 0.780 and 0.824 on the etch. The best reflected scores are 0.520 and 0.570. All thirteen central samples at etched x 7145 exceed both edges. Neither displaced track does.

**Evidence for polarity is weaker.** MLYI, MLYJ, MLYP and MLYQ resemble four successive inverters. The three T-shaped contacts around (15705,20023), (15711,20125) and (15704,20209) match both 01I3/W7 and the reflected MFI/MFJ example above 0.82 versus below 0.50 reversed. The final ring alone scores only 0.54. The short connection from the first drain at (15605,20069) to the second gate row near y 20101 is inferred. The simulations assume it conducts. Under that interpretation, MLB6 can assert only for a zero sample and MLBI only for a nonzero sample. They select different sources for the return through MLBJ and MLBK.

**Tests.** The [device audit](src/audit.py) checks 2,048 input combinations including the three sequencer loads. The [switch bench](tb.sv) now feeds MLB6 and MLB1F.in1 from the same western wire. The previous bench had tied MLB6 to MLB1F.in4. The revised 65,536-case test passes. A second test drives the actual modeled shift chain and latches, with the latch strobe controlled independently. It inverts the live five bits after capture for each of the 32 values. Only the stored zero waits. Capturing a new nonzero value releases it. These are predictions of the reconstruction.

**Column coverage.** The strip at x ≈ 15565 from y 19681 to 24786 contains 21 proposed gates and three state cells. All 59 modeled inputs have candidate drivers and all 27 outputs have candidate loads across 46 nets. All 74 recorded ML route segments on these nets intersecting x 15565–15813 and y 19681–24786 pass the map’s visibility checks. That count excludes the cell interiors and remote continuations. The [horizontal evidence](evidence/block-branches.csv) includes 39 additional or rechecked etched profiles. At the second ML1R clear arm, the short step below the metal has eight consecutive samples at etched x 5779 that exceed both edges by at least 13 gray levels. Both displaced tracks fail on every row. The two lower MLZ4 inputs step toward each other on etched rows 8249 → 8251 and 8259 → 8257. The ML3R complementary arm includes the formerly missing diagonal between y 22706 and 22690. The two local decoder returns match PSRL and PSRK in all three views. Solid strokes indicate visible routes. The XOR interiors, buried joins, remote clock and clear connections still carry the uncertainties recorded in the [port table](ports.csv).

### Four candidate controller channels

**Column 01 appears to select a controller output and its return together.** Three observations line up. The PHM decoder selects tap1 and ext1 together, then tap2 and ext2, and so on. The [measured contacts](evidence/channel-feeds.csv) land on consecutive pairs of pad circuits. Two strips farther out in each circuit also match the expected layout family. The package numbers below use [REcon slide 66](../references/pif/recon.pdf#page=66) as a hypothesis. The [N64brew die labels](../references/pif/reference-pads.png) put the same physical groups at different pins.

| Select code | Outgoing contact and two scores | Return contact and two scores | REcon output / data | Other die numbering |
| --- | --- | --- | --- | --- |
| 0 | tap1 (29642,14253) 0.892 / 0.909 | ext1 (29627,10373) 0.860 / 0.870 | 15 / 16 | 27 / 26 |
| 1 | tap2 (29644,6492) 0.863 / 0.874 | ext2 (30737,4146) 0.878 / 0.869 | 17 / 18 | 25 / 24 |
| 2 | tap3 (28418,4127) 0.862 / 0.874 | ext3 (25861,4142) 0.859 / 0.871 | 19 / 20 | 23 / 22 |
| 3 | tap4 (23553,4121) 0.827 / 0.870 | ext4 (12410,4134) 0.881 / 0.893 | 21 / 22 | 21 / 20 |

The [layout test](src/audit.py) rotates each edge to face right and compares 1,701 × 550 native metal windows starting 700 and 1,300 pixels outward from the contact. The two references are tap2 and ext1, with tap3 and ext3 substituted for self-comparisons. Both families can move up to 400 pixels along the edge and 100 pixels across it. All 16 expected matches land within eight pixels on both axes. No competing family exceeds 0.337. These scores describe layout similarity. The windows are separate from the original contact checks but taken from the same photograph.

The [switch test](pair12_tb.sv) checks the conditional decoder over 16,384 settings. With PJ_ctl and all three ctl_a high, PHM3 through PHM5, most significant first, select the row. The selected tap follows the second register state, the other taps stay low, and D1 takes the complement of the selected return. The [package pinout](../references/pif/pif-nus.html#Pinout) assigns alternating controller outputs and inputs to pins 15–22. This favors the REcon numbering. It does not show that the machine visits the rows in numeric order, establish pad polarity or prove bond continuity. The two wires in each pair remain separate nets.

**Other pads provide useful checks.** Ext5 at (6436,4134) also resembles the return family (0.892 / 0.894). The middle pad near (9220,4133) resembles the outgoing family (0.831 / 0.814) with a 174-pixel offset. Tap5 already leads to SN2B, so assigning it directly to the middle pad would skip unresolved logic. At the left end of [control B](#two-pad-routes-for-the-shared-control), the return layout scores 0.886 / 0.900. The [clock](#clock-drivers-above-the-sm5-rom) reaches the pad circuit immediately above it. REcon places PIFCLK and RC_COLD there, while the other numbering gives PChRsp and Test 1. At the bottom A branch, the outgoing layout scores only 0.775 / 0.654 with over 300 pixels of displacement, and the return layout is weaker. The two references disagree between Power Good and /Cold. Keep this pad unassigned.

### Two return paths per pad

**Five pad circuits appear to have two separate outputs apiece.** The X path on each reaches a column 01 selector. Three of the Y paths may supply the serial bit, read mode and clock of the same 16-stage register. These are names for internal signals. [Two gates ahead of each return pair](#two-gates-ahead-of-each-return-pair) may share an input. Whether the register samples an external controller remains unresolved.

| Pair | X tap and proposed destination | Y tap and proposed destination |
| --- | --- | --- |
| EIO1 | (29627,10373) → 01B1e.in2 | (29677,10288) → [SD4R.d](#sd4-input-candidate) |
| EIO2 | (30737,4146) → 01B2e.in2 | (30653,4098) → short stub, load unknown |
| EIO3 | (25861,4142) → 01B3e.in2 | (25777,4094) → read_feed to SB1D, SB1N, SD1D and SD1N |
| EIO4 | (12410,4134) → 01B4e.in2 | (12325,4088) → [clock_feed](#common-clock-candidate) to SA1P and SC1P through an obscured section |
| EIO5 | (6436,4134) → 01B5e.in2 | (6351,4086) → L2, possible SN1_select route left open at (15488,9756) |

**Evidence for two inverters.** At EIO1 the two X drain candidates lie at (29734,9391) and (29759,11391). The adjacent gate contacts are (29666,9418) and (29694,11368). Y has a separate drain pair at (29775,9586) and (29775,11259), beside (29700,9609) and (29695,11235). The two output tracks are about two pitches apart. The [device coordinates](devices.csv) mark each end separately. [Vertical runs](evidence/east-routes.csv) and [horizontal arms](evidence/block-branches.csv) describe the long straps in between. The gate contacts, especially where a short arm meets a crowded crossing, and the proposed supply order remain uncertain. The inverter model assumes P above N at the right edge, rotated to P left of N at the top.

For each end, compare the next pad in cyclic order after rotating the layout to the same orientation. The [scores](evidence/east-cells.csv) use the weaker of two matches with 181 × 181 native and 66 × 66 lower magnification windows. Across ten proposed gates the minima are 0.717, 0.538 and 0.599 on 50× metal, 20× metal and etch. Each beats its best reflected control by at least 0.13. EIO3X is particularly weak on 20× metal. The comparisons support the repeated geometry, with no independent proof of polarity.

**A separate outer track.** At the right edge, contacts at (29885,9440), (29887,9640), (29885,10921), (29881,11213) and (29881,11345) follow one vertical line. The four rotated copies run along the top at y ≈ 3889, 3885, 3880 and 3877. The four spans per pad are labeled outer 0–3 in the same route tables, with a separate sense net for each pad. All twenty spans exceed 93% strong samples on both photographs. The central contact near y 10921 faces a wide metal region. The short approaches from the other contacts toward X and Y are less clear at 20×. The proposed sense net connects those two earlier gates. Its upstream source is unknown.

**Two limits on the trace.** At EIO2Y the stub reaches (30653,4198). All 66 interior samples from y 4202 to 4285 fail the vertical contrast test on both metal scans. No supply connection is inferred. At EIO5Y the next 23 pixels toward the SN1_select bend remain unresolved. The [channel measurements](evidence/channel-feeds.csv) preserve the R2 and L2 contacts separately from those of ext4 and ext5.

**Inverter tests.** With the preceding gates disconnected, the [transistor audit](src/audit.py) varies ten independent receiver inputs, six select lines and ext6 over 131,072 combinations. Swapping the five X and Y routes changes D1 in 15,694 cases. With the PHM decoder connected, the [column 01 test](pair12_tb.sv) distinguishes the two assignments in 2,560 of 8,192 cases. In codes 0–4 the two inversions make D1 follow the selected X gate input. The [feedback test](tb.sv) restores the preceding gates, drives the sense inputs for serial data, read mode and clock, then checks the two clock branches and the register contents. These tests establish predictions under the chosen wiring. The photographs alone do not identify the external signals.

### Two gates ahead of each return pair

**The proposed input circuit can send the same bit down two paths or force either path to a fixed level.** Each EIO pair has one local sense track. The A gate appears to combine that track with WT_side. The B gate appears to combine it with a second control. With P above N at the right edge, A is a NOR and B is a NAND. The following X and Y inverters give

```
X = sense | WT_side
Y = sense & control
```

With WT_side low and the second control high, both outputs follow the same input. Raising WT_side would make D1 low for any of the five selected returns. Lowering the fourth B control would hold the proposed shift clock low independently of that pad's sense level. The [shared enable](#shared-enable-for-read-and-clock) may drive the third and fourth B gates. The [rim review](evidence/rim-feeds.csv) links EIO5B to the S4W3081 arm and EIO2B to a rail edge. The EIO1B continuation to EP_f remains inferred across the shadow. The outer track might receive a processed signal. No bond connection, hardware mode or controller protocol follows from these tests.

**What distinguishes A from B.** The two stripes at each end of the proposed gate leave room for an intervening contact. A center connection to the inverter input, with both outside regions on a supply, would give two devices in parallel. A continuous active region with no center contact would give two in series. The [profiles](evidence/pad-profiles.csv) record the actual center and flank levels in all three photographs. The [device rows](devices.csv) use the two stripe positions, separately from the contact probes.

| Right-edge pair | First and second stripe y | Center x,y | Proposed arrangement |
| --- | --- | --- | --- |
| A upper | 9440 and 9463 | 29812,9451 | Series |
| A lower | 11345 and 11313 | 29832,11329 | Parallel |
| B upper | 9640 and 9670 | 29833,9656 | Parallel |
| B lower | 11213 and 11190 | 29832,11202 | Series |

The same order recurs in the four top copies after rotation. The first probe averages eleven pixels across the center and each flank at ±11 native or ±4 lower magnification pixels. The center is brighter than the mean of the flanks in all ten proposed parallel halves and darker in all ten series halves in both metal scans. Etched center levels span 151–176 for the proposed parallel halves and 81–124 for the series halves. The [audit](src/audit.py) repeats the sign test with a seven-pixel strip. Both metal scans agree at 20 of 20 locations, the etch at 19 of 20. Shifting that probe one pixel reduces agreement to 16 of 20 in the worst case. The measurements distinguish two recurring shapes. They cannot prove an electrical contact beneath a crossing or establish supply polarity.

**How the controls reach the gates.** The [right-edge branches](evidence/block-branches.csv) at y 9463 and 11313 reach x 29451 and 29446. The track turns onto the [WT_side row](evidence/channel-feeds.csv) near (29446,4283). Its seven vertical spans exceed 93% in both metal scans. The four top A gates use the previously measured rim pairs 6, 4, 2 and 1. These five gates join WTJ and WYB on the [proposed WYV output](#decoder-control-of-the-five-pad-returns). The uncertain crossing at (14724,4281) could still divide the control into two groups.

| B control | Two taps or rail approaches | Other measured point | Limit |
| --- | --- | --- | --- |
| EIO1_ctl | (29335,9670), (29331,11189) | (28365,4328) via (29334,4330) | Separate from x28325. Bond shadow on x29335 at y7130–7320 |
| EIO2_ctl | (30032,4208), (31560,4208) | Broad rail | Both arms approach the rail. Their tie and level are unresolved |
| EIO3_ctl | (25157,4380), (26681,4380) | (22583,4376) | Candidate EP_f branch at (15123,8118) |
| EIO4_ctl | (11708,4420), (13231,4421) | (14869,4421) | Candidate EP_f branch at (15125,4420) |
| EIO5_ctl | (5732,4302), (7256,4301) | (13634,4304) and (14869,4305) | Shared SM5 arm with S4W3081.in1 |

The eight longer B rows exceed 96% strong samples on both photographs. The six [vertical extensions](evidence/east-routes.csv) beyond the B turns on pads 3–5 score zero on both. The 24 much shorter top approaches are less clear. The ordinary 20× measurement falls to 16% at EIO3A's N sense arm. A fixed five-pixel native probe against flanks nine pixels away exceeds six grayscale levels on over 83% of the interior of every approach. Both tracks displaced eight pixels sideways have negative mean contrast. The weaker measurements remain in the table. The map follows the three-scan route review and retains the EIO1B shadow as a dash.

**Functional checks.** With WT_side and the B controls driven independently, the transistor walk restores both stages for all 262,144 combinations of sense, controls, six independent selects and ext6. Reversing the proposed supply order changes the prediction for D1 in 38,912 cases. The [PHM simulation](pair12-results.txt) drives the five sense lines, WT_side, the five B controls and all eight select codes. The two supply assignments disagree in 5,120 of 16,384 cases. The [feedback simulation](test-results.txt) drives both paths through the decoder and exercises all four 16-stage hypotheses. The predicted differences identify what a future hardware test could resolve. They do not select a supply assignment.

### Shared enable for read and clock

**One decoder selection may open both paths into the 16-stage register.** The line from EQ1.in1 at (15125,9974) appears to continue north past two branches to the pad gates. The [ledger](ports.csv) keeps the original names EIO3_ctl and EIO4_ctl on the gate terminals and joins both to east/EP_f. Its only proposed driver is WJ1I. If the NAND and inverter assignments hold, the register receives the following signals.

```
enable = WJ_a & WJ_b
read_feed = EIO3_sense & enable
clock_feed = EIO4_sense & enable
EQ2_raw = ~(SA1_tap & enable)
```

**Read branch.** From (22583,4376) the [line](evidence/east-routes.csv) crosses two rails and turns west at (22590,8128). At the rail crossings the etched scan supports 97% and 96.6% of the tested rows. Beyond the bend neither metal image supports a straight continuation. The [long arm](evidence/block-branches.csv) runs to (15696,8118), then under a wide stripe to (15123,8118). The adjacent read_feed runs 23 to 25 pixels farther south in the 50× image and 8 to 9 pixels farther south at 20×. The long arm has no gap over two pixels. Moving its eastern endpoint one track up or down produces a gap of 309 or 418 pixels at 50×.

**Clock branch.** From (14869,4421) the line appears to reach (15125,4420). The two buried sections on the read and clock branches pass 92% and 100% of the etched samples at y 2944 and 1606. The upright joining the two branches to EQ1 has no gap over four samples on either metal image. Shifting the southern endpoint of either segment one pitch left or right produces a gap of at least 427 samples. The upper segment has a weak overall registration score of 0.663. Local contact matches at its two ends score 0.924 and 0.927. The two joins, particularly the upper one, remain tentative.

**Testing this interpretation.** The [transistor audit](src/audit.py) runs all 16 combinations of the two decoder inputs and two sense bits. Nine give different clock or read levels than permanently enabling both paths. The [feedback test](test-results.txt) drives the decoder, both gates and EQ2 together. The three disabled selections are each pulsed twice, once for each value of WY_third. The proposed clock and read paths stay low and the register holds its contents. X is forced high in both mixed selections and follows the proposed WY control in the other two. With both decoder inputs high, all four feedback variants pass 16 walking loads and 80 shifts. The address stays fixed during each pulse. Both decoder inputs now have [candidate pad drivers](#two-stages-at-the-bottom-pads). Switching behavior and external signal identities remain open.

### Shared control across the die

**One possible active-low clear reaches several banks.** The [port ledger](ports.csv) groups 52 inputs under `12/ctl`. WAI is the [candidate source](#candidate-source-of-the-shared-control) for 21 previously open inputs, the input to WAB, 17 ML register controls and thirteen latch controls across the two banks, including the [byte bank and MLUR](#the-third-branch-of-g). The [coverage map](../views/PIF-coverage.png) counts all 52 as provisionally driven.

| Local signal | Inputs | Where the candidate line meets the previous trace |
| --- | ---: | --- |
| `ML_ctl` | 20 | Six counter registers, the [bottom register](#bottom-register-and-the-other-clock-phase) and [eight byte latches](#eight-latches-beside-the-shift-register) through the southern bond shadow, plus [five western latches](#five-latched-bits-and-a-zero-test) on the counter line |
| `MLA_ctl` | 9 | Eight shift stages and MLUR |
| `WA_out` | 1 | WAB.in1 at (19345,13531) to the local buffered copy |
| `WV_side` | 1 | WVN.in3 at (4942,20824) via (4942,20669) |
| `PJ_ctl` | 13 | (23206,18271) to PHM3–5, PHU and PHV auxiliary pins and PJ4–7 and PK4–7 controls |
| `ctl` | 3 | (25038,14949) to 01C3 and the existing 01C1–3 control |
| `allow_feed` | 4 | (26788,18899) to the SA1Y, SB1F, SC1Y and SD1F buffer inputs |

Follow slice `WC` in the [vertical measurements](evidence/east-routes.csv) and [horizontal measurements](evidence/block-branches.csv). From WVN, the line crosses the WVI output on a separate layer and bends east at (4942,20062). It crosses two rails, turns north at (13555,20062) and then east at (13558,17622). The exposed centers of the two short crossings pass 100% of samples. The wide crossing at x 19738–20709 passes 90%. The [audit](src/audit.py) samples the fixed centerline and two half-pitch offsets in the second metal scan. Each horizontal metal span longer than 40 pixels in that scan passes over 90% on center and under 1% at each offset. It also checks the two edges of each arm at seven corners or junctions on the native photograph.

**The weakest links are three vertical stretches in the bond shadow.** Measured support at 50×, 20× and on the etch is 82%, 62%, 58% toward PJ, 87%, 65%, 54% toward C3 and 72%, 50%, 61% toward SA. These percentages describe contrast along the proposed paths. The most useful independent check would be another view of the SA descent from (26789,17641) to (26790,18281). Removing that join would separate four inputs. At (25042,17641) one edge continues south but the other disappears. Only the north arm meets the two-edge test.

**Column 03 stays separate.** The line from 03R6.d reaches (23047,16802). Across the next 86 pixels the metal tests pass 0% and 9%. The contact below at (23044,17635) therefore does not justify joining `34/data6` to `12/ctl`. There is also a break after (4941,21666) toward WR. The junction at (14623,17622) has a continuous vertical track north to y 4760 and south to y 25230 with a short fork at y 14545. The upper contact at (14628,8257) leads toward WAI. The branches at (14628,8397) and (4942,21301) remain unresolved. No package signal has been assigned.

**Electrical consequence.** The [switch bench](pair12_tb.sv) drives the same control into WVN, the four two-inverter chains and the register models for 01C3, PJ4 and PK4. It loads all eight register states, checks that the qualified clock advances 01C3 and PK4 independently of PJ4, then holds all clocks high or low. Each of the three combinations that brings the control low clears all three outputs in both phases. All four buffer outputs follow the shared input. The [results](pair12-results.txt) establish the behavior under the proposed wiring. They cannot establish that the obscured contacts join, or that the signal is the external reset. In particular, low control does not necessarily stop the clock. The other two WV inputs can still enable it.

### Shared control above the SM5 ROM

**The WVI output appears to feed both repeated blocks.** The [four western gates](evidence/east-cells.csv) have ordinary library matches. WVA and WVB invert two signals. Their outputs meet a third signal at WVN, a reflected three-input NOR. WVI inverts the result at the local bridge (5158,20738). This gives `WV_bus = WV_side | ~(WV_top & WV_bottom)`. The side input appears to share the [control that crosses the die](#shared-control-across-the-die). The top and bottom inputs still lack drivers.

* The [two short runs](evidence/east-routes.csv) share x 4966. Their y ranges are 20669–20761 and 20792–20859. Both metal scans pass across each run. The intervening gap passes 0% at 50× and 21% at 20×. The third input arrives at (4942,20824). The first input arm is weaker on the etch at 34%.
* From (4896,20699), WVI runs north across the rail at y 20429–20319 to (4896,20193). The crossing passes 89% and 76% in the metal images and 97% in the etch. The [horizontal bus](evidence/block-branches.csv) passes at least 98% in each metal view. Its taps at (6481,20189) and (7493,20186) pass 74% and 84% in the etch. Four other tap locations remain unassigned to devices.
* A gap separates the end at (8120,20184) from the clock line at x 8147 in both metal scans. Directly joining them would bypass the two candidate terminal gates and connect the WVI output to three other drivers.

**The two terminal gates remain uncertain.** WVM and WVZ repeat at a fixed displacement with correlations of 0.97 on native metal, at least 0.88 on 20× metal and 0.76 on the etch. This establishes repetition. The center strap appears to pick up the middle p terminal and turn right to the outer n terminal. That geometry suggests parallel p devices and series n devices. The right p supply connection is obscured. The [whole-cell comparison](evidence/competitors.csv) favors NOR examples (0.26 and 0.27) over NAND examples (0.11 each), with low scores for both families. The [map](../views/PIF-coverage.png) uses hollow gold outlines for these two conditional NANDs.

| Site | Return input | Output | Predicted effect if NAND |
| --- | --- | --- | --- |
| WVM | (6450,20258) | (6465,20438) → WUE | `WUH = WU_left & ~(WV_bus & WU_return1)` |
| WVZ | (7461,20255) | (7477,20435) → WZA | `north_clock = WV_bus & WU_return2` |

For WVZ, a NOR instead predicts `north_clock = WV_bus | WU_return2`. A low bus and high return would distinguish the two directly. The [switch bench](pair12_tb.sv) drives the six boundary signals through WUH, the parallel WZ outputs, PWQ and PK. The [audit](src/audit.py) also evaluates each parallel driver separately. The alternatives differ in 32 of 64 input words. Those are model predictions. No observed clock waveform resolves the choice, and neither a divider ratio nor reset behavior follows from this test.

### Northern clock and input switches

Five contacts on one proposed clock line serve eleven blocks. The clock candidates enter two cascaded inverters in each block. Those local phases select the data or feedback side of an input switch pair. Landmarks 1 and 9 in [block sites](evidence/block-sites.csv) independently locate each clock and data input. The zero suffix denotes the row above the first AOI group.

| Clock contact on 50× metal | Blocks reached |
| --- | --- |
| (28833,10361) | EW0R, EM0R, EE0R |
| (28833,11860) | EW1R, EM1R, EE1R |
| (28838,13362) | EM2R, EE2R |
| (28833,14857) | EM3R, EE3R |
| (28834,16358) | EM4R |

The [vertical measurements](evidence/east-routes.csv) labeled `north spine` run from (28840,9037) to (28833,16427). No contrast gap exceeds eight pixels in either metal view. The [clock branches](evidence/block-branches.csv) reach the register landmarks on both sides. EM3 has the weakest 20× median at 13.3 grayscale levels. In the [bank comparisons](evidence/block-banks.csv), all 22 input strips beat both the reversed template and a one-pitch offset. The EM4 clock P strip slightly favors the reverse orientation, 0.8425 against 0.8411. Record the phase assignment as provisional.

The upper arm runs west to (26889,9033). A transposed W8 inverter template at (26858,8584) matches all three scans, and the short approach scores 56% strong rows on 20× metal and 95% on the etched scan. Both projected gate stripes lie at x 26890. The proposed inverter PQI therefore receives the northern clock. Its output reaches a separate track at (26920,8856). The proposed [driver bank](#clock-drivers-above-the-sm5-rom) sits above the SM5 ROM. At the southern end the proposed lower-layer track at etched x 10391 has 96.6% strong rows before the turn at (28838,18173). That arm runs west to (25019,18175) and appears to continue to [three southern taps](#pwq-capture-and-shared-clear). The short break before the SD4 entry candidate keeps the two nets separate. There is no established link to the southeast clock.

Ten data turns lead to separate short runs of roughly 300 pixels, each above 98% strong rows in both views. The source gates remain unidentified. EM4 has a separate lower-layer candidate below. A straight connection to the EE bus fails both gap tests. The [simulation](test-results.txt) uses one northern clock, with the local switches selecting external data when the clock is low and feedback when it is high. The open-loop test supplies the eleven feedback inputs and the eleven later transfer pairs independently. This tests the switches and their shared phase without assuming a complete register.

### Compact registers in the upper-right rows

The northern and compact groups account for 26 state blocks on this network. Eleven of these receive the northern clock directly. PQI inverts that line for PR7–PR9. Each of those three appears to clock a [group of four](#three-four-bit-banks-feeding-pwq). The PR7 group is in the upper-right rows, and the two other groups lie farther west.

| Cells | Clock evidence in 50× coordinates | Data and output evidence |
| --- | --- | --- |
| PR0 | Separate turn at (28248,5396) | WT_other reaches the data side via (28092,5348). The first output turns at (27745,5371). |
| PR1, PR2 | Shared span from (26628,6251) to (28268,6253) | Four separate via candidates near y 6160–6168. Further destinations open. |
| PR3–PR6 | PR7 output taps the row at (27484,8502) between clock inputs at x 26333, 26982, 27631 and 28280 | Eight contacts near x 26271. Each proposed bit has its own pair. |
| PR7–PR9 | PQI output at (26920,8856) feeds clock inputs at x 26981, 27631 and 28281 | Three data lines and two outputs run west. PR7's other measured connection heads north. |

The [layout measurements](evidence/east-cells.csv) compare PR0 to PR3 and the other nine to PR0 after reflection. The lowest correlations were 0.862 on native metal, 0.731 on 20× metal and 0.720 on etched silicon. The opposite orientations scored below 0.12. Each 632 × 248 window uses its actual footprint. The raw registration starts 12 px west and 20 px north of the interior origin (x, y + 12). The [section measurements](evidence/block-banks.csv) independently fit six parts of 01C1 per cell. All 60 beat the reflected and pitch-shifted alternatives on native metal. The weakest native match was 0.763. Each copy also has two measured [short straps](evidence/block-branches.csv).

The 24-switch model uses ordinary feedback inverters in the two intervals that are shorter than 01C1. The transfer section shifts by about 27 pixels and the output by 66. A second control input like C1's would need additional devices. In each copy the native contrast at the proposed master p stripe was above 21, and one 31-pixel pitch farther along it was below zero. The corresponding n-side probe 22 pixels farther along was bright in every copy, so the two banks do not independently settle the question. These probes use the same peak measurement as [devices.csv](devices.csv) at local x 210 and y 42 or 182 relative to the interior origin, with x reflected for PR0. Reset behavior, output polarity and the active edge remain provisional. Complementary outputs have no assigned external turn.

**PR7 connection.** The [vertical measurements](evidence/east-routes.csv) from (27484,8502) toward PR7 scored 90% strong samples on native metal, 34% on 20× metal and 96% on etched silicon. The gap north to PR4's output at y 8432 scored zero in all three views. The opposite exit below PR7 scored 29% on etched silicon. Keep PR4's output separate. PR8's data approach has only 49% strong etched samples and its first buffer n site is weak on both metal scans.

**Lower data routes.** All three turn south next to the ext1–3 tracks. The rail crossings at y 9412 have at least 97% strong etched samples. The following coordinates trace the wires from the proposed inputs toward column 04.

| Input | Observed path after the westward arm | Channel contact |
| --- | --- | --- |
| PR7 | (25528,8969) through (25528,9412) to (25528,9565) | An arm runs east to the next strip. The straight continuation to y 9728 has only 8% strong samples on 20× metal but 100% in the etched probe. The proposed route through (25528,9728) depends on a buried connection. |
| PR8 | (25481,8946) to (25481,10919), west to x 25410, south to y 13870, then around the short step at x 25317 to (25898,14053) | Contact at (25895,16415) |
| PR9 | (25505,8923) to (25506,9906), west to (25366,9906), south to (25364,14115), then east to (25859,14116) | Contact at (25856,16415) |

The long PR8 and PR9 vertical runs exceed 96% strong samples in each metal view. PR8's 71-pixel westward step has the lowest 20× median contrast of the proposed horizontal spans, 17.8. The aligned tracks past each bend drop below 20% strong samples on 20× metal. No connection to a column 01 output is implied by sharing an x coordinate. The [audit](src/audit.py) walks each chain from its measured input and checks both rejected continuations.

The [bank test](pair12_tb.sv) drives all 1,024 data words, changes the data during hold and checks separate captures. The [shared clock test](tb.sv) runs both northern feedback orderings. Under the proposed polarities PR7–PR9 capture on the falling edge of the northern clock. PR3–PR6 update only when PR7 changes from zero to one. The tests check the consequences of the proposed wiring. They cannot establish silicon timing or identify the bus.

### Column 04 to the compact bank

The three candidate outputs of the rotation circuit run south, turn east and then return north. The [vertical measurements](evidence/east-routes.csv) use the driver cell as the slice key. The [horizontal measurements](evidence/channel-feeds.csv) use the signal prefix `rotation`. Coordinates below are in 50× pixels.

| Driver | First south turn | East end of channel | Proposed destination |
| --- | --- | --- | --- |
| 04G09 at (22584,14837) | (22589,17982) | (25864,17988) | PR9 via (25856,16415) |
| 04G12 at (22607,15279) | (22612,17959) | (25901,17965) | PR8 via (25895,16415) |
| 04G15 at (22629,15719) | (22636,17750) | (25948,17315) | PR7 via (25943,14007) and (25527,14007) |

The main eastward runs have over 94% strong samples on both metal scans. Each output crosses a rail near y 16424 where 20× metal support drops to 47–49%. Etched support there is 86–94%. The three west branches end near x 21654, 21677 and 21700 with unknown loads. The 04G15 path steps north at (23794,17750) to (23798,17317). The gap above it toward G36 scores under 3% on both metal scans.

**Crossing uncertainty.** At PR7 the exposed stripe at etched x 9194 continues above, across and below y 3461–3520. The parallel stripe at x 9190 appears only inside that interval. The 20× metal gap leaves open the possibility that PR7 receives a different signal. At PR8 the etched stripe at x 9116 spans y 5018–5084 with 100% strong samples and less than 4% beyond each end. This supports a short step separate from the longer C1 track at the same metal x. See `exposedTests` for the center and both offsets.

**Possible function.** If the three routes and proposed polarities hold, the northern clock samples three phase signals. With E high, a valid one-hot input and P complementary to Q, the order at PR9, PR8, PR7 is XYZ, ZXY or YZX. PR7 therefore selects Z, Y or X respectively. A rising PR7 then captures four bits in PR3–PR6. With E low the next sample clears all three phase bits. The four proposed data drivers are described below. The phase relationship to the pointer clock remains unknown.

The [switch tests](tb.sv) compare the three outputs against a rotating bit, test an independent PR7 input, and check 128 four-bit loads covering every word in 768 samples. With the upstream registers running, two clock and feedback assumptions produce 767 and 825 loads in 8,192 samples each. These counts describe the test stimuli. The tests sample settled outputs and cannot establish the timing or continuity of the buried connection.

### Four data bits and two phase outputs

The four data inputs and four first-buffer outputs of PR3–PR6 run west alongside the proposed PR8 and PR9 outputs. The table follows each wire from the register side, regardless of signal direction. The last column marks the approach to the crossing. The next section continues west to the proposed drivers.

| Wire | Bend near the bank | Turn west | Western contact candidate |
| --- | --- | --- | --- |
| PR4 Q | 26101,8433 | 26101,8594 | 24976,8591 |
| PR3 D | 26123,8525 | 26122,8617 | 24977,8617 |
| PR3 Q | 26147,8478 | 26145,8640 | 24976,8637 |
| PR4 D | 26170,8455 | 26169,8664 | 24976,8660 |
| PR8 Q | 26167,8879 | 26169,8688 | 25000,8686 |
| PR9 Q | 26145,8903 | 26145,8710 | 24976,8710 then 24976,8685 |
| PR5 D | 26082,8408 | 26082,8753 | 24979,8755 |
| PR6 D | 25991,8364 | 25991,8776 | 24978,8775 |
| PR5 Q | 26036,8384 | 26036,8802 | 24978,8798 |
| PR6 Q | 25946,8341 | 25945,8822 | 24978,8822 |

From the bank to these contacts, all ten long westward [spans](evidence/block-branches.csv) have zero weak samples on both metal scans. Each [vertical step](evidence/east-routes.csv) exceeds 92% strong rows in both views. The four PR5 and PR6 stripes also appear in the etched scan at x 9344, 9360, 9377 and 9394. Their center contrast exceeds ten levels on 87–100% of rows between bends and under 9% beyond. The apparent continuation south of PR4 Q crosses three other lines and is weaker evidence for a stop than the other four tested bends.

**PR4 D and PR8 Q remain separate.** The bends align at x 26169 only 24 pixels apart. At y 8676 the midpoint brightness is 93 versus 207 and 206 on the bends. The corresponding 20× metal samples are 91 versus 154 and 188. The etched samples are 107 versus 161 and 171. The `exposedTests` field records the midpoint coordinates and all three profiles in north-to-south order. A dark gap on all views argues against a local metal connection.

### Four candidate data drivers and their inputs

The proposed circuit has two four-bit inputs. For each bit j from 3 to 6, PDjA and PDjI implement `PRj_d = (A_j & T) | (C_j & H)`. The first four wires A go south and have no assigned source. Each C appears to come from a buffer at the end of a long state block. The same C also goes through two inverters to another track. In this interpretation, H selects a local word and T selects a word from four separate wires. Whether the controls exclude each other in operation remains open.

| Register | Driver output | Middle horizontal span, east to west | C buffer contact | Separate buffered output | A contact |
| --- | --- | --- | --- | --- | --- |
| PR3 | PD3I (21092,11552) | 23767 to 22074 at y 9403 | 21045,11119 | 21463,11335 | 21556,11367 |
| PR4 | PD4I (21134,14484) | 23812 to 22120 at y 9449 | 21043,14055 | 21485,14272 | 21576,14302 |
| PR5 | PD5I (21580,11552) | 23902 to 22213 at y 9541 | 21991,11120 | 21510,11336 | 21602,11366 |
| PR6 | PD6I (21987,14488) | 23925 to 22236 at y 9564 | 21985,14055 | 21529,14272 | 21621,14302 |

**Crossing the channel.** Read the [horizontal spans](evidence/block-branches.csv) marked `register channel` together with the [vertical spans](evidence/east-routes.csv) using the raw net name. On the etched photo the lanes from north to south are PR4 Q, PR3 D, PR3 Q, PR4 D, PR9 Q, PR8 Q, unassigned, PR5 D, PR6 D, PR5 Q and PR6 Q. They occupy rows 3111, 3119, 3127, 3136, 3144, 3152, 3161, 3169, 3177, 3186 and 3194. Strong samples cover 96–100% of each exposed run, with less than 1% at either displaced control. The two sets of vertical legs near the contact rows at native y 9379 and 9633 score over 96% on the etched image.

PR9 Q steps north to (24976,8685). The proposed PR8 Q step south relies on etched x 9002 at y 3144–3152. Both metal scans show a gap, so this ordering is tentative. The unassigned lane stays open. PR3, PR4, PR5 and PR6 Q reach the points at (21114,13043), (21066,14200), (22032,13042) and (22055,12993). The PR4 Q underpass has only 34% support on etched row 3556. [Four selectors](#pr3-through-pr6-returns-to-pwq) may receive these returns.

**Open lane on etched row 3161.** The contact at (24976,8730) has no eastward metal exit. The buried run heads west to (23879,8730) and south to (23879,9379), crossing the IO3 read line on a different layer. Metal continues via (23879,9518) and (22190,9518) to (22190,9633). A second buried section reaches (22189,9874). The metal turns at (22189,9967) and (21211,9963) and ends near (21207,16420) without a via. Both metal scans and the etched scan show no intermediate tap to a device. These measurements describe an isolated conductor, excluded from the electrical routes.

PR3 D has 99.7% support on etched row 3563, but only 57% on the short 20× leg at the west end. The PR4 D step at x 22120 scores 100% in native metal and 29% at 20×. The PR6 D line crosses 19 weak native pixels near a seam, with continuous 20× contrast. At the driver it turns west by 23 pixels. The straight continuation below it is weak.

**Cell evidence.** The four [AOI22 and inverter pairs](evidence/east-cells.csv) match D2 and W5 in the first column with correlations of at least 0.821, 0.812 and 0.755 on 50× metal, 20× metal and etched silicon respectively. Each beats its reversed control. All four central bridges match on both metal scans. PD3's bridge favors the opposite orientation on the etched scan (0.397 against 0.506).

PF3Q through PF6Q are proposed first output inverters. Their contacts line up within three pixels vertically of the [C1 buffer matches](evidence/repeated-cores.csv). The targeted search at (20745,13363) recovered the missing fourth block, scoring 0.878, 0.689 and 0.710. The PL input stages below belong to these same blocks. The [PL fits](evidence/polling-gen-pl.csv) now locate the intervening control stages and the slave sense connections to PF3Q…PF6Q. The C line taps the input of PFjX before reaching PDjA input 3. PFjX and PFjY together match the I3/W7 pair in all three views, with a margin above 0.21 over the reflected pair. The output and A tracks run side by side to the southern rail. Their behavior there differs as described below.

**Shared controls.** Two candidate taps connect PD input 2 to column 04's T and PD input 4 to H. T runs from (21306,17312) to (22683,17312). H runs from (21329,17289) to (22706,17289). Each horizontal run exceeds 94% support in both metal images. Registering both rows together keeps the 20× fit from shifting by one pitch. Each tap pair matches better than moving either end onto the adjacent crossing. The four vertical passages score 77–91% in the etched view. The west H leg also scores 65% just beyond its tap, so its southern extent is uncertain. Both drivers remain open.

**Electrical check.** The [switch tests](tb.sv) first exercise all 1,024 combinations of two words and two controls with a separate phase stimulus. The joined test holds the rotation toward PR7 with f1 low, checks both PF outputs, and varies I and the G03 input as well. In this configuration a fresh phase pulse requires `(T & I) | (H & ~G03_in)`. With both controls low the data gates give zero but the stored word holds. With both high a load gives the bitwise OR. The test produced 1,792 loads and 2,304 holds in 4,096 cases. It assumes a low sample between trials. It cannot establish the buried PR7 connection, real clock timing or which control combinations occur on the chip.

### Four buffered bits reach the upper row

PF3Y through PF6Y appear to drive one input each of four NAND gates, PN3N through PN6N. The long branches leave to the north. At y 16420 the four southern stubs have no matching pair of contacts. Across the next 423 pixels, strong samples cover at most 38% on either metal view. The adjacent four PD inputs have paired contacts scoring 0.81–0.88, compared with 0.62–0.71 on the stubs. The PD routes below those contacts are still open.

| Source | First north-to-east bend | Etched row crossing the vertical rail | Metal contact north of the next rail | NAND input 3 | Buffered result Y |
| --- | --- | --- | --- | --- | --- |
| PF3Y | 21467,10080 | 3345 | 26104,7541 | 26383,7238 | 26430,7216 |
| PF4Y | 21491,10103 | 3353 | 26128,7541 | 26879,7262 | 26925,7171 |
| PF5Y | 21513,10127 | 3253 | 25853,7542 | 27375,7239 | 27416,7126 |
| PF6Y | 21536,10149 | 3244 | 25829,7542 | 27871,7263 | 27912,7079 |

Follow `PF3_copy` through `PF6_copy` in the [vertical measurements](evidence/east-routes.csv) and [horizontal spans](evidence/block-branches.csv). The audit walks the main path from each buffer to the corresponding NAND input. The six bend profiles per path in `exposedTests` give contrast across the two proposed arms followed by both straight-through alternatives. The four etched underpasses between x 8797 and 8836 have 100% strong center samples, with 0% on fixed controls four pixels away. Both vertical crossings exceed 97% in the etched view. At the far end PF5 and PF6 turn back west near x 28590 and 28637. Breaks between groups keep the two segments using y 7240 separate, and likewise at y 7263. The four additional taps on these lines have no assigned loads.

The [cell fits](evidence/east-cells.csv) support a NAND3 (N) and two NOR2 gates (B and R) per group. All twelve beat their vertically reversed templates in all three views. The two common inputs run near y 7310 and 7286. The proposed A inverter between N and R drives R input 1. Y inverts R at the return contact. The short B-to-R branch has midpoint brightness 189–212 on native metal, versus 72–84 in the gap between the two R arms. The 20× samples on the individual gate approaches are weaker, down to 44% strong rows. The etched checks at the gate ends span 68–100%. The B drain assignment and the local input beside the next cell are provisional.

An earlier pass mistook the drain bars of A and Y for outputs of N and R. Each bar lies beyond another pair of gate stripes. The [switch test](tb.sv) now checks the corrected path for all 16,384 patterns. The candidate output is `(copy & enable1 & enable2) | ~(arm | local)`. The first term passes the copied bit when both controls are high. The second can force a one even when the copy is zero.

### Four return paths from PN to PL

The Y outputs appear to return to the data contacts of the same four long blocks whose buffers feed PN. Each neighboring B input follows a separate track into two more columns to the west. Coordinates below are native 50× pixels except for the two etched rows at the crossing near x 24428. The [route table](evidence/east-routes.csv) and [branch table](evidence/block-branches.csv) use PL for the return bundle and PW for the western branches.

| Block | Etched rows Y / B | Y drop | Data contact | Clock contact | B drop | West / east taps |
| --- | --- | --- | --- | --- | --- | --- |
| PL3R | 3336 / 3328 | 22823,9218 | 21373,10541 | 21350,10386 | 18299,9190 | 1 / 2 |
| PL4R | 3320 / 3311 | 22845,9169 | 21392,13476 | 21346,13322 | 18276,9143 | 1 / 1 |
| PL5R | 3303 / 3295 | 22868,9123 | 21419,10541 | 21350,10386 | 18253,9097 | 3 / 2 |
| PL6R | 3286 / 3278 | 22891,9076 | 21438,13477 | 21346,13322 | 18230,9050 | 3 / 3 |

All eight underpasses show 100% strong center samples and 0% on the displaced controls. The four Y drops have at least 98% support on the etched image. In each pair the D arms stop 46 pixels apart at separate contacts. At etched (7701,3820) and (7709,4880) the middle is visibly blank, while the clock line crosses the same interval 56 pixels above. For these short comparisons `etchDark` records 255 minus median brightness. Some 20× metal samples on the clock arms are weak. All five tracks continue toward paired contacts near y 16415. The proposed clock driver is RCKY, downstream of RCKI and possibly RCKA.

The [bank fits](evidence/block-banks.csv) compare both transistor strips separately to C1. All 16 clock and input fits beat the opposite orientation and one-pitch controls on native metal. The weakest orientation margin is just 0.023. The isolated test uses eight switches per block. The [device ledger](devices.csv) now includes the 22 additional switches in each PL body. With the proposed clock low, each PL master input follows its corresponding PN result. With the clock high, it follows a separately driven feedback input even when the data changes. The test exercises both phases for every pattern. This checks the proposed wiring and switch logic. It cannot establish the stored polarity, a capture edge or a complete feedback loop.

**Extended register feedback.** The 50× metal, 20× metal and 20× etched views of PH1R (24112,19786), SA1R (26346,19833) and vertically reflected MBR (19481,12340) repeat the MJR master pair and the stepped gate beside its inverter. The working model follows the MJR and NER returns. The master common drain drives the lower inverter, whose output drives the lower control stack. Its drain supplies master hold and slave load. The upper control drain supplies slave hold. Raw names at opposite ends of a local connection can differ. The closed test joins them by port net.

On PL3R the east strap joins the two control gates and auxiliary input at x21047 near y10681, 10767 and 11030. The lowest arm reaches the p-side contact near (20753,11030). PL4R, PL5R and PL6R repeat the three contacts near x21042, x21990 and x21986. The high tie and buried return order are **provisional/inferred**. The closed test in [tb.sv](tb.sv) exercises all 48 extended registers with controls enabled. The partial tests still expose the feedback nodes to compare alternative orders. The modeled edge and polarity remain hypotheses.

The four B tracks have 16 side branches between x 18019 and 18884. Eight reach the n-side end of a B1b-like layout in the western strip. Eight reach the middle input row of a similar layout to the east. Each match beats its reflection in all three views. The western tap at (18220,14406) is displaced seven pixels from the template row. The visible tracks stop at y 16499, with no strong metal samples below them over y 16519–16810. Four neighboring tracks exceed 80% on both scans. The four B lines also extend west past the drops. All 16 branches have proposed input assignments. Three are tentative because of a second approach from the west and a different arrangement of local contacts.

### Two columns on the same four wires

The five-gate groups in the upper row recur in the eastern strip PU and the western strip PV. The [port table](ports.csv) uses N for NAND3, A for its following inverter, B for the NOR2 on the shared line, R for the NOR2 combining A and B, and Y for its following inverter. The resulting candidate function is the same as in PN, with a separate data input in place of the PF copy. A sixth gate L appears to drive the other B input in these 13 groups. The sources of the shared control tracks remain open. PV6 and PV7 have [candidate data returns](#pv6-and-pv7-feedback-across-the-channel).

| Control pair | Groups in physical order | Shared B lines in that order |
| --- | --- | --- |
| PU1 | PU1, PU2, PU3 | PN6, PN5, PN3 |
| PU4 | PU4, PU5, PU6, PU7 | PN3, PN4, PN5, PN6 |
| PU8 | PU8, PV8 | PN6, PN5 |
| PV1 | PV1, PV2 | PN3, PN6 |
| PV6 | PV6, PV7 | PN5, PN6 |

**Polarity evidence.** The 34 proposed output inverters were compared across orientations. The four PN groups use PV1 as a reference and the thirteen vertical groups use PN3. Each 44-pixel window scores above 0.86 and 0.74 in the two metal images. The weakest etched score is 0.415. All three images favor the proposed orientation. The six additional inverters A and Y at PV3–PV5 score 0.80–0.93, 0.72–0.84 and 0.64–0.76 respectively in the three views. The [audit](src/audit.py) separately checks the common bar, the source straps and the two intervening stripes. The A stripes lie about 16 and 24 pixels in from the bar. Both Y stripes lie about 16 pixels in. Native contrasts exceed 20 at all 80 sites. Some 20× samples are weak. These are repeated structures with a proposed circuit interpretation. Their cross-matches alone cannot prove the gate connections.

**Wire direction.** In PU the shared line enters B from the left. In five PV copies a branch approaches on the right, aligned with the outer n-side strap. The earlier reading of this alignment as a diffusion connection was too strong. The same geometry occurs at the six previously assigned B inputs in column 01. At all five PV copies, contrast on the opposite approach is below 25 while the right branch continues beyond the rail. The measured B drain goes separately to R. All 13 B-to-R links have at least 89% strong samples on both metal scans, with zero strong samples on native metal across the break between the R inputs. This favors a shared input. The right-side crossover is still obscured. PV3–PV5 have contrast above 60 on the opposite approach. Their different routing is [described separately](#the-three-middle-receivers-and-their-six-channel-crossings).

**Outputs.** PU4 through PU7 have separate Y wires at (18322,12236), (18340,12728), (18363,13222) and (18386,13716). They pass the rail near y 16499 and reach (18320,17717), (18343,17740), (18366,17763) and (18390,17787). The etched legs at x 6593, 6601, 6609 and 6618 have 96–99% strong samples. These four tracks continue east to the proposed PJ bank. PU8 and PV8 share the two N controls and the two proposed L controls but have separate data inputs and Y outputs. The two gaps between these arms have median contrasts below ten on both scans.

**Local gate L.** Each group has a three-input layout beside B. PU1–PU3 are upside down. An independent placement at (20769,18558) provides a layout reference with the external turns on the opposite side. The [fits](evidence/east-cells.csv) score 0.846–0.918 on 50× metal, 0.744–0.878 on 20× metal and 0.674–0.783 on the etch. All reverse orientations score below 0.35. The reference is outside the 13 proposed gates. These matches identify a repeated layout. The [original column templates](evidence/competitors.csv) give weak and conflicting evidence for its function.

**Connections.** The short [L to B tracks](evidence/east-routes.csv) pass on over 90% of samples on each metal scan. Input 1 appears to branch from the N data wire. The other two inputs follow the groups in the table, with over 94% support between consecutive contacts. PU8 and PV8 approach the same two contacts from opposite sides at (18806,15688) and (18783,15720). Their data wires appear separate. The intervening row at y 15658 scores only 9.4 and 8.0 median contrast. The westward PU8/PV8 data assignment at (18411,15665) is tentative, as is the PU5 jog through (18710,12682) where the ring match scores 0.675. See the [horizontal measurements](evidence/block-branches.csv) and [input coordinates](evidence/east-pins.csv).

**Conditional logic.** Let A be the data input, B and C the two shared controls in order from the data side. Within each upright 248 × 124 window the p stripes are near y 44, 64 and 97. The proposed p supply tap at (28,81) sits after the second stripe. The n side reaches the opposite rail at (230,112). The first two p stripes are only 20 pixels apart. If their shared diffusion has no additional contact, the p path is output → A → island → B → supply with C in parallel across the whole path. The [audit](src/audit.py) enumerates three-switch n networks with the output and ground at the two ends, allowing the middle device to bridge different nodes. It requires all inputs to matter and exactly one supply to reach the output for every word. Only the OAI21 truth table `~((A | B) & C)` survives those assumptions. The proposed n circuit places A and B in parallel and C in series.

The center bar has a visible break at (122,53). The return to the output and the n-side spur remain inferred. If the third p device instead returns to the small island, the same search also admits AOI21, `~(A | (B & C))`. The [switch tests](test-results.txt) exercise 65,536 joint patterns, all 32 original input combinations and all 64 with L connected per group. They verify the proposed circuit under those assumptions. The hidden contact and external protocol remain unresolved.

#### The three middle receivers and their six channel crossings

PV3–PV5 share four controls but have separate data wires. In each group the NAND and its output inverter A face the opposite way to PV1. The data line runs from N.in3 to **L.in2**. In the other 13 groups data enters L.in1. The [vertical measurements](evidence/east-routes.csv) give over 98% strong samples on both metal scans along each data line and at most 11% in the intervening gaps. Each of the eight shared spans passes at over 98%. PV5 connects the second enable to the common track at (18148,13067). The [etched row](evidence/block-branches.csv) passes at 112 of 119 positions. The sources of the other three controls remain open.

| Receiver | Data at N → L | Proposed B.in1 | Y output turn | Western fork of data |
| --- | --- | --- | --- | --- |
| PV3 | 17811,12112 → 17811,12453 | PN4 at 18268,12312 | 17664,12189 | 17147,16220 |
| PV4 | 17811,12607 → 17807,12943 | PN5 at 18240,12805 | 17639,12682 | 17124,16252 |
| PV5 | 17807,13098 → 17807,13440 | PN6 at 18217,13300 | 17613,13175 | 17101,16282 |

**Internal returns.** Each B fits the NOR2 at 04G07 above 0.94 in native metal and above 0.77 in the etch. The B to R path passes all 12 sampled etched rows per copy at x 6430. The proposed A to R path crosses Y. Only 8, 13 and 18 of 20 etched rows pass respectively. Both returns are tentative. The westward approach beside B is visible, but its connection remains unresolved. Testing the usual central L to B bridge gives zero strong samples on either metal scan in all three copies. The [ledger](ports.csv) therefore keeps L.out separate from B.in2. An offset or buried connection remains possible. The [comparisons](audit.csv) also favor a different gate family for PV4L and PV5L, so the OAI21 interpretation is conditional.

**Across the channel.** Three output tracks head to distinct C1-like layouts. Three more return from nearby chains of inverters PHM3–PHM5. Each data line also forks west before it reaches the channel. The [route table](evidence/east-routes.csv) uses intermediate sampling points to accommodate offsets between photo tiles. The six [underpasses](evidence/block-branches.csv) give 86–93% strong samples in the etched image and under 5% four rows away. Both horizontal metal sections exceed 94% on both scans. The eastern vertical sections are weaker at 71–77% on the etch, so they remain tentative.

| Receiver | Etched rows toward register / back | Last Y turn | C1 data landmark | Return driver J | Sense contact candidate |
| --- | --- | --- | --- | --- | --- |
| PV3 | 6388 / 6463 | 23146,22929 | 23293,22938 | 23080,22122 | 23412,22411 |
| PV4 | 6396 / 6471 | 23126,23952 | 23296,23961 | 23053,23138 | 23415,23434 |
| PV5 | 6404 / 6480 | 23113,24981 | 23305,24990 | 23033,24157 | 23416,24454 |

The [audit](src/audit.py) locates the C1 data feature from the clock end of each layout independently of the traced wire. All three horizontal arms end within one pixel in x and nine pixels above the matching landmark. The six tracks stop at their respective turns, with under 9% support over the next 140 pixels. These observations support the proposed pairing. The ledger now includes the final joins as tentative. The three blocks count as partial state candidates.

**Electrical check.** Each D → I → J chain inverts its independent sense input three times. With its result called `data`, the proposed output is `(enable1 & enable2 & data) | ~(PN_arm | B_other)`. The separate local result is `~((select | data) & active)`. The [switch bench](tb.sv) and the independent transistor walk check 8,192 combinations. Connecting B_other to the local result changes one or more outputs in 4,228 words. Reversing PN4 and PN6 changes 2,752 words with B_other independent. These are differences between hypotheses, without a hardware observation to decide between them.

#### PHM3–PHM5 state and clock paths

The three receivers appear to return data to the same three blocks that feed them. In each lane the sense contact drives D → I → J, the resulting copy feeds N and L, and Y comes back to the proposed register data input. These connections explain a possible read and update path. The other input to B and the polarity of the stored bit are still open.

| State candidate | Clock turn → landmark | PJ control tap | X output → northern pair |
| --- | --- | --- | --- |
| PHM3R | 23169,23085 → 23402,23086 | 23193,22705 | 23010,22261 → 23020,18271 |
| PHM4R | 23173,24105 → 23405,24106 | 23195,23728 | 22961,23278 → 22974,18271 |
| PHM5R | 23182,25136 → 23414,25138 | 23197,24747 | 22917,24297 → 22927,18271 |

**One input, two clock drivers.** The inputs to PHMI and PHMCI connect at (22497,18509) and (22497,18671). Both metal views show a continuous track between them and a gap below. Each driver uses two inverters. PHMJ feeds all three blocks, while PHMCJ appears to feed the existing PJ clock at (22402,19580). Above their respective outputs, fewer than 17% of samples support continuing straight to the channel. The [clock arms](evidence/block-branches.csv) each have over 96% strong samples on the etched image.

The common input may be PL_clock. The wire from (21348,16415) turns east at y 18122. At x 22496 the proposed descent passes 117/117 fixed center samples on native metal and 35/41 on 20× metal. Half-pitch probes on either side pass at most one sample. Only 39.5% of the etched descent passes the longitudinal test. The buried junction stays tentative. The westward PJ control link from (22417,24724) to (23197,24725) is also provisional. Its etched arm passes 89% of samples. The next contact just 22 pixels below it feeds PHM5R.

**Physical checks.** All 42 non-output [bank fits](evidence/block-banks.csv) beat their reversed and displaced competitors in native metal. Five of six C1 output windows favor the reversed comparison. The model instead uses separately measured X inverters, each preferred over its reverse in all three views. Each X and its neighboring D appear to [feed the six-way selector](#phm-selection-of-the-six-external-paths). The [control measurements](evidence/block-controls.csv) span a ten-pixel photo seam at PHM5. Refitting the lower half within twelve pixels puts the p and n return stripes at y 24819 and 24820, within one pixel of the external turn. The PHM3 p-side control orientation disagrees in the etch despite both metal views favoring the proposed orientation.

**What the model tests.** The [switch bench](tb.sv) drives the shared input through both clock buffers. It exercises the three sense paths through PV3–PV5 and back to the master input switches over 16,384 settled points. The master input follows Y in the low phase and an independent feedback stimulus in the high phase. The [landmarks](evidence/block-sites.csv) for transfer sites 19–21 match above 0.91 after local registration, while site 18 scores below 0.16 for all three. The model leaves internal feedback and both middle controls independent. A complete capture and hold cycle is unverified.

#### Shared receiver controls

The five groups in the table each have three inverters I, J and K beside another copy Q of the three-input layout. The [measured contacts](evidence/east-pins.csv) put Q before two successive inversions through J and K. The output of K feeds the first enable of every N in the group. I independently inverts the second input of Q and feeds the second input of each L. The second N enable appears common to all 16 receivers, including PV3–PV5. A fourth long track reaches a proposed three-input gate G in each group. Its output appears to feed the third L input through inverter V.

| Group | Q output turn | J to K bridge | K output to first enable | I output to L | Separate Z contact at channel |
| --- | --- | --- | --- | --- | --- |
| PU1 | 18767,10008 | 18985,10163 | 18767,10202 | 18814,10078 | 19132,16499 |
| PU4 | 18760,14405 | 18977,14251 | 18759,14213 | 18806,14335 | 18550,16499 |
| PU8 | 18759,16111 | 18976,15957 | 18759,15921 | 18806,16042 | 18783,16499 |
| PV1 | 17763,11304 | 17980,11150 | 17763,11112 | 17810,11234 | 17524,16498 |
| PV6 | 17756,14978 | 17973,14822 | 17756,14784 | 17802,14907 | 17780,16499 |

**Four tracks between PU and PV.** The [vertical measurements](evidence/east-routes.csv) split each track into seven intervals between observed contacts. Every interval has over 95% strong samples on each metal scan. Intermediate bends in the separate Z paths mark sampling positions at changes in scan alignment. The five Z contacts remain distinct. No external driver has been established for these wires.

| Track | North contact | South contact | Proposed destination |
| --- | --- | --- | --- |
| PV_bus_b | 18137,9861 | 18128,16499 | Q.in2 and I.in1 in all five groups |
| PV_enable2 | 18160,9861 | 18152,16499 | All 13 N.in2 contacts, preserving the original group names in the raw fields |
| PV_bus_d | 18183,9861 | 18175,16499 | G.in1 except in the reversed PU1 layout, where it reaches G.in3 |
| PV_bus_a | 18207,9861 | 18198,16499 | Q.in1 in each group |

**Uncertainty.** The [crossing checks](evidence/block-branches.csv) compare both metal scans with fixed etched rows. All five second-enable arms pass at over 95% in native metal and 94% on the selected etched rows. The B feed steps near (18321,9931) in PU1 and (18134,11366) in PV1 are tentative. In PV6 the proposed feed passes through the I input stripe from (18128,14939) to (17802,14938). Native support is 93% but only 24% passes in 20× metal. The etched row 5412 passes at 78% against 68% four pixels away. That join remains tentative. The [audit](src/audit.py) checks the three gaps per group between nearby tracks, the center bridge and the two supply features of Q. The scans locate every Q stripe within two native pixels of its projection. Q shares L's unresolved internal contact.

**The third L input.** The full G window gives a modest match to AOI21 cell 02G63 (0.57–0.63 at 50×). The [audit](src/audit.py) separately compares each transistor bank with another AOI21 cell, 02G07. In all five copies, the two banks score 0.88–0.93 and 0.78–0.81. Each wins by over 0.10 against NAND3, NOR3, OAI21 and the opposite orientation. All 30 stripes land within three pixels of their projections. The adjacent V matches the inverter at (17847,11567) at 0.94–0.96 in 50× metal. The G to V coordinates below mark the window between two contact rings. The [pins](evidence/east-pins.csv) retain both centers.

| Group | Proposed J branch endpoint on G | Etched x and rows, end excluded | Rows passing | G to V window | V to L.in3 turn |
| --- | --- | --- | --- | --- | --- |
| PU1 | 18985,10241 | 6829, 3685–3707 | 21/22 | 18980,10317 | 18790,10362 |
| PU4 | 18977,14173 | 6829, 5136–5158 | 19/22 | 18972,14096 | 18782,14050 |
| PU8 | 18976,15881 | 6829, 5752–5774 | 21/22 | 18972,15804 | 18782,15758 |
| PV1 | 17980,11073 | 6466, 4013–4035 | 22/22 | 17976,10996 | 17786,10950 |
| PV6 | 17973,14744 | 6466, 5342–5364 | 21/22 | 17969,14667 | 17780,14621 |

The proposed branch starts at each J to K bridge above and crosses the K drain. On the [etched scan](evidence/east-routes.csv), 104 of 110 rows pass at the center. Two pixels either side, at most one row per group passes. Metal support is 72–90% at 50× and 43–68% at 20×. The track is visible, but which layer connects across the drain remains uncertain. In the proposed circuit J is the single input of the AOI21, with the other two inputs Z and PV_bus_d forming the AND pair.

**Predicted behavior.** With A and B the two bus tracks, Z the group's third Q input and G the common second enable, the proposed gates give `enable1 = ~((A | B) & Z)` and `local2 = ~B`. If Z is low, G alone enables the data path. If Z is high, both A and B must be low for G to pass data. B also controls whether a low PN arm can set a bit independently of its previous value. With the proposed J branch, V supplies `local3 = J | (Z & PV_bus_d) = Z & (A | B | PV_bus_d)`. The [switch bench](tb.sv) checks all 256 combinations of A, B, PV_bus_d and the five Z inputs. The [PV6 and PV7 feedback checks](#pv6-and-pv7-feedback-across-the-channel) also include the shared controls.

### Paired southern feedback banks

The most likely local operation is `next = (old & PU_out) | set` per bit. A high set input writes one. With set low, a high PU output preserves the bit and a low PU output clears it. These names describe the proposed gates. The external meaning of the four bits is unknown.

| Source | Middle input turn | Receiving register in the [survey](evidence/registers.csv) | Feedback from Q | D contact | Set buffer output |
| --- | --- | --- | --- | --- | --- |
| PU4Y | 22276,23679 | PJ4R · R22525_22825 | 22821,22937 | 22484,23354 | 22824,23852 |
| PU5Y | 22258,20745 | PJ5R · R22532_19891 | 22831,20004 | 22491,20420 | 22822,20907 |
| PU6Y | 22229,23679 | PJ6R · R21627_22825 | 21925,22935 | 21588,23355 | 21927,23850 |
| PU7Y | 22212,20599 | PJ7R · R21635_19746 | 21937,19860 | 21596,20275 | 21933,20769 |

**Route evidence.** The [horizontal arms](evidence/block-branches.csv) change layer near x 19738 and return near x 20709. At etched rows 6413, 6421, 6430 and 6438, 87–93% of samples across x 7104–7453 pass the contrast test. Four pixels above and below, at most 2% pass. The second crossing south to y 18277 is less certain. Etched support is 66–76% and parallel tracks are strong too. The assignment depends on the order of the four turns. The [vertical runs](evidence/east-routes.csv) below that rail have over 98% strong rows in both metal images. Continuing past the four destination contacts gives at most 13%. The short PU4 input arm has eight weak samples out of twelve in 20× metal and none in 50×.

**Local circuit.** Each G matches a vertically reversed 02G07, followed by an A4 inverter. At the proposed AOI21, the top stripe takes the register output, the middle takes PU and the bottom takes the separate set input. The apparent straight connection between the top and bottom contacts scores below 7% in both metal views. Both the return from Q and the inverter drive to D exceed 97% in each view. The four lower arms reach the candidate inverter outputs in the last column.

**Register evidence.** Six separately aligned sections per register match 01C1. The earlier [landmark survey](evidence/sites.csv) found 33 or 34 of 34 sites above 0.65 in each copy. Both [feedback straps](evidence/dual-loops.csv) exceed 98% strong rows in both metal scans for all four copies. The proposed common control follows x 22426 down to (22417,24724) and branches to both control inputs of each of the eight registers. The proposed clock follows the neighboring line from (22398,20428) to (22392,23509). PJ4 and PJ6 share the lower clock tap. The source of this clock remains open.

**Uncertainty.** PJ5R_master2_n has weak point contrast. Its surrounding window matches PJ4 better than either neighboring stripe in all three images. The PJ6R high output landmark scored only 0.306 in the survey. A separate 51 × 31 window centered on (21742,22921) favors the PJ4 counterpart in 50× metal and etched silicon, but 20× metal favors a displacement of one stripe. Reversing the buffer polarity would change a hold into a toggle when PU is high and set is low.

**Set inputs.** Each PJ set wire comes from a proposed pair of inverters T and S. Their input contacts in lane order 4–7 are (22654,23920), (22655,20978), (21756,23920) and (21759,20832). The model calls these inputs `request`. The adjacent NAND now drives T. Its first input remains open. The short T-to-S links are weak in metal. At etched x 8165, 8166, 7840 and 7842 the contrast test passes on 21, 21, 21 and 15 of 21 interior rows, respectively. Moving two pixels to either side gives zero. PJ7S crosses a seam and matches B2d at only 0.458 in native metal, but 0.797 and 0.842 in the other two scans. The T drain wires also fork west to four matching 91 px windows, JBPJ4U–7U. Each is modeled as a pair of transmission gates sharing a common output. See the [PJ controls](block-diagram.md#joybus--phase-3c).

#### Four returns to PK

Each proposed PJ complementary output goes south to a different register's feedback gate. Every measured section of those four wires exceeds 99% strong rows in both metal images. The second bank uses a reflected F3 OAI21 and an A4 inverter. Under the proposed polarities its next state is `PK_next = (PK | pulse) & ~PJ`. When PJ is high, PK clears on its next rising clock edge. Otherwise PK holds or sets. The name `pulse` describes an input in the testbench. Its waveform is unknown.

| Lane | PJ complement | PK gate input from PJ | PK register in survey | PK feedback from Q | PK data contact |
| --- | --- | --- | --- | --- | --- |
| 4 | 22845,22844 | 22855,25150 | R22528_24255 | 22824,24368 | 22486,24785 |
| 5 | 22854,19911 | 22847,22200 | R22529_21317 | 22822,21426 | 22488,21845 |
| 6 | 21948,22843 | 21958,25149 | R21630_24257 | 21929,24367 | 21591,24790 |
| 7 | 21960,19767 | 21954,22055 | R21630_21169 | 21927,21280 | 21591,21697 |

PK has a separate proposed clock track from (22442,21853) to (22446,24948). Its phase relative to PJ is unknown. The two PK7 control arms are weaker in 20× metal, with 14 of 25 and 15 of 24 weak samples versus two and zero in native metal. The northern branches of PK Q approach the PJ set outputs, but each intervening gap has at most 2.2% strong samples on either scan. They remain separate. The west branch of PK4 D at (22255,24785) appears to reach PHWE in the [shared zero detector](#shared-zero-detector-for-pj-and-pk). The external contacts of the PK complementary outputs remain unresolved.

#### Eastern drivers and the column 01 clock

The four candidate PB drivers occupy a single column near x 25782. Each has two stages. PB4, PB5 and PB7 match inverter pairs. PB6 matches the NAND and inverter layout of 02G39 and 02G40. Its proposed output is `PB6_a & clk_n`. The other three pass their inputs unchanged. Each A input now has a proposed source in the adjacent PX logic.

| Lane | PB output | East channel turn | West channel turn | PK middle input | Etched support east / west |
| --- | --- | --- | --- | --- | --- |
| 4 | 25457,13712 | 25460,17222 | 22382,17222 | 22377,25117 | 94% / 52% |
| 5 | 25434,13141 | 25437,17245 | 22359,17245 | 22349,22171 | 77% / 49% |
| 6 | 25481,11650 | 25483,17201 | 22336,17198 | 22330,25118 | 81% / 59% |
| 7 | 25503,10430 | 25507,17176 | 22313,17176 | 22303,22009 | 92% / 49% |

**Route confidence.** The exposed vertical runs on either side have over 98% strong rows on both metal scans. Each horizontal route has at most three weak samples out of 134–139 per scan. The buried spans remain provisional, particularly at the western crossing where the etched view is obscured in the upper half. The assignment depends on the turns and track order. The adjacent contact (25462,17248) has a separate southbound leg and east arm. No join to lanes 4 or 5 is assumed. The PB7Y n-side site at (25975,10401) is weak. Across 50× metal, 20× metal and etched silicon the surrounding window matches 01B5d at 0.871, 0.726 and 0.841 versus at most 0.375, 0.655 and 0.549 one stripe away.

**Clock branch.** PB6A's second input runs west to (24853,11588), south through the 01C1 clock contact (24851,12555) and on to 01I2 at (24853,13296), two pixels east of its original annotation. All tested rows on the two vertical segments pass in both metal views. The line stops below 01I2. The arm from the branch to PB6A has zero weak samples of 42 at 50× and 13 at 20×. The [ledger](ports.csv) joins PB6_b to `12/clk_n`, also used by 01C2. The other three lanes use the opposite polarity at NOR inputs. The phase relationship between column 01 and either southern clock remains unknown.

**Tests.** [tbSouthFeedback](tb.sv) drives the PU4–PU7 switch networks with their shared enables asserted and the local NOR term suppressed. It checks all 4,096 combinations of PJ previous word, mask and request. A second sweep covers 8,192 combinations of PJ and PK words, four PB inputs and both levels at the input of 01I2. It observes the PB outputs separately, checks independent clock steps and verifies shared active-low clear. The [results](test-results.txt) test consistency of the proposed circuit. They cannot establish buried joins, register polarity or timing on the chip.

#### Clock qualification of all four PK inputs

The proposed circuit suppresses all four PB outputs while the column 01 clock is high. A high clock therefore blocks new sets through these inputs. It does not force the PK registers to zero. PK can hold a bit or clear it according to the corresponding PJ output when the separate PK clock rises. There is no established package-level meaning for the bits.

**Evidence from column 01.** The [vertical measurements](evidence/east-routes.csv) with slice PX connect 44 gate inputs to fourteen tracks. They include the clock, both 01C1 output polarities, 01C3 high and all ten controls shared by columns 01 and 02. Each measured span passes on more than 96% of rows on both metal scans. All long [decoder arms](evidence/block-branches.csv) pass on over 87% of their native samples. Some score as low as 58% at 20×. The ledger strips the `PX_` prefix for these shared nets and uses the `12/` region.

| Input to PB | Clock path | Proposed behavior while the column 01 clock is low |
| --- | --- | --- |
| PX4D | PX4B.in3 at (25015,13405) | Sets when u1147, u1126, u1056, u963, 01C1 high and PY4I are all low. |
| PX5J | PX5J.in1 at (25015,12917) | Requires low u1126 and low PX5_south, plus either PX5D or the separate input of PX5I. |
| PX6I | 01I2 to PB6A.in2 at (24853,11588) | Inverts the proposed PZ6U result at (25928,11473). The W3 output to NAND link has six strong interior etched rows and weaker metal evidence. |
| PX7D | PX7B.in3 at (25017,10123) | Requires low u1077, u1172, u1100 and u1007. PX7Z must also be low. |

**Lane 7.** PX7W and PX7Y together propose `w = c3_hi | (PY7I & c1_lo)`. PX7Z is an AOI22, giving the enable `~PX7Z = (w & u985) | (u963 & c1_hi)`. A straight line from (25296,9751) into PX7Z would skip the first two gates. It fails across 229 consecutive native samples. The wire instead turns north at x 25545 to y 9626. The parallel 01C3 wire at (25342,9728) turns at x 25525 to y 9565. Etched tracks at x 9199 and 9190 pass on 100% and 98% of interior samples. The latter is weak in both metal scans. The short PX7Y to PX7Z contact at (25824,9727) remains tentative. Only three interior rows survive trimming on the etched image, and the straight metal test fails.

**Lane 5.** The PX5A–D and PX5E–H groups each combine a two-input and three-input NOR through a NAND and inverter. PX5D feeds PX5I through (25226,12386) and (25225,12839). At most 16% of samples pass across the gap to the u1126 contact at (25224,12994). The other possible source, PX5H at (25998,12785), lies close to PX5I.in2 at (26000,12849). Just 23% of etched samples and under 18% on either metal scan support the join. A wider [native cut](evidence/polling-gen-profiles.csv) at x9365 shows a weak ridge with 13/16 positive samples and a dip at row 4638. The [ledger](ports.csv) marks the link provisional/inferred. If connected, 01C1 selects which group can pass, since PX5B and PX5F use opposite 01C1 polarities. The southern path branches at (24656,17107) and appears to turn south near x 22040 toward [PWCY](#column-04-and-the-two-western-control-outputs). The second path through (25269,16525) provisionally reaches the PHV1N drain via y21037.

**Paired PY gates.** Two NOR4 cells near x 26123 face opposite directions. Each feeds a NOR2 and an inverter. The resulting proposal for each lane is `PY_out = d | ~(a | b | c | local)`. The four shared wires run between the following contacts. Every vertical segment has over 98% strong rows in both metal scans. The local input at (26073,11056) appears to come from PY4V at (26077,11187). The second at (26263,11977) appears to take the output of PY7T.

| Shared wire | PY4 contact | PY7 contact |
| --- | --- | --- |
| a | 26994,11079 | 26998,11894 |
| b (SB4_parallel) | 27018,11104 | 27020,11868 |
| c (SB3_parallel) | 27159,11153 | 27160,11839 |
| d (SB2_parallel) | 27065,10943 | 27067,11739 |

PY4I at (26460,10879) and PY7I at (26510,11629) run south, cross the channel westward near y 17179 and y 16805, then return north to PX4B and PX7W. The four lower-layer legs have 88–98% support on the etched scan. Neither horizontal channel span has a weak sample in either metal image. The line below the PY4 turn continues toward (25649,17734) with 77% etched support. Below the corresponding PY7 turn only 4% pass. No additional load is assigned. Both NOR2 output wires continue south beyond their inverter taps. PY4_n appears to feed PZ6L.in4. PY7_n appears to feed [PHZA.in3 and PSWT.in1](#northern-decoder-paths-to-ph1).

**Validation.** [tbSouthFeedback](tb.sv) first cuts the PZ6U link and independently sweeps the nine controls entering PX directly, two register bits, clock and six open inputs to PX. All 262,144 combinations agree with the gate equations and all 16 output words occur with independent inputs. This does not imply every word is reachable on the chip. [The column pair test](pair12_tb.sv) drives PX directly from the column 01 switch outputs, includes both PY groups and PZ6, and compares the two PX5 interpretations. It checks all 64 PY input words across 32,768 settled points against the separate column 01 model. See [pair results](pair12-results.txt) and [bank results](test-results.txt). The lane 5/6 overlap check below distinguishes the models. The physical join remains unresolved.

**Three shared load lines.** EW0Y at (27158,9628) appears to drive both PY NOR4 inputs marked c as well as the SB3 parallel load pair. EW1Y at (27065,11127) lies between the two d contacts and appears to drive both NOR2 inputs and the SB2 parallel load pair. The four segments joining the inverter turns to PY taps have no weak rows at 50× and at least 98% strong rows at 20×. The horizontal crossings farther south into SB remain tentative. In the proposed circuit a high SB2 input forces both PY outputs high. EM0Y at (27639,9628) appears to drive b and the SB4 parallel load pair. It turns west at (27640,12728) and runs up from (27022,12726) to PY7F and PY4F. The west arm has 95% strong samples on 50× metal, 48% on 20× metal and 96% on the etched image. With SB2 low, either SB3 or SB4 high forces both PY outputs low and s2 high. With all three low, two inputs remain in each NOR4. The [east test](tb.sv) drives the three Y inverters and checks all three pairs of SB loads and both PY outputs across 64 input words.

#### Northern decoder paths to PH1

**Conditional prediction.** In the [PH1 selection case](#phz-return-to-ph1), a high SB2_parallel forces PH1R_d to follow C1_hi when 01C3.lo is high. A low 01C3.lo blocks both choices in that case. The decoder also predicts a high PSY_e and a low PSW_t whenever SB2_parallel is high. These names denote circuit nodes. A protocol role and an operating sequence have yet to be established.

| Proposed driver | Principal turns on 50× metal | Southern loads | Weakest evidence |
| --- | --- | --- | --- |
| PS5I via PZ6_s5 | (25462,17248) → (25461,17802) → (23804,17800) | PHZA.in1 | 36.6% strong on 20× metal and 63.9% on the etch below the west turn |
| PY7N before PY7I | (26532,16420) → (26534,17826) → (23851,17823) | PHZA.in3 and PSWT.in1 | 42.0% on 20× metal and 49.3% on the etch below the west turn |
| 01C3.lo | (25528,15399) → (25524,16416) → (25530,16851) → (24494,16851) | PHZQ.in1, PSWT.in2 and PHHT.in1 | Faint center along the descent, stronger support on both edges |
| PYEI | (26558,12154) → (26555,16420) → (26558,17803) → (25742,17804) | PHDU.in1, PHGT.in2 and PSYB.in2 | Contact near (25738,18275) scores only 0.635 |

**Separation at the channel.** All four [long horizontal runs](evidence/block-branches.csv) exceed 95% strong samples on both metal scans. The PS5 and PYEI arms occupy the same row. The center contrast from x 25700 through 25730 at y 17803 is 2.9 levels versus 42.9 on the continuous PY7 row beneath. The etched PYEI descent passes 80.4% of samples. Its neighboring signal PHJ_x remains unassigned. The [vertical measurements](evidence/east-routes.csv) preserve the weaker descents as tentative.

**C3 versus s4.** The C3 and s4 turns near x 25530 and 25554 are one track apart. Both have bright rims. The center five pixels at (25542,16852) have a mean intensity of 72 on 50× metal, versus 109 and 105 one track either way. The etched trace at x 9194 passes all 156 rows between 5940 and 6095 and disappears below the turn. At the far end, the x 8820 center test passes just 24.5%. A second test compares the two dark edges with the outer background. It passes 464/513 samples, versus 13/111 above and at most 94/513 when displaced four or nine pixels. At the register itself, etched rows 5539 and 5572 support separate high and low arms over 277/291 and 275/291 samples. These tests favor C3.lo but cannot resolve contact depth.

**Six additional gates.** Two facing NOR4 pairs have candidate internal straps at (26263,11977) and (26264,12503). The second pair repeats the first 526 pixels lower. PY7T feeds the previously open PY7F.in4. PYET appears to feed PYEF.in4. Both appear to take PYE_v, PYE_m and PS_e. The [shared X traces](#shared-x-inputs-to-lanes-4-and-7) explain the proposed sources. PY7T also takes PYE_u, while PYET takes the output of PYEB, a proposed NOR2 fed from PSRK.in2 and in3. The lower pair drives PYEN and PYEI. All six [cell fits](evidence/east-cells.csv) favor the assigned orientation on all three scans. The two short PSRK offsets and the two hidden straps are conditional. The 20× horizontal check on PYEN.out is weak at 14.3% despite the full 50× run and the vertical link to PYEI passing in both views.

```
common   = PY_a | SB4_parallel | SB3_parallel
tail     = PYE_v | PYE_m | PS_e
PY7_n    = ~(SB2_parallel | (~common & (PYE_u | tail)))
PSY_e    =   SB2_parallel | (~common & (~(PS_g | PS_f) | tail))
PHZ_a    =   SB2_parallel | ~PS5_in
PSW_e    =   PY7_n
PSW_f    =   01C3.lo
```

**Tests and remaining inputs.** The [switch bench](pair12_tb.sv) checks the two decoders through the PH1 data input for 8,192 combinations. A second [switch test](pair12-results.txt) uses the simulated column 01 C1 and C3 buffers and lane 6 sources. Substituting s4 for C3.lo changes PH1R_d at 1,413 of 32,768 settled points. The [transistor walk](src/audit.py) exercises PHZ and PSWT together for 32,768 static inputs. Substituting PYEI for PS5I changes PHZ_triple in 1,024 cases. Reversing the C1 selection changes it in 6,144. PS_e at (26789,11567) and PS5_in have [candidate drivers](#the-seven-gates-feeding-ps5). PY_a may come from EM1Y.

#### Shared X inputs to lanes 4 and 7

**Prediction.** In the proposed circuit, a high PY7I output requires a high PY4I output. Lane 4 alone goes high when SB2, SB3, SB4 and PY_a are low, the four inputs of PY7T are low, and EE2X or EE3X is high. This is a static relation between signals. The lane numbers identify destinations in the reconstruction. Their protocol meaning remains unknown.

**Two mirrored groups.** PY4K and PY4L are candidate three-input NOR gates driving NAND2 PY4J and inverter PY4V. The opposite-facing group near x 27320 substitutes a two-input NOR for PY4L. The [eight cell fits](evidence/east-cells.csv) favor these orientations on all three scans. PY4V alone has a smaller etched margin of 0.155. Comparing the complete NAND and inverter to the other pair gives 0.763 versus 0.298 on 20× metal and 0.683 versus 0.263 on the etch. The [six arms](evidence/block-branches.csv) approaching PY4K and PY4L pass 98.4–100% on native metal, 79.2–87.3% on 20× metal and 99.3–100% over the sampled etched strips. These are contrast measurements. They cannot establish buried joins.

| Candidate source | Raw input | Key 50× turns or steps | Loads |
| --- | --- | --- | --- |
| EE0X | PYE_v | (28395,13685) → (28010,13685) → (28010,13531) | PYML.in2 and tentatively the west arm to PY4L, PY7T and PYET |
| EE1X | PYE_u | (28460,11035) → (28460,11004) → (26855,11003) | PY4K.in3, PY7T.in1, PYMK.in3 |
| EE2X | PYE_d | (28581,12185) → (27965,12187), fork through (27276,11893) | PY4K.in2 and PYMK.in2 |
| EE3X | PYE_w | (28671,14888) → (28034,14891) → (28010,14674) → (27963,13755) | PYMK.in1 and tentatively PY4K.in1 |
| EM3X | PYE_m | (27894,13501) → (27896,12333) → (27229,12333) | PYML.in1, PY4L.in2, PY7T.in3 and PYET.in3 |

**Correction to the previous trace.** EW1I turns right at (27229,12038) to x 27253, toward EW2N.in1 at (27252,12271). On the original 20× metal image the center of the shifted track averages 165 levels against 75 on the abandoned track. Neither metal scan supports the straight continuation to (27229,12062). The west-going arm there and the one at (27230,12581) instead connect toward EM3X via the row at y 12333. The EM3X contact near (27894,13501) is weak at 0.782. Both revised loads retain that caveat in the [ledger](ports.csv). The [route table](evidence/east-routes.csv) records the gaps, including the break between the EE2X path and EW1R.d.

**Limits of the trace.** The west and east arms at PYML and PYMK terminate on opposite sides of the respective cells. The shared input assignments across those cells and the step at (27963,13616) are tentative. The apparent PYMV drain at (27361,13808) may feed PYXT. The reduction of five inputs is repeated locally in the six-input circuit. No direct PYMV to PY4 wire is assumed.

```
PYM_y     = ~(PYE_v | PYE_u | PYE_d | PYE_w | PYE_m)
PY4_local = PYM_y & ~PS_e
PX4_south = SB2_parallel | (~common & ~PY4_local)
PX7_south = SB2_parallel | (~common & (PYE_u | tail))
```

The [transistor walk](src/audit.py) resolves the five inverters from the ledger. The [switch bench](pair12_tb.sv) independently wires them in Verilog and checks the outputs and the separate EW1I to EW2N path for 4,096 words. Twelve words give lane 4 alone. Substituting EW1I for EM3X changes lane 7 for 16 words. Neither test establishes that these combinations occur in operation.

#### Two returns to column 02

**Working interpretation.** Two groups of five gates appear to finish two ten-input OR functions in the northeast. They feed separate terms of the column 02 decoder that drives G69 and returns east to EE5H. The groups share one input, EW1Y. A high EW1Y would therefore enable both terms, while their other inputs can enable either term separately. The labels `12/s4` and `12/s5` identify column 02 tracks. The lane 6 signals `PZ6_s4` and `PZ6_s5` are separate wires.

| Track | Proposed inputs | Route from the central NAND to column 02 |
| --- | --- | --- |
| 12/s4 | EE0–3Y, EM0–3Y and EW0–1Y | PYNT (27252,12944) → (27250,16427) → (27251,17085) → (23821,17082) → (23812,16424) → 02G53.in2 (23809,14696) |
| 12/s5 | EE0–3X, EM0–3X, EW0X and EW1Y | PYXT (27227,13863) → (27226,16427) → (27226,16529) → (25734,16525) → (25734,16375) → (23836,16378) → 02G55.in2 (23835,14877) |

**Evidence for the two groups.** In [the cell table](evidence/east-cells.csv), PYNT and PYXT lie 919 rows apart. Comparing their larger neighborhoods gives correlations of 0.864 on 20× metal and 0.792 on the etch. Reflected controls give 0.291 and 0.160. Each proposed middle NAND takes two local inverter outputs, from PSRV and PYNV above, and PYMV and PYXV below. The west-facing arms leave between those inputs. The direction at each NAND and the short central connections are provisional. The two long [channel spans](evidence/block-branches.csv) pass 97.2% and 94.3% of native samples and 95.4% and 91.3% on 20× metal. The eastern descent for s5 is weak in metal at 48.2% and 38.8%. Its fixed etched center at x 9809 passes 39 of 39 samples and zero of 188 below. The [route table](evidence/east-routes.csv) retains the layer transitions as tentative. The two eastward branches near y 16319 and 16350 appear to reach [PY5U and PY5D](#the-seven-gates-feeding-ps5).

**Two discriminating contacts.** At (27066,14304), PYXL.in2 appears to tap EW1Y again. The center on raw 20× metal averages 91 intensity levels versus 144 at EW1X one pitch west. The etched arm passes all 53 interior samples. PYNK.in2 also appears to connect EM1Y to PY_a through (27734,13255) → (27229,13254) → (27229,12604) → (26999,12603). The etched row through the occupied cell passes 152 of 165 samples. The straight continuations north and south both fail on native metal. This accounts for three previously open inputs on PY4F, PY7F and PYEF, subject to the crossing inside PYNK.

**Effect at EE5I.** The [transistor model](src/audit.py) predicts `G56 = (G52 & u1172 & s4) | (G68 & s5)`, `G69 = ~G56` and `EE5I = G36 & G69`. Exchanging the returns changes G56 in 4,088 of 4,194,304 static combinations of the 19 inverter inputs and three controls. Replacing the shared EW1Y tap on s5 with its hypothetical complement changes G56 in 3,073 cases. This comparison does not assume EW1X actually has that polarity.

With complementary C1 outputs there are 2,048 combinations of C1 and ten shared controls. The transistor model and [independent column 02 equations](hdl/combinational.sv) agree on the following counts. These describe possible static inputs, not time spent in a state.

| s4 | s5 | Combinations with EE5I high |
| --- | --- | ---: |
| 0 | 0 | 1,440 |
| 1 | 0 | 1,335 |
| 0 | 1 | 920 |
| 1 | 1 | 865 |

#### PS3 and the two state paths

**The proposed PHK_east wire carries the complement of PZ6_s3 to both PHRN and PHKQ.** PS3F drives the wire before PS3I inverts it. The two polarities cross the central channel at different heights. The nearby PH4_s2 wire appears to come from the EM4 region, with the source still open.

| Wire | 50× route | Evidence from the three scans |
| --- | --- | --- |
| PS3_n | PS3F (26627,12874) to (26626,16421), west from (26628,16991) to (25578,16993), south through (25571,18272) to PHRN.in2 and PHKQ.in1 | Horizontal support 97.8% and 96.3%. Etched x 9591 passes 177/191 before turning and 0/112 below. Exit x 9211 passes 326/454. |
| PH4_s2 | (28011,16095) to (28010,16427), west from (28011,17107) to (25555,17108), south through (25548,18272) to PH4S, PHBZ and PHDO | Horizontal support 96.7% and 95.9%. Etched x 10091 passes 220/233 before turning and 0/86 below. Exit x 9202 passes 295/406. |

The southern double contacts match at 0.934 and 0.921. The [exit tracks](evidence/east-routes.csv) pass only 50% and 51% of the raw 20× metal samples. The gaps north of the western turns separate these wires from the two PZ6 inputs. The PH4_s2 continuation below its eastern bend has 69% support on raw metal but only 17% at 50×. The stretch north toward PYH_v passes at most 20% on metal. Neither is joined.

The [supply walk](src/audit.py) varies ten decoder inputs and four controls. PS3_n is high in 1,520 of 16,384 cases. Both PHRI and PHKK are high in 95. Reversing the proposed polarity changes at least one result in 9,216 cases. The [switch bench](pair12-results.txt) tests both products against a separate threshold calculation. In the 20-input decoder model, PH4_m3 high always implies PS3_n high. Under the proposed wiring, a high PZ6_s3 disables the PHK_right product and makes PHF_b depend only on q4 and q3.

#### The second pair of channel routes

**Two adjacent wires appear to carry opposite polarities of another decoder output to PH4M and PHDA.** Four [proposed cells](evidence/east-cells.csv) at x 26118–26121, y 10243–10797 produce the pair. PYDZ tests four Y signals for zero. PYDO combines the result with two X lines. PYDQ feeds both the channel and PYDI, the inverter above it.

```
PYD_z  = ~(EE2Y | EE1Y | EE0Y | EM3Y)
PYD_o  = ~((PYD_z | EM2X) & EM1X)
PH4_m2 = EM0Y & EW0Y & EW1Y & PYD_o
PHD_a1 = ~PH4_m2
```

| Source | Proposed route in the 50× photo | Etched evidence at the turn and exit |
| --- | --- | --- |
| PYDI | (26414,10298) south to (26419,17342), west to (25602,17341), through (25594,18272) to PH4M.in2 at (25593,19689) | x 9516 passes 278/328 rows before the turn and none below it. The exit at x 9219 passes 270/329. |
| PYDQ | (26437,10345) south to (26442,17366), west to (25625,17365), through (25618,18272) to PHDA.in1 at (25610,21752) | x 9524 passes 90% above the turn and 4/311 below. The exit at x 9228 passes 73%. |

Both [westbound arms](evidence/block-branches.csv) exceed 98% support in both metal scans. The [double contacts](evidence/east-routes.csv) match at 0.919 and 0.931. The lower exit is the weaker etched run. The PYDQ and PHWQ comparisons reuse the same two cells in opposite directions. A separate comparison of PYDO with PV1Q scores 0.973, 0.876 and 0.812 versus at most 0.229 one stripe away. The exact receiver diffusion and gate assignment remain tentative.

**The two decoder outputs can be high together.** In the [supply walk](src/audit.py) over 14 source inputs and two independent receiver controls, m2 is high in 6,016 of 65,536 cases, m3 in 4,032 and both in 504. When m3 is high, m2 follows the product of EM0Y, EW0Y and EW1Y. Swapping the two X taps at PYDO changes 256 cases. The [switch bench](pair12-results.txt) checks all 16,384 source words with varying side inputs. The earlier receiver tests below vary their inputs independently.

#### Three western routes to the state logic

Eleven candidate gates near x 26122 between y 14561 and 16383 link the northern decoder to four previously unassigned southern inputs. **One proposed signal reaches PH4M directly and PHDA inverted.** The third route appears to carry the inverse of PSQ_first to PSTN and PHHD. These are working connections. The channel bends, local drain straps and transfers between layers remain uncertain.

The [cell fits](evidence/east-cells.csv) use the PYW prefix. U and V face each other above PSQ. The V drain ends at the bar near (26157,14653) with no identified load. Below PSQ, C and D feed B and Z. K and L then feed J and T. I takes T from the short western track at x 26084. The [ports](ports.csv) use the existing names of the southern loads.

```
anyY     = EE0Y | EE1Y | EE2Y | EE3Y | EM3Y | EM2Y
anyX     = EM1X | EM0X | EW0X | EW1X
PH4_m3   = anyY & ~anyX
PHD_a3   = ~PH4_m3
PST_b    = ~PSQ_first
PYW_v    = ~PSQ_second
```

**What it changes.** When PH4_m3 is high, the neighboring PYHI output is low and both PZ6_s5 and PSQ_first follow EW1Y. The [transistor audit](src/audit.py) checks this across all 1,048,576 combinations of the 20 source inputs. PH4_m3 is high in 64,512 of them. Using the nearby five-input reduction in place of the six-input one changes 1,024 results.

For a separate test, hold the other inputs steady and force PH4_m3 from low to high at the input of PYWI and PH4M. Use complementary PH2 outputs. In 65,536 contexts, the PH4R data input rises in 1,152, PSVA.in4 falls in 4,096 and both happen in 288. Neither output moves in the opposite direction. Both effects require the SA2_parallel and PHC_gate signals high. This checks the combinational paths under the proposed wiring. It does not show which contexts the chip reaches or what gets clocked in.

| Driver | Path in native coordinates | Evidence and limits |
| --- | --- | --- |
| PYWU | (26699,14567) south to (26695,16421), west near y 16551, through (25785,18277) to PSTN.in3 and the existing PHHD.in1 branch | Etched x 9617 passes 42/44 rows before the turn and 0/50 below it. The west descent at x 9286 passes 520/616. |
| PYWT | (26084,15554) east to (26835,15632), west at y 17734, through (25641,18272) to PH4M.in1 | The etched bend at x 9646 passes 20/20 rows. The descent at x 9667 passes 406/470 before turning west and 1/32 in the gap below. |
| PYWI | (26858,15601) south, one track west near (26859,17842), west again at y 18152, through (25664,18272) to PHDA.in3 | The approach at etched x 9675 passes 473/510. The next span at x 9667 passes 91/102 but has only 20% and 12% support on metal. The short step is weak on 20× metal. The nearby SA2 G turn at y 17873 stays separate. |

All three long [horizontal channel runs](evidence/block-branches.csv) exceed 95% strong samples on each metal scan. The [vertical measurements](evidence/east-routes.csv) include the weaker K3 bend at etched x 9616 with only 5/8 rows. The Z and D orientation fits are close on the etch. Wider comparisons against PS4V/J and PYWK score 0.844 and 0.788 versus 0.204 and 0.425 reflected. The opposed U/V pair is nearly symmetric, so the individual inverter fits and PSQ contacts carry more weight.

The [switch bench](pair12-results.txt) exercises all 16,384 local decoder words with varying receiver inputs. The separate supply walk frees all seven receiver inputs for 2,097,152 combinations. Swapping the two polarities would change PH4M in 1,572,864 cases and PHDA in 524,288. These tests distinguish the predictions of the models. The photographs alone leave the layer changes provisional.

#### Mixed X and Y decoder above PS5

Nine proposed gates at x ≈ 27321, y 14345–15282 share ten inputs with the surrounding logic. **A high on PYHI requires PZ6_s3, PZ6_s4 and PZ6_s5 all high.** It also requires a high on the separate column 02 return `12/s5`. These implications follow from the common inputs. There is no assigned path from PYHI to the lane 6 gates.

The upper NAND3 and NAND2 feed PYHG, a candidate AOI21. PYHT inverts its output. The lower NAND3 and NAND2 feed PYHN, a NOR2. PYHV and PYHI provide the two polarities. Using the inverter output names from the [port ledger](ports.csv), the proposed functions are

```
PYH_t = ~(EM3Y & EM2Y) | (EE0X & ~(EE3Y & EE2Y & EE1Y))
PYH_n = EW1X & EW0X & EM0X & EM1X & PYH_t
PYH_v = ~PYH_n
PYH_i = PYH_n
```

**Why the implication holds.** EW0X alone raises the third and fourth signals. EW0X, EM0X and EM1X together satisfy the fifth regardless of EW1Y. This last prediction depends on the [tentative EM0X tap at PY5A](#the-seven-gates-feeding-ps5). The output destination and the meaning of this combination in operation remain open.

**Physical evidence.** The [cell fits](evidence/east-cells.csv) favor the assigned orientations in all three views. Comparing the two NAND3 windows directly gives 0.942, 0.906 and 0.750 in native metal, 20× metal and etched silicon respectively. The two NAND2 windows give 0.891, 0.849 and 0.753. PYHD_p2 at (27391,15038) is weak on both metal scans. The window around that site matches PYHA one bank above at 0.969, 0.910 and 0.724. Shifts of one pitch score at most 0.373, 0.041 and 0.338.

| Candidate connection | Evidence and limits |
| --- | --- |
| PYHA → PYHG.in3 | The east arms at y 14358 and 14682 end near x 27855. The vertical metal contrast is almost absent. On the etch, x 10036 has a dark center on 106 of 110 rows. The probes ten pixels either side pass at most five. |
| PYHB → PYHG.in1 | The link from (27468,14574) to (27468,14619) has only 21% strong rows on 20× metal. The bright etched center at x 9896 passes 17 of 17. Swapping the two NAND sources would change which term bypasses EE0X. |
| PYHT → PYHD.in1 | The west track at x 26885 from y 14776 to 15008 passes over 98% of rows on both metal scans. The gap before PSQ_top at y 15039 passes no native rows. |
| PYHD and PYHE → PYHN | The local PYHD drain assignment near (27475,14977) is inferred. The separate west return from (27283,15137) to (27282,14922) passes over 93% on both scans with zero strong rows in the extensions. |
| PYHV → PYHI | The candidate lower layer at etched x 9986 passes 71 of 71 rows. Its east arm at etched y 5438 passes 88 of 88. The EM1X arm four rows away passes zero over that same interval. The turn at (28011,15030) reaches (28011,15255). Metal continues toward EM4 near y 15978. No contact to the nearby SD4 J step is established. |

The [audit](src/audit.py) checks the [vertical runs](evidence/east-routes.csv), [horizontal arms](evidence/block-branches.csv) and transistor conduction with all 20 X and Y inputs free. PYHI is high in 56,320 of 1,048,576 combinations. Swapping the AOI sources changes the result in 10,240 cases. Substituting PSQT for PYHT changes it in 52,224.

The [switch test](pair12-results.txt) uses an independent comparison for all 1,024 local input words. Pack EW1X, EW0X, EM0X, EM1X, ~EM2Y, ~EM3Y, EE0X, ~EE1Y, ~EE2Y, ~EE3Y from high to low. The low six bits reach or exceed 9 exactly when PYHT is high, and the full word reaches or exceeds 969 exactly when PYHI is high. This is a test encoding. It does not imply the hardware counts to 969 or that the X and Y stages are complements.

#### The seven gates feeding PS5

The proposed path runs down the strip at x ≈ 27320. PY5F and PY5V combine EE2X and EE3X. PY5Q and PY5J combine that result with three more X lines. PY5K and PY5L add two ways to satisfy the condition. PY5A feeds PS5B at (27468,15978). The [pin ledger](ports.csv) and [routes](evidence/east-routes.csv) use the local names on each side of the joins.

```
PY5_j  = (EE2X | EE3X) & EE1X & EE0X & EM3X
PS5_in = ~(EW0X & EM0X & (EM1X | EM2X | PY5_j))
PZ6_s5 = EW1Y | ~PS5_in
```

**What this predicts.** With EW1Y low, a high PZ6_s5 requires both PZ6_s3 and PZ6_s4 high. The common inputs EM0X and EW0X suffice to raise both of those signals. With EW1Y high, PZ6_s5 is high independently of both. In either case PZ6_s5 high implies a high on the separate column 02 return `12/s5`. This constrains the inputs to lane 6. It does not imply a set request by itself.

**Crossings and alternatives.** The taps at (27616,15925), (27710,15719) and (27802,15749) could extend west to PS_a, PS_d and PS_e respectively. This would give drivers to eight previously open inputs in the PS and PY groups. The EM0X contact is the weakest. Its 7 × 7 center averages 114 on native metal versus at least 148 at three nearby crossings on the same track. Its ring correlation is only 0.736. The proposed EE3X elbow at x 28011 has 39 of 39 strong etched samples and the PY5V to PY5Q connection has 9 of 9, but the latter has only 32% strong rows on 20× metal. The buried connections through occupied cells remain tentative.

**Three inverter taps.** PY5C takes PZ6_s5 near (27274,16233). PY5U and PY5D appear to invert the two column 02 returns at (27250,16319) and (27227,16350). The [branch measurements](evidence/block-branches.csv) and [audit](src/audit.py) keep their three output nets open. PY5C's proposed descent ends at (27027,16414). The adjacent PS4_sel route ends separately.

**A compact check of all three outputs.** Pack the X outputs from most to least significant as EW1, EW0, EM0, EM1, EM2, EM3, EE0, EE1, EE2, EE3. Call that unsigned word X. For the fifth input only, replace the top bit with EW1Y and call the result Z. The switch test uses integer comparisons independently of the gate equations.

| Output | Condition for high |
| --- | --- |
| PZ6_s3 | X ≥ 96 when PS3_in is high, otherwise X ≥ 64 |
| PZ6_s4 | X ≥ 64 or PS4_in is low |
| PZ6_s5 | Z ≥ 413 |

For example, 412 and 413 differ only at EE3X. With EW1Y low, the proposed fifth path switches at that boundary. In the 384–511 range, the two high bits require EW0X and EM0X. The remaining seven bits have to reach 29. This gives a way to test the weak contact by holding all other inputs fixed at the 413 pattern and taking EM0X low. The ordering is a convenient encoding. It does not establish a hardware counter, a bus order or a protocol value.

**Checks.** With all 20 X and Y inverter inputs independent, the transistor walk agrees with the equations for 1,048,576 combinations. Forcing PY5A's EM0X input low changes PZ6_s5 in 101,376 cases. Replacing the product at PY5J with an OR of the five X inputs changes it in 28,672. The [switch bench](pair12-results.txt) checks 8,192 combinations with the two upstream PS3 and PS4 reductions free. Both tests evaluate the proposed wiring. Neither can establish a buried contact or say which inputs occur in operation.

#### Lane 6 selection and overlap with lane 5

The [PZ6 cells](evidence/east-cells.csv) fill the interval between PB7Y and PX5A around the previously located PX6I and PB6 pair. Two eight-input layouts start at (25783,11180) and (25783,11660). Each matches the other at 0.945 on native metal, 0.908 on 20× metal and at least 0.702 on etched silicon. The upside-down controls score below 0.30. Neither has a labeled counterpart in columns 01–04.

The proposed **AOI44** function comes from two groups of four gate stripes separated by a central drain. On the right each group appears to run in series from the outside rail to the drain. On the left alternating contacts suggest two parallel banks linked through an intermediate node. The p strips end and restart on different nodes at the central gap. The [switch walks](src/devices.py) use the rail polarity assumed in the earlier columns. Repetition establishes layout similarity. It cannot settle the buried contacts or the rail polarity.

Each AOI44 appears to feed an inverter. The resulting two products per cell give four ways to request a set at PK6 while the column 01 clock is low. Every term in a row must hold. The first and fourth rows can be true together.

| Route | Required high | Required low |
| --- | --- | --- |
| PZ6A through PZ6I | 01C1, u1056, u985, u1100, u1172, PX5_south, PZ6_s4 | — |
| PZ6C and PZ6D through PZ6E and PZ6F | 01C1, u1056, u985 | 01C3, u1172, u1100, u1007, PZ6_s5 |
| Lower array, first group | u1172, u1100, u963, u1056, PZ6_s1, PZ6_s2 | 01C1 |
| Lower array, second group | 01C1, u1172, u1100, u963, u1033, u1077, PZ6_s3 | — |

**Wire boundaries.** PZ6I returns to PZ6N at x 25224 from y 10639 to 11112. The lower inverter PZ6V returns to PZ6U from (25226,11991) to (25225,11449). Both have at least 99% strong samples on the two metal scans. The gaps before, between and after those spans each contain at least 91 consecutive weak samples on 20× metal. The [ledger](ports.csv) keeps them separate. PX5_south connects PZ6A and PX5J along x 25387 with over 98% support in both metal scans. The other five southbound inputs reach the routing channel at x 25709, 25617, 25570, 25547 and 25663 respectively near y 16416. The proposed drivers are listed below.

**Uncertainty.** The two drain-to-inverter connections near x 25921 have only 67–69% native support and 90–95% at 20×. The internal PZ6D strap has 63% etched support. The n-side PZ6B site is weak. Its surrounding window favors 01W1 over windows one stripe away on all three scans, scoring 0.729, 0.752 and 0.797 against at most 0.329, 0.525 and 0.581. The overall interpretation remains conditional.

**A distinguishing prediction.** If PX5H drives PX5I, lanes 5 and 6 cannot request a set simultaneously. With 01C1 low, lane 5 needs u1172 low and lane 6 needs it high. With 01C1 high, lane 5 needs u1056 and u963 both low, while lane 6 needs at least one high. With an independent high at PX5I the [paired test](pair12-results.txt) observes simultaneous requests under the same external stimulus. This concerns the signals entering PK, since previously stored bits can coexist. It does not resolve the weak PX5 join.

The [audit](src/audit.py) traces conducting paths from each array drain under all 256 input patterns per cell. Exactly one supply reaches the output in every case. The [bank test](test-results.txt) checks all 131,072 combinations of the eight controls used by PZ6, two register bits, six independently driven southbound inputs and the column 01 clock. The paired column test connects the proposed drivers of s1–s5 and exercises each of the four paths in isolation with modeled register outputs.

#### Five proposed lane 6 sources

The second input branches from PY4N before the lane 4 inverter. The fifth uses the same SB2_parallel line as PY4N and PY7N, tapped at (27065,16095). A high on this line forces s2 low and s5 high. That blocks the first lower group and the PZ6C/D path. The [connected test](pair12-results.txt) still observes the PZ6A path and second lower group separately under that condition.

| Input | Proposed output | Load | Channel turns, west to east |
| --- | --- | --- | --- |
| s1 | PHV2I (23926,21130), tentative | PZ6L.in3 (25713,11743) | (24015,18151) to (25251,18150), then (25246,16549) to (25709,16547) |
| s2 | PY4N (26483,10964) | PZ6L.in4 (25620,11775) | (25624,16782) to (26488,16785) |
| s3 | PS3I (26604,12781) | PZ6L.in8 (25575,11930) | (25578,16828) to (26604,16829) |
| s4 | PS4I (26649,13708) | PZ6A.in1 (25550,10477) | (25554,16851) to (26651,16854) |
| s5 | PS5I (27274,16140) | PZ6D.in1 (25666,10787) | (25670,17246) to (27275,17246) |

The [channel arms](evidence/block-branches.csv) for s2–s5 exceed 96% strong samples on 50× metal and 95% at 20×. The [etched legs](evidence/east-routes.csv) on either side score 80–100%. Continuing straight past each of the five incoming turns scores under 19%. The weakest crossing is s1. Its long vertical section scores 86% on the etched scan and the short leg under the rail to (24012,18316) scores 67%. On s5 the western stub at x 25462 stops before SB1_J_out, with just 6% etched support across the gap. The eastern turn has 166 consecutive weak 20× samples toward SB1_parallel. Both possible joins remain excluded.

Four shared lines PS_a through PS_d link the two gate groups near x 26124. They each show over 98.5% strong samples on both metal scans. Their turns appear in the [pin table](evidence/east-pins.csv). With a–e denoting PS_a through PS_e, the proposed gate equations are

```
s1 = PHV_en & PHV2_a
s2 = PY4_n = ~PX4_south
s3 = a | b | c | (d & (e | ~PS3_in))
s4 = a | b | c | d | ~PS4_in
s5 = SB2_parallel | ~PS5_in
```

**Shared inputs from the northern bank.** EW0X at (27134,9536) appears to drive b. The route runs through EW1B at (27132,10446) and an intermediate turn at (27137,12387) to PS3F at (27137,12952) and PS4G at (27135,13940). EW1X at (27040,11033) appears to drive c via EW2B at (27044,11947) to PS3F at (27044,12983) and PS4G at (27043,13972). The [ledger](ports.csv) retains the raw b and c names under EW0_X and EW1_X. The two extensions have over 97% strong rows in each metal view. Both weaken near y 12589. On raw 20× metal, the [audit](src/audit.py) checks y 4506–4558 at x 9774 and 9740. All 53 rows pass on the first wire and 51 pass on the second. These are proposed continuations through a dense crossing.

In the switch model, either X output going high forces both s3 and s4 high and the corresponding EW B output low. The enable W can suppress both EW B outputs without suppressing the branches to PS. This does not by itself set PK6, since the four request paths have additional conditions.

**What drives PS3_in and PS4_in.** Each group has a NOR3 (K) and NOR2 (L) feeding a NAND2 (J). The J outputs appear to meet the V inverter inputs at (26272,13292) and (26270,14204). Each group implements a five-input OR. The two outputs can differ only when all four common inputs are low.

```
common = PS_f | PS_g | PS_h | PS_i
PS3_in = common | PS3_sel
PS4_in = common | PS4_sel
```

| Wire | Upper tap | Lower tap |
| --- | --- | --- |
| PS_f | PS3K (26953,13440) | PS4L (26953,14451), short bend tentative |
| PS_g | PS3K (26975,13471) | PS4L (26977,14514) |
| PS_h | PS3L (26929,13555) | PS4K (26930,14352) |
| PS_i | PS3L (26905,13601) | PS4K (26908,14382) |

The four vertical runs exceed 98.9% strong samples on both metal scans. Each L return to J passes every sample, with zero strong rows in the gaps to the intervening PS4F return. The central K straps are less certain, with 64% and 81% support on the etched image. All six reflected layouts score over 0.91 on native metal and over 0.61 on etched silicon. The reference cells are 01A3, 01A2 and 01B3e.

**Different fifth inputs.** PS3_sel reaches (26999,13502) from the track between (26998,12634) and (26999,14391). The gap above it to (26999,12603) fails on both metal scans. PS4_sel bends north from (26955,14413) to (26955,14365), then east to (27282,14365). Its track continues past (27282,14550) to (27283,14868), turns west to (27023,14869) and runs south through (27023,15148) to (27020,16149). The gap above the west turn has 54 weak rows on both metal scans, keeping PS4_sel separate from PSR_zero. PS_f takes a shorter bend near x 26930. The [fixed-row audit](src/audit.py) checks raw etched rows 5215 to 5198 and 5235 to 5229 respectively. At least 90% of the incoming samples and over 98% of the shifted outgoing samples pass. No samples pass in either straight outgoing window. The short PS_f elbow has only six usable etched rows at x 9700. The inferred connection to the nearby ring remains tentative.

**Functional check.** The [switch test](tb.sv) exercises all 2,048 combinations of the eleven inputs affecting s3 and s4, including the two J outputs before later gates can mask them. If s3 is high, s4 must be high. With the four common lines low, the two distinct inputs realize all four J output pairs. A further 131,072 combinations including the EW inverters and independent PHV controls produce exactly 24 of 32 source words. The eight absent words have s3 high and s4 low. This isolated check leaves PS_a, PS_d, PS_e and PS5_in free. The [connected model](#the-seven-gates-feeding-ps5) instead uses the proposed X inputs. PHVD and PHUX are the candidate drivers of PHV_en and PHV2_a. Further tracing may restrict the reachable words.

#### Three products of U and V

Three neighboring gate pairs appear to distribute two state signals to different groups of gates. U and V are the PHUD and PHVD outputs. UX and VX are PHUX and PHVX, taken from the upper control loops. The proposed terms in order are `U & VX`, `V & UX` and `V & U`.

**Conditional decode.** In the partial state model, `UX = ~PJ_ctl | (~U & PHUR_ctl_a)` and VX follows the same equation with V and PHVR_ctl_a. With all three controls high, only PHV1 fires for (V,U) = 01, PHV2 for 10 and PHV3 for 11. All three are low for 00. With PJ_ctl low and both state outputs high, all three fire together. The operating phase and the two ctl_a sources remain unknown.

| Proposed output | Direct loads | Possible consequence |
| --- | --- | --- |
| PHV1I at (23480,21009), `PSY_b = U & VX` | PH1U.in2, PHCT.in2, PSYA.in2, PHGA.in2, PSWU.in1, PHZT.in1 | Two paths may reach PH1, one through PH1U and one through PHZ. |
| PHV2I at (23926,21130), `PH2_q3 = PHV_en & PHV2_a` | PH2Q.in3, PHLQ.in3, possibly PZ6L.in3 | One control can reach PH2, the PH5 clear path and lane 6. |
| PHV3I at (24019,21253), `PH4_step = PHV_en & PHV3_a` | PH4T.in2, PHDO.in2, PHJA.in2, PHBZ.in2 | This product appears to reach PH4 data and both sides of PH3. |

**Physical basis.** Each [cell pair](evidence/east-cells.csv) fits a NAND2 followed by an inverter. The complete windows at (23278,21123) and (23278,21247) correlate at 0.94 and 0.95 against the ET2 neighborhood on 50× metal and 0.86 and 0.77 on the etch. The [center connections](evidence/east-pins.csv) at (23388,21154) and (23388,21278) are proposed strap midpoints. Both input turns at x 24065 share a line which turns east at (24065,21524) toward the proposed PHVF input. The input at (23949,21176) may come from PHUX. PHUD appears to feed both (23879,21300) and (23879,21059).

**Alternate outputs.** The [two crossings](evidence/block-branches.csv) have over 95% strong samples on each metal scan. PHUX runs from (22856,18888) via (22859,18054) to (24517,18057), down past PHVF.in2 and west from (24502,22368) to (23951,22367). Its east descent has only 47% etched support. The ledger preserves PHV_b and PHV2_a as raw names on east/PHU_alt. PHVX at (21962,18726) passes a stain and turns east at (21961,18332). The inferred elbow at (22404,18332) is separated from the PJ clock by a gap on both metal scans. From (22405,18077) the route crosses to (24540,18081), descends to (24525,22175) and turns west to (23974,22174). The branch at (24524,21934) may feed PHJO.in2. The southern continuations remain open.

**PHV1 to PSY_b.** The NAND at (23266,21047) and inverter above it both favor the assigned orientation in all three scans. Their shared strap is inferred near (23388,21030). The [drain arms](evidence/block-branches.csv) have 168/172, 177/180 and 12/12 strong etched samples on rows 7605, 7597 and 7603. The first bend at x 24026 passes all 23 native samples and all nine etched samples. The second at x 24549 passes 13/16 and 4/7, so this connection remains tentative. Beyond the contact at (24593,20998) only 1/32 samples on row 7603 pass, compared with 32/32 on parallel row 7591. Both halves of the tapped track have over 99% support on each metal scan. The PH1U turn near the seam is independently uncertain.

**Correction to lane 6.** The former PS1I and PH2X fits share the input at (23228,18368) and both transistor sites agree within seven pixels. The model keeps one inverter, PH2X. Its drain passes under the apparent approach to s1. Neither metal scan supports the last 25 pixels from y 18316 down to that drain. Instead, etched row 6628 supports the short westward step to x 23939. The [five spans](evidence/east-routes.csv) from there through PH2Q.in3 and PHV2I.out to PHLQ.in3 at (23929,23838) have over 92% strong rows in each metal view. The connection under the rail to PZ6 remains tentative.

**PH4 return.** PHV3I runs south to (24021,21988), then east to the previously traced PH4_step turn at (25377,21976). The [two arms](evidence/block-branches.csv) have over 97% support on 50× metal. The eastern arm ends at that turn on etched row 7955 while the neighboring row 7946 continues. The 12-pixel offset at x 24937 is less secure. Only four of six samples pass at etched x 8986.

**Predictions checked.** The [supply walk](src/audit.py) exercises the three terms and PHVF over 64 free input words and 16 words with complementary rails. It checks both transistor banks for 4,096 combinations through PHV1 and its first five loads, 8,192 around PHV2 and 1,024 around PHV3. The [switch test](pair12_tb.sv) independently checks all 32 sense and control words, isolates those five PHV1 loads and retains independent inputs for comparison on the other two paths. These checks test the circuit implied by the proposed joins. They cannot prove the hidden contacts or the operating sequence.

#### PV6 and PV7 feedback across the channel

The two long D wires and two return wires form a candidate feedback path for each bit. PV6Y appears to feed PHVR, whose buffered output PHVJ returns to PV6N. PV7Y appears to feed PHUR, with PHUJ returning to PV7N. Under this interpretation the two bits have common controls for recirculation. Each also has a separate path that can force its data input high.

| Signal | Western turn and channel elbow | Etched underpass row | Eastern elbow and lower contact | Other end |
| --- | --- | --- | --- | --- |
| PV6Y to PHVR.d | (17404,13793) → (17407,17809) | 6446 | (22030,17820) → (22030,18271) | (21675,19407) |
| PV7Y to PHUR.d | (17428,14288) → (17430,17832) | 6455 | (22054,17843) → (22054,18271) | (22572,19567) |
| PV6N.in3 from PHVJ | (17451,13586) → (17454,18065) | 6539 | (21984,18076) → (21984,18271) | (21986,18585) |
| PV7N.in3 from PHUJ | (17476,15016) → (17477,18088) | 6547 | (22007,18099) → (22007,18271) | (22009,18748) |

**Evidence for the ordering.** The [four western trunks](evidence/east-routes.csv) pass on over 99% of rows on both metal scans. Exposed tracks at etched x 6263, 6272, 6280 and 6288 pass on 97–100% of rows up to their respective elbows. Fewer than 4% pass on the same centers beyond the elbows. The [long metal arms](evidence/block-branches.csv) on either side of the central bundle pass on over 95% of samples in both views. The exposed underpasses pass on 87–96% at their assigned rows, below 4% four pixels either way.

**Weakest joins.** The short eastern descents pass on only 50% and 45% of etched samples for D, 70% and 74% for the copies. All four have matching double contacts at the lower rail. Their order, endpoints and the abrupt drop in support north of each turn favor the assignment. The layer changes remain tentative. The two data inputs at (17705,13747) and (17705,14242) use the same x coordinate. The intervening span from (17706,14025) to the second input has no strong rows in 20× metal. The model keeps them separate.

**Local branch to L.** Each buffered copy also reaches a horizontal stripe at (17706,14025) or (17709,14521). Two neighboring tracks are shared between the blocks at y 14056/14552 and 14087/14582. Both 224 × 124 windows starting at (17849,13991) and (17852,14486) match the PU4 neighborhood at (18858,12434) above 0.95 in 50× metal, 0.90 in 20× metal and 0.73 on the etch. The flipped controls score below 0.32. PV6L and PV7L appear to drive B.in2 from (17961,14010) and (17964,14505). The assignment of the internal contacts is conditional as described above.

**Predicted data response.** With `E = PV6_enable1 & PV6_enable2`, the proposed gates give

```
PHVR.d = (E & PHV_copy) | ~(PN5_arm | PV6_local)
PHUR.d = (E & PHU_copy) | ~(PN6_arm | PV7_local)
```

Holding the local inputs fixed, a low mask arm and low local input force that bit high. Otherwise E selects the buffered bit or zero. The [rail walk](src/audit.py) checks all 256 static input combinations. The [switch bench](pair12_tb.sv) drives the independent internal nodes of both partial registers, through the buffers and PV gates, back to the master inputs. It checks 8,192 combinations. Swapping the copies changes the predicted D pair in 30 of 256 static cases and 960 of 8,192 switch cases. These counts quantify sensitivity to the proposed ordering. They do not prove the joins, the sampling edge or which combinations occur in normal operation.

**With the proposed local gates connected**, each bit reduces to `D = (E & copy) | (~arm & C & (copy | B))`. Here B and C are PV6_local2 and PV6_local3. When C is low or the arm is high, only the E path operates. With C high and the arm low, B selects between copying the bit and setting it. The switch bench exercises another 8,192 combinations through the two master inputs with L connected.

The competing AOI21 interpretation changes one or both D inputs in 42 of 256 static words. A distinguishing case is E low, arm low, copy high and C low. OAI21 predicts zero and AOI21 predicts one regardless of B. This is a prediction for a future measurement, with no assumption that all words occur in operation.

**With the shared control tracks connected**, let A and B denote PV_bus_a and PV_bus_b, Z denote PV6_z, G denote PV_enable2, and C denote PV6_local3. The resulting equation is

```
D = (copy & G & ~(Z & (A | B))) | (~arm & C & (copy | ~B))
```

This model permits clearing, retaining or setting the bit. It never forces a high bit low while forcing a low bit high under the same controls. The two bits have different PN arms. The [switch bench](pair12-results.txt) checks 16,384 combinations through the master inputs, including both values of C. The independent [transistor walk](src/audit.py) checks both supplies in 512 static words. Swapping A and B changes the predicted D pair in 56 words because only B drives I. Substituting AOI21 in both Q and L changes 105 words. These differences offer ways to distinguish the interpretations if hardware observations become available.

**With the third input connected**, substitute `C = Z & (A | B | PV_bus_d)`. With Z low the PN arm has no effect and the common enable selects copy or clear. With Z high and A or B high, a high arm clears the bit. A low arm then copies if B is high and sets if B is low. When Z is high and A and B are both low, C follows PV_bus_d.

The switch bench exercises a further 16,384 cases through both master inputs. In a separate 512-word transistor check, taking the branch from K instead of J changes at least one predicted input in 175 words. Making PV_bus_d the single AOI input changes 52. For example, with A, B, PV_bus_d, arm and copy all low, J predicts a zero register input and the K alternative predicts a one. These are model differences. Which words occur on the chip and which node actually connects remain open.

#### Two candidate state returns to column 04

The two previously open southern inputs of 04U2 lead to neighboring register layouts below the channel. The [ledger](ports.csv) uses the inverter outputs V = PHVD.out and U = PHUD.out. With P complementary to Q, the proposed 04U2 and 04G18 circuit selects `T & V` when Q is high and `H & U` when Q is low. If the weaker eastern branch also connects, PH4_step tests whether both returns are high. This yields a checkable prediction. When PH4_step is high, the auxiliary output follows T or H according to Q.

| Return | Inverter and local buffer input | Channel and 04U2 turn | Other proposed loads |
| --- | --- | --- | --- |
| V, PHV_en | PHVD (21939,18819) and PHVI (21939,18648) | West elbow (21941,17059), tap (22567,17059), in3 at (22564,16284) | PHVF.in3 via (24563,17060), PHV2N.in2 and PHV3N.in2 |
| U, PHV3_a | PHUD (22833,18980) and PHUI (22833,18810) | Tap (22835,17728), west elbow (22543,17726), in6 at (22541,16370) | Tentative PHV1N.in1 and PHV3N.in1 via (23896,17732) and x 23879 |

**Where the traces break.** The gaps from the two 04U2 turns toward Q and P have at most 8% strong rows in either metal image. The U driver has no continuous metal to PJ5 at (22831,19834). The V driver has under 4% support toward PJ7. Both [horizontal channel routes](evidence/block-branches.csv) exceed 95% strong samples on both metal scans. These checks distinguish segments that share an x coordinate.

**Uncertain connections.** The [vertical measurements](evidence/east-routes.csv) keep etched edge and center scores separate. On the V route, fixed etched edges support 375/433 rows at x 7897 and 358/436 at x 8845. The center alone is weak. The 04U2 leg at x 8124 passes on 94.5% of rows and drops below 10% past the tap. On the U route, the edges at x 8115 and 8222 pass on 371/461 and 162/184 rows, compared with 9/183 and 2/140 beyond the turns. The east leg at x 8605 passes on only 89/184 rows. Its metal track continues south of PHV3N to at least (23879,23700). No further load is assigned there.

**Two repeated blocks.** The [survey](evidence/repeated-cores.csv) places PHVR at (21641,18806) and PHUR at (22538,18968). The PHVR output region at (21654,18699), 222 × 215 pixels, matches PHUR at (22552,18862) with correlations 0.895, 0.879 and 0.826 in 50× metal, 20× metal and the etch. The flipped comparison scores below 0.19 in each. Short sense legs lead to PHVD and PHUD. The upper control loops lead to PHVX and PHUX. Each I/J pair buffers the corresponding return. The two buffered copies appear to drive [PV6 and PV7](#pv6-and-pv7-feedback-across-the-channel).

The proposed clock taps meet PJ at (22402,19580) and (22402,19713). The PHVR elbow at x 21938 is tentative. The [fixed etched row checks](src/audit.py) support 47/52 and 146/146 samples on its two arms. The auxiliary taps meet PJ_ctl at (22425,19171) and (22425,19334). The D tracks rise separately to (22030,18271) and (22054,18271). The PHUR data arm has only 48% strong samples on 20× metal but 175/176 at etched row 7077. PV6Y and PV7Y are the proposed D sources. The two middle controls per block and internal feedback order remain open. The 30 proposed devices per block model partial transfer and control circuits.

**Four-input path.** PHVF and PHVB give `PHV_or = V | PH4_end | PHV_b | C1_hi`. The output reaches (24067,21895). PHV_b appears to come from [PHUX](#three-products-of-u-and-v). The proposed load is PHZM.in4 at that turn. At the third NOR input, etched row 7792 supports 23/26 west and 43/45 east samples. A step at (24522,21525) to (24546,21510) is inferred. The straight alternative has 15% strong samples on 20× metal against 76% along the proposed east arm. PHVB_n1 at (24304,21617) is weak. A small etched window favors a displaced row 0.542 to 0.485, while a wider etched window and the second metal scan favor the assigned site.

**Tests.** The [rail walk](src/audit.py) evaluates 512 input combinations through the two drivers, buffers, OR, products and column 04. The [switch bench](pair12_tb.sv) independently exercises 1,024 input words per partial block with their clock and auxiliary input shared. Its 1,024 combined cases include an independent alternative for PHV3N.in1. Across all eight values of V, U and that alternative, splitting the branch changes PH4_step exactly when V is high and the two candidate inputs differ. The [results](pair12-results.txt) establish the consequences of the proposed wiring. Physical contact depth, feedback and operating phase remain unresolved.

**Local uncertainty.** The s5 inverter feed at x 27591 scores 51% and 30% in metal, but every interior etched row at x 9941 between y 5814 and 5850 passes. The s4 inverter feed at x 26262 scores 73% and 59% in metal and 100% in the etched sample. Its final 16 pixels to the elbow at y 13755 are inferred. PS4B_n1 at (26311,13786) is weak. Compared with PS4V_n1, the [audit](src/audit.py) scores the proposed center at 0.774, 0.872 and 0.833 against at most 0.355, 0.509 and 0.673 one stripe away. The switch tests establish consistency under these assumptions. Physical contact depth, package polarity and timing are unresolved.

#### Northern Y branches and the second zero detector

The [pin table](evidence/east-pins.csv) retains the original PS labels. The [wiring ledger](ports.csv) groups them by proposed driver. The [vertical measurements](evidence/east-routes.csv) and [horizontal measurements](evidence/block-branches.csv) use PSR for the four gates near x 27322 and PSQ for the six gates near x 26125. Coordinates below are native metal pixels unless marked as etched.

| Input | Proposed driver and net | Route to PSR | Western tap |
| --- | --- | --- | --- |
| PS_f | EE1Y, EE1_A_in3 | (28512,13393) west to x 28035, up to y 13176, west to x 28011 and up to y 12698 | PSRK.in3 (26952,12696) |
| PS_g | EE2Y, SD2_parallel | Via EE2A.in3 to (28604,11992), west to x 27872 and south to y 12667 | PSRK.in2 (26975,12667) |
| PS_h | EE0Y, EE0_Y | (28419,12503) west to (27849,12504), south to (27850,12581) | PSRL.in2 (26930,12557) |
| PS_i | EM3Y, SC3_parallel | Via EM3A.in3 to (27919,12558), west to x 27779 and north to y 12535 | PSRL.in1 (26906,12535) |
| PS3_sel | EE3Y, SD3_parallel | (28698,14003) west to x 27940, north to (27942,12604), west to x 27754 and south to y 12634 | PSRK.in1 (26998,12634) |

Each assignment across a gate rests on matching the two arms to a common stripe. PS_h is the least certain. Its two arms differ by 24 pixels in height. The western contact at (27283,12581) appears to carry the PSRL drain to PSRJ.in2. The PS_i and PS3_sel elbows are short or obscured. On PS_f, a 24-pixel step at y 13176 has midpoint intensities of 204 and 199 in the two metal photographs against at most 102 and 78 on displaced rows. Straight continuations to EM2R.d and EM3B.out have zero strong samples in either view. The gap farther south toward SD1 remains open.

The four layouts match 01B3e, 01A2, 01A3 and 01A4 at 0.901–0.948 on native metal, 0.836–0.909 on 20× metal and 0.705–0.904 on etched silicon. The proposed NOR3 return to the upper NAND input runs at x 27461 from y 12610 to 12752. About 86% of its etched samples pass. The NOR2 drives the lower NAND input. The [audit](src/audit.py) checks their physical order since swapping the two inputs leaves the NAND truth table unchanged.

```
PSR_k = ~(PS3_sel | PS_g | PS_f)
PSR_l = ~(PS_i | PS_h)
PSR_j = ~(PSR_k & PSR_l)
PSR_zero = ~PSR_j
```

PSRV and PS3V give the same five-input zero test on distinct wires. PSRV runs from (27021,12882) to (27020,14798), then west to PSQA. The horizontal arm has 100% strong native samples and 91% etched support.

#### Two related outputs south of PS4

PSQA and PSQB match reflected 02G55 layouts at (26127,14767) and (26127,14968). The top two stripes in each AOI21 form the series pair. The third appears to take SB2_parallel from EW1Y, with an offset near the upper tap. Each AOI21 feeds an inverter through a proposed local strap. The two NOR4 cells below match reflected 01F5. PSQL takes g, f, h and i in that physical order. Their four legs from PS4 have over 93% strong samples on both metal scans.

PSQT appears to feed PSQB.in3 through the east contact at (26885,15039). The arm on etched row 5428 bends near x 9664 where a scratch crosses the wiring. The short offset and the connection across the gate to (26087,15001) are tentative. On the west side the line runs north to PSQA.in2 at (26087,14830). A separate line runs from PSQL at (26085,15291) to PSQB.in2 at (26088,15031). Neither metal view has a strong sample between y 15001 and 15031.
The remaining fifth input PS4_sel appears to come from EM2Y (SC2_parallel). Its vertical route from (27824,12627) to (27825,14551) exceeds 99% strong samples on each metal scan. The arm runs west to (27282,14550), branching north to PS4K and south to PSQT. Both windows on etched row 5266 exceed 98%. Continuity across the intervening NAND layout is inferred.

The proposed middle inputs to PSQT come from EM1Y (SC1_parallel) at (27732,11128) and EM0Y (SB4_parallel) at (27639,9628). The taps are (27732,15192) and (27639,15215). Two parallel arms cross the narrow gap near x 27322. The western sections reach (26840,15168) and (26840,15199). The jogs under the vertical strip near x 26885 and the last 23 pixels to the SB4 tap are inferred. In the etched image the western arms occupy rows 5488 and 5499. The eastern pair is at 5496 and 5502. The [route table](evidence/east-routes.csv) records both candidate rows on both sides of the strip. Over 80% of the samples pass in each assigned window and under 27% in each displaced window. The order follows the visible parallel tracks. The NOR function alone cannot distinguish a swap.

```
PSQ_top    = ~(SC2_parallel | SC1_parallel | SB4_parallel | SB3_parallel)
PSQ_bottom = ~common
PSQ_first  = SB2_parallel | (PSQ_top & PSR_zero)
PSQ_second = SB2_parallel | (PSQ_top & PSQ_bottom)
```

In the [switch test](tb.sv), SB2 high forces both outputs high. The only split in 1,024 independent combinations occurs with SD3_parallel high and all nine other inputs low. The first output is low and the second high. A separate evaluation of the ten gates using driver names from [ports.csv](ports.csv) gives 513 patterns with both high, 510 with both low and the same single split. This is a prediction conditional on the gate and wire assignments. The two southern tracks reach (26718,16421) and (26812,16421). Three proposed loads are described below. Whether the chip can produce that distinguishing pattern remains open.

#### PSQ routes into the southern logic

Both outputs appear to cross the routing channel and drive combinational logic. The first enables a four-input AND. The second enables one product in PSX and overrides both other inputs in PSY. These are local functions. The external meaning of the outputs remains unresolved.

| Net | Channel path from north to south | Proposed receiver and input turn |
| --- | --- | --- |
| PSQ_first | (26721,17503) east to (26767,17503), south to (26767,17917), west to (23875,17916) | PSWN.in1 (23862,24139) |
| PSQ_second | (26813,17754) west to (25764,17758) | PSXA.in4 (25751,20731), then PSYA.in1 (25748,22943) |

The two [westbound arms](evidence/block-branches.csv) have 98.2% and 98.3% strong samples on 50× metal and 97.0% and 96.6% at 20×. The long southern tracks from the rail near y 18276 exceed 97.7% in both views. The [route table](evidence/east-routes.csv) records a further continuation to y 25000 and 24590 respectively without assigning additional loads. A straight line on metal can include an adjacent track beneath a crossing. The fixed etched windows in exposedTests check the expected centers without selecting the strongest neighbor.

**First route, tentative.** Above the clock_feed contact at (26721,17526), the etched edges appear to step from x 9625 to x 9642. All eleven center samples on row 6329 at x 9629–9639 exceed their side controls by over ten levels. At x 9642 the segment above the step scores 0%, the proposed leg below scores 89% and the continuation past the westbound turn scores 6%. The short gap to clock_feed is difficult to resolve. The [ledger](ports.csv) keeps them separate. At the western turn, fixed x 8597 scores 69% below the turn and 0% toward (23875,17829). This western segment and the step are the main uncertainties.

**Second route.** Fixed etched x 9658 has 88% support from the north and zero in the 33 sampled rows beyond the turn. Searching nearby centers would pick x 9656 and incorrectly suggest 68% support there. At the west end, x 9278 has 93% support below the turn and 2% above. The two downstream contacts share one track with zero weak native rows between them.

**Receiver logic.** The [layout comparisons](evidence/east-cells.csv) favor a reflected 02G01 NAND4, 01D2 AOI22 and 02G09 AOI21. Their native scores are 0.893, 0.905 and 0.915, with etched scores of 0.707, 0.861 and 0.756. The [audit](src/audit.py) checks stripe order on both transistor banks. Independent fixed windows on etched rows 8735, 7502 and 8303 support the three PSQ gate arms at 100%, 100% and 97%. The PSX_c arm also steps from row 7502 to 7491 at x 8973. Nine of ten vertical samples pass, with zero two pixels to either side.

```
PSW_out = PSQ_first & PSW_b & PSW_c & PSW_d
PSX_out = (PSX_a & PSX_b) | (PSX_c & PSQ_second)
PSY_out = PSQ_second | (PSY_b & PSY_c)
```

When SD3_parallel alone is high, PSW_out must be low and PSY_out high. PSX_out then follows PSX_c OR the first product. PSW_b, PSW_c and PSX_d have proposed sources at PH5Y, PSTX and PSTY. PH2X appears to drive PSX_a and PSW_d, with PH2Y driving PSX_c. PSX_b and the two PSY inputs remain open.

#### Where the detector signals go next

The western path combines two products. In the middle, a common enable can suppress two separate results. In the east, a high PSY_d can force the result high independently of the detector. These are predictions of the local wiring model. The signal names do not identify external pins.

| From | To | Proposed effect |
| --- | --- | --- |
| PSWI (24049,24069) | PSWR.in1 (24049,23977) | OR the four-input result with the neighboring three-input result from PSWJ |
| PSXI (24961,20814) | PSXN.in2 (24965,20908) | Gate the result with PSX_d |
| PSYI (25981,23099) | PSYB.in3 (25980,23213) | Combine with PSY_e on the series pair, with PSY_d on the single stripe |

```
PSW_t   = PSW_e & PSW_f & PSW_g
PSW_sum = PSW_out | PSW_t
PSX_g   = PSX_d & PSX_out
PSY_g   = PSY_d | (PSY_e & PSY_out)
PSV_out = (PSV_a & PSV_b) | (PSY_d & PSV_d)
PSV_g   = PSX_d & PSV_out
PSW_u   = PSW_h & PSY_b & PSY_c
```

**Western branch.** The line from PSWJ at (24073,24310) passes PSWI and reaches PSWR.in2 at (24072,24008). It scores 100% and 96% strong rows in the two [metal measurements](evidence/east-routes.csv). PSWK drives a separate track north to PHLA.in3 at (24046,23442). Both metal scans give zero strong rows in the gap between this track and PSWI. This distinguishes the OR result from its input.

**Two shared inputs.** Five segments from PSXN.in1 (24869,20884) to PSVN.in1 (24873,23079) each have at least 98.9% strong rows in both metal scans. PSXN.in2 has a weak 20× arm. The [fixed etched check](src/audit.py) finds 17 of 20 dark samples on row 7570 and none three rows above it. The second shared input, PSY_d, joins PSVA.in3 (25841,22897) and PSYB.in1 (25840,23152). Both metal scans support the full intervening track. On the etched scan, all 82 sampled rows at x 9321 pass the side comparison. The horizontal west arm stops at that track. The ring does not establish a connection farther east on the same row.

**Tentative reuse of PSY_b and PSY_c.** Two [long arms](evidence/block-branches.csv) pass through the middle column near y 23050 and 22802. They reach (24596,23048) and (24619,22801). From there the tracks run south to PSWU.in1 (24599,24551) and PSWU.in2 (24622,24581). They have over 98% vertical support on both metal scans. The etched scan supports the arms at both ends but loses the vertical tracks in between. The PSY_c arm ends at y 22803, eleven pixels above the ring center. The model assumes a join there. If that assumption fails, PSW_u may use a different input. Its output reaches (24072,24759).

The [switch test](tb.sv) drives all three detector pairs through the northern logic. For each pair, 512 patterns exhaust the inputs to each local function and check ten drains and ten buffered outputs. The test reuses stimulus bits between functions. It does not enumerate every joint setting of the 21 open inputs or prove physical connectivity. PSX_g has a proposed load at PHCA.in3 at (24965,21125). The PH5 model uses the turn at (24966,23235) for PSV_g.

**How to distinguish the proposed joins.** The [port audit](src/audit.py) separately evaluates all 2,097,152 joint input settings for each detector pair, including the PST inputs. With PSQ_second low, set PSY_b, PSY_e and PSW_h high and PSY_d low. Flipping PSY_c should then change both PSY_g and PSW_u. Those conditions hold for 65,536 of the 1,048,576 assignments of the other inputs. With PSQ_second high, the eastern output loses sensitivity to PSY_c. To test PSX_d, set PSX_a, PSX_b, PSV_a and PSV_b high. Both PSX_g and PSV_g should follow PSX_d regardless of the detector pair. Whether these internal patterns can be driven from package pins remains unknown.

#### Candidate driver of the SA4 parallel line

The shared enable PSX_d appears to originate at **PSTY**, one of two output inverters on the southern end of [K25018_18768](evidence/repeated-cores.csv). The PH4 model below assigns a shared clock and candidate control pair. The entire core is a weak variant, scoring 0.684, 0.698 and 0.698 in the 50× metal, 20× metal and etched scans. The 01C1 output section alone scores 0.901, 0.811 and 0.831. Its y origin is 19458, one pixel below the first output turn. The two inverters are counted as gates. The PH4R count excludes both buffers.

| Output | Proposed input path | Proposed loads |
| --- | --- | --- |
| PSTY at (24880,19457) | From (25169,19394) to the central contact (25159,19447) | PSXN and PSVN to the south. SX2 to the north, then SA4V, SA4H and WM4M on the previously traced parallel line |
| PSTX at (24858,19550) | From the window at (25127,19417) around the west side through (24973,19424) to (24973,19517) | PSTN.in2 at (24858,19828), PSWN.in3 at (24853,24202) and PH5T.in2 at (24853,24419) |

Both outputs turn west. On etched rows 7041 and 7074 the fixed inside windows have 100% and 93% dark samples, falling to zero beyond the two turns. The external input loop of PSTX has full support in both metal scans, with zero strong rows in the adjacent gaps. The center line of PSTY scores 89% and 92%. These resemble the loop and center paths of the northern bank after reflection. The model permits all four combinations of their input levels.

**Continuity.** The [route table](evidence/east-routes.csv) links PSTY to SX2.in2 at (24884,18404) with over 99% strong rows in both views. The segments from PSTY to PSXN exceed 95%. Registration weakens near y 20000, so the [audit](src/audit.py) also checks fixed columns on the raw 20× metal photograph. From y 7010 through 7537, 506 of 528 samples at x 8964 and 513 at x 8955 exceed their side controls by 15 levels. The [ledger](ports.csv) keeps PSX_d as a local name under east/SA4_parallel. Its long branches to SA4 and WM4M depend on the previously proposed channel joins.

PSTX drives PSW_c in the model. Its possible northern extension turns west at (24864,17733). Fixed etched x 8953 scores 86% below this turn and zero above it. The west arm has 99% and 98% support to (24035,17733). A blemish obscures the next bend. The nearby contact at (23897,17732) faces away and remains separate.

**Local product.** The NAND3 below the output pair combines PSW_c with turns at (25825,19797) and (25778,19858). Its inverter output runs from (24973,19928) to (24972,19990), the single input of an AOI21. The third input at (24781,20045) shares PSX_c with PSXA. The candidate function after inversion is

```
PST_result = (PST_a & PSW_c & PST_b) | (PST_c & PSX_c)
```

The output near (24970,20135) is projected from the etched arm near (8995,7289). A stain obscures the turn on metal. PSTJ_n1 is weak, and the 19 × 11 etched window favors a site one pitch south. A wider 31 × 21 window and both metal windows favor the proposed position. The proposed destination is PHCN.in1.

The [switch test](tb.sv) drives the two buffer gates independently across 1,024 patterns and observes their local product, the two SA4 load gates, SX2 through SX1, and WM4M. It also checks the PSX and PSV branches in the southern detector test. Flipping the PSTX input changes both PST_result and PSW_sum for 43,008 of 1,048,576 combinations of the other inputs when PSQ_first is high. With PSQ_first low, the western branch is masked. These counts describe the model with independent inputs. They do not measure how often these conditions occur on the chip.

#### PH4 and PH5 select data for the next stage

The [repeated layouts](evidence/repeated-cores.csv) at (25018,18768) and (25010,23480) face the opposite direction from the northern bank. They appear to exchange data with two neighboring serial stages. PH4 also appears to choose part of what PH5 captures. These are working names. Both registers now have candidate data drivers. The clock driver, several upstream signals and the meaning of the bits at the package pins remain open.

| Block | Clock turn | Two taps from the G line | Auxiliary J input | Buffer pair |
| --- | --- | --- | --- | --- |
| PH4R | 24584,18728 | SA4 at (25503,19022) and (25500,19363) | SA4 at (25433,19107) | PSTY and PSTX |
| PH5R | 24573,23434 | SB1 at (25516,23731) and (25523,24081) | SB1 at (25446,23816) | PH5Y and PH5X |

**Common clock and controls.** Four [clock segments](evidence/east-routes.csv) between the two turns have at least 98.4% strong rows in each metal view. The horizontal arms are weaker on 20× metal. Independent etched rows 6776 and 8481 support at least 97% of each sampled span. The G lines pass both control banks. Each proposed J inverter has a separate return wire between them. The return stops before the output loop in both copies, with zero strong rows in both gaps. SB1 J is the least certain [channel join](evidence/channel-feeds.csv). Its contact at (25460,18275) scores 0.617 despite strong metal below it.

**Two different inputs.** PH4 D turns at (25989,18774). A short step west leads to an apparent layer change at x 25943. On the [etched scan](../inputs/scans/nintendo_pif-nus_mcmaster_2013-07-06_etched_04_00_mit20x.jpg), all 33 samples at x 9343 from y 6796 to 6828 exceed the side comparison. Row 6832 continues toward the register. PH5 D instead comes from PH5I at (24966,23358). Both metal views show a gap separating it from the preceding input at (24966,23235), then over 95% support down to (24966,23590).

**PH4 input logic.** Sixteen candidate gates link the three SX gates to PH4R. The model uses q4 for PSTY on SA4_parallel and drops the PH4_ prefix from input names below. PH4S and SX3 produce s. SX2 and SX1 feed the middle input of PH4N. PH4A/B/T/J and PH4M/H/E/F form two products. PH4U tests four inputs for zero. PH4V/L and PH4O/K combine those results before PH4N/I drive D.

```
s      = s3 | (en & s2)
left   = q4 & SX2_in1 & s
top    = (x | (y & z)) & step & t3
bottom = x & r & (m3 | (m1 & m2))
zero   = ~(r | b1 | z | end)
vout   = v & (zero | bottom)
select = en & (top | vout)
PH4R_d = outer | left | select
```

**Two contacts 22 pixels apart.** The arm from the projected SX1 drain at (25244,18311) runs to (25966,18303). It scores 93% and 74% in metal and 98% on etched row 6622. From there the track descends to (25966,18395). The gap down to the PH4K return at (25966,18426) scores zero in both metal scans. The adjacent contact at (25988,18303) faces PH4I and descends to D. Joining the two upper contacts would connect two proposed inverter outputs and feed the OR back into itself. The model keeps them separate. The short interval between the rims remains unresolved.

The PH4N/I center at (26185,18343) matches the reflected PH5N/I center at 0.926, 0.704 and 0.693 across the scans. Shifting by one device pitch scores at most 0.246, 0.311 and 0.399. The local strap appears to bend toward (26176,18439), scoring 100% and 86% versus 20% and 34% straight down. PH4N_n3 at (26216,18365) remains weak despite a better match to the reflected PH5N_n1 than either shift. PH4B/T has a similar central connection to the reflected PH4H/E. These local comparisons support placement. They cannot establish buried joins.

**Crossings and open ends.** All sixteen [vertical track samples](evidence/east-routes.csv) exceed 95% strong rows in each metal view. Nine neighboring gaps have zero strong rows at 50× and at most 32% at 20×. Two PH4T inputs appear aligned at y 18734. The western one steps up at x 25795 and 25957 to y 18713 and 18700. Etched columns 9291 and 9350 support both offsets across five samples each. Input 3 runs straight from (25828,18734). The en line links PH4S and PH4O via y 18588. Only 12% of the native span from (24720,19550) to the opposing PSTX turn at (24858,19550) supports a continuation.

The b1 arm runs from the SB1 probe at (24931,18697) to (25920,18696) and south to PH4U.in2 at (25920,19090). Etched row 6765 supports 96% of the horizontal span. The weak channel crossing leaves b1 independent of both SB1_parallel and PSW_b. The outer input at (25943,18364) has 97% support down to y 18760. Its source beyond the D crossing remains open.

**PH5 input logic.** PH5N and PH5I appear to form a three-input OR. PSVJ reaches its first input. PH5J drives its second input up a 1,063-pixel track at x 24943–24949. A gap below PH5J separates that track from PSW_h. The third input follows an apparent elbow near (24897,23297) supported by etched rows 8407 and 8432 and column 8971. The [western input](#western-ph5-input-and-retention) appears to come from PHLI. The reflected NAND and inverter PH5T and PH5J form the product on the second input. The middle input of PH5T continues from PSWN.in3 along x 24853 with full support in both metal views. The [lower input traces](#ph3-feedback-and-the-ph5-input) suggest PHKB and PH2Y as the two outer sources.

```
PH5R_d = PH5_west | (PSX_d & PSV_out) | (PSW_c & PH5_a & PH5_b)
```

With complementary outputs and a settled read, PSX_d follows the SA4 tap and PSW_c is its inverse. A high tap selects PSV_out. A low tap selects PH5_a AND PH5_b. PH5_west forces D high in either case. The PH5 output pair makes a second choice. With the SB1 tap high, PSW_sum follows PSQ_first AND PSW_c AND PSW_d. With the tap low it follows PSW_e AND PSW_f.

The N site of PH5I is weak. Compared with the corresponding site in PSVJ, it scores 0.693, 0.835 and 0.913 across the three scans. The best shifts by one pitch score 0.334, 0.618 and 0.735. This supports the proposed row while leaving the individual site flagged.

**Open return to SB1.** PH5Y and PSWN.in2 share (24923,24171). A second branch reaches PHCN.in2 below the stain. PH5X reaches PSWT.in3 at (24903,24446). A possible continuation from PH5Y toward SB1 crosses a stain at y 19977–20260. Strong samples drop to 63% in native metal and the exposed channel leg scores only 68%. The [ledger](ports.csv) keeps PSW_b and SB1_parallel separate. The tests leave this path disconnected.

**Limits of the model.** Each [partial register](evidence/block-banks.csv) contributes 30 proposed sites plus two separately counted buffers. The [control windows](evidence/block-controls.csv) favor mirrored banks. The etched auxiliary inverter matches are weak, especially on the P side. The two vertical probes from the master contact toward its inverter exceed 92% support in both metal views even though they are 16 pixels apart. The contact windows are recorded, but the photos do not settle which wire drives that inverter. The [switch tests](tb.sv) keep both feedback orderings. For each ordering they exercise 16 independent data and tap pairs, 1,024 captures with the PH5 input logic connected and 64 western read patterns. These checks assume the control joins, complementary settled outputs and positive local clock edges.

**State behavior with the PH4_x branch disconnected.** The [switch tests](tb.sv) check all 19 gate outputs for 262,144 input combinations. An independent [walk of the port table](src/audit.py) evaluates both starting levels for each of 131,072 settings of the other 17 inputs. With the read released and q4_next = ~PH4R_d, 73,472 settings force PSTY low, 40,096 force it high and 17,504 toggle it. No single setting holds both starting levels through an ordinary capture. Gated clocks and correlations between open inputs could change which cases occur in hardware.

In a directed test, SX2_in1, PH4_s3, PH5_a and PH5_b are high. All other independent PH4 inputs, PH5_west and PSV_out are low. Each capture flips PSTY and copies its previous level into PH5Y. Both feedback orderings pass 16 captures from each of four starting pairs. The connected test also interleaves 256 reads with 1,024 captures for each ordering. The physical clock and the availability of these input patterns on the PIF remain unknown.

#### How PH4 and PH5 feed a common branch

Eight gates between y 20220 and 21372 appear to combine the two register outputs. PHC is a local label. Let q4 be PSTY and q5 be PH5Y. The following equations assume that PSTX is the complement of q4.

```
PST_result  = (~q4 & PST_a & PST_b) | (PST_c & PSX_c)
PSX_g       = q4 & ((PSX_a & PSX_b) | (PSX_c & PSQ_second))
PHC_product = PST_result & q5 & PHC_c & PHC_d
PHC_pair    = PHC_t1 & PHC_t2
PHC_bypass  = PHC_gate & (PSX_g | PHC_pair)
PHC_result  = PHC_enable & (PHC_bypass | PHC_product)
```

**Two paths into PHCN.** The first input at (24968,20241) faces the stained PSTJ output. Registered metal gives only 48% and 65% support. At fixed 20× x 8997, 30 of 32 rows pass between y 7268 and 7299, then none of 35 beneath the turn. Etched row 7326 supports 17 of 18 samples of the short arm. The join remains tentative. At (24920,20270), the second input appears to tap PH5Y. All four segments south to (24923,24171) exceed 98% in each metal view. This route ends below the stain and requires no connection across it to SB1. The other two inputs also reach PHDM and PHDU respectively. PH3Y appears to drive PHC_c. PHC_d may come from 01C1.lo.

**Two mirrored gates.** PHCN and PHCI feed PHCO at (24968,20514). PHCT and PHCK feed PHCA at (24965,21156). The gap above the latter toward PSX_g scores zero in both metal views. The [transistor rows](devices.csv) put the single series input first in PHCO and last in PHCA. The reflected central contacts at (25162,20567) and (25159,21071) match at 0.972, 0.813 and 0.903, with no one-pitch rival above 0.263. The PHCB return to PHCO runs from (24942,21032) up to (24944,20481). The two vertical segments exceed 98% in both metal views. The short output arms of PHCB and PHCK are weak at 20×. Fixed etched rows 7613 and 7692 support 15 of 15 and 8 of 9 samples. PHCK_n1 at (25198,21281) is weak. Its surrounding layout matches the reflected PSXJ site at 0.874, 0.712 and 0.719 versus shifted scores of 0.137, 0.298 and 0.432.

**Provisional PH4N connection.** PHCJ turns north at (25936,20607). Its arm scores 99% and 69% in metal and 89% on etched row 7457. Both metal scans support over 98% of the run up to (25943,18892). PH4_outer approaches from above on the same x coordinate. The interval y 18760–18892 spans the PH4 data elbow. Only 48% and 14% of its registered metal samples pass. Fixed 20× x 9347 drops to 8 of 29 rows in the middle. Etched x 9343 supports the D route at this location. On the original 50× scan the [red and green profiles](evidence/polling-gen-profiles.csv) exceed their flanks on all 97 rows through the middle. The [port table](ports.csv) now joins PHC_result to PH4_outer provisionally. The isolated test keeps this feedback cut.

**Isolated PHC test with PHC_t1, PHC_t2, PHC_c and PHC_gate independent.** The [switch test](tb.sv) checks all 65,536 patterns with the two PH4 buffers independent. It then imposes complementary levels and tries all four q4/q5 pairs for each of 8,192 settings of the other inputs. A separate walk of the 70 transistor connections in these 19 gates found the same counts. For every settled case each gate output connected to exactly one supply rail.

| PHC_result as a function of q4 and q5 | Settings |
| --- | ---: |
| Always low | 6,703 |
| q4 | 585 |
| Always high | 512 |
| q5 | 164 |
| q5 AND NOT q4 | 141 |
| q4 OR q5 | 87 |

For example, set PHC_enable, PHC_c, PHC_d, PST_a and PST_b high. Set PHC_gate and PST_c low. Only q4 low with q5 high produces a high result. These are possible local responses under the proposed wiring. Which settings the chip uses and what consumes the result remain open.

#### Where the PH5 selector inputs come from

Twelve proposed gates near x 25012 between y 21383 and 22777 supply two inputs to PSVA and one to PHCT. Under the same settled-output assumption, the [port assignments](ports.csv) give

```
PHC_t1 = (PHD_east & PSX_c & PSY_c & q4) | (PH4_end & PHC_d & PSV_a & PSX_a)
PHC_t2 = PSY_b
PSV_b  = PSX_a | (PHC_enable & PHC_c)
PSV_d  = ((PHD_a1 | (PH4_end & PHD_a3)) & PSX_c & PHC_gate)
       | ((PHD_o1 | PHD_o2) & PSX_a)
```

When q4 is low, a high PHC_t1 requires both PSV_a and PSX_a. This forces PSV_b and PSV_out high. At that moment PH5 ignores PSV_out because q4 selects the other input. PHCT can still use PHC_t1. This is a constraint on the two paths, independent of the other eastern inputs. The [PYWI route](#three-western-routes-to-the-state-logic) proposes a driver for PHD_a3. The isolated tests below still vary that signal independently.

**Physical evidence.** The eight input stripes in PHDU match the reflected PZ6U at 0.877, 0.823 and 0.679 in native metal, 20× metal and the etched scan. The upright comparison scores 0.281, 0.329 and 0.301. The [audit](src/audit.py) walks both supply networks for all 256 input patterns. The PHDI output arm at (24965,21388) is weak on 20× metal. Its track reaches PHCT at (24964,21311) and stops before the next aligned contact. The other PHCT input joins the western PSY_b track at (24592,21339). The PHDU tap at (24615,21510) reaches the western side of PSY_c. The eleven-pixel offset at the distant PSY_c crossing still matters.

PHDK drives PSVA.in4 from (24941,22328) to (24943,22926). PHDH drives PSVA.in2 from (24966,22772) to (24966,22865). The [route table](evidence/east-routes.csv) records the six local straps and the shared input runs. Four apparent continuations along x 24964–24967 score zero in both metal scans, which separates the short local wires. The [switch tests](tb.sv) cover all 32,768 input patterns of PHD. For each feedback ordering they also connect both outputs to PSVA and PHC_t1 to PHCT during 1,024 reads and 4,096 captures.

**Effect on PHC with PHC_c and PHC_gate still independent.** An independent supply-path walk through the 142 proposed devices of PST, PSX, PH5Y, PHC, PHD and PSV found all six responses above with PHC_t1 driven. With both bits varied for each of 2,097,152 settings of the other 21 inputs, PHC_result was always low in 1,767,776 settings, q4 in 201,888, q5 in 43,136, q5 AND NOT q4 in 38,944, q4 OR q5 in 29,024 and always high in 16,384. Each gate reached exactly one supply in each test. The counts describe the model with those inputs free. They give no estimate of how often the hardware visits those settings.

#### PH3 and the SA3 return

The clock leaves the vertical track at (24571,21904). On the [etched scan](../inputs/scans/nintendo_pif-nus_mcmaster_2013-07-06_etched_04_00_mit20x.jpg) it follows row 7929, steps to 7936 at x 8983 and returns to 7923 at x 9118. This takes it below the PHDB output. At both bends the straight continuation loses contrast. The eastern arm reaches (26168,21898), the independently fitted clock [landmark](evidence/block-sites.csv) of K26027_21152. The clock and data landmark scores are 0.954 and 0.934. The proposed connection to the [northern clock](#pwq-capture-and-shared-clear) depends on the weak PH rail tap.

The proposed data path is a NAND, an inverter and a NOR. PHET and PHEI share the contact at (26176,22129). The inverter drives the middle NOR input via (25983,22074) and (25981,21992). PHEN turns north at (25981,21930), crosses the clock and bends east at (25981,21737) toward the data landmark (26060,21751). The vertical run scores 99% and 100% in the metal scans. Sections immediately above and below it score at most 14%. There is no proposed clock-to-data contact.

```
PHE_select = ~PHE_pre
PHE_d = ~(PHE_a | PHE_c | (PHE_select & PHC_gate & PHC_enable))
```

The two controls appear to pass between PHDJ and PHDN. The gate arm runs from (24802,22174) through (25865,22170). The enable arm runs from (24733,22206) through two short offsets. Etched rows 8024 and 8035 support separate tracks east of the offsets. The bends remain tentative.

The PHE_select turn at (25983,22144) has a weak ring score of 0.761. The track to (25980,22525) scores 99.7% and 97.0% on the metal scans. On raw 20× metal, 116 of 122 rows pass at x 9365 and none at x 9361 or 9369. Below the output only 7 of 89 pass. PHEB matches the W3 inverter at 0.898, 0.811 and 0.856, versus at most 0.288 when reflected. Its input at (26173,22488) appears to come from PHGN in the [selector below](#how-ph4-selects-a-ph3-input).

With both outer NOR inputs low and PHE_pre low, either control going low should raise PHE_d. The switch test exercises all 32 settings with the same controls driving the two PSV paths. A separate walk through the 16 proposed devices finds a high data input in seven cases. Both outer inputs must be low, and just one of the eight remaining settings blocks the high level. PHEN now drives PH3R.d in the model. The first NOR input comes from PHFJ. The [southern return](#southern-return-to-ph3) appears to supply PHE_c. This local test drives PHE_pre and PHE_c separately.

**Control from SA3.** The upright layout at K26027_21152 has two input arms from the proposed SA3G pair at (25479,18273). They turn east at (25469,21249) and (25470,21605). The SA3J pair at (25414,18277) reaches the auxiliary input at (25398,21513). The [channel measurements](evidence/channel-feeds.csv) give a weaker match for G than J, 0.705 versus 0.940. Both vertical paths pass over 98% of samples on each metal scan. Parallel neighbors also score highly. Fixed columns 9179 and 9154 on raw 20× metal support the runs across the seam. Etched rows 7692, 7786 and 7820 support the three arms. The channel contacts remain provisional.

**Two returns.** The [track measurements](evidence/east-routes.csv) and [arms](evidence/block-branches.csv) support these connections.

| Proposed output | Trace in 50× coordinates | Loads |
| --- | --- | --- |
| PH3Y, called q3 | West from (25910,21156), south at x 25290, west to (24823,21215), north via (24828,20300) to (24839,18952) | PHCN and PHDM on PHC_c, plus the SA3_parallel path through SW6 |
| PH3X, provisionally ~q3 | From (25863,21064) north to (25871,19495) and (25874,19067), south to (25865,22170) | PH4E and PH4U on PH4_r, PHET, PHDT and PHCA on PHC_gate |

The PH3Y offset is visible on etched rows 7658 and 7681, with a 19-sample vertical leg at x 9115. Raw metal x 8947 supports 802 of 813 samples toward SW6. The tempting straight continuation north to PH4_m1 breaks at y 20150–20180 in both metal scans. The separate PH3X route passes 386 of 391 samples at raw x 9322 toward PHET.

**Data from the north.** Two OAI21 gates and their inverters share drain contacts at (26179,20446) and (26179,20648). PHFI turns at (25983,20482) and feeds PHFB at (25983,20560). PHFJ reaches PHEN from (25959,20683) to (25958,21960). Each of the three legs passes 98% of both metal samples. The aligned PHF_a and PHF_d contacts at x 25844 have no supported vertical join. PHF_a appears to share the PH2Y wire with PH4_v and PSX_c. PHF_d shares the proposed PSY_d track. [PH1X may drive PSY_d](#ph1-branch-through-psva). PHBI appears to drive PHF_e. PHE_c has a separate route south from (25934,22023) through (25930,23200) to PHHY. The straight approach to PHCJ above it scores only 3.1% and 1.1% in metal.

**PH3 selects between two conditions.** Six [gates](evidence/east-cells.csv) near x 26032 between y 19756 and 20299 appear to drive PHFA.in2 and PHFA.in3. With settled complementary outputs, PH2 can disable both contributions to PHF_first. PHF_e can still bypass that gate.

```
PHF_b     = ~q3 & (q4 | (PH4_b1 & PHK_east))
PHF_c     =  q3 & SW8_in3 & PSY_c & PSV_a
PHF_first =  q2 & (PHF_b | PHF_c)
```

* PHRN taps PH4_b1 at (24926,19767) and PHK_east at (25569,19820). PHRI drives PHRO.in3 from (25986,19874) to (25986,19982). The next span south to y 20281 has zero support in both metal scans. PHRO also takes PH3X and PSTY. PHRJ then drives PHFA.in2 from (25958,20073) to (25960,20358). PHRI_n1 is weak. Its surroundings match PHFI at 0.793, 0.785 and 0.781 across the scans, versus at most 0.572 one device pitch away. PH4_b1 stays independent of SB1 and PSW_b.
* PHRQ appears to take SW8_in3, PSY_c, q3 and PSV_a. The [first two arms](evidence/block-branches.csv) step at x 25326 and 25349. Both etched offsets pass 12/12 samples, but a stain obscures the joins. The proposed PSY_c branch also reaches PH4M.in3 at (25917,19657). Its contact at (25913,20150) and the q3 contact at (25913,20180) are separated by a clear gap. PHRV drives PHFA.in3 from (25982,20281) to (25982,20389).

The isolated supply walk with PHF_e independent covers 1,024 local settings. The [switch bench](pair12_tb.sv) includes the proposed bypass and checks 8,192 combinations through PHE_a. PHF_first is high in 160 cases with q3 low and 32 with q3 high. Reversing the selection changes 304 results. The [connected test](#ph3-feedback-and-the-ph5-input) follows these paths through to the proposed PH3 input.

**The PH3 bypass.** The last PHFB input appears to come from four more [gates](evidence/east-cells.csv) at x 26030–26032, y 20701–21074. With the proposed local connection the bypass works even with q2 low. It requires q4 and PH4_t3 high, plus at least one of the three inputs below. The PHF_d input still gates the result.

```
PHB_any = PH4_s2 | PH4_step | PSV_a
PHF_e   = q4 & PH4_t3 & PHB_any
PHE_a   = PSY_d & (PHF_first | PHF_e)
```

| Input | Turn in the 50× scan | Etched row and passing samples |
| --- | --- | --- |
| PSTY to PHBN | (25885,20788), weak contact | 7525, 48/49 |
| PH4_t3 to PHBN | (25816,20817) | 7536, 73/73 |
| PH4_s2 to PHBZ | (25538,20963) | 7589, 163/163 |
| PH4_step to PHBZ | (25375,20994) | 7600, 221/224 |
| PSV_a to PHBZ | (24895,21001), then down at x 25295 to y 21025 | 7603, 130/130 and 7611, 256/256 |

The [etched arms](evidence/block-branches.csv) all score below 9% three pixels above and below their measured rows. The PSV_a step passes 7/8 samples versus 1/8 and 0/8 nearby. PH4_s2 and PH4_step have weak 20× metal support at 47% and 45%. Against PH4N the central PHBZ NOR3 window scores 0.886, 0.871 and 0.873. The isolated etched match to A2 is only 0.550. PHBN matches the PHET NAND3 center at 0.876, 0.936 and 0.771.

**Main uncertainty.** The short return from PHBJ at (26070,20902) toward PHBN.in3 at (26046,20848) lacks a continuous bright metal line. A dark trace passes 14/16 etched samples at x 9382 and another at x 9388 passes just as many. The local join is provisional. The output inverter PHBI drives (25982,20722) to PHFB.in3 at (25982,20591) with full support in both metal views. PHBI_n1 is weak. Its local window fits PHFI better than either pitch shift, but the raw 20× strip favors reflection.

**A shared input from the SA2 channel.** Starting at the [SA2 pair](evidence/channel-feeds.csv) at (24795,18275), the track continues past (24788,19187) to (24781,19956). From there it appears to run both south to PSTA at (24781,20045) and east to (25847,19959). The east end turns north to PH4V at (25848,19340) and south to PHFA at (25844,20327). The two vertical segments there exceed 98% in each metal view. A gap separates PHFA from PHFB. Raw 20× x 9313 has median brightness 189 above the gap, 103 inside it and 181 below.

The western turn lies on a visible seam. The local 50× ring match is poor. On raw 20× metal the 19 × 19 windows at x 8929, rows 7200 and 7233, match at 0.955. The fixed column passes 276 of 277 samples above the first turn and all 22 between turns. Four sections on etched rows 7221–7223 support 352 of 375 samples going east and zero of 34 going west. The ledger provisionally groups eight inputs under SA2_parallel, including SA2V and SA2H, PSTA, PSXA, PHDU, PHDT, PH4V and PHFA. The distant gap toward WM2 remains open.

**Isolated PH4 with SX2_in1 and PH4_x independent.** This test cuts the proposed q4 feedback at PH4_x. The [connected result](#how-ph4-selects-a-ph3-input) changes the transfer prediction. For each of 65,536 settings of the other PH4 inputs, the [audit](src/audit.py) varies both q3 and the old q4. In 1,050 settings q4 takes the previous q3 regardless of the old q4. In 410 it takes its inverse. Both require SA2_parallel high because the only two paths from PH3X through PH4U and PH4E meet at PH4V. With SA2_parallel low, changes on PH3X alone cannot change PH4 D. This makes the SA2 wire a candidate enable for this transfer, consistent with the proposed PH2 wiring below.

```
PHF_a     = PH4_v = PSX_c = SA2_parallel
PHF_first = PHF_a & (PHF_b | PHF_c)
PHE_a     = PHF_d & (PHF_first | PHF_e)
q3_next   = PHE_a | PHE_c | (~PHE_pre & ~q3 & PHC_enable)
```

This assumes a settled normal capture with q3_next equal to the inverse of PHE_d. With PHF_b, PHF_c, PHF_d, PHF_e, PHE_c and PHE_pre treated as independent inputs, the [independent transistor walk](src/audit.py) finds 172 settings that force q3 high, 63 that force it low and 21 that toggle it, across the 256 settings of the eight external inputs. Nine of the toggle settings have SA2_parallel high and twelve have it low. None retain both starting values on capture. This says nothing about holding the clock fixed.

**PH3 selects the PHC path.** With complementary outputs the two PHC branches cannot both be active. A low q3 selects the bypass. A high q3 selects the product. PHC_enable still gates both. Repeating the supply walk with the two PH3 inverters included covers 146 sites, 524,288 external settings and eight register states per setting. Every tested gate reaches exactly one supply. The table counts external settings for each response as q4 and q5 vary.

| q3 | Always low | q4 | Always high | q5 | q5 AND NOT q4 | q4 OR q5 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 400,640 | 115,456 | 8,192 | 0 | 0 | 0 |
| 1 | 466,944 | 0 | 0 | 32,768 | 24,576 | 0 |

**Isolated transfer test.** This experiment disconnects PH4_x from PSTY. Both feedback orderings pass 2,048 reads and captures with the SA3 return connected. A directed [switch test](tb.sv) drives PHC_enable, PH4_en, PH4_x, PH4_b1, SA2_parallel (PH4_v, PHF_a and PSX_c), PH4_m3, PH5_a and PH5_b high. The other independent data controls in this local test are low. With read released, q3 toggles, q4 takes the previous q3 and q5 takes the previous q4 for 16 clocks from each of eight seeds. With PH2 disconnected and only SA2_parallel changed to low at all eight taps, q3 continues toggling while q4 captures a one and q5 still takes the previous q4. Both feedback orderings pass another 128 captures in this configuration. This test isolates the PH3–PH5 subcircuit. The proposed PH1 outputs below rule out driving both enables high together during normal settled operation.

**What could change this result.** The [individual W1 inverters](evidence/east-cells.csv) match at 0.700 or better in all three images, with reversed scores below 0.437. The full [output banks](evidence/block-banks.csv) slightly favor the opposite orientation in native metal, 0.860 versus 0.832 and 0.868 versus 0.828. The etched P control window also favors the rival while both intact metal views favor the model. The master contact at (26183,21791) has a clear path to (26181,21722). Beyond it toward y 21642 the center falls to 60% at 20×, while a parallel track 17 pixels east passes 100%. The [transfer landmarks](evidence/block-sites.csv) 19–21 refit above 0.90 but site 18 scores only 0.112. The feedback order, output phase and three internal connections remain unresolved. The 30 PH3R sites are a partial model. Other physical targets include the contact at (25870,19921) on PH3X and the local joins in the proposed PHHY return.

#### PH2 and the SA2 return

The candidate register at (23272,18420) has two buffered outputs. The proposed wiring makes PH2 a selector for both the PSX detector and the next state of PH4. The labels here describe local behavior. No particular bus transaction or PIF command has been assigned.

| Buffer | Route in the [50× photograph](../inputs/scans/nintendo_pif-nus_mcmaster_mz_ns50xu_2.jpg) | Proposed loads |
| --- | --- | --- |
| PH2Y, called q2 | From (23544,18433) east to (24010,18433), south to (24007,19187), east to the SA2 branch at (24788,19187) | SA2H, SA2V, PHFA, PH4V, PSTA, PSXA, PHDU, PHDT, PHZM, PHZN, PHZF, PHJA, PHLA and PH5T |
| PH2X, provisionally ~q2 | From (23544,18339) east to (24772,18343), south to SX2 at (24769,18372), then across the seam to PSXA at (24758,20632) and down to PSWN at (24762,24233) | SX2, PH1Q, PSXA, PHDU, PHDO, PHDM, PSWN and tentatively PH4T, PSTN, PHBN, PHGN and PHHA |

**Separating the two tracks.** The [PH2Y vertical run](evidence/east-routes.csv) scores 99.9% and 98.6% in the two metal views. Raw 20× x 8648 passes 257 of 263 samples. The [east arm](evidence/block-branches.csv) passes 270 of 272 samples on etched row 6944. The seam at (24781,19956) on the shared branch remains a weak point.

The two turns at the top of PH2X are only 29 pixels apart. The intervening stripe passes in both metal views. The adjacent input gap at (23226,19663) to (23226,19694) passes in neither. Across the long run the [audit](src/audit.py) checks five fixed windows in the original 20× metal scan, from x 8921 near SX2 to x 8924 near PSWN. Each passes over 98% of samples. Moving three pixels to either side gives under 2%. On the etched scan the arms face east on rows 7468, 7853, 8161 and 8187, then west on row 8769. The neighboring track can also look continuous. The turns and their directions distinguish them.

**SA2 controls and clock.** The [western contact pairs](evidence/channel-feeds.csv) at (23778,18271) and (23732,18271) match at 0.927 and 0.910. The first descends to two PH2 control inputs at (23777,18524) and (23778,18871). The second reaches the auxiliary input at (23731,18787). The exposed channel legs pass only 66% and 46% respectively. The SA2G source turn at (26858,17873) is also weak. The [clock landmark](evidence/block-sites.csv) at (23411,19162) matches at 0.932. Its arm reaches the proposed PH3–PH5 clock track at (24580,19163). Etched row 6936 supports 336 of 390 samples.

**Data path.** PH2I drives the candidate D input at (23305,19021) through an offset near x 23963 and a vertical leg from (24053,19581) to (24057,19013). The offset is visible on etched rows 7086 and 7094 with a short step at x 8634. The final horizontal arm passes only 49% in registered 20× metal but 194 of 200 samples on etched row 6880. The gap north to SW5 is blank in both metal views. The input of PH2T at (24007,19496) lines up with PH2Y, but the interval y 19358–19411 scores 25% and 0%, with strong runs on either side. The two signals remain separate.

PH2N is a proposed NOR3 feeding PH2I. PH2T and PH2B supply a two-input product. PH2Q and PH2J supply a four-input product through the contact at (23406,20183). The [cell fits](evidence/east-cells.csv) match the vertically reflected 02G14 and 02G15 pair. Comparing the central contact to the corresponding 02G14/15 window gives 0.919, 0.603 and 0.797 across the three scans. Shifting by one pitch scores at most 0.282. The PH2N/I contact at (23418,19639) matches the reflected PH5N/I window at 0.950, 0.785 and 0.695, with every pitch rival below 0.300.

The return from (23220,20128) to (23226,19694) passes every sampled row in both metal views and all 153 at raw x 8366. The track ends below PH2J. Three PH2Q inputs turn at (23976,20199), (24046,20230) and (23930,20261). Etched rows 7312, 7323 and 7334 support 164/166, 188/190 and 143/148 samples. Only one of 40 passes on row 7346 beyond the fourth stripe. Its contact stays open, as do the first PH2T and third PH2N input locations.

**A possible fourth input.** Two contacts at (23306,20331) and (23484,20331) resemble the output pair of 02G13 beside 02G14. Both match above 0.90 in native metal and above 0.63 in each lower magnification scan. Straight runs north to y 20307 on the west and y 20291 on the east give zero strong interior samples in native metal. The corresponding 02G13 connection is itself a proxy. The layout suggests checking for a buried connection here, but the model keeps PH2_q4 independent.

```
PH2_q1    = ~q1    (tentative in the joined model)
PH2_other = PH2_q1 & PH2_q2 & PH2_q3 & PH2_q4
PH2R_d    = (PH2_a & PH2_b) | PH2_other | PH2_third
q2_next   = ~PH2R_d
PSX_out   = q2 ? PSQ_second : PSX_b
PSW_out   = ~q2 & PSQ_first & q5 & ~q4
```

**What the tests establish.** Walking the proposed transistors from each supply gives q2_next high for 45 of 128 independent input words, for either prior q2. A separate walk of both buffers and the PSX and PSW gate pairs checks all 64 settings with the detector inputs, PSX_b, PSW_b and PSW_c free. The equations above substitute the proposed q5 and ~q4 sources for PSW_b and PSW_c.

With PH4_x still independent, PH4_v tied to q2 and SX2_in1 to ~q2, 14 other PH4 inputs remain after setting q3 and the old q4. Of their 16,384 settings, 840 copy q3 and 328 invert it when q2 is high. Of those, 630 and 246 respectively toggle the old q4 when q2 goes low, regardless of q3. These counts describe the local model. They do not predict how often a mode occurs in hardware.

The [four-register switch test](tb.sv) drives PH4_en, s3, x, b1 and m3 high along with PHF_b, PHF_d, PHE_pre, PHC_enable and both PH5 product inputs. It checks a mode in which q3 takes q2, q4 takes q3 if q2 is high and toggles otherwise, and q5 takes the previous q4. Each feedback ordering exercises all 16 starting states and 128 PH2 input words, with four captures per read and input changes while the clock is high. The test also observes PSX, PSW and the shared PHC branch. It disconnects PH1 to drive the two enables high together and cuts the PH4_x feedback. The direct copy disappears when PH4_x follows PSTY. The five-register test below uses the proposed complementary enables.

**Remaining uncertainty.** The individual output inverters favor the selected orientation in all three views, but the [larger output banks](evidence/block-banks.csv) slightly favor the opposite orientation in native metal. The master contact at (23429,19060) tracks well to y 18991. Farther north the center passes only 53% at 20× while the lane 17 pixels east passes 92%. Transfer landmarks 19–21 refit above 0.90 and site 18 scores 0.134. PH2R has 30 proposed sites. Three internal nodes, the feedback ordering, the output phases and six data sources remain unresolved. The first input of PH2Q appears to receive ~q1 through PH1U. The four-register test cuts this link. The five-register test includes it.

#### PH1 branch through PSVA

PH1X may select between two inputs to PH3. In the proposed readout PH1X is the inverse of q1. Its wire runs from (24719,19813) past PH1U.in3 at (24708,20783) and (24712,22600) to a turn at (24712,22893). The other end of the proposed crossing is the PSVA.in3 contact at (25841,22897). The two ring matches score 0.952 and 0.947. The [route measurements](evidence/east-routes.csv) show no support in either metal view for extending the eastern track from PHJO at (25848,24833) to (25848,25135).

**Why the crossing is tentative.** The [PHBX and PSVA measurements](evidence/block-branches.csv) show strong arms on both sides. Under PSVA, only 18% of the raw 20× metal samples pass. The etched scan supports the crossing, but it cannot prove electrical continuity. The two control windows beyond the turns pass 0/25 and 0/28 etched samples. For the eastern arm, sample x 9093–9301 inclusive on row 8287 with the same contrast threshold as the PHBX checks.

| 50× x interval | 50× metal | 20× metal | Etched row | Etched samples |
| --- | ---: | ---: | ---: | ---: |
| 24712–25069 | 99% | 55% | 8287 | 108/112 |
| 25069–25226 | 92% | 18% | 8286 | 57/67 |
| 25226–25841 | 97% | 73% | 8287 | 207/209 |

The [ledger](ports.csv) groups PHF_d and PSY_d under east/PH4_en. This adds six candidate loads to PH1X for twelve total. To test the alternative, disconnect the crossing and drive PSVA.in3, PHFB.in1, PSYB.in1, PHHN.in3, PHJA.in1 and PHJO.in1 together independently of PH1X. The earlier PH3 and PH5 sweeps that vary PSY_d use this alternative.

```
PHE_a       = ~q1 & (PHF_first | PHF_e)
PHE_product =  q1 & ~q3 & ~PHE_pre
q3_next     = PHE_a | PHE_product | PHE_c
PSV_out     = (PSV_a & PSV_b) | (~q1 & PSV_d)
```

With q1 low, PHH_sum and PSY_g must both be high. With q1 high, PHJ_pair and PHE_a must both be low. The southern PHE_c path can still set PH3 in either case. The [switch test](pair12_tb.sv) compares all six receiving gates against their equations across 32,768 words.

The [transistor audit](src/audit.py) pairs both starting q3 values with the PHBJ return joined and PSY_d equal to PH1X, leaving PH4_t3 independent. This leaves 2,097,152 settings per C1 value. Every retention case from the joined PHBJ test survives this restriction.

| C1 | Force low | Force high | Toggle | Retain |
| --- | ---: | ---: | ---: | ---: |
| Low | 351,232 | 857,088 | 855,040 | 33,792 |
| High | 868,352 | 278,528 | 901,120 | 49,152 |

For PH5, reconnecting the PH1X transistor pair gives the same totals as restricting the independent PSY_d sweep. Of 3,145,728 paired settings after excluding the impossible PSQ combination, 888,832 clear PH5, 1,634,304 set it, 73,728 toggle it and 548,864 retain it. These tests check the circuit interpretation. They cannot resolve the weak metal crossing.

#### PWS control paths from columns 01, 03 and 04

**Six gates appear to control the four PWQ tracks and one additional input below the bond wire.** The proposed connections give the first modeled loads for the paired outputs of 01W7 and 01W8. Let P be the 01W7 output. The 01D3, 01F5, 01I3 and 01W7/8 model predicts

```
P = ((c1_lo & u1147) | (c1_hi & u1172)) & ~(u985 | u1077 | u1126)
01W8 = ~P
```

| Track | Proposed driver | Condition | Effect when asserted alone |
| --- | --- | --- | --- |
| PWQ_s0 | PWSN → PWSI | I & H | Load three inputs and a one into Q0 |
| PWQ_s1 | PWSB | P & ~H | Shift toward Q0 |
| PWQ_s2 | PWSA | ~P & ~I | Hold all five bits if A shares I |
| PWQ_s3 | PWSC | P & ~T | Shift toward Q3 and insert zero |
| PWS_y | PWSD | ~T & ~Z | Enable one term of PWQ4M below the wire |

The first four controls can produce seven words when P, I, H and T vary independently. In s3 through s0 order, they are `0000`, `0001`, `0010`, `0100`, `1000`, `1001` and `1010`. Hold cannot overlap another control. With P high and T low, s3 can overlap load or the opposite shift. The candidate gates OR the selected terms. The available scans do not establish which of these combinations occur in use. The drivers of I, H and T remain open. Z may come from [PWL4](#pr3-through-pr6-returns-to-pwq).

**Crossings.** The [route table](evidence/east-routes.csv) and [branch table](evidence/block-branches.csv) use the PWS prefix. Both long rows from 01 pass over 95% of samples on each metal scan. The weaker vertical runs and the two small steps near the stitch keep these connections provisional.

| Signal | Proposed route in native metal pixels | Checks |
| --- | --- | --- |
| 01W7 | (25337,16183) via (25343,17340) and (21532,17338) to (21527,20608) | Etched x 9127 passes 263/328 before the turn and 0/55 past it. At x 7749 only 174/326 pass. The raw 20× center passes 189/326 versus at most 2 on either side. |
| 01W8 | (25360,16261) via (25367,17364) and (21090,17361) to (21086,20724) | Etched x 9135 passes 300/337 and x 7590 passes 303/317. The two short gate arms at the tap share an inferred step. |
| I | 04G02.in1 through both 03 taps to (22729,17034), west to (21485,17035), then (21480,20561) | Etched legs pass 191/216 and 286/437. An additional elbow at x 20984 toward PWSN passes 11/11 etched rows but under 5% on the smaller metal scan. |
| H | Existing PD_d row at (21507,17290) down to (21504,20492) and (21504,20655) | Only 154/342 etched samples pass on the descent. Raw 20× x 7741 gives 210/344 versus at most 2 on either side. |
| T | PWCA.in1 at (21065,19150) down to (21056,20807) | Two short arms bracket the contact. The 20× scan shows no continuity to the PWSD output at (21056,20855). |

**Lower limit.** The s3 output contact at (21079,20769) is clipped by a stitch and scores 0.629. Its run south to (21080,21914) passes over 99% on both scans. Farther down, a bond obscures parts of five proposed continuations into PWQ4M. Pin 2 may receive PWS_y, pins 3, 5 and 7 may receive s1, s2 and s3, and pin 8 may receive the complement of Q3. The s0 track breaks before (21151,24217). The proposed fifth register uses a separate input at that contact. PWSD's other input Z reaches (21428,20877) from the north. Near x 21437 the metal darkens across y 18307–18318. The [western selector measurements](#pr3-through-pr6-returns-to-pwq) support a tentative connection at the rail.

**Tests.** The [audit](src/audit.py) walks the joins and checks the transistor model against the equations for 2,048 input words. It separately tests 1,024 lower selector words. Reversing each proposed bond input in pin order changes 350, 350, 356, 343 and 126 outputs respectively. The [connected bench](pair12_tb.sv) drives the column 01 gates, captures PWQ and checks both PWC outputs over 4,096 cycles. These checks show the consequences of the proposed wiring. They cannot resolve hidden contacts.

#### Fifth PWQ bit under the bond wire

**PWQ4R may exchange inverted data with PWQ3R in both directions.** This is a weaker assignment than the four above. The proposed low output returns north to the previously unexplained input of PWQ3M. The high output may loop back to PWQ4M. [PWTJ and PWTB](#pwq-capture-and-shared-clear) are candidates for the clock and clear drivers.

| Proposed connection | Native metal contacts | Supported samples at 50× / 20× |
| --- | --- | --- |
| PWQ4I → PWQ4R data | (20716,24833) → (20716,24635) | 99% / 100% |
| PWQ4R low → PWQ3M input 4 | (21244,24124) → (21239,23951) | 100% / 99% |
| PWQ4R high → PWQ4M input 6 | (21151,24217) → (21150,25080) | 77% / 88%, obscured |
| PWQ3R clock → PWQ4R clock | (21193,23719) → (21198,24790) | 89% / 94%, obscured |
| PWQ3R control → upper control | (21216,23502) → (21220,24255) | 100% / 99% |
| Upper → lower control | (21220,24255) → (21221,24575) | 63% / 79%, obscured |

**Physical checks.** The targeted [register match](evidence/registers.csv) at (20759,24107) scores 0.596 and 0.367 on metal, below the blind survey threshold at 20×. The etched match scores 0.743. All six etched sections match PWQ3R better than reflected or displaced alternatives. The [horizontal arms](evidence/block-branches.csv) pass 288 of 290 etched samples in total. The vertical runs across the bond remain tentative. Only 26 of 34 native landmarks exceed 0.65. Three projected switches are weak. The second local [feedback span](evidence/dual-loops.csv) has a 49-pixel gap at 50× and a weak endpoint. The etched center at x 7459 passes 35 of 41 samples, against 0 of 21 above and 2 of 21 below. This supports a local span but leaves its far contact unresolved.

**Behavior to test.** Taking Q4 as the high terminal, the selector predicts

```
D4 = (PWS_y & A) | (s1 & B) | (s2 & Q4) | (s3 & ~Q3)
```

The two [proposed input routes](#pwq-inputs-from-i-and-the-sb2-branch) reach A at (21476,24926) and B at (21453,25019). With s1 active, the Q3 selector receives ~Q4. In a [switch network check](src/audit.py) over 2,048 combinations of state and inputs, removing the inversion into Q3 changes 384 outcomes and removing the inversion into Q4 changes 288. With A independent of I, Q4 rises during hold in 32 combinations. This is a comparison case for testing the shared-I hypothesis below. The [clocked test](pair12_tb.sv) drives all 32 starting states through the physical selectors, checks 32,768 next-state cases and captures 1,024 results. These tests check the model internally. They cannot establish polarity on the die.

#### Three four-bit banks feeding PWQ

**All twelve data inputs of the four PWL selectors now have proposed drivers.** The eight new upright cells sit in two columns flanking a pair of clock tracks. The same four PD outputs appear to feed each bank. A rising phase output writes one word in the model. A separate set of three wires chooses which word reaches PWQ. The phase and selector names describe internal nodes only.

| Proposed bank | Write phase | Read enable | Shared clock contacts for bits 3 and 5, then 4 and 6 | Destination |
| --- | --- | --- | --- | --- |
| PWR3B–PWR6B | PR9 Q | PWL_a | (21162,11606), (21157,14538) | PWL4M through PWL1M input 2 |
| PWR3D–PWR6D | PR8 Q | PWL_c | (21184,12255), (21182,15196) | PWL4M through PWL1M input 4 |
| PR3–PR6 | PR7 Q | PWL_e | Horizontal row at y 8502 | PWL4M through PWL1M input 6 |

**Physical evidence.** Each [248 × 632 window](evidence/east-cells.csv) matches a transposed PR3 on both metal scans and the etched image. Correlations exceed 0.86, 0.84 and 0.73 respectively, with reversed controls below 0.09. All 48 [section fits](evidence/block-banks.csv) beat the reflected and pitch-shifted rivals on native metal. The etched input section of PWR6D is weaker at 0.486. The [clock arms](evidence/block-branches.csv) exceed 93% etched support. The PWR6D data arm has only 62%, and two output arms have 67%. These weaker arms are dashed on the map.

Each [data track](evidence/east-routes.csv) starts at its PD inverter output and visits B then D. Three D outputs are close to their own data tracks. Both metal scans show 25 blank samples immediately after each of those data contacts. The fourth output, PWR5D, is on a different track. The audit checks both ends of all sixteen proposed local feedback straps and the eight connections to selector inputs. Complementary outputs are unlocated. The upstream PR8 step at x 25000 remains tentative because the metal scans show a gap. Exchanging the phase assignments would change which word gets written.

**Electrical tests.** The [column 04 test](tb.sv) drives the three phase registers through the proposed rotation logic. All 576 writes and 576 repeated high phases matched the predicted selection and retention. In the [readout test](pair12_tb.sv), the column 03 decoder and the unrotated column 04 outputs load all 4,096 possible triples of words. Each of four forced R2:R1 codes then loads PWQ and shifts four times. In all 16,384 cases Q0 presents a leading one and the selected bits in order 6, 5, 4, 3. This test supplies the write and read timing and includes the normally unused code 11.

#### PWQ capture and shared clear

**The proposed clock paths put a write and a read half a cycle apart.** PQI inverts the northern clock for PR7–PR9. When a phase rises on a falling clock edge, its bank takes the PD word. Two inverters on the PWQ branch preserve the clock polarity. In parallel load mode with the same bank selected throughout, the next rising edge transfers that word to PWQ. A phase that stays high causes no new write.

| Proposed branch | 50× tap near y 18174 | Evidence across the rail on the etched image | Destination |
| --- | --- | --- | --- |
| PWQ | (21205,18170) | 28/28 rows at x 7632 | PWTI → PWTJ → PWQ0R–4R |
| PK | (22881,18168) | 21/28 at x 8239 | PWTK → PWTL → four PK registers |
| PH | (24588,18174) | 18/28 at x 8853 | PH4 clock spine, weakest tap |
| Column 01 | (25019,18175) | 471/621 at x 9009 and 0/27 past the turn | 01C3 clock via (25011,16423) |

The [channel arms](evidence/block-branches.csv) continue east to the EM4 turn at (28838,18173). The segment between PH and column 01 has 88% strong samples on 50× metal and 95% at 20×. The PH contact is one pixel off the projected spine. The [vertical measurements](evidence/east-routes.csv) include tests past the proposed turns. The PWQ input at (21205,19242) and output at (21204,19304) have a 45-sample break in both metal views. The local bridge is at (20910,19265). The mirrored PK pair has its bridge at (22673,22295) and output at (22442,22257). The [WZ drivers](#clock-drivers-above-the-sm5-rom) may supply this clock. Their relationship to the clock advancing the column 03 pointer is unresolved.

**A second route could reset the read and write positions together with the shift register.** PWTN takes u1126 at (25224,13806) and u1172 at (25270,13760). Its NAND output passes through PWTA and PWTB. The proposed clear becomes active when both inputs are high. Their drivers remain unknown. From (25410,13921) the route turns west at (25413,16990), branches at (22798,16988) toward 03R1–2 and 04R2–3, and turns south at (21229,16989) to PWQ. The three buried sections give 184/191, 174/194 and 410/453 strong etched samples respectively. The model leaves the twelve stored data bits outside this clear group.

**Tests.** The [layout audit](src/audit.py) checks seven cell orientations, the turns, the breaks and the etched tracks against neighboring offsets. The [switch bench](pair12_tb.sv) drives a common clock through the proposed buffers and tests all 256 old/new word pairs in each of three banks. In the 720 cases where the words differ, PWQ retains the old word while its input changes, then captures the new word on the next rise. A separate stimulus puts each of the nine clear destinations high before asserting clear at both clock levels. In two temporary comparison runs, inverting the PWQ clock failed the first changed-word recapture and blocking the 03/04 clear after initialization failed the first clear check. These are settled digital predictions. The physical joins, propagation delays and behavior during a pointer change remain open.

#### Column 03 selects the word for PWQ

**The proposed read index comes from two state bits in column 03.** Their decoder outputs X, Y and Z appear to split at column 04. One path goes directly to the four PWL selectors. The other passes through the column 04 rotation logic before controlling writes. That would let the chip write a different four-bit word from the one visible at the selector outputs.

| R2:R1 | Active read signal | Word at PWL | Write bank for F2:F3 = 00 or 01 | 10 | 11 |
| --- | --- | --- | --- | --- | --- |
| 00 | X → PWL_a | B | B | D | PR |
| 01 | Y → PWL_c | D | D | PR | B |
| 10 | Z → PWL_e | PR | PR | B | D |

Here B, D and PR denote the four-bit banks clocked by PR9, PR8 and PR7 respectively. The write columns assume E high, complementary P and Q, and a rising transition on the sampled phase. A phase that stays high leaves its bank unchanged. With a common edge and the proposed polarities, R2:R1 holds when J is high and advances 00 → 01 → 10 → 00 when J is low. Forcing 11 activates Y and Z together and gives the bitwise OR of D and PR.

**Evidence.** The [column 03 runs](evidence/neighbor-runs.csv) pass through 04M3–04M5. Follow PWSelX, PWSelY and PWSelZ in the [vertical measurements](evidence/east-routes.csv) and [channel spans](evidence/block-branches.csv). Coordinates are in the native 50× photograph. The fractions are contrast measurements.

| Driver | Last tap on 04M5 | Channel from west to east | Strong samples on 50× / 20× metal | West / east etched leg |
| --- | --- | --- | --- | --- |
| 03G03, X | (22841,15999) | (21206,17010) → (22820,17011) | 95.8% / 94.3% | 167/180 and 173/191 |
| 03G01, Y | (22861,16026) | (21260,17126) → (22843,17128) | 97.8% / 96.0% | 235/247 and 178/233 |
| 03G05, Z | (22884,16113) | (21283,17149) → (22860,17151) | 97.1% / 97.3% | 205/254 and 210/242 |

**Uncertain offsets.** The X route steps west near (21236,16941). The displaced etched stripe passes 19/22 samples against 0/22 straight ahead. At the other end, the apparent extension from the 03G17 clock input to (22815,16414) contains a 22-pixel gap on native metal and a 21-pixel gap on the registered 20× view. The three 23-pixel offsets at the eastern rail rely on track order. The Y and Z depths are inferred. Continuing Z straight instead gives only 2/105 strong etched samples. Z also overlaps the proposed PWQ4 input 4 elbow in projection. The model keeps them separate because the Z stripe crosses the entire interval without visible contacts at either end of that elbow. The buried elbow remains uncertain.

**Independent checks.** The [switch audit](src/audit.py) recomputes the outputs from the two transistor networks for all 32,768 combinations of R1, R2, T and the twelve stored bits. Swapping the outer selects changes the result in 20,960 cases. This demonstrates sensitivity to the assignment. It cannot resolve the buried contacts. The [sequential tests](tb.sv) cover all nine read/write bank combinations for both clock hypotheses over 8,192 samples each. Same-bank writes changed the visible value 1,195 and 1,342 times respectively. The [common clock hypothesis](#pwq-capture-and-shared-clear) predicts which word is captured when the pointer stays fixed.

#### PR3 through PR6 returns to PWQ

**The proposed circuit can shift out a leading one and four stored bits.** Each PWL selector combines three pairs of signals. Three shared wires enable the pairs. If only PWL_e is high, PWL1 through PWL4 pass PR6 through PR3, respectively. Multiple enabled products combine by OR in this model. The proposed [column 03 controls](#column-03-selects-the-word-for-pwq) leave the capture timing open.

With I and H high and P and T low, the proposed five stages capture the following values. Q4 uses the NOR at PWSD, which makes the last bit different.

| Stage | Q0 | Q1 | Q2 | Q3 | Q4 |
| --- | --- | --- | --- | --- | --- |
| After capture | 1 | PR6 | PR5 | PR4 | ~PR3 |
| After one shift toward Q0 | PR6 | PR5 | PR4 | PR3 | East input |

The proposed Q4-to-Q3 path inverts the stored complement. The predicted sequence at Q0 is therefore **1, PR6, PR5, PR4, PR3**. This prediction concerns an internal node. It does not establish a protocol, a package pin or the operating sequence of the chip.

**Eastern pair.** The first two proposed paths reach PWQ1M and PWQ2M.

| Proposed path | Selector and first inverter output | Channel crossing east to west | Inferred step at supply | PWQ input 2 |
| --- | --- | --- | --- | --- |
| PR6 → PWL1 → Q1 | (21695,15836) and (22014,16097) | (22016,17103) → (21400,17105) | (21399,18146) → (21367,18146) | (21360,21759) |
| PR5 → PWL2 → Q2 | (21692,12888) and (22078,13150) | (22086,17081) → (21423,17082) | (21422,18169) → (21390,18169) | (21377,22819) |

**Where PR5 ends.** Its last turn at (22032,13042) coincides with PWL2M input 6. The next 43 tested rows on that line have zero support in either metal scan. PR6 reaches (22055,13102), steps west to the line below the gap and continues to (22038,15989). The [route table](evidence/east-routes.csv) retains the gap as a negative check. The three shared tracks pass 99% of sampled rows between the selectors on both metal scans.

**Gate assignment.** Each mirrored 04M5 match has three following inverters. All eight [layout matches](evidence/east-cells.csv) beat vertical reversal by over 0.20 on each scan. All twelve [input arms](evidence/block-branches.csv) exceed 93% etched support. PWL1M input 4 clips a stitch at (21989,15942). Its contact match is only 0.523 at 50× but 0.782 on the etch. The outer control pairing follows the proposed p-side order. Four data paths meet PWR6B, PWR6D, PWR5B and PWR5D at (22010,15046), (21987,15703), (21990,12110) and (21623,12757), respectively. Two further inversions give a second copy of each result with unknown destination.

**Uncertain joins.** The horizontal channel spans exceed 96% support on both metal scans. Below the channel, the etched tracks pass 259/363 and 296/379 samples. Across the two short steps the displaced tracks pass 30/35 and 26/27 samples against 0/35 and 1/27 straight ahead. Crossing lines hide the turns themselves. The [full-die map](../views/PIF-coverage.png) marks the uncertain portions with dashes.

**Western pair.** PWL3 and PWL4 appear to share all three controls with the eastern pair. The middle arm touches the same contact on each side at (21255,15910) and (21253,12965). Both outer arms use separate turns on continuous tracks. See the [contact coordinates](ports.csv), [channel runs](evidence/east-routes.csv) and [input arms](evidence/block-branches.csv).

| Candidate source | Gate origin | First inverter output | Channel and rail turns | Proposed destination |
| --- | --- | --- | --- | --- |
| PR4 → PWL3 | (20752,15834) | (21069,16095) | (21090,17335) → (21328,17336), then (21326,18284) → (21414,18284) | PWQ3M input 2 at (21403,23890) |
| PR3 → PWL4 | (20751,12890) | (21114,13151) | (21111,18302) → (21437,18302) | PWSD input Z at (21428,20877) |

**Where PR3 and PR4 end.** PR3 arrives at (21114,13043). The apparent continuation to the first inverter output has 68% and 0% support, so the two contacts remain separate. PR4 appears to step from x 21065 to x 21042 at y 14615. The horizontal step has one strong sample on each scan. The legs before and after the step exceed 97% support in both. The earlier underpass of PR4 remains weak. The four additional inputs trace to (21065,15042), (21136,15699), (21045,12108) and (21090,12756). These are the proposed outputs of PWR4B, PWR4D, PWR3B and PWR3D, respectively.

**Registration correction.** Both gates match 04M2, which is already reflected relative to the device walk. The earlier short registration window misplaced the etched reference by about one track pitch. Registering the 420-pixel stack including the three following inverters gives scores of 0.904/0.876/0.737 for PWL3M and 0.975/0.946/0.711 for PWL4M. The etched fit also wins if the position is taken from the adjacent inverter. The outer control assignment follows the n-side order and remains provisional.

**Channel uncertainty.** The first outputs descend between two copies. The copies turn west at (21049,16988) and (21096,17009). The measured sections to x 20709 and 20710 have 100% support on both metal scans. Their eventual loads are open. The inner two lines appear to change spacing near y 17035. Their order there is inferred. The proposed PWL3 turn lies between two unrelated controls. The 50×/20× photos show gaps of 6/8 pixels toward N and 9/9 pixels toward H. The following drops pass 252/329 and 355/434 fixed etched samples for PWL3 and PWL4. The two short horizontal exits at etched y 6617 and 6623 pass 25/29 and 114/114. In the native image the x 21414 stripe darkens before x 21437. The later dark band near y 18314 also crosses the neighboring two load tracks. The evidence supports different turns but leaves the buried connections uncertain.

**Tests.** The [transistor audit](src/audit.py) checks all 65,536 combinations of the three shared controls, twelve data signals and T. Swapping the outer controls, adjacent PR feeds or neighboring output paths changes each selector result in 12,288, 9,216 or 23,296 cases. Interchanging the western outputs changes PWSD in 11,648 cases. The [clocked tests](pair12_tb.sv) exercise the four selector outputs, their copies, PWSD and the five-stage bank. The [three-bank experiment](#three-four-bit-banks-feeding-pwq) also changes the PD inputs during hold and checks each serialized word. It supplies the clock order and assumes the proposed polarities. These tests check consequences of the routes and cannot prove the hidden turns.

#### PWQ inputs from I and the SB2 branch

**The proposed fifth bit holds with the other four.** The trace to PWQ4M input 1 suggests A is the same I line that inhibits hold. This removes the apparent exception in the independent-input model. Input 4 may receive the output of EW1Y, which also feeds SB2. The two joins have different levels of support.

* **A, shared I.** From (21480,20561) at PWSA, the track continues to (21476,24926). Both metal views support over 99% of each segment before the last one. On the final approach across the bond shadow, support falls to 90% and 94%. The second scan gives 444/445 samples at x 7735 and 700/700 farther south at x 7736. The driver of I remains unknown.
* **B, possible EW1Y input.** From (21453,25019), the adjacent track runs north to (21459,18272). The last segment at the bond has 92% and 95% support. Above the rail it appears to reach (21461,17243), then turns east to (22288,17245). Both metal views support over 97% of the horizontal run. The gap to the facing PK5 contact at (22359,17245) has median contrasts of only 9.4 and 4.7. The etched scan has 0/160 positive samples toward PJ4.
* **Uncertain bend.** The proposed route climbs to y 17152, runs east under a crossing and descends at x 22405 to the [SB2 west arm](evidence/channel-feeds.csv) at (22404,18005). On the 20× metal scan the two vertical legs pass 19/20 and 260/296 samples with zero on either flank. Etched evidence for the long leg is weaker at 121/296. Both legs stop above the proposed bend. The dark etched row continues beyond both ends, so the horizontal connection is inferred. A 55-sample gap below the SB2 contact separates it from the neighboring PHV line on the native photograph.

The [route measurements](evidence/east-routes.csv) and [arms](evidence/block-branches.csv) use PWI. Intermediate points on long vertical lines compensate for image stitches. PWQ1M, PWQ2M and PWQ3M input 2 also trace north to (21367,18262), (21390,18263) and (21414,18263), respectively. [All three proposed sources](#pr3-through-pr6-returns-to-pwq) rely on uncertain turns at the rail.

**Prediction.** The proposed load term is now `I & ~T & ~Z`. The hold signal requires `~I`, excluding a simultaneous load. The [transistor audit](src/audit.py) checks 1,024 combinations including 256 holds. Cutting either new term changes 88 results and inverting EW1Y changes 176. The [connected test](pair12-results.txt) runs the column 01 mode logic and EW1Y into the five registers over 4,096 cycles. It checks 1,920 holds and 64 cycles with only s1 selected among the four shift controls. These results depend on the proposed joins. No package signal has been assigned.

#### PWQ state and bidirectional shift paths

**Four adjacent bits appear to load, hold or shift in either direction.** PWQ0R through PWQ3R are four candidate registers below PWCN. Their numbers follow the photograph from top to bottom. PWQ1R through PWQ3R each take their data from an eight-input gate and inverter. The next table gives the proposed next value when one control alone is high.

| Active track | PWQ0R | PWQ1R | PWQ2R | PWQ3R |
| --- | --- | --- | --- | --- |
| PWQ_s0 | 1 | PWL1 at (21360,21759) | PWL2 at (21377,22819) | PWL3 at (21403,23890) |
| PWQ_s1 | Q1 | Q2 | Q3 | ~Q4 candidate at (21244,24124) |
| PWQ_s2 | Q0 | Q1 | Q2 | Q3 |
| PWQ_s3 | 0 | Q0 | Q1 | Q2 |

The proposed gates OR together the enabled terms. With all controls low the bank captures zeros. The proposed [PWS control paths](#pws-control-paths-from-columns-01-03-and-04) allow two overlapping selections. A fourth eight-input gate and inverter below the bond wire match the same cell layout. Three control tracks may continue across the obstruction. The load track has a visible break.

**Top bit.** PWQ0N drives the separate input at (20722,19851) from (20720,20041). Its proposed NAND3 inputs come from two NAND2 gates and an inverter. PWQ0A takes Q1 at (21318,20267) and PWQ0B takes Q0 at (21342,20361). The drain at (21132,20337) is separate from the control at (21132,20383). The gap between them and the gap below the D contact both give zero continuity on both metal scans. The model predicts `D0 = s0 | (s1 & Q1) | (s2 & Q0)`. The short link between (20799,20135) and (20799,20174) is tentative. It passes 9 of 9 central etched rows at x 7487 but only 9% of the lower magnification metal samples. Removing the load term would change 9 of 32 input combinations.

**Physical evidence.** The four [register matches](evidence/registers.csv) have 34, 33, 34 and 34 of 34 [landmarks](evidence/sites.csv) above 0.65. Each has two [return paths](evidence/dual-loops.csv) above 96% on both metal scans. PWQ2R crosses a stitch near y 22400. Its native whole-cell match drops to 0.612, but both lower magnification matches exceed 0.69 and the flipped rivals stay under 0.14. The clock joins (21202,20004) to (21193,23719). The other shared track visits both control sites in each register from (21227,19474) to (21216,23502). [Measured segments](evidence/east-routes.csv) preserve the intermediate taps. All eight inter-array control segments pass over 98% on both metal scans.

**Gate interpretation.** PWQ1M begins at (20761,21705). Its n side has rail straps at offsets 15, 131 and 247 and candidate shared drains at 69 and 193. This arrangement repeats in PWQ2M–4M. It supports four parallel two-transistor paths. The p side appears to change strips at offset 131 with a supply contact at 224. The [device model](src/devices.py) treats this as an AOI2222 feeding an inverter. The p links under metal and the register polarities remain provisional. The [audit](src/audit.py) samples these rows directly and evaluates both transistor networks for all 256 input patterns per copy. The AOI44 alternative differs on 144. The [switch bench](pair12_tb.sv) checks clear, hold, capture and both decoder outputs across 4,096 combinations of old state, three incoming bits, the boundary bit and controls. The bench loads a one into Q0, then shifts once to initialize any four-bit word through the proposed gates.

**Decoder taps.** The proposed Q0, Q1 and Q2 outputs leave at (21344,19436), (21312,21017) and (21289,22084) and reach PWCN inputs d, c and b. Input a follows 34/T via (21064,18272), (21067,17314) and the existing PD_b turn at (21306,17312). Etched x 7582 gives 318/337 samples on that descent and 2/80 above it. The two short a arms are weaker. With that join and the proposed polarities, the enabled outputs indicate **Q0 when T is high, or Q2 through Q0 all zero when T is low**. Q3 affects future state through the selectors. No package function is assigned.

#### Column 04 and the two western control outputs

**Seven gates deliver complementary levels to the two western paths.** The proposed enable comes from 04G04. The first output reaches SW6 and the other reaches SW8, lane 5, lane 6 and the PH4_end taps. Three inputs trace to [PWQ registers](#pwq-state-and-bidirectional-shift-paths). The fourth shares T. The labels a through d follow the order of the four physical turns at PWCN and imply no particular bit significance.

```
enable   = ~(u1 | f2)                      from 04G04
zero     = ~(a | b | c | d)                PWCN
both     = a & d                           PWCA followed by PWCI
PWC_n    = ~((zero | both) & enable)       PWCL
SW6_in1  = ~PWC_n                          PWCX
PH4_end  = PWC_n                           JB20771_18429 then PWCY
```

With the enable high, the matching patterns in a,b,c,d order are **0000, 1001, 1011, 1101 and 1111**. With the enable low, SW6_in1 stays low and PH4_end stays high. The two output nets remain distinct in the [ledger](nets.json). SW5 can pass the X output when q3 is high. SW7 can pass the Y output when C1 and SW8_in2 are high. Either path can affect SW3. A high flag takes PH4_end low, allowing the NOR feeding PB5_a to rise and forcing PZ6A high.

**Physical evidence.** The six [original windows](evidence/east-cells.csv) and JB20771_18429 form the bank. The PWCL drain at (21135,18577) feeds PWCX at (21134,18531) and the small inverter at (21134,18438). Its output turns at (20910,18415) into PWCY. The [paired layout](evidence/polling-gen-buffers.csv) matches PHMI → PHMJ on all three scans. The break separating the small inverter input from the PWCY output at (21135,18377) is real. The PL clock has a similar pair at (20891,16296) between RCKY and the four PL clock inputs.

| Path | Native metal contacts | Strength and limits |
| --- | --- | --- |
| 04G04 to PWCL.in3 | (22655,12320) to (22656,16423), turn at (22659,17382), west to (21183,17384), south to (21181,18655) | Three upper segments pass at least 97% in both metal scans. Etched x 8157 passes 274/339 before the turn and 2/310 past it. The opposite leg passes 272/312. The double contact at the upper rail is weak at 0.661. |
| PWCX to SW6.in3 | (21158,18501) up to (21160,17268), east to (24632,17270), south to (24630,18891) | Etched x 7615 passes 336/356. Eastern x 8870 passes only 176/350, with 0/40 above. The metal below the double contact passes at least 99%. |
| PWCY to PH4_end | (21135,18377) up to (21137,17175), east to (22040,17174), up to (22041,17106), east to the [lane 5 tap](#ph2-selection-through-pstn) at (24656,17107) | Etched x 7607 passes 361/387. At the short step, x 7933 passes just 14/27. The separate turn at (22016,17103) heads north. No connection across the adjacent contacts is assumed. |

All four [channel arms](evidence/block-branches.csv) pass at least 95% of samples on each metal scan. This replaces the earlier open survey line toward x 21628. The two short a input arms at (21065,19004) and (21065,19150) have weak etched support, 12/23 and 11/23. Their intervening metal passes over 93% on both scans. The d taps at (21344,19089) and (21343,19174) have full intervening support. Two additional turns on the pair and enable tracks at (21158,18818) and (21181,18848) remain unassigned to local gates.

**What could change the result.** PWCL is the original [receiver layout](evidence/competitors.csv) used to locate the PU and PV gates. Here the comparison uses PU4L to avoid matching the window to itself. This confirms repetition only. The best OAI21 reference from columns 01–04 barely beats the NOR3 rival, 0.2874 to 0.2691. The OAI21 interpretation still depends on the hidden return discussed under the receiver local gates. An AOI21 alternative would let the all-zero word pass with the enable low.

The [switch simulation](pair12-results.txt) checks all 4,096 combinations from 04G04 through SW3. An independent [transistor walk](src/audit.py) also includes the two lane gates and checks 262,144 combinations, with the flag high in 20,480. The AOI21 alternative changes 1,152 SW3 results. Holding only the X branch low changes 1,280, holding only Y low changes 22,656, and holding both low changes 23,936. These differences identify useful observations for distinguishing the alternatives. No operating trace is available to choose between them.

#### PH2 selection through PSTN

**PH2 appears to select what reaches the PST branch of PHCJ.** With q2 high, the branch tests the two state outputs U and V together with PH4_end. With q2 low, it tests q4 and PSQ_first. The labels refer to the proposed complementary outputs of the state cells. [PWCY](#column-04-and-the-two-western-control-outputs) drives PH4_end. The destination of PHCJ remains open.

```
PST_a      = PH4_t3 = PH2X = ~q2
PST_b      = ~PSQ_first
PST_c      = V | ~U | PH4_end = ~PHV1_y | PH4_end
PST_result = q2 ? PST_c : (~q4 & ~PSQ_first)
PHV_or     = PST_c | C1_hi
```

**PH2X branch.** The contact at (24765,19804) scores 0.900. On the 20× metal scan, x 8921 passes 498/509 samples above it and 288/291 below it. The two adjacent samples at x 8918 and 8924 pass at most one each. The [arms](evidence/block-branches.csv) reach the PSTN stripe at (25065,19797) and the existing PH4_t3 contact at (25825,19797). Etched support from west to east is 98/101, 48/67 and 196/210, falling to 7/36 and 0/34 beyond the ends. The center only passes 42% on the 20× metal scan. This tentative join assigns five more inputs to PH2X.

**Two gates above PSTN.** PHTN at (25019,19570) and PHTI at (25017,19681) form a proposed NOR3 followed by an inverter. The shared contact at (25165,19696) scores only 0.785 on its own. Comparing the drain to PHHN gives 0.961, 0.879 and 0.867 on the two metal scans and the etched scan. The best displaced match scores 0.512. The [output track](evidence/east-routes.csv) from (24949,19734) to PSTA.in2 at (24943,20015) passes both metal tests throughout. The short gap above it fails both.

| Proposed source | 50× contact | Evidence and limits |
| --- | --- | --- |
| PHVD, V | (24557,19635) | A step at (24835,19635) reaches y 19612. Etched x 8948 passes 8/8, but x 8957 fits equally well. |
| PHUX, ~U | (24510,19658) | Two smaller shifts to y 19643. The order of the first two inputs remains uncertain. Exchanging them preserves the OR. |
| PH4_end | (24649,19674) | A straight arm to x 25068 passes 138/144 samples on etched row 7119. |

**Shared controls across the channel.** PH4_end appears to pass SW8.in1 at (24653,19077), reach (24656,17107) and turn east to (25391,17106) on the PX5_south path to PX5J and PZ6A. The vertical section passes 312/410 etched samples and only 2/78 above the turn. The horizontal section passes 96% and 98% on metal. The drop in brightness before (25555,17108) keeps PH4_s2 separate. With this join, a high PH4_end blocks PB5_a and PH4_zero and forces PST_c high. A low PH4_end blocks SW7_y and the PZ6A product. In 8,192 combinations PB5_a never coincides with either of those products. Reversing the channel polarity permits 128 and 64 overlaps respectively.

The second proposed control connects PH4_s3 to PSV_a. From (24007,17756) the arm runs east to (24910,17755) and south past PH4S to PHRQ at (24897,20207). The etched vertical passes 169/178 samples and 0/77 above the turn. At the stain near y 20160 the raw 20× metal passes 79/82 at x 8972 and zero at x 8969 and 8975. Across 256 settings, PHF_c implies SX3_y and SX3_y implies PHB_any. The possible continuation north to column 02 at (23998,16424) passes only 299/476 at etched x 8644 with a competing track at x 8640. It has no assigned connection.

**Tests of the interpretation.** The [supply walk](src/audit.py) and [switch simulation](pair12_tb.sv) check 32,768 combinations through PHCJ. Excluding PSQ_first high with PSQ_second low leaves 24,576. With q1, q2, q3 and q5 high and C1 low, PHCJ follows PST_c regardless of q4. It is high in 672 of 768 such settings. Removing any one input at PHTN alone loses 96 of those highs. This depends on the earlier tentative route to PHCN.

Joining PH2X also affects PH3 and PH4. With q1 low and q2 low, the northern PH3 contribution reduces to `q4 & (PH4_s2 | PH4_step | PSV_a)`. The southern path can still set PH3. With PHBJ and PH1X joined, the transistor model gives the following paired results. These agree with restricting the earlier independent sweep to PH4_t3 equal to ~q2. Using q2 instead changes 1,374,208 of 4,194,304 individual predictions.

| C1 | Force low | Force high | Toggle | Retain |
| --- | ---: | ---: | ---: | ---: |
| Low | 117,760 | 441,344 | 455,680 | 33,792 |
| High | 376,832 | 155,648 | 491,520 | 24,576 |

With PH4 feedback connected, 48 of 4,096 control settings at q2 high produce the inverse of q3 for either starting q4. At q2 low the same controls toggle q4 in 42 cases and set it in six. No setting copies q3 for both starting values. The tests establish consequences of the proposed wiring. Physical continuity and which combinations occur in operation remain uncertain.

#### How PH4 selects a PH3 input

**PH4 appears to choose between two sources for the PH3 update.** The line previously called PH4_x appears to be q4 itself. It also reaches the input of a second three-input NAND at (25888,22633). The opposite PH4 output goes to a two-input NAND at (24849,22360). The seven gates between the two branches and PHEB now have [device placements](devices.csv) and [pin locations](ports.csv). The output polarities still depend on the register model.

```
PHG_di      = ~q4 & PSV_a
PHG_ab      = PHG_east | (PSY_b & PSY_c)
PHG_product =  q4 & PSY_e & PHG_ab
PHE_pre     = ~(PHG_di | PH4_t3 | PHG_product)
PHE_select  = ~PHE_pre
```

With PH4_t3 low, a clear q4 selects PSV_a. A set q4 selects PSY_e AND PHG_ab. PH4_t3 high forces the selection output high in either state. The result can affect PH3 only when q1 is high and q3, PHE_a and PHE_c are low. The name PHG_east is retained for the unresolved PHGA.in1 stripe at (26099,22882).

**Correction at SA3.** I withdrew the proposed route from PHGA to (26303,22891). The U-shaped feature returns into SA3 and recurs beside SA1, SA2 and SA4 in all three scans. The measurements remain as comparison windows without a net assignment. On etched row 8287 the PSY_d arm stops at its turn. All eight samples immediately west pass and none of 29 east do. The same 29 positions pass on the PSQ_second arm at row 8303. The short vertical feature near etched x 9379 overlaps the supply rail, so a connection from PSYA.in1 to PHGA.in1 remains uncertain. If they share this input, PHG_ab equals PSY_out. The ledger leaves them independent.

**Physical evidence.** The [audit](src/audit.py) checks whole groups of gates to distinguish repeated layouts from coincident turns. PHGD and PHGI match 02G03/04 at 0.772, 0.835 and 0.800 in the native metal, raw 20× metal and etched images. The 310-pixel window through PHGJ/T/B/A matches the reflected PH4A/B/T/J group at 0.929, 0.729 and 0.743. The upright comparison scores at most 0.243. PHGN is less certain. Its isolated match to A2 is only 0.494 in native metal. The longer window including PHEB matches the PH5 NOR and inverter at 0.780, 0.838 and 0.773. The drain of PHGI at (26174,22402) and that of PHGB at (26174,22697) are projected. PHGI_n1 is weak in both metal images. The model requires both local joins.

The three stepped [arms](evidence/block-branches.csv) pass between gates of the adjacent column. The following counts are dark samples against a background three pixels to each side on the etched image. The west and east coordinates are in the native metal image.

| Input | West contact | West row | Vertical step | East row | East end |
| --- | --- | --- | --- | --- | --- |
| PHGD.in1 from PSV_a | (24895,22212) | 8038, 122/132 | x 9110, 18/20 | 8058, 269/274 | (26066,22265) |
| PHGD.in2 from PSTX | (24849,22360) | 8094, 140/155 | x 9116, 25/25 | 8069, 266/269 | (26066,22296) |
| PHGT.in1 from PSTY | (24874,22585) | 8175, 124/142 | x 9113, 17/17 | 8192, 214/214 then 54/56 | (26066,22633) |

**Shared controls.** Each [route](evidence/east-routes.csv) has a second check at fixed x in the raw 20× metal image. The two half-pitch offsets score lower by over half the sample count on every run. The two metal scans also show breaks above and below PH4_x. The PSY_b track ends at PHGA.in2 with a gap of 286 native pixels to the PHGJ output. The nearby PSY_c tap at (25981,22814) retains the eleven-pixel offset uncertainty on its western arm.

| Proposed net | Measured taps | Raw 20× x and passing rows |
| --- | --- | --- |
| SA4_parallel, including PH4_x | PH4A (25897,18480), PH4E (25894,19465), PHBN (25885,20788), PHGT (25888,22633) and the PSTY arm above | 9331, 1107/1133 below PH4E |
| PHC_d, including SW1_in1 and PH4_z | SW1 (24700,18380) south to PHCN (24689,20331). A branch at (24700,18465) reaches (25850,18464), PH4A and PH4U. Etched row 6681 passes 408/410. | 8897, 684/695 |
| PH4_s2 | PH4S (25549,18618) via PHBZ (25538,20963) to PHDO (25540,22486) | 9213, 1372/1390 |
| PH4_step | PH4T (25386,18734) via PHBZ (25375,20994) to PHDO (25377,22517) | 9146, 1339/1358 |
| PH4_t3 | PH4T (25828,18734), PSTN (25825,19797), PHBN (25816,20817) and PHGN (25818,22433) | 9306, 1290/1323 |
| PSY_e | PHDU (25724,21474), PHGT (25725,22664) and PSYB (25725,23181) | 9272, 575/585 |

**Correction to the transfer model.** Earlier experiments held PH4_x high while varying q4. With PH4_x following q4 and PH2 driving SX2 and PH4V, but PH4_t3 free, the [gate sweep](src/audit.py) finds zero direct copies of q3 across all 8,192 control settings at either q2 level when the result must hold for both prior q4 values. At q2 high, 72 settings give the inverse of q3. They require q1 low, outer, b1, z, end and m3 low, and both products step AND t3 and m1 AND m2 low. In that case PH4U sees only the complement of q3. At q2 low, PH3 cannot affect PH4 through this path. These counts describe the proposed circuit with the remaining controls free. The source of those controls and the reachable operating states are unresolved.

**Validation.** A supply walk through the seven PHG gates, PHEB and both PST buffers checks all 128 combinations of q4 and the six other selector inputs. The two products cannot be high together under the proposed phases. The [clocked test](tb.sv) independently drives all 32 starting states through 1,024 combinations of PH4_s2, PH4_step, PH4_t3, PSY_e, PSV_a, PSY_b, PSY_c, PHG_east, PH4_y and PHC_d. It checks all five register inputs and captured values under both candidate feedback orderings, with the other controls fixed. PH4_y remains independent of PHW_y in this test. The [results](test-results.txt) establish consistency of the model. The two projected drains, the third PHGA input and the actual phase relationship still need physical confirmation.

#### PH5 selection below PSY

**PH5 appears to select between a single input and the AND of two inputs.** Eight proposed gates at x 26022–26032, y 23335–24057 lead to a branch that also uses the output of PSYJ. Here q5 means PH5Y, with PH5X assumed complementary. PH4_t3 is shared with PH4 and PHG and may come from [PH2X](#ph2-selection-through-pstn).

```
PHH_triple = ~q5 & PHH_a & PHH_b
PHH_pair   =  q5 & PHH_c
PHH_sum    = PSY_d | PHH_triple | PHH_pair
PSY_g      = PSY_d | (PSY_e & (PSQ_second | (PSY_b & PSY_c)))
PHH_out    = (~q3 & PSY_g) | (PH4_t3 & PHH_sum)
```

PH3 and PH4_t3 can enable both paths together. PSY_d high makes the result independent of PH5 and all three unknown inputs. To isolate the PH5 choice, set q3 and PH4_t3 high and PSY_d low. Set PHH_a and PHH_b high and PHH_c low. The output should then invert q5. Reversing those three inputs should copy q5.

**Physical evidence.** The [routes](evidence/east-routes.csv) and [arms](evidence/block-branches.csv) use the prefix `H ` under PH4. PH5X runs from (24900,24264) to (24896,23382) and PH5Y from (24923,24171) to (24920,23404). Both runs pass at least 99.1% of vertical samples in each metal view. On the raw 20× metal scan, independent fixed probes pass 303/304 rows at x 8974 and 263/263 at x 8983. Neither displaced probe passes more than two rows. The two arms then pass above the PH5 clock input. The lower arm bends down past the clock near etched x 9112. All 58 rows favor that bright center over the flanks. The eastern arms reach PHHT and PHHD on etched rows 8464 and 8528 with 251/265 and 265/265 dark samples. The buried crossings remain provisional.

| Proposed input to PHHA | From | Turn on 50× metal | Vertical support on 50× and 20× metal |
| --- | --- | --- | --- |
| PHC_gate | PH3X via PHET.in2 | (25865,23854) | 99.6% and 99.1% from PHET |
| PSY_g | PSYJ | (25957,23885) | 100% and 100% |
| PH4_t3 | PHGN.in2 track | (25818,23916) | 99.6% and 99.7% |
| PHH_sum | PHHK | (25980,23947) | 100% and 97.4% |

The [audit](src/audit.py) checks seven gaps including the return path and compares each gate against its reflection in all three scans. PHHN gives the weakest etched match at 0.593 versus 0.260 reflected. The PHHD drain near (26168,23589) has a weak ring. The PHHJ drain to PHHN at (26169,23691) is projected. A supply walk through all twelve PHH gates, PSY and the PH3/5 output buffers checks 32,768 input combinations including the return below.

**Two shared inputs.** PHH_a appears to be PSW_f. From PSWT.in2 at (24484,24411) the track runs north to (24480,23203), east across PH5, drops near x 25300 and enters PHHT at (25980,23359). The vertical span passes 99.9% and 98.9% in the metal scans. PHH_c appears to be PST_b. From PSTN.in3 at (25778,19858) three legs reach PHHD.in1 at (25772,23537). Every leg passes at least 99.4% in both metal scans. Fixed probes on raw metal give 419/428 rows at x 8823 and 1,296/1,320 at x 9289. These assignments identify shared loads. The proposed [PYWU route](#three-western-routes-to-the-state-logic) supplies PST_b. The drivers of PSW_f and PHH_b remain unresolved.

**Testing the solo PHGA input.** With SB3 high, PSQ_second follows SB2. The [switch test](tb.sv) drives PHGA.in1 first with the opposite value, then with PSQ_second itself. PH3 D changes in 192 of 4,096 comparisons under each feedback ordering. With q1 high, q2 and PSV_a low and the remaining controls as in the test, the change requires q3 low, q4 high, PH4_t3 low, PSY_e high and at least one of PSY_b or PSY_c low. The test identifies a way to distinguish the alternatives. No physical join is inferred from this count.

#### Southern return to PH3

**All three inputs of PHEN now have proposed drivers.** PHFJ supplies the northern input, PHEI the middle one and PHHY the southern one. The southern path uses four more gates. PHHL and PHHV form a sum of products. PHHM and PHHY gate that result with PHH_en.

```
PHE_c   = PHH_en & ((PHH_out & PHH_l2) | (PHH_l3 & PHH_l4))
q3_next = PHE_a | PHE_c | (~q3 & q1 & PHE_select)
```

PHHB drives a track from (25986,24045) to the top input of a reflected AOI22 at (25986,24322). Both metal views have a gap between that turn and (25986,24385), where a separate input arrives. The PHHY output at (25940,24083) runs north through (25934,23855) and (25930,23200) to PHEN.in3 at (25934,22023). The 50× and 20× metal samples exceed 98% on all four sections. The section across the seam has a weaker registration score of 0.619. On raw 20× metal, x 9349 passes 708/734 rows. Neither metal view shows continuity from the PHHY output to the enable at (25940,24145) directly below. The [route table](evidence/east-routes.csv) retains both breaks.

PHHY, PHHM and PHHV together match 04G09–04G11 at 0.786, 0.705 and 0.733 on the three images. The vertically reflected comparison scores below 0.25. Two internal joins around the NAND are inferred at (26176,24119) and (26179,24206). The [PHHL inputs](ports.csv) at (25963,24353) and (25986,24385) have short arms. The first is weak on raw metal but has 26/28 dark samples on etched row 8811. The last input near (26167,24412) is a proposed local connection to PHJI. The southern traces below suggest drivers for both short arms and a shared control for the enable.

**Isolated prediction.** With the southern inputs driven separately in the [256 capture cases](tb.sv) with q1 and q2 low, the southern return alone chooses q3_next. Setting PHH_en and PHH_l2 high and PHH_l3 low gives `q3_next = q5 | (~q3 & PSY_e)` under the other test conditions. With PSY_e high, q5 low toggles q3 and q5 high sets it. Both register feedback orderings are tested. The simulations check the proposed wiring and polarities. They do not establish which controls occur together in operation.

**Why PH3 can toggle even with PH1 low.** The line previously called PHF_d at (25844,20529) appears to be PSY_d. It continues through PSVA.in3, PSYB.in1 and PHHN.in3. The first span passes 99.9% and 99.7% in metal. At raw 20× x 9314 the center passes 831/842 rows, with neither three-pixel offset passing any. This line affects both ends of the final NOR.

The earlier PH3 test held PHE_c fixed. With the return connected, the q3-dependent part of the southern branch can toggle the register even if PH1 disables the middle branch. This requires PHH_en, PHH_l2 and PSY_g high, with all unconditional set terms low. The [transistor walk](src/audit.py) pairs both q3 values for 524,288 combinations with PHH_l2 and PHH_l3 driven by PSTX and PH5Y, PHF_d tied to PSY_d and independent inputs at PHE_pre and PHH_l4. Counts refer to captures under the assumed phases. They give no estimate of real operating frequencies.

| PH1 | Force low | Force high | Toggle | Retain |
| --- | ---: | ---: | ---: | ---: |
| Low | 132,352 | 119,552 | 10,240 | 0 |
| High | 66,176 | 119,552 | 76,416 | 0 |

#### Bottom of the PH3 column

**PH4 and PH5 appear to select two paths into PH3.** The eight [PHJ gates](evidence/east-cells.csv) run from y 24445 to 25172 at the bottom of the column. With PHC_d high, a low q4 admits PHH_out and a high q5 admits the new branch. Both can contribute. A high q4 and low q5 together block the entire southern return, regardless of the remaining PHJ inputs. Other paths through PHEN can still set PH3.

```
PHJ_pair = PSY_d & (PHJ_x | PHJ_y)
PHJ_all  = PHJ_r & PHJ_s & PHJ_t
PHH_l4   = (PSY_d & PH4_step) | (PH5_b & (PHJ_pair | PHJ_all))
PHE_c    = PHC_d & ((~q4 & PHH_out) | (q5 & PHH_l4))
```

The two paths into the NOR are distinct. At PSY_d low the bottom NAND3 and inverter can still pass a one through PH5_b. With PHC_d, q4, q5 and PH5_b high, PSY_d low and the other two PHEN branches low, PH3 should capture the AND of the three bottom inputs. This distinguishes the proposed wiring from a common PSY_d enable on both paths.

| Proposed connection | Evidence and limits |
| --- | --- |
| PSTX to PHHL.in2 | The complement of q4 passes PH5T.in2 and turns near (24854,24505). It follows the second of four closely spaced tracks to (25963,24516). The western jog is tentative. The nearby enable drops one row to its south in the etched view. |
| PH5Y to PHHL.in3 | The q5 track narrows beside PH5J. Raw metal x 8983 passes 119/125 rows. The [crossing](evidence/block-branches.csv) from (24926,24493) to (25985,24492) passes 97.8% at 50× and 68.8% at 20×. |
| PHC_d to PHHM.in1 | Four [vertical sections](evidence/east-routes.csv) from PHDU.in6 to (24691,24512) pass at least 97.7% in both metal scans. Raw x 8898 passes 1,014/1,033 rows. The offset near x 25815 is inferred from the etched view. The oblique section at the western end is weak at 20×. |
| PH4_step to PHJA.in2 | The line from PHDO.in2 runs through (25377,23840) to (25384,24585). Raw metal x 9148 passes 734/743 rows. The proposed source is [PHV3I](#three-products-of-u-and-v). PHC_d may come from 01C1.lo. |
| PH5_b to PHJA.in3 | The PH5T input continues from (24784,24465) to (24784,24543). The lower track steps south near x 25294. The position of that step is approximate. |
| PSY_d to PHJA and PHJO | The track continues from PHHN.in3 through (25848,24547) to (25848,24833). Raw x 9316 passes 375/380 rows across the seam. |

**Local wiring.** PHJJ drives PHJN.in1 between (25986,24678) and (25989,24942). PHJK returns north from (25966,24880) to PHJA.in4 at (25963,24639). Both legs pass at least 97.5% in both metal views. The continuations above them pass at most 15.1%. The [ports](ports.csv) record the western drain windows at (26070,24445) and (26072,25011). The short links from these drains into PHHL and PHJN are inferred. PHJN and PHJV together resemble a reflected PZ6F and PZ6N pair, scoring 0.817, 0.692 and 0.662 on the three images. This supports the proposed layout but cannot establish continuity.

**Proposed VX input.** PHJ_y at PHJO.in2 (25917,24802) runs north to (25911,21953) then west to (24925,21953). Neither metal view supports a straight connection north to PH3Y at (25910,21156). A short step to (24925,21934) appears to reach VX at (24524,21934). The [two arms](evidence/block-branches.csv) have 127/132 and 319/337 strong samples on etched rows 7940 and 7946. The bend at etched x 8981 has 6/7. The competing PSV_a arm passes only 1/5 samples after its turn at (24896,21958). This join remains tentative. The [transistor walk](src/audit.py) checks VX and PHV3 through PHJO and PHJA for 512 words.

**Open ends.** PHJ_x is traced to the channel at (25685,19822). The three PHJT arms have 248/250, 238/240 and 232/232 dark samples on etched rows 9077, 9088 and 9099. Their proposed connections are traced below.

**Isolated checks.** With PH5_b and the three PHJT inputs independent, the [supply walk](src/audit.py) checks both transistor banks for 4,096 combinations, allowing the other PHHL product input to vary independently. The [switch simulation](tb.sv) checks 2,048 PH3 captures per feedback ordering with PH4_step and PHC_d shared, q1 and q2 low and q3 initially high. This checks the proposed circuit under those conditions. No package function has been assigned.

#### PH3 feedback and the PH5 input

**PH3 can retain a one through its own input.** Three tracks step west beneath PH5. The outer two appear to carry q1 and q3, and the middle one shares the PH4_end control. A fourth line appears to carry q2 to both PH5T and PHJA. This gives a feedback term in q3_next equal to `PHC_d & q5 & q2 & q1 & PH4_end & q3`. If this term is enabled and no other term can set the bit for either previous q3 value, the register retains its value. Treating PHH_l4 as independent removes this southern feedback term.

| PHJT pin | Proposed track and 50× coordinates | Etched step, passing rows |
| --- | --- | --- |
| 1, PHJ_r | q1 from PHDM.in2 via PHKA and PHKT to (24744,25144), then east to x 25308 and north to y 25087 | x 9115, 20/20 |
| 2, PHJ_s | PH4_end from PHDA.in2 to (24652,25166), east to x 25331 and north to y 25118 | x 9123, 15/15 |
| 3, PHJ_t | q3 from PHDM.in3 to (24836,25190), east to x 25354 and north to y 25149 | x 9132, 11/12 |

The seven [north–south sections](evidence/east-routes.csv) west of the steps pass at least 98.3% in each metal view. The first turn sits six pixels above the apparent arm and is less certain. The q2 span from PHDT.in2 at (24780,22043) to PH5T.in3 at (24784,24465) passes at least 98.9% in both, split at PHLA.in2. The [transistor check](src/audit.py) now pairs both q3 values with PHJ connected and PHE_pre driven by the PHG selector, including its shared PH4 and PSY inputs. These are counts of distinct input settings in this model. The number of independent inputs differs from the earlier isolated test.

| PH1 | Force low | Force high | Toggle | Retain |
| --- | ---: | ---: | ---: | ---: |
| Low | 2,310,144 | 1,692,672 | 191,488 | 0 |
| High | 684,896 | 1,774,752 | 1,700,512 | 34,144 |

**A second way to retain PH3.** The table above leaves PHF_b and PHF_c independent. Reconnecting the six PHR gates and the complementary C1 taps changes the result. The [transistor audit](src/audit.py) compares both starting q3 values in 8,388,608 contexts. It includes the PHG, PHH and PHJ paths and keeps PH4_b1 and PHK_east independent.

| C1 | Force low | Force high | Toggle | Retain |
| --- | ---: | ---: | ---: | ---: |
| Low | 1,185,792 | 1,864,704 | 1,110,016 | 33,792 |
| High | 1,798,144 | 1,155,072 | 1,216,512 | 24,576 |

All retention cases require q2 high. With C1 low they require q1 high and use the southern PHJ path. With C1 high they require q1 low and use PHRQ instead. For example, set q2, PSY_d, PSY_c, PSV_a and C1 high and q1, q4, PH4_b1 and PHF_e low. The proposed input then reproduces q3 on capture. This depends on the stained arms and the C1 taps. The counts measure logical possibilities under the model. Hardware reachability remains unknown.

**Including the proposed bypass.** The previous table treated PHF_e as free. The next [test](src/audit.py) reconnects PHBI to PHFB, shares PH4_step with PHJA and compares two versions of the short PHBJ return. With the return open, PHBN.in3 varies independently. With it joined, PH4_s2 varies instead. In both tests q2 must be high to retain PH3 and the q1 requirement still reverses with C1. The counts are for 4,194,304 settings per row. The same number of settings across tests does not imply the same inputs.

| PHBJ return | C1 | Force low | Force high | Toggle | Retain |
| --- | --- | ---: | ---: | ---: | ---: |
| Open | Low | 1,268,736 | 1,524,736 | 1,367,040 | 33,792 |
| Open | High | 2,170,880 | 442,368 | 1,531,904 | 49,152 |
| Joined | Low | 1,235,968 | 1,642,496 | 1,282,048 | 33,792 |
| Joined | High | 2,121,728 | 606,208 | 1,417,216 | 49,152 |

With PHBJ joined and PSY_d independent of PH1X, raising PH4_step at both taps can set PH3 through either side of the register. Across 8,388,608 pairs of settings, 122,880 change through the northern path alone, 210,944 through the southern path alone and 27,648 through both. The predicted next bit never falls in this comparison. With q2, q1, q5, PSV_a and PH4_s2 low, set q4, PH4_t3 and PSY_d high. The proposed next bit now follows PH4_step through the northern path alone. This is a way to distinguish the wiring hypotheses if these signals can be observed. It assumes the other inputs stay fixed.

**Ten gates below PH1 and PH5.** PHKB at (24973,24569) appears to feed PH5T.in1. The PH1 phases select two mutually exclusive products, which PHKA combines with the PH3 and PH5 returns.

```
PHK_left  = q1 & PHC_d & ((PSY_b & PSY_c & PSW_h) | PSQ_second)
PHK_right = ~q1 & q5 & SW8_in3 & PHK_east
PH5_a     = (q1 & ~q5) | (~q3 & (PHK_left | PHK_right))
q5_next   = ~(PH5_west | PSV_g | (~q4 & q2 & PH5_a))
```

With PH5_west, PSV_g and q4 low and q2 high, q1 determines which behavior is possible. High q1 holds q5 unless q3 is low and PHK_left is high, which clears q5. Low q1 toggles q5 when q3 is low and both SW8_in3 and PHK_east are high. Otherwise low q1 sets q5.

**Physical limits.** The short PHKJ to PHKR step near (24944,24921) has 12/12 etched samples at x 8989 but little metal support. The PHKL to PHKA turn at (24970,24752) scores only 0.630 and PHKA_p1 is weak at the same seam. The etched PHKA match alone scores 0.684 versus 0.607 flipped. Including PHKB and the shared contact improves separation to 0.678 versus 0.288 for the pair against 02G67–68. This helps establish orientation. Continuity across the seam remains provisional. PHK_east reaches (25572,18600) with its driver open. The SW8_in3 track may come from 01C1.hi. PH4_end also lacks a driver. The next section traces PH5_west.

**Checks.** Both transistor banks of the PH5 input network were checked for 16,384 combinations. For each of two possible register feedback orderings the [clocked tests](tb.sv) also exercise 2,048 joint PH3 and PH5 captures. With PH4_t3, PSY_d, PSY_e, PSV_a and PH5_west low and the other PH3 set paths suppressed, only the feedback product can set PH3. It produces 32 high captures in each ordering. These tests establish predictions for the assumed wiring and clock phases. Which combinations occur on the chip remains unknown.

#### Western PH5 input and retention

**All three PH5N inputs now have proposed drivers.** The third comes from PHLI, just below the gate that combines q3 and PHC_d. The eight [PHL gates](evidence/east-cells.csv) extend from y 23072 to 23862 in the PH1 column. They combine a return from PSWK with a separate path from PH5X. The two branches share a final enable.

```
PHL_product = SW1_in3 & ~q1 & PH2_q3
PHL_any     = PHL_product | ~q5
PHL_select  = (PHL_any & q2) | (PSW_sum & q1)
PH5_west    = PHC_d & q3 & PHL_select
```

Here PH2_q3 is the third input of PH2Q. It is separate from q3, the PH3 register output. [PHV2I](#three-products-of-u-and-v) appears to drive PH2_q3. The proposed SW1_in3 driver is PYWI.

**What the feedback does.** When q2, q3 and PHC_d are all high, the predicted next value of PH5 is especially simple. A zero stays zero. For a stored one, q1 determines which pair of signals can clear it.

| q1 | PH5 clears if both are high | Otherwise |
| --- | --- | --- |
| Low | SW1_in3 and PH2_q3 | Retain q5 |
| High | q4 and PSV_a | Retain q5 |

For example, with q1 high the two q2-controlled terms of PSW_sum and PSV_d that require low q2 drop out. High q3 blocks the other PSV_d term. PH5_west becomes the complement of q5 and PSV_g becomes `q4 & PSV_a`. The PH5T product cannot add a further clear condition. These conclusions assume complementary settled outputs and the proposed capture polarity.

**Physical evidence.** The [vertical measurements](evidence/east-routes.csv) use the L prefix under PH4 for this part of the column. The existing J, K and H lines are split at the new taps. The [arms](evidence/block-branches.csv) and [ports](ports.csv) preserve the junctions.

| Connection | Evidence and limits |
| --- | --- |
| PHLI to PH5N.in3 | The drain window near (24332,23232) faces the arm at (24340,23226). The arm follows etched row 8407 for 190/192 samples before the proposed step at x 8971. The row above at y 23203 goes to PSW_f. The offset to PH5N remains tentative. |
| PHLJ to PHLT, PHLB to PHLA, PHLK to PHLN | Three runs near x 24069 span y 23157–23287, 23381–23550 and 23613–23705. Both metal scans support at least 96.7% of each run, with zero strong rows in both intervening gaps. Raw x 8675 passes 45/47, 58/61 and 33/33. |
| PSWK to PHLA.in3 | The second track at x 24046 runs from y 23916 to 23442. Raw x 8667 passes 166/171. The west arm to PHLA crosses the middle of the three runs above. Its registered 20× support is only 62.5%. |
| SW1.in3 and PH2Q.in3 to PHLQ | The track from (23823,18455) to (23814,23774) passes 1,911/1,926 fixed samples across raw columns 8581–8583. The second runs from (23930,20261) to (23929,23838), with 1,274/1,293 at x 8624. The two arms have 108/108 and 65/68 dark samples on etched rows 8604 and 8627. |

The individual etched PHLA match is ambiguous at 0.687 versus 0.644 for the other orientation. Including inverter PHLJ and the common contact gives 0.667 versus 0.290 against the 02G67–68 pair. The proposed PHLB n-channel site at (24303,23583) is weak on both metal scans. These observations leave physical uncertainty even where the logic tests agree.

**Validation.** The [supply walk](src/audit.py) checks both transistor banks across 16,777,216 input words including both prior q5 values. Pairing those values and excluding the impossible PSQ_first high and PSQ_second low combination gives 6,291,456 settings. PH5 would clear in 1,777,664, set in 3,277,824, toggle in 147,456 and retain in 1,088,512. This sweep leaves PSY_d independent of PH1X. The [connected test](#ph1-branch-through-psva) constrains that input. The [clocked checks](tb.sv) independently exercise 4,096 captures per feedback ordering with PSV_g held low and both PHK and PHL connected. In 288 cases the western input changes the capture compared with tying that input low.

### C1 returns across the central channel

The two outputs of 01C1 appear to reach eleven inputs in column 02. Two less certain branches could explain another eleven inputs in the southern logic. The [ledger](ports.csv) preserves the raw input names and marks the southern assignments as tentative. Counts refer to loads on shared wires.

| Output | Proposed path in the 50× photo, east to west | Column 02 | Possible southern branch |
| --- | --- | --- | --- |
| 01C1.lo | (25295,13305) via 01D3.in2 to (25297,16804), (24695,16806), (23867,16807) | s6 at G18, G30, G59 and G65 | To SW1.in1 at (24700,18380), then the PHC_d group. Nine loads including PH4_z and PHH_en |
| 01C1.hi | (25317,13126) via PX4B.in2 and 01D3.in4 to (25320,16828), (24671,16829), (23890,16827) | s7 at G09, G14, G16, G37, G41, G45, G61 | To SW8.in3 at (24676,19138), PHVF.in4, PHKQ.in2, PHZA.in2 and possibly PHRQ.in1 |

**Evidence.** See C1L and C1H in the [vertical measurements](evidence/east-routes.csv) and [horizontal measurements](evidence/block-branches.csv). Both metal scans support over 91% of each of the four horizontal sections. The two apparent continuations east toward PY7 and PS3 score below 38%. The north runs show over 95% support between successive loads. In the etched scan, fixed samples at the east corners pass 136/139 and 145/148 rows. At the west corners they pass 125/135 and 123/143. Continuing south past any of these corners scores below 6% even after fitting the center locally.

**What remains uncertain.** The southern branches change alignment near y 17066. At fixed etched x 8895 and 8886, only 311 and 287 of 436 rows pass south of the offset. The lower double contacts match well, but the offset itself is inferred. Removing these two branches leaves the eleven column 02 connections intact.

**Testable consequences.** With C1 high, u1172 high forces G08 high and G11 low. The [combined switch test](pair12_tb.sv) compares all four column 02 outputs with a separately written decoder. Swapping the two C1 outputs changes at least one result at 14,800 of 32,768 settled points. The comparison establishes sensitivity to polarity. Only physical evidence or a hardware observation can decide the wiring. The combined model defaults to the proposed connection. Set `JOIN_C1=0` to drive s6 and s7 independently.

If both southern taps connect, PHC_d equals the complement of C1 and SW8_in3 equals C1. With C1 high, the southern PH3 retention path and PH5_west are disabled. The [northern PH3 path](#ph3-feedback-and-the-ph5-input) can still retain the bit. The [transistor audit](src/audit.py) pairs both starting q5 values for 1,572,864 input settings per C1 level, excluding the impossible PSQ detector pair. PH5 toggles under these conditions in the model.

| C1 | Required state | Additional conditions | Settings |
| --- | --- | --- | ---: |
| Low | q1 high, q2 low, q3 high, q4 low | PSQ_first high and at least one of PSW_e and PSW_f low | 24,576 |
| High | q1 low, q2 high, q3 low, q4 low | PHK_east high | 49,152 |

The switch test also drives both C1 outputs directly into the PHK and PHL circuits for all eight C1, q3 and q5 combinations at one setting of the other inputs. These are logic predictions. Reachability in normal operation and the external purpose of C1 remain unknown.

**SW1 third input.** SW1.in3 and PHLQ.in1 may share the horizontal arm from (23829,17849) to (25670,17848). The arm passes 98.3% and 97.2% on metal. The west link down to (23824,18271) passes 105/156 fixed etched rows, then the short run to SW1.in3 passes over 97% in both metal scans. The east endpoint lines up with PZ6_s5 above and a turn at (25672,18153) below. Only 15/111 fixed etched rows passed below the endpoint in the original narrow cut. On the [native etched image](evidence/polling-gen-profiles.csv), the center of the facing rings lies at x9244. From y6462 through y6560, 96/99 samples exceed 10 against flanks six pixels away, versus 46/99 at x9247. The ledger provisionally takes this return to PYWI on PHD_a3.

#### PH1 and the SA1 return

**A five-bit condition on the PH1 input.** The proposed circuit can respond to the single pattern `10101` in PH1, PH2, PH3, PH4, PH5 order. This depends on the output polarities and three tentative turns at PH1U. The pattern says nothing yet about the numerical significance or time order of the bits.

Each q denotes the corresponding buffered Y output, with PSTY serving as q4. Under the same read and capture assumptions used for PH2, the model gives

```
PH1_term    = q1 ? (q3 & q5) : (PH4_y & PSY_b)
PH1_product = PH1_term & ~q4 & ~q2 & PHC_d
PH1R_d      = (q1 & PH1_m) | PH1_product
q1_next     = ~PH1R_d
PHC_enable  = q1
PH4_en      = ~q1
```

With PHC_d high and PH1_m low, only `10101` drives PH1R_d high when either PH4_y or PSY_b is low. When both are high, `00000`, `00001`, `00100` and `00101` also drive it high. In this interpretation q1 selects which pair of signals matters. The [transistor check](src/audit.py) walks all 32 states with 1,024 settings of the ten remaining PH1 and PH2 inputs. A local check compares both starting q1 values for 256 settings of the other inputs. After capture, 121 settings force q1 high, 127 toggle it, five force it low and three preserve it.

**Control timing.** PH1X reaches PH4S and PH4O, while PH1Y reaches PHCO, PHET and PHDM. With PH1X driving PHFB, all 16 toggle settings in the isolated PH3 test with PHE_c fixed require q1 high. The [southern return](#southern-return-to-ph3) adds a separate way to toggle with q1 low. With PH4 feedback connected and PH4_t3 free, the 72 settings that invert PH3 independently of the old PH4 all require q1 low and q2 high. The earlier tests with both enables high therefore describe isolated subcircuits. The connected [switch test](tb.sv) loads all 32 seeds and applies 256 control words with three captures each, changing inputs while the clock is high. It checks the SA1 return, SW4, SN1, the common PHC result and all five registers. Both proposed feedback orderings pass 24,576 captures each. The test varies PH4_y and PSY_b independently, feeds PH1X to both PH1U and PH2Q and drives the three remaining PH2Q inputs together.

**Physical evidence.** The [pin ledger](ports.csv) uses the following native 50× coordinates. The [arm measurements](evidence/block-branches.csv) and [vertical spans](evidence/east-routes.csv) preserve the intermediate turns.

| Proposed connection | Traced locations | Evidence and limits |
| --- | --- | --- |
| PH1R clock and data | (24254,20634) to (24573,20633) on PH_clock. PH1I at (24042,21215) to (24046,20477), then (24145,20487) | Clock and data landmarks match at 0.966 and 0.915. Both metal scans show a gap immediately above the data turn. |
| SA1 controls | G from (23755,18271) to (23751,19995) and (23746,20346). J from (23709,18271) to (23700,20284) | The south legs below the pairs have strong metal support. Only 62.5% and 65.9% of the etched channel samples pass. Both joins remain tentative. |
| PH1X and PH1Y | X at (24719,19813) runs north to (24723,18588). Y at (24742,19906) runs north to SW4 at (24746,18759) and south to PHCO at (24735,20447) and PH1A at (24731,21308) | At the tentative SA1 crossing, a fixed etched column passes 212/304 rows. Allowing either x 8911 or 8912 gives 250/304, versus at most three for either flanking pair. |
| PH1U to PH1B | Shared contact (24258,20897). Lower inputs at (24731,20814), (24823,20838) and (24916,20860) | The [cell fit](evidence/east-cells.csv) favors a vertically reflected 04U2 AOI33 in all three views. The native seam lowers the whole-cell score to 0.570. The two halves separately score 0.883 and 0.709. Etched rows 7535, 7546 and 7552 support 129/130, 149/163 and 198/198 samples. The middle elbow is weak on native metal. |
| PH1B to PH1Q and PH1J | (24065,20936) to (24065,21013). The other three inputs turn at (24847,21045), (24755,21076) and (24685,21107) | These taps reach PSTX, PH2X and PHC_d respectively. The NAND4 and inverter share (24252,21121). The product runs from (24941,21164) to PH1A at (24942,21373). |

**The upper inputs.** Four arms approach three gate stripes. The western arm from PH2Q turns at (23976,20770) and steps from etched row 7519 to row 7524 at x 8678. All five samples on the step pass. The west and east arms then align on the third stripe, with 24/25 and 119/119 etched samples respectively. The join across the cell relies on the reflected 04U2 layout. The adjacent PH4_y arm at (23953,20725) ends earlier. At 20×, tracks x 8640 and 8632 pass 21/22 and 6/22 samples on rows 7500–7521.

| PH1U pin | Proposed route | Limits |
| --- | --- | --- |
| in1 | (23953,20725) north to (23963,18478), east under SW1, then north and east above SX1 to PH4A.in2 at (25386,18517) | The arm passes 48/48 samples on etched row 7502. The long route relies on a step near x 8822. Its source is uncertain. |
| in2 | (24593,20755) south to PHCT.in2 at (24592,21339) on PSY_b | All 191 raw 20× samples on x 8863 pass between rows 7500 and 7690. The etched arm passes 75/77. The turn scores only 0.688 near the seam. |
| in3 | PH1X at (24719,19813) south to (24708,20783), possibly continuing west to PH2Q.in1 | Raw x 8905 passes 358/360 samples. The turn matches at 0.899. The west connection is less certain than the return to PH1U. |

**Correction at SW1.** Only 6/34 samples pass along etched row 6672 immediately east of SW1, compared with 157/158 farther east. The latter wire steps down at x 8822 and continues beneath SW1 on row 6684 with 170/177 strong samples. The ledger now assigns the old turn (24954,18442) to the PH4_y route. SW1.in3 enters from (23823,18455) on the west, with 64/65 strong samples on row 6678 and a short offset toward row 6673. Its driver is open.

**Open questions.** The [proposed PH1_m driver](#phz-return-to-ph1) depends on a weak section of metal. The PHC_d connection to 01C1.lo is tentative. The 30 proposed sites in K24112_19886 leave three internal nodes unlocated. The master track at x 24270 passes 90.6% at 20× from y 20527 to 20457, falling to 40.3% farther north. The return at (24069,20021) also has a weak match of 0.685. Neither the internal feedback ordering nor the output phases are proven by the simulations.

#### PHZ return to PH1

**A candidate two-input selector.** When q1, q3, PSV_a and PSW_f are high and q2, q4 and q5 are low, the proposed PH1 data input follows PHZ_a with C1 high and PSW_e with C1 low. When q1 is low the entire PHZ path drops out. This prediction assumes complementary state outputs and C1 rails. The [channel traces](#northern-decoder-paths-to-ph1) suggest PS5I and PY7N as the two sources. The actual capture phase and whether the chip enters this state remain open.

**Placement and wires.** Twelve [cells](evidence/east-cells.csv) starting near x 24115 span y 21696–23022. All favor the assigned orientation over the flipped example in all three views. Six gates each feed an inverter. PHZA/Y chooses an input, PHZQ/L and PHZF/B form the lower branch, PHZT/K and PHZN/J form the upper branch and PHZM/I combine them. All 28 [external arms](evidence/block-branches.csv) have over 83% strong samples on 50× metal and over 84% on the etch.

**Two nearly aligned inputs.** PHZM at (24115,21776) matches the six-input 04M5 layout at 0.928, 0.865 and 0.697 versus 0.507, 0.352 and 0.250 flipped. Its west arm at (24067,21957) appears to take PHZ_top to input 2. The east arm at (24896,21958) appears to take PSV_a to input 6. The proposed p-side order is 1,6,3,4,5,2. Reversing the two arms changes PH1R_d for 704 of 16,384 input words. This tests the importance of the ordering but cannot resolve the buried contacts.

**Tentative return.** PHZI.out at (24044,21709) appears to join PH1_m at (24042,21572), then PH1A.in2 at (24042,21339). The [weak segment](evidence/east-routes.csv) passes only 38.3% and 25% of samples on the metal views. At etched x 8664, all 43 rows from 7810 through 7852 exceed the flanking brightness by more than ten levels. Moving the test three pixels either way gives only four and two hits. Continuing below the drain gives six of 55. This supports a continuous trace through the stain. A possible west tap near (24042,21582) has a weak contact score of 0.60 and remains unassigned.

| Signal and proposed source | Channel contact | First PHZ input | Other proposed loads |
| --- | --- | --- | --- |
| PHZ_a from PS5I | (23801,18271) | PHZA.in1 (23790,22908) | PZ6D.in1 |
| PSW_e from PY7N | (23847,18271) | PHZA.in3 (23836,22971) | PSWT.in1 |
| PSW_f from 01C3.lo | (24493,18275) | PHZQ.in1 (24480,22677) | PHHT.in1 and PSWT.in2 |

Each of the nine southbound segments has over 97% support on both metal scans. The proposed assignments depend on weaker segments across the channel. The proposed high C1 tap passes PHVF.in4 on its way to PHZA.in2. The low tap passes PHDU.in6 and PHZT.in3 before reaching PHZA.in4.

**Connected model.** Write h for C1_hi, d for PHC_d (proposed C1_lo) and a for PSV_a. The equations use the [three products of U and V](#three-products-of-u-and-v) with PSY_b = U & VX and PHV_or = V | UX | PH4_end | h.

```
choice  = (PHZ_a & h) | (PSW_e & d)
top     = q2 | q4 | (PSY_b & a & d)
bottom  = q2 | q4 | (PSW_f & q3 & choice)
PHZ_out = (~q3 & top) | (q2 & PHV_or) | (a & bottom)
PH1R_d  = PH1_product | (q1 & PHZ_out)
```

The [switch simulation](pair12-results.txt) and [transistor walk](src/audit.py) check 16,384 local words. Forcing PH1_m low changes PH1R_d in 2,670. The walk checks another 32,768 words with upstream logic and 65,536 with PH1 feedback and neighboring state outputs. In the last set the low substitution changes 22,912 words, all with q1 high. These are exhaustive static combinations for the stated models. They do not measure how often the circuit switches in service.

#### Shared zero detector for PJ and PK

The PHW circuit appears to combine the four PJ complementary outputs and the four PK data inputs. **Its result can change before PK captures a new value.** The most specific interpretation supported so far is a zero test across those signals. The scan does not establish a protocol meaning for it.

For lanes 4–7, let `j` and `k` be the four-bit PJ and PK outputs under the proposed polarities. Let `pulse` be the four PB outputs after the clock qualification in lane 6. The [device model](devices.csv) gives these settled values.

```
dk       = (k | pulse) & ~j
PHW_i    = ~(~j7 & ~j6 & ~j5 & ~j4)
PHW_nn   = ~(dk5 | dk6 | dk7)
PHW_en   = ~(dk4 | PHW_i)
PHW_y    = PHW_nn & PHW_en
PHW_x    = ~PHW_y
```

If any PJ bit is high, PHW_i is high and PHW_y must be low. Otherwise every PK data bit is the OR of its stored bit and its incoming pulse. Thus PHW_y is high only when PJ, PK and the qualified pulses are all zero. For example, with both banks clear, a lane 5 pulse alone should pull PHW_y low while PK still reads zero. Conversely, an asserted PJ bit can keep PHW_y low even when all PK inputs are zero.

**PK connections.** The [pin ledger](ports.csv) uses the existing PK feedback nets. Rechecking the two upper gate pairs against the reflected 02G24/25 stack gave the same input turns and shared contacts as PK5 and PK7. The [arm measurements](evidence/block-branches.csv) and [track measurements](evidence/east-routes.csv) preserve the branches and gaps.

| Net | Proposed path to detector | Main evidence or uncertainty |
| --- | --- | --- |
| PK4_d | PK4R D at (22486,24785) west to (22255,24785), then north to PHWE.in1 at (22251,22610) | The arm passes 78/78 etched samples on row 8970. Each north segment passes 99% or more of both metal samples. The line stops before y 22447. |
| PK5_d | PK5I at (22489,22047) west to (22210,22031), then south to PHWN.in1 at (22204,22478) | Both metal views support the entire vertical. The two short steps rely on etched rows 7973/7979 and 8139/8144. |
| PK6_d | PK6R D at (21591,24790) across to (21569,24789), then north to PHWN.in2 at (21563,22525) | The adjacent contacts are a tentative join. Etched row 8971 passes 12/12 samples, and x 7770 in raw metal passes 790/797. The gap to PHWX passes no native samples. |
| PK7_d | PK7I west turn at (21591,21898), opposite drain arm to (21976,21899), then south to PHWN.in3 at (21972,22556) | The bank layout supports a shared drain. The east leg passes 100% and 99.4%. The connection through the inverter is inferred from its layout. |

**PJ connections.** PHWQ at (22528,22534) appears to be a NAND4 with its output contact below the four series n devices. A second layout at (26130,10346) matches the full window at 0.802, 0.788 and 0.750 in native metal, raw 20× metal and the etched scan. Reversing that window scores 0.532, 0.493 and 0.480. The p bank also matches PH1Q. The output routing differs, so the transistor interpretation remains provisional.

| PHWQ input | Tap | Other end | Etched arm |
| --- | --- | --- | --- |
| PJ7_qn | (21949,22532) | PK7G.in1 at (21954,22055) | 198/199 on row 8164 after the step |
| PJ6_qn | (21948,22579) | PJ6R.lo at (21948,22843) | 210/213 on row 8175 |
| PJ5_qn | (22845,22612) | PK5G.in1 at (22847,22200) | 32/39 on row 8187 |
| PJ4_qn | (22844,22643) | PJ4R.lo at (22845,22844) | 34/39 on row 8197 |

All four legs pass at least 98% of sampled rows in both metal views. The short gaps between PJ7 and PJ6 and between PJ5 and PJ4 score zero in native metal. The eastern gap has some residual contrast at 20×. The proposed output at (22653,22673) reaches PHWE.in2 on etched rows 8203 and 8209.

**Gate chain.** PHWE exits at its west p drain (21594,22609) and reaches PHWT at (21593,22386). PHWN and PHWT share (21770,22441). The next contact at (21779,22353) is projected across a seam. A 57-pixel window scores 0.770 against the reflected A3/A4 junction versus 0.562 or less at either neighboring pitch. PHWK drives (21931,22318) and the wire runs north through PHWX at (21930,22272) to PHWI at (21930,22179). PHWX sends the opposite level north to (21575,18348), one track beside PHWJ. Its continuation remains open.

**Validation.** The [device audit](src/audit.py) traced both supply paths through the detector and all four PK feedback pairs for every combination of PJ, PK and qualified PB words. Exactly one of the 4,096 combinations raised PHW_y. In the [clocked simulation](tb.sv), 29 of 8,192 combinations distinguished this circuit from one sensing only the stored bits. Fifteen had a nonzero input with the column 01 clock low. Fourteen retained a nonzero input with the clock high and lane 6 suppressed. These checks validate consequences of the proposed wiring. They cannot establish the two uncertain contacts below.

**Possible source of PH4_y.** PHWI and PHWJ at (21638,22169) and (21638,22103) match the vertically reflected I3/W7 pair. The full pair scores 0.876 versus 0.478 upright in native metal. Both other scans favor the reflection. The shared contact at (21776,22155) matches at 0.933. The input at (21930,22179) runs south to (21930,22272) and has a visible break to the north. Walking the two inverter stages gives PHW_y equal to PHW_in for both levels.

The PHWJ output at (21545,22114) runs north to (21552,18416). Raw x 7759 passes all 1,331 samples. The arm turns east on etched row 6665 and reaches a pair at (22518,18271). The PH4_y track reaches another pair at (23962,18271). A horizontal wire from (22521,18147) to (23966,18150) passes 95.9% and 94.8% in the metal scans. Only 48.5% and 61.8% of the two short legs pass in the etched image. In rows 6573–6605, x 8107 passes 16/33 samples versus 21/33 at x 8103. In rows 6572–6605, x 8630 passes 21/34 versus 20/34 at x 8634. Each comparison uses the center minus the mean of the pixels two columns to either side, with a threshold of 10. The [route table](evidence/east-routes.csv) keeps those legs without a net assignment. The [generation ledger](evidence/polling-gen-feeds.csv) provisionally joins PHW_y to PH4_y using the independently measured crossings below.

A second [measurement](src/audit.py) excludes the rings and follows the visible centers instead of interpolating between the endpoints. Native x 22519 from y 18160 and x 23967 from y 18163 each pass 90/90 rows against a background ten pixels to each side. All four offsets by eleven pixels pass 0/90. At 20×, x 8108 from y 6551 and x 8631 from y 6550 pass 27/32 and 19/32 against a four-pixel background. The offsets by four pixels pass at most 1/32. The horizontal wire faces inward at both ends. The left and right contrast levels are 4 and 101 at the west turn and 98 and 4 at the east turn. The adjacent contact at (24015,18151) faces east with levels of 3 and 105. The metal traces favor the connection, but the etched scan does not cleanly distinguish the legs from nearby stripes.

**Prediction if the two contacts connect.** PHW_y would feed PH1U.in1 at (23953,20725) and PH4A.in2 at (25386,18517). The [switch test](tb.sv) drives the two inputs together for all 256 combinations of PJ outputs and PK data inputs in all 32 PH states. It sets PSY_b, PHC_d, PH4_z, PH4_step, PH4_t3 and PH4_s2 high, and PH1_m, PH4_outer and PH4_s3 low. PH4_x follows q4. Under those controls, both data inputs follow PHW_y whenever q1, q2 and q4 are low, regardless of q3 and q5. In the proposed inverted capture model, an incoming pulse with PJ and PK clear would then make both q1 and q4 high on capture. Whether the chip ever applies these controls together remains open.

### Northern data paths

The data wire of each northern block except EM4 reaches two adjacent contacts in the next slice down. The intervening layout matches EE2 between gates B and I in both metal scans and the etched scan. Across the nine other copies the minimum correlations are 0.74, 0.83 and 0.68 respectively. The vertically reflected controls score below 0.42. See the paired data contacts in [block branches](evidence/block-branches.csv) and the [vertical measurements](evidence/east-routes.csv).

For example, EE1R.d reaches (29061,12015) and (29108,12015) in EE2. The proposed EE2B NOR drain turns at (28906,11915) and runs down to (28907,12123), then east to (29015,12129). The EE2I inverter output loops from (28860,12208) through (28860,12153) to (28992,12146). These are three separate nets. The B assignment follows the west contact beside the reflected P drain and remains conditional. The short inner B segment has weak native contrast in some copies and stays outside the net assignment.

All ten B legs and nine I loops have support in both metal scans. EW2 lacks the usual I loop. Its direct path from (27361,12147) to (27362,12203) has 77% strong rows at 50× and 36% at 20×. The [later comparison](block-diagram.md#five-former-survey-gaps) traces the short outer return. The repeated geometry suggests a common function. The state simulation keeps D independent. A separate test exercises the XNOR hypothesis below.

**EM4 and the eleventh copy.** EE5 names the same layout at (28950,15948), found by matching the EE2 interior in the 20× metal scan. Its two contacts at (29059,15979) and (29104,15979) face a westward run that bends south near (28764,15971) and west again near (28764,16202). The latter arm approaches the EM4R.d landmark at (28109,16212). The final connection inside EM4 remains tentative.

In etched coordinates the bends are (10368,5778) and (10368,5862). The vertical leg has dark contrast above 15 levels in all 75 sampled rows. The two arms exceed the same threshold in over 95% of sampled columns. The four extensions past the bends score at most 12%. The upper-metal vertical test scores under 3% in both photographs. This supports a distinct buried route. In the EE5 elbow row of east-routes.csv each exposedTests entry lists the leg, fixed coordinate, sample start, exclusive end, median contrast and strong fraction.

**EE5 input gates.** Four more gates narrow down what can drive the last data block. Let W be the common input at (28787,15771), F the other NAND input at (28811,15924) and Z the proposed EM4X output that also feeds EE4A.in1. The Z trace continues from (28903,15530) to (28904,16194). Both metal views show over 97% strong rows. The [ledger](ports.csv) uses EE5_common, EE5_other and EE4_A_in1 respectively.

| Gate | Candidate function | Evidence |
|---|---|---|
| EE5L | ~W | I1 inverter with a 483-pixel run to EE5B.in2 |
| EE5H | ~(W & F) | F2 NAND with a 123-pixel shared input run from EE5L.in1 |
| EE5I | W & F | W3 inverter and a short bridge from EE5H, with a run toward the repeated layout |
| EE5B | W & ~Z | B1e NOR taking Z and the inverted W |

The [switch test](tb.sv) checks all eight W, F, Z combinations. The I output reaches the vicinity of (29012,16092). Only 53% and 42% of rows on the proposed B output approach pass the two metal tests. That final link stays open. A straight extension to east_bus_4 or SD4_parallel would cross gaps of at least 192 pixels. If both outputs eventually prove to be the parity inputs, W low forces them both low. XOR would then give zero and XNOR one, a useful distinction for checking reset behavior.

### Shared enable on eleven NOR gates

The proposed circuit has one control W and eleven individual X signals. EE5L inverts W. Each B gate therefore computes `~(X | ~W)`, or `W & ~X`. When W is low, all eleven outputs are low. When W is high, each passes the inverse of its own buffer output. The proposed source of W is column 02 inverter G36.

| Buffer outputs in order | NOR loads in order | Other identified loads |
|---|---|---|
| EE0X–EE3X | EE1B–EE4B | EE1X–EE3X also feed EE1A–EE3A |
| EM0X–EM3X | EM1B–EM4B | EM1X–EM3X also feed EM1A–EM3A |
| EW0X, EW1X | EW1B, EW2B | Both also reach PS3F and PS4G |
| EM4X | EE5B | EE4A |

The [vertical traces](evidence/east-routes.csv) labeled common NOR spine start at (28880,10469) and meet EE5L at (28880,15740). The existing extension ends at (28880,16223). Each of the four northern taps branches toward EE and EM. The first two also reach EW. In the exposedTests field the first horizontal window covers the EM–EE channel and the second covers EW–EM where present. At least 96% of the sampled columns show a dark run in the etched scan. The [arm measurements](evidence/block-branches.csv) identify each load. The EM and EW shared stripe coordinates mark the gate row, without assuming an additional via there.

The ten newly followed X runs have over 98% strong rows in both metal views. EE4B.in1 has a weak 20× horizontal arm, supported by the etched run at y 5407. The four newly modeled X inverters match the flipped W1 n-side strip in all three views, although the individual EE0X n-channel sample is weak. The proposed drivers are the corresponding upper control outputs.

The [tests](test-results.txt) walk a single asserted X through all eleven positions plus the all-zero case with W both low and high. A second check follows eleven transfer models through their X buffers to the NOR loads under both buffer assignments. The downstream data function is tested separately below.

### Column 02 to the eastern register bank

The [connection ledger](connections.csv) joins 02G36.out to EE5L.in1 and EE5H.in1 under `12/g36`. If this route is correct, the logic producing G36 controls all eleven NOR outputs and gates F through EE5H and EE5I.

* The [G36 input and output](../inputs/edge-check.csv) are on the same x coordinate. The metal traces break for 14 and 10 pixels between them. From the output at (23791,13349), eight [measured sections](evidence/east-routes.csv) run south to the middle of a group of three paired contacts at (23789,16423). Every section has over 94% strong rows in each metal view.
* The [W channel](evidence/channel-feeds.csv) bends at (23797,17152) and (28791,17155). Across its 4,994-pixel horizontal span, 98.1% and 95.5% of the sampled columns pass the contrast test. Both bends have stronger inward than outward arms. The eastern leg reaches (28787,16427) and then EE5H.in1 at (28786,15894). The existing short run continues to EE5L.in1.
* The weakest part is the western layer change. On the etched scan, the vertical leg at x 8569 has 79.7% strong rows versus 99.2% at x 10374 in the east. Several neighboring tracks run in parallel. The contact positions and bend directions support the assignment, but the photographs do not establish via depth.
* The proposed F input is `12/g69`. Both metal views show a 15-pixel break between G69.in1 and G69.out. From (23720,16275) the output continues to (23720,16421). The F-west segment turns at (23728,16850) and (24462,16850). Strong columns cover 96.4% and 93.3% in the two metal views.
* On the etched scan, the short horizontal segment from (8808,6087) to (8856,6087) has positive contrast above threshold in all 43 interior samples. The neighboring contact at (24494,16851) has a stronger arm to the right, opposite the F-west contact. The jog appears to pass above it. This handoff is tentative because the ends of the jog are obscured. The x 8856 leg leads to the long F segment from (24596,17062) to (28814,17062), then north to EE5H.in2 via (28810,16427).
* G08 also appears to cross the channel. From (23769,10955) it passes the G11 input and reaches (23766,16421). Its candidate bends are (23776,17131) and (28767,17130). A bright spot near (8559,4459) in the 20× metal view obscures about 37 native pixels along the approach. The 50× view is continuous there. The western etched leg is weaker than W, with about 73% strong rows. The eastern approach reaches (28764,16202), coincident with the EM4R.d bend. The lower trace turns west. The [narrow metal crest](evidence/polling-gen-overlaps.csv) supports a provisional continuation of G08 above EM4R.d to the ten AOI22 second inputs and the XOR. There is no visible via to EM4R.d.

The column 02 [testbench](tb.sv) drives W and F from the G36 and G69 switch outputs. It compares all eleven B outputs and EE5I against the independent [column 02 equations](hdl/combinational.sv) over 16,384 input words. All four W and F combinations occur. G36 enables the bank in 11,704 cases and `EE5I = G36 & G69` is high in 9,394. The X stimuli are correlated with those words. This tests the consequences of the proposed joins. The physical evidence comes from the scans.

**Function remains conditional.** [Data banks](evidence/data-banks.csv) records the five candidate gate stripes on each side per copy. The closest pair is at the top on P and bottom on N, consistent with series devices sharing diffusion. Coordinates are native pixels after local alignment. Each arm score compares a strip toward the rail with its flanks at the indicated offset from origin_y. A bright strip alone cannot establish electrical contact.

The local Sharp [XOR](../references/dmg/img/cells/xor_sch.png) and [XNOR](../references/dmg/img/cells/xnor_sch.png) schematics suggest two ten-switch candidates. The [audit](src/audit.py) tests both with gate order A B u B A. Here P and N denote the supplies, Y the proposed output, u the intermediate control, s a local junction and t a separate series node in each bank.

| Candidate | P diffusion | N diffusion | Y for 00, 01, 10, 11 |
|---|---|---|---|
| XNOR | PtYPuP | sYsNtu | 1, 0, 0, 1 |
| XOR | utPsYs | NuNYtN | 0, 1, 1, 0 |

The two strong outer P arms and the N arm after row three favor XNOR under these walks. The weak middle P supply approach and apparent link between (29037,12078) and (29133,12084) in EE2 still need explanation. Joining those two diffusion nodes leaves XNOR without a valid driven state for 00 and XOR without one for any input. Other transistor arrangements remain possible. The shared tables now include the conditional ABuBA XNOR model. Its two weakest input routes, EW2.I and EE5.B, remain isolated. The legacy register harness still injects data independently.

**Independent comparisons.** WC0–WC5 and WF0 label seven western comparison windows in data-banks.csv, outside the eastern circuit count. The six WC windows begin near x 11743 with a 448-pixel pitch. WF0 starts at (5343,16873). All 18 windows have the same close stripe pair on each side. The two halves of the apparent middle connection are bright in all three views even where the surrounding wires change. Each middle field compares a short horizontal strip with its two flanks. These separate measurements leave the electrical join unresolved. Several western rail comparisons differ from the eastern ones at 20×, especially WF0.

The audit also enumerates diffusion walks for the assumed A B u B A order. Each bank must contain its supply, Y and u, with a private series node in the tight gap. At most one other repeated junction is allowed, confined to one bank. Four walks give a driven parity result for all inputs. Two give each polarity. None has a common diffusion node after row two. If the apparent strap really joins those nodes, the assumed wiring family needs revision. The test does not establish that the cell performs parity.

### Candidate update rule for eleven positions

The strongest current hypothesis is an XNOR between the I and B outputs. The [testbench](tb.sv) retains a separate ten-switch model. It exercises all four input combinations at each position. The predicted data value depends on the shared G36 control.

| G36 | B | Proposed D for the ten ordinary positions | Proposed D for EM4R via EE5 |
|---|---|---|---|
| 0 | 0 | inverse of I | 1 |
| 1 | inverse of X | X XOR I | X XOR G69 |

With G36 high, I selects whether D copies or inverts the local X signal. Each of the eleven candidate D destinations is in the same position as the X buffer feeding its B gate. The audit checks this correspondence from the net assignments. All eleven X inputs now have a proposed route back to that block's control output. X polarity relative to stored state and the actual transfer on a clock edge remain open. The equations also assume the weak EW2 I and EE5 B approaches connect.

The open-loop northern switch test runs 4,096 patterns with D driven independently and 4,096 with the candidate XNOR outputs wired to the matching input switches. It checks all eleven master input nodes against a separate register-order calculation, including both assignments of the buffer signals. The transfer and feedback inputs remain external. This checks a path through the input switches, without demonstrating that data survives a clock transition.

**Physical test.** The previous middle measurements sampled two separate bright arms. The seam fields on the P rows of [data-banks.csv](evidence/data-banks.csv) add the intervening measurement for both banks. Values are native x and y of the weakest column's peak, left peak median, weakest peak, right peak median and nearby background median. The 20× coordinates are projected into the aligned native window. At each column from P x +29 through +52, take the brightest pixel from origin_y +168 through +185, then take the lowest such peak. Any continuous path inside the window must pass through a pixel at least that dim.

In all eleven eastern copies the weaker of the two arms exceeds that peak by at least 69.5 gray levels at 50× and 43 at 20×. The seven western copies show the same effect. Only eight of the eighteen etched views have a drop greater than 20. A bend, overlapping layers or an optical shadow could also cause this dip. The data weaken the case for a continuous bright strap but do not prove electrical separation.

**Electrical test.** The broader [search](src/audit.py) fixes the two outer P supplies and the N supply after row three. It tries every shared five-row order using both inputs and an internal drive u, counting input renamings once. It retains the private tight gaps and allows the extra junction s to span banks. Of 88 assignments with a unique driven result depending on both inputs, ten join the disputed nodes. Only two assignments change their valid truth table when any single switch is removed. Both use PtYPuP and sYsNtu, with orders ABuAB and ABuBA. Both give XNOR and require separate middle nodes. This ranking assumes every switch matters to static logic. Redundant devices, pass inputs, separate P and N gate orders or another internal control could change the result. The weak P supply after row three remains a specific check on this interpretation.

### Northern clocked feedback hypothesis

All eleven lower control banks have the same three-stripe order as the lower group in SD1. The primary P and N pitch comparison favors AOI21 over the other three reference families in each copy. All 22 lower supply probes exceed their local controls in both metal images. The etched P comparison for EE3 is negative and the etched EM2 N orientation is ambiguous. Both inverter references beat their reversed and displaced matches in the 50× image, but the weakest native correlation is only 0.334. The P inverter sites in EE2 and EW1 have weak contrast. See [bank fits](evidence/block-banks.csv) and [control stripes](evidence/block-controls.csv).

Ten lower gate arms start at the second measured contact on the same G or local control line as the corresponding upper gate. EM4 follows an offset from (27986,16095) east to x 28055 and north to y 16072. The contact at (28033,16072) previously associated with that arm is now assigned tentatively to J because its southward path leads to SD4 J. The [etched step](evidence/polling-gen-feeds.csv) connects EM4R.ctl_b to SD4G. The [arm measurements](evidence/block-branches.csv) mark this possible step separately. The second auxiliary branch depends on a short interval between two contacts. The 20× tests are continuous in all eleven copies, while the 50× result falls to 57% in EE3. EW0 has weak horizontal contrast at 20×.

The [internal probes](evidence/east-routes.csv) cover six segments per block. The sx leg, sense bend and two upper legs pass 80% strong rows in both views for all eleven. Only four lower uprights pass that test. For example, EE0's lower upright runs from (29101,10123) to (29101,10179), next to the proposed inverter row at y 10177–10178. The center tracks are too close to determine which node drives the inverter. These probes are unassigned and the register feedback joins exist only in the [testbench](tb.sv).

Let F(x) be auxiliary AND NOT(control AND x), using the appropriate control row. The slave feeds its upper control output back to the hold switches. In both master arrangements the low phase admits D and the high phase selects the master's return.

| Master arrangement | Transfer input | Master return | Eight forced bits after release high |
|---|---|---|---|
| REVERSE=0 | F(mx) | inverse of F(mx) | Retained |
| REVERSE=1 | inverse of mx | F(inverse of mx) | Complemented |

The two [clocked tests](test-results.txt) each run 64 rising-edge captures. Eight G/J pairs come from the modeled stage gates, with external tap values. Only the closed test assumes EM4’s lower control also receives SD4 G. The open-loop test independently varies that input. Unpaired positions use transparent control values after initialization. The test drives X from the inverted upper control, assumes the XNOR layout, holds ordinary AOI enables low and varies W and F at EE5. Here the EE5 input F is G69, distinct from the gate function above. Data changes during the high phase must leave the captured outputs unchanged. Both orderings pass. Loading across the rising edge and releasing while high separates their predictions. This is a potential hardware test, not a measured result on the chip. The scans have not settled the order or the clock polarity.

## A possible 16-stage shift path

Each R label refers to a long block. The strongest evidence is the repeated routing between output and data landmarks. The proposed order is **SD4 → SD3 → SD2 → SD1 → SC4 → SC3 → SC2 → SC1 → SB4 → SB3 → SB2 → SB1 → SA4 → SA3 → SA2 → SA1**. The first proposed input follows a track north to a pair of contacts around (28837,18276). [EIO1Y may supply that bit](#sd4-input-candidate). The last output still has local loads.

* In the [landmark comparisons](evidence/block-sites.csv), all 16 blocks match 01C1 at sites 1 (clock), 9 (data) and 31 (output) with native correlations above 0.84. Many middle sites match poorly. Role names here belong to the reference. The split alignment uses independent offsets at the two ends.
* Twelve short paths run from a data turn to the next row's shared tap. Six step sideways by one track. In the [route table](evidence/east-routes.csv), D-next stops at the bend in those six cases. The elbow scores compare that bend with the one at SD2. The remaining three paths run roughly 4,950 pixels each between columns. The entry segments record stitch offsets. The north break controls check the empty space above each turn. The weakest cross-column assignment is SC1 → SB4 because it relies on continuity across the SC1 output structure and the short SB4 branch has only one weak sample.
* The SC4 tap crosses a seam. The straight-line test scores 0.6923 and 0.5385 after resampling. In the original 20× metal scan the patch around (10142,8642) matches the complete SC1 bend at 0.9258. The proposed vertical leg has mean contrast 42.51 against 0.55 on the vacant lane. The assignment remains conditional.
* The [horizontal measurements](evidence/block-branches.csv) and eight clock spine segments suggest a shared line for SA/SB and another for SC/SD. Each branches to four pairs of clock landmarks. Several horizontal runs are weaker in the 20× scan. The proposed clock sources lie near (26716,19204) and (28186,19208). Both now appear to be driven from one line through matched buffer pairs.
* The H NAND output appears to reach two turns per block. In SD1 they are (28876,20036) and (28876,20393). An adjacent return at x 28899 spans y 20067–20331, then a short ambiguous interval precedes another turn at y 20362. A clear gap separates it from the candidate data turn at y 20524. SB, SC and SD show this short return. SA has a possible lower-layer route 36 pixels left of each block origin. Its 20× support is weak (0.29–0.61). The interior function, feedback polarity and effect of K are open.

### Inside the 16 blocks

The [bank measurements](evidence/block-banks.csv) compare seven sections of each block against 01C1, separately for P and N. Coordinates refer to the top left of each window in the 50× scan. The source fields locate the reference. Flip 2 reverses the rows. All 256 comparisons (including two references for the lower inverter) beat a shift of one gate pitch in either direction on the native photograph. The 16 copies share one design, so any shared misidentification can repeat throughout.

The strongest new match lies between the clock and output ends. In SD1 the proposed transfer gates flank (29007,20213). Across the 16 copies the median correlations for sites 19, 20 and 21 rise from 0.66, 0.45 and 0.51 to 0.92, 0.93 and 0.90 after local alignment. The [site table](evidence/block-sites.csv) preserves both fits. The local search uses a four-pixel radius around the P bank prediction. **Feedback site 18 fails in every copy** with scores of 0.08–0.17. Its reference name sn describes an open input in the test.

The proposed sx leg runs from (29023,20159) to (29023,20215) in SD1. Fifteen copies have a strong vertical segment in both metal images compared with adjacent tracks. SC3 is weak, especially at 20×. The outer leg is also weak at 20× in SB3 and SB4. The two upper legs recur near the three control rows. The [route table](evidence/east-routes.csv) leaves these segments unassigned until the turns and layer changes are resolved.

Each partial model includes two clock inverters, two pairs of transmission gates, a sense inverter, a possible inverter driven by K, a lower inverter, two proposed AOI21 gates and two output buffers. Nine projected N sites in the output buffers have weak metal contrast. In 29 of 32 output bank comparisons the opposite orientation scores higher. The placement alone cannot settle which buffer drives the neighboring stage.

The east_partial test drives mn, mf, sn, drive and lower_in externally. With the local phase low, mx selects data and sx selects sn. With it high, mx selects mf and sx selects mn. The test checks 2,048 vectors per output assignment, including propagation to the next data input. SWAP exchanges the two buffer controls. Both variants satisfy their respective equations. Neither result establishes the actual polarity, storage or shift behavior. The 32 H turns now have candidate gate stripes. The source and drain assignments depend on the AOI21 interpretation.

### Paired control rows

The [control measurements](evidence/block-controls.csv) locate two groups of three stripes per block. In SD1 the P stripes sit at x 29025 and 29017. From top to bottom the upper group has a possible feedback input, H and a possible inverted K. The lower group reverses that order. On the N side the upper H stripe is eight pixels higher than on the P side. The measurement table separates the projected stripe position from the local peak shift. The device_x and device_y fields locate the 192 proposed transistors. The P return device is displaced toward the rail relative to the stripe probe, based on the staggered contact pair.

Comparing the upper and lower windows within each block favors vertical reversal in 32 of 32 banks on native metal and etched silicon, and 31 of 32 on 20× metal. SB4 N is the exception. Each score is shared by the six stripe records for that bank. The P windows are 70 × 120 pixels and the N windows 48 × 120. SD1 defines the starting positions. Mirror scores compare the two ends of each block, so they also test a different relationship from similarity to SD1.

All 32 [H branches](evidence/block-branches.csv) exceed both neighboring rows in median native contrast. Their proposed source is the H NAND, with the same signal reaching both middle stripes. The possible second control starts at the K inverter drain near (29028,20323) in SD1 and turns at (28899,20331). Only 12 of its 48 horizontal probes beat both neighboring rows, including just one upper return. Keep the two return assignments provisional. The short interval to (28900,20362) and the weak 20× dogleg in SA limit confidence.

The lower inverter in SD1 has proposed sites at (28999,20493) and (29154,20493). Both 01C1 inverter references locate the same row within six pixels across both banks of all 16 blocks. Both beat their opposite orientation and one-pitch controls in native metal. The two references share design features. Only one pair per block enters the simulation. The open-loop test exposes lower_in and lower_out separately. The lower upright in the [route table](evidence/east-routes.csv) ends near the proposed gate. Resolving which side of that line connects to the three-stripe group would constrain the feedback direction.

### Feedback and shift test

The candidate circuit can shift a 16-bit word from SD4 toward SA1. It also accepts a parallel pattern in simulation. The proposed H and K drivers use the same parallel bit and three shared controls. The read input may come from EIO3Y. Select and allow remain open.

**Physical evidence.** The [audit](src/audit.py) compares the four gaps between the six P and N stripes with the earlier AOI21, OAI21, NAND3 and NOR3 templates. The search detects peaks across each bank without supplying individual gate positions. The gaps are typically 31 and 31 pixels on P, 22 and 31 on N. The closer N pair suggests two series devices without an intervening supply contact. The larger gap aligns with the proposed VSS branch. In the 50× SD1 upper bank, that branch is sampled at (29159,20045) against (29159,20018). All 64 supply probes beat their internal comparison points on both metal scans, and 62 do on the etched image. Brightness alone cannot establish electrical contact.

The primary probe favors AOI21 for all 30 complete groups. SC1 and SC2 have incomplete lower P profiles. Repeating six pixels to the right favors AOI21 in 28 groups including both of those. Three upper groups are incomplete and SD1 upper favors NAND3. Its alternate N profile picks up a peak at offset 73 near the supply feature at 70. Both profiles are retained in the [control table](evidence/block-controls.csv), in pixels from the window top after reversing the lower group. The shared templates and nearby profiles are correlated.

**Electrical hypothesis.** The N path puts the feedback input and H in series, in parallel with the presumed inverted K. The complementary P network puts the displaced return device in series with the parallel input and H devices. Each group would then implement `F(x) = K & ~(x & H)`. With H and K high the group inverts x. H low forces the output to K. K low alone forces zero. A three-input NAND with those inputs would instead force one whenever H is low.

The [feedback test](tb.sv) drives the surrounding gates through the proposed control buffers and parallel lanes, uses both clock buffers, and connects every stage output back to G and U. With REVERSE=0 the master computes `mn = F(mx)` and feeds back `mf = ~mn`. The slave computes `sn = F(~sx)`. With REVERSE=1 the master instead computes `mn = ~mx` and `mf = F(mn)`. These joins are hypotheses in the testbench. The [device list](devices.csv) keeps them separable.

All four combinations of master ordering and output wiring pass 80 rising-edge shifts each, including four patterns preset and released with the clock low. SWAP=0 passes each bit unchanged. SWAP=1 inverts each hop. A fifth preset held through a rising edge separates the master orderings. With REVERSE=0 the complementary outputs persist and the word survives release. With REVERSE=1 the two outputs agree during the high preset and the word complements on release. This is a prediction for a future trace, not a measured hardware response. Neither clock skew nor analog timing is simulated.

### Common clock candidate

The proposed path is `clock_feed → SA1P → SA1Q → clock_AB` with a parallel branch through SC1P and SC1Q to clock_CD. Each P/Q pair fits the two-inverter layout of 01I3 and 01W7. The center bridges at (26494,19170) and (27963,19169) score 0.9531 and 0.9354 against the 01 bridge. Both pairs preserve polarity in the switch test. The test drives one input, so it cannot establish that the physical line is shared.

The input turns at (26720,19147) and (27778,19147) run north to y 18875–18876. Both vertical legs score at least 98% strong rows in both metal images. Between them 45 of 46 horizontal samples are strong at 50× and 25 of 46 at 20×. A parallel line 29 pixels south also has high contrast. The endpoints and the visible gap between the SA1 input and output distinguish the proposed path. The contact at (26721,17526) may connect to EIO4Y through the following route.

**From the pad.** The [R2 crossing](evidence/channel-feeds.csv) runs east between (12326,4581) and (14606,4584) and reaches (14606,4759). Fourteen [vertical sections](evidence/east-routes.csv) reach (14599,17506). Each exceeds 92% strong rows in both views. The section immediately south falls below 6% in both. The west arm from the turn to (19737,17516) exceeds 99% in both views.

**Across the channel.** At the buried crossing the track is 23 native pixels below SB1_parallel on both sides, eight pixels below it in each 20× metal view and eight rows below it on the etch. The etched bridge at y 6338 passes 90.4% of samples. The arm from (20710,17520) to (26721,17526) passes 92.2% and 92.6% in the metal photographs. A stain near x 24000 hides 136 consecutive native samples and 53 lower magnification samples. A hidden turn there could invalidate the assignment. The buried leg to (26720,18276) passes 87.8% in the etched view. The adjacent PSQ step above this turn remains separate.

### SD4 input candidate

The SD4 track reaches a contact pair near (28837,18276). A one-pitch step under the wide horizontal crossing would put it on x 28861 above the crossing. In [east-routes](evidence/east-routes.csv), etchX, etchY and etchEnd are native etched pixels, with the last row excluded. The center exceeds the average of both edges by more than ten grayscale levels on 87% of the rows below the proposed step and 98% above. Continuing straight gives 15% above the step. The short horizontal link is only one probe wide. This supports a bend but leaves the buried contact uncertain.

Following that bend leads east at y 17616 and north near x 29284. Ten measured segments lead to (29280,10288), then a horizontal branch reaches (29677,10288). Two arms head toward the I/O circuitry beside [pad 26](../references/pif/reference-pads.png). The [pinout](../references/pif/pif-nus.html#Pinout) labels pin 26 N/C and the [adapter](../references/pif/adapter.pcb) leaves it unwired. The [four-channel comparison](#four-candidate-controller-channels) favors an alternative numbering that puts pin 16, controller 1 data, here. The proposed ext1 contact at (29627,10373) is on a different track. The candidate SD4 driver is [EIO1Y](#two-return-paths-per-pad). Its connection to the bond pad remains unknown.

**Corrected lower bend.** The earlier trace turned east at (29672,11174). That row begins on the next track near x 29695. The metal level in the gap at (29683,11174) is about 74 compared with 207 at (29683,11260). The 20× photo at (10694,4020) and (10694,4051) gives about 63 and 158. All four rotated copies preserve the gap. The trace now continues 85 pixels south to (29672,11259) before turning toward (29775,11259). The earlier row is a candidate gate strap. The etch does not independently resolve this junction. The [audit](src/audit.py) checks the gap, the continuation, both sides of the new bend and the path back to SD4R.d, including the uncertain buried step.

The audit checks the proposed chain against measured positions and ledger drivers. The surrounding gate test isolates R. The feedback test connects R to its neighbors. Follow the northern contacts to identify the parallel drivers and G and J loads. Trace the upstream feed and I/O cell before assigning an interface name.

## What changed

* In 01–02, the [paired model](pair12.sv) and ledger separate F4 input 2 onto u1033. The original 01 device table retains u1126 for comparison. The [routing landmarks](../inputs/landmarks.csv) show two possible contacts at X 24044 and 24137 near Y 16044. Both metal scans show the weaker eastern ring. This supports splitting the tracks locally. They could still connect elsewhere. Ten proposed shared controls are exercised together.
* In 03, the branch at (22930,13224) aligns with G14's input stripe. The output at (23233,13240) appears to drive G13 at (23233,13201). Two inversions would buffer a clock. R1 and R2 give a three-state sequence under a common capture edge. In [512 phase trials](evidence/phase-options.csv), only opposing R1 and R2 polarities entered state 11 under the chosen stimulus. This constrains a model intended to avoid 11, without determining physical polarity.
* In 04, R3's clock is now assigned to the east turn at (22814,13957). The [horizontal](evidence/state-horizontal.csv) and [vertical](evidence/state-vertical.csv) checks support the run to 03R5 at (22811,14812). The [narrow crests](evidence/polling-gen-overlaps.csv) over the [lower-layer branch](evidence/state-etch.csv) support a provisional clock join to 03G13.out.
* The candidate P line links 04M1, 04G07 and 04U2 between (22534,13462) and (22541,16314). Both spans score at least 99.7% in both metal scans, with gaps beyond the outer turns. The [horizontal probes](evidence/state-horizontal.csv) show no direct east arm at y 14622. The proposed 04R3 low output instead reaches the 04G07 arm locally from the N drain window near (22366,14623) to y 14651.
* The [etched measurements](evidence/state-etch.csv) compare both ends of all nine output buffers at fixed offsets from the last register section. At etched x 8054, rows 5298–5302 stay brighter than either flank four pixels away by at least 16.7 levels. Only 04R1 and 04R3 pass this N-side comparison. The 04R3 result survives three-pixel spacing but fails at five, and the 50× metal span has no strong rows. The link remains tentative. The similar 04R1 feature also leaves the polarity of its local 04G03 input worth checking.
* Twelve [switch trials](tb.sv) force P equal to Q with E high, using all three valid input phases. With f2 low the output stays XYZ. With f2 high, P = Q = 0 raises two outputs and P = Q = 1 raises none. The one-hot interpretation therefore depends on complementary signals during rotation. These results cannot identify the physical driver.
* [S1 and S2](evidence/polling-gen-feeds.csv) both return to f2. If P complements Q, C complements f2 and both registers capture together, 04R2 and 04R3 implement a reversible Johnson counter. U advances 00 → 10 → 11 → 01 → 00, W reverses and V holds. The enabled outputs select XYZ, ZXY, YZX and XYZ respectively. See [all twelve transitions](evidence/johnson.csv). The common clock remains provisional where it crosses f2.
* For 04U2, two of 4,140 candidate junction partitions under the chosen rail and output constraints drive complementary values with all six inputs active. The [observed bridges](evidence/custom-probes.csv) favor [one](evidence/u2-options.csv), also retained when [relaxing the first ground contact](evidence/u2-rail.csv). It gives an AOI33 followed by G18, producing the OR of two three-input products. [PHVD and PHUD](#two-candidate-state-returns-to-column-04) are candidate drivers of the two southern inputs. 04U1 has a conditional split-strip XOR model and a probable route to 04G04. Its output remains external in simulation.

## Evidence and limits

The [landmark table](../inputs/landmarks.csv) combines 306 register observations, 90 transistor bank probes and four routing observations. The audit checks the positions against cell windows and the spacing of the two proposed rings in each metal scan. It also checks the [original register markers](../inputs/core-sites.csv). The landmark count records observations, including repeated views. It is not a confidence score. The alternative F5 routing sites are alignment evidence, separate from the assigned terminal in the ledger.

[Devices](devices.csv) contains 284, 262, 242 and 222 proposed transistor sites for columns 01–04, plus 566 northeast, 432 southeast around the long blocks and 544 inside them, 44 below the western taps, 22 each in the northern selectors and R1 bank, 48 in EQ and ER plus 4 in the proposed SA1 tap buffer, 80 across ET, EU, EV and EZ and 16 in WD and WR, 40 in WM, 22 in WH, 8 in WX, 108 in MX, 42 in MB, 56 in MC, 64 in MD including the conditional readout, 4 in MF, 8 in MG, 206 in MH, 40 in MJ, 32 in MK including possible spares, 1,898 in ML, 24 in WJ, 4 in WK, 30 in WY, 18 in PG, 16 in PI, 16 in WT, 2 in PQI, 240 in PR0–PR9, 192 in PWR, 40 in PD, 24 in PF, 72 in PN, 120 in PL, 484 in PU and PV, 160 in PJ, 144 in PK, 18 in PB, 100 in PX, 272 in PY, 66 in PZ, 224 in PS, 24 in PWC, 228 in PWQ, 22 in PWS, 72 in PWL, 16 in PWT, 22 in WZ, 22 in WU, 20 in WV, 10 in WA, 16 in the eight WI pad stages, 60 in EIO, 968 in PH four in ZCI/ZCO and 40 in RIB plus 8 in RBI and 18 in RCK and 28 in MLRO plus 496 in [additional Joybus windows](evidence/joybus-sites.csv). Including Stages 3 and 4 the table has 10,612 rows, of which 208 are non-switch survey footprints. The [audit](audit.csv) checks layout competitors and [registration](evidence/registration.csv) against two metal scans and an etched scan. For 1,309 of 1,325 instances with both kinds of rival, the same-family example scored higher. Two exceptions are the [conditional terminal NANDs](#shared-control-above-the-sm5-rom) WVM and WVZ. [MLNC](#mh6-and-the-second-mj-control) uses a rotated geometric reference from the opposite family. The other thirteen use the conditional receiver layout (MLFO, PV1L, PV2L, PV4L, PV5L, PV8L, PU2L, PU6L, PU7L, PU8L, PU4Q, PU8Q and MXQ). The examples share templates and are not an independent validation set. Outside the additional Joybus survey, the metal checks flag 102 weak sites, including MLRCY_n1, MLHFY_n1, MLHAY_n1, MLSW_n1, MLS4R_m_load_n, MLS4R_buf_lo_n, MLY2L_outer_n, MLY4L_load_p, MLY5L_outer_n, MLY5L_inner_n, MLV3L_input_n, MLV4L_outer_n, MLG2R_buf_lo_n, MLG2Y_n1, MLG2A_p2, MLB4R_slave_inv_p, MLB4R_buf_hi_p, MLB4R_buf_hi_n, MLB4R_buf_lo_p, MLBJ_n1, MLBJ_n2, MLBK_n1, MLB0A_n4, MLJB_n5, MLJO_p1, MLJU_p1, MLJZ_n1, MLA3R_buf_hi_n, ML2R_master1_n, ML4R_s_hold_n, ML4R_s_load_n, MKP_n1, MKC_n1, MH3R_slave_inv_p, MH5R_buf_hi_n, MH2R_master_inv_p, MXL_p3, PWQ4R_s_hold_n, PWQ4R_s_load_n, PWQ4R_slave1_p, PWQ3R_slave2_p, 03G18_n1, PR8_buf_hi_n, PJ5R_master2_n, PB7Y_n1, PZ6B_n1, PS4B_n1, PSTJ_n1, PH4N_n3, PHCK_n1, PHGI_n1, PH5I_n1, PHKA_p1, PHLB_n1, PHVB_n1, PHZM_n1, PHZM_n5, PHZJ_n1, PHZB_n1, PYHD_p2, PHRI_n1 and PHBI_n1. A strong feature does not prove a transistor or its connectivity. The column 01 register layout is projected onto the other registers. Column 01 still has more independent circuit tracing.

The wider [layout search](evidence/family-native.csv) recovered 150 of 165 previously labeled non-register windows and 480 additional candidates. The [blind register search](evidence/die-registers.csv) found 58 passing candidates including the 12 in the original strips. The [targeted checks](evidence/registers.csv) include a further candidate under the bond wire. See [local markers](evidence/sites.csv) and [feedback spans](evidence/dual-loops.csv). These are search results only. The next physical checks are the remaining Joybus sources and loads, the f2 and clock returns, the unresolved local links and the paths leaving the strips.

## Reproduce

From the project root run `sh reconstruction/run.sh` with the local virtual environment, original scans and bundled Icarus installation. It rebuilds the regional data and checks the existing survey. To refresh the die survey first run `sh reconstruction/survey.sh` with djpeg available.

[Switch tests](test-results.txt) compare column 02 on 16,384 words and 03–04 on 65,536 main words with correlated auxiliary inputs. Each nine-register variant visits 384 states in 49,153 settled samples. The split variant exposes uncertain inputs and clocks separately. The joined variant connects f2 to S1, S2 and G04a, uses inverted r3 for G03 and shares the A edge. Both use complementary register outputs. [Paired 01–02 tests](pair12-results.txt) cover 32,768 settled points and all eight register states. These checks catch implementation differences between models sharing assumptions. They cannot resolve hidden contacts or establish hardware timing.
