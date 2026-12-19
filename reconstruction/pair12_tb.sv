module tb12;
 // Connected PV returns. Keep the two internal storage nodes of each
 // block independently driven so this tests routing without a phase model.
 reg [12:0] loop_word;
 wire phase=loop_word[12];
 wire [1:0] master=loop_word[11:10],slave=loop_word[9:8],held_input=loop_word[7:6];
 wire [1:0] bus_arm=loop_word[5:4],local_arm=loop_word[3:2];
 wire [1:0] sense_in,buffer_in,stored_copy,sample;
 reg use_local,use_controls,use_gv,pv_z;
 wire [4:0] pv_enable,pv_select,pv_active;
 mask_controls decode_pv(loop_word[1],loop_word[3],loop_word[2],{pv_z,4'b0},pv_enable,pv_select,pv_active);
 wire [12:0] received,from_l;
 mask_local localbank({1'b0,stored_copy,10'b0},use_controls ? pv_select : {loop_word[3],4'b0},use_gv ? pv_active : {loop_word[2],4'b0},from_l);
 phv_partial vloop(.clk(phase),.d(received[10]),.mf(held_input[0]),.mn(master[0]),.sn(slave[0]),
    .ctl_a(1'b0),.aux(1'b0),.ctl_b(1'b0),.drive(1'b0),.lower_in(1'b0),.hi(sense_in[0]),.mx(sample[0]));
 phu_partial uloop(.clk(phase),.d(received[11]),.mf(held_input[1]),.mn(master[1]),.sn(slave[1]),
    .ctl_a(1'b0),.aux(1'b0),.ctl_b(1'b0),.drive(1'b0),.lower_in(1'b0),.hi(sense_in[1]),.mx(sample[1]));
 phv_feed vbuf(.src(sense_in[0]),.upper(1'b0),.last(1'b0),.b(1'b0),.c1(1'b0),.en(buffer_in[0]),.buffered(stored_copy[0]));
 phu_feed ubuf(.src(sense_in[1]),.upper(1'b0),.second(buffer_in[1]),.buffered(stored_copy[1]));
 mask_receivers pv(.arm({bus_arm,2'b0}),.e1(use_controls ? pv_enable : {loop_word[1],4'b0}),.e2({5{loop_word[0]}}),
    .d({1'b0,stored_copy,10'b0}),.local_in(use_local ? from_l : {1'b0,local_arm,10'b0}),.y(received));
 wire [1:0] selected=phase ? master : slave;
 wire [1:0] forced=use_local ? (~bus_arm & {2{loop_word[2]}} & (selected | {2{loop_word[3]}}))
                             : ~(bus_arm|local_arm);
 wire allow_copy=&loop_word[1:0];
 wire [1:0] data_ref=forced | (allow_copy ? selected : 2'b00);
 wire [1:0] crossed=forced | (allow_copy ? {selected[0],selected[1]} : 2'b00);
 // The first shared track qualifies a hold only when the second is low.
 wire permit=loop_word[0] && (!pv_z || !(loop_word[1] || loop_word[3]));
 wire act_ref=use_gv ? (pv_z && (|loop_word[3:1])) : loop_word[2];
 wire [1:0] decoded_ref=(selected & {2{permit}}) |
    (~bus_arm & {2{act_ref}} & (loop_word[3] ? selected : 2'b11));
 integer distinguish;
 task check_pv;
 integer i;
 begin
   distinguish=0;use_controls=0;use_gv=0;pv_z=0;
   for(i=0;i<16384;i=i+1)begin
     {use_local,loop_word}=i[13:0];#3;
     if(buffer_in!==selected || stored_copy!==selected || received[11:10]!==data_ref ||
        sample!==(phase ? held_input : data_ref))$fatal(1,"PV feedback %b",loop_word);
     if(!use_local && received[11:10]!=crossed)distinguish=distinguish+1;
   end
   if(distinguish!=960)$fatal(1,"PV swapped pair comparison %d",distinguish);
   use_controls=1;
   for(i=0;i<32768;i=i+1)begin
     {use_gv,pv_z,loop_word}=i[14:0];#3;
     if(received[11:10]!==decoded_ref || sample!==(phase ? held_input : decoded_ref))
       $fatal(1,"PV shared controls %b %b",pv_z,loop_word);
   end
   $display("PASS PV6/7 shared control paths through PHVR and PHUR master inputs, 16384 split and 16384 with G/V");
   $display("PASS PHVR and PHUR via PV6 and PV7 with open and modeled local inputs, 8192 each, 960 distinguish crossed returns with open inputs");
 end
 endtask
 reg ck0,ck12,pq_in;
 reg [9:0] word,held;
 wire [9:0] pr_q,pr_qn;
 compact_bank pr(ck0,ck12,pq_in,word,pr_q,pr_qn);
 task check_bank;
 begin
   #3;
   if(pr_q!==held || pr_qn!==~held)
     $fatal(1,"Compact bank %h expected %b got %b / %b",word,held,pr_q,pr_qn);
 end
 endtask
 reg clk,ctl,d2;
 reg [5:0] ext;
 reg use_pad;
 reg [9:0] pad_gate;
 wire [9:0] pad_value;
 wire [3:0] read_copy;
 integer pad_changes;
 reg [4:0] pad_sense,pad_ctl;
 reg use_front,side_drive;
 wire side_n;
 integer front_changes;
 wire [9:0] first_stage;
 pad_inputs front_end(pad_sense,pad_ctl,side_drive,first_stage,side_n);
 pad_receivers eio(use_front ? first_stage : pad_gate,pad_value,read_copy);
 wire [5:0] pad_mux=use_pad ? {ext[5],pad_value[4:0]} : ext;
 // Keep independent pin tests and switch to the proposed drivers
 // for the connected sweep. The external word is in PHM5..PHM3 order.
 reg [5:0] select_stimulus;
 reg use_phm,phm_phase,phm_aux;
 reg [2:0] phm_ctl,phm_mn,phm_sn;
 wire [5:0] phm_lines;
 wire [2:0] pv_copy;
 phm_select phm(phm_phase,phm_aux,phm_mn,phm_sn,phm_ctl,
     phm_lines[5],phm_lines[4],phm_lines[3],phm_lines[2],phm_lines[1],phm_lines[0],pv_copy);
 wire s612,s635,s658,s681,s705,s728;
 assign {s612,s635,s658,s681,s705,s728}=use_phm ? phm_lines : select_stimulus;
 reg s4,s5,s6,s7;
 reg u963,u985,u1007,u1033,u1056,u1077,u1100,u1126,u1147,u1172;
 wire [5:0] tap,tap_r;
 wire [2:0] q,q_r;
 wire out_p,out_n,g08,g36,g69,g11,p,n,a,b,c,d;
 // Proposed column 01 to SN2B route. Keep the alternate data leg independent.
 wire [4:0] pick,wt,linked;
 reg [63:0] wt_seen;
 wire [5:0] wt_in={u963,s7,s6,s5,s4,tap[5]};
 west_tap isolated(wt_in,wt);
 // Only this instance assumes the short horizontal join.
 west_tap trial({wt_in[5:3],linked[0],wt_in[1:0]},linked);
 wire [5:0] active_taps={s612&s681&s705,s635&s681&s705,s612&s658&s728,
                         s635&s658&s728,s612&s681&s728,s635&s681&s728};
 reg [7:0] mux_seen;
 north_selectors joined({s5,tap[4],s4,3'b000},pick);
 pair12 dut(.ext(pad_mux),.*);
 // Test the possible PX5 side join here. The standalone sweep drives
 // its two ends independently. The untraced inputs are test stimuli.
 wire [8:0] px_controls={u1172,u1147,u1126,u1100,u1077,u1056,u1007,u985,u963};
 wire [3:0] px_source,px_pulse;
 wire px_other;
 reg [1:0] open_pins;
 reg [10:0] source_inputs;
 reg [3:0] common_inputs;
 wire [4:0] ext6;
 reg [5:0] py_in;
 wire py4,py7;
 wire py4_ref=py_in[3] | ~(py_in[4] | (|py_in[2:0]));
 wire py7_ref=py_in[3] | ~(py_in[5] | (|py_in[2:0]));
 paired_nor py(py_in[3:0],py_in[4],py_in[5],py4,py7,ext6[1]);
 wire en,copy_en,any_high,aux04,ualt;
 wire [3:1] terms;
 wire [4:0] first_loads;
 reg [31:0] control_seen;
 integer z,seed;
 reg [1023:0] feed_seen,state_seen,second_seen;
 reg [7:0] split_seen;
 // Exercise all ten inputs without assuming a feedback order. Use the
 // selected slave input as the independent reference for the west return.
 wire [9:0] state_word={z[8:0],source_inputs[10]};
 wire vcp,vcn,vmx,vsense,vupper,vlower,vlower_inv,valt;
 wire expected_en=state_word[9] ? state_word[6] : state_word[5];
 wire expected_upper=state_word[3] & (expected_en | ~state_word[4]);
 phv_partial vstate(state_word[9],state_word[8],state_word[7],state_word[6],state_word[5],
    state_word[4],state_word[3],vsense,vupper,vcp,vcn,vmx,state_word[2],
    state_word[1],state_word[0],vlower,vlower_inv);
 phv_feed feed(vsense,vupper,source_inputs[0],ualt,q_r[0],en,copy_en,any_high,valt);
 // The second state block shares the clock and auxiliary input.
 // Its feedback and middle controls are independent of the first.
 wire [9:0] uword={state_word[9],z[12:9],z[7],state_word[3],z[6],z[1:0]};
 wire ucp,ucn,umx,usense,uupper,ulower,ulower_inv,second,copy_second,split_step;
 wire expected_second=uword[9] ? uword[6] : uword[5];
 wire expected_uupper=uword[3] & (expected_second | ~uword[4]);
 phu_partial ustate(uword[9],uword[8],uword[7],uword[6],uword[5],
    uword[4],uword[3],usense,uupper,ucp,ucn,umx,uword[2],
    uword[1],uword[0],ulower,ulower_inv);
 phu_feed other_feed(usense,uupper,second,copy_second,ualt);
 phv1_loads first_fanout(terms[1],first_loads);
 phv_products decode_terms(en,valt,second,ualt,terms[1],terms[2],terms[3]);
 // The original lane below retains an independently driven PHV2_a as a rival.
 phv3_split separate(en,source_inputs[6],split_step);
 phv_aux column4(source_inputs[2],source_inputs[3],en,source_inputs[4],second,aux04);
 lane6_sources ps({en,second,source_inputs[8:0]},common_inputs,py_in[3],py_in[2],{py_in[1],1'bx},21'bx,ext6[0],ext6[2],ext6[3],ext6[4]);
 wire [4:0] s_ref={py_in[3] | ~source_inputs[8],
                   (|source_inputs[3:0]) | ~(|{common_inputs,source_inputs[7]}),
                   (|source_inputs[2:0]) | (source_inputs[3] & (source_inputs[4] | ~(|{common_inputs,source_inputs[6]}))),
                   ~py4_ref,expected_en&source_inputs[5]};
 wire inv6,back6;
 wire back_ref=q_r[0] ? (u1033 & u1077 & s_ref[2]) : (u1056 & s_ref[0] & s_ref[1]);
 wire side6=s_ref[3] & open_pins[0] & u1100 & u1172;
 wire north6=~(q_r[2] | u1172 | s_ref[4] | u1007 | u1100);
 wire local6=(side6 | north6) & q_r[0] & u1056 & u985;
 wire returned6=u1172 & u1100 & u963 & back_ref;
 reg [3:0] paths6,paths6_sb2;
 wire [3:0] isolated6={local6 & ~returned6 & side6,local6 & ~returned6 & north6,
                       ~local6 & returned6 & q_r[0],returned6 & ~q_r[0]};
 lane6_products pz(dut.a.c1_hi,dut.a.c1_lo,dut.a.c3_hi,u963,u985,u1007,u1033,u1056,u1077,u1100,u1172,
                   open_pins[0],ext6,back6,inv6);
 reg [63:0] py_seen;
 reg [3:0] px_seen,px_expected;
 eastern_decode px(clk,dut.a.c1_hi,dut.a.c1_lo,dut.a.c3_hi,px_controls,
                   py4,open_pins[0],open_pins[1],px_other,inv6,py7,px_other,px_source);
 // Challenge the proposed PX5 link with an independent high input.
 // Observe requests before PK retention and PJ clear can obscure them.
 wire [3:0] independent;
 reg saw56;
 eastern_decode split5(clk,dut.a.c1_hi,dut.a.c1_lo,dut.a.c3_hi,px_controls,
                       py4,open_pins[0],open_pins[1],1'b1,inv6,py7,,independent);
 south_feedback south(.clk(1'b0),.ctl(1'b0),.clk_k(1'b0),.mask(4'b0),.request(4'b0),
                      .source(px_source),.clk01(clk),.pulse(px_pulse));
 west_split reg_ref(.*,.q(q_r),.tap(tap_r),.out_p(p),.out_n(n));
 // Compare the full column 02 switch network with both polarities.
 // s6 and s7 remain independent stimuli for the unrelated WT test.
 wire [3:0] reversed;
 integer differences;
 column02 swapped(.s6(q_r[0]),.s7(~q_r[0]),.*,.g08(reversed[3]),.g36(reversed[2]),.g69(reversed[1]),.g11(reversed[0]));
 // Southern tap prediction. Hold q1,q4 low, q2 and both PHL product
 // inputs high. PHK_east high, PSV_g low. Vary q3 and q5 independently.
 wire q3_probe=s4, q5_probe=s5;
 wire product5,west5,d5;
 reg [7:0] south_seen,product_seen;
 // Isolate the same product at PH2, PH5 and the first lower PZ6 term.
 // q1=0, q2=q3=q5=1, q4=C1=0. Other PH2 terms are inactive.
 wire prod_q2,prod_nq2,prod_d2,prod_west,prod_d5,prod_back;
 // Isolate PHV3 in PH4, PHD and PHJ. Hold x, en, t3, PSX_a
 // and PSY_d high and competing terms low.
 // z sweeps every combination of the 12 branch inputs, q1
 // and PH1_product. Compare the stained join with an open cut.
 wire z_choice,z_top,z_bottom,z_out,z_join,z_cut,vx_j;
 phz_return z_stack(z[11:0],z_choice,z_top,z_bottom,z_out);
 ph1_return z_follow(z[12],z_out,z[13],z_join);
 ph1_return z_split(z[12],1'b0,z[13],z_cut);
 wire z_mux=(z[0]&z[1]) | (z[2]&z[3]);
 wire z_upper=z[6] | z[7] | (z[8]&z[9]&z[3]);
 wire z_lower=z[6] | z[7] | (z[4]&z[5]&z_mux);
 wire z_expect=(z[10]&z_upper) | (z[6]&z[11]) | (z[9]&z_lower);
 // PH1 selector sensitized with q1=q3=PSV_a=1, q2=q4=q5=0.
 // C3.lo gates the low branch. PS5 and PY7 use the same SB2.
 wire y7_local,ye_local,y7_n,y7_inv,ye_out,y5_out,y_choice,y_result,y_d;
 py_channel y_driver(z[10:0],y7_local,ye_local,y7_n,y7_inv,ye_out,y5_out);
 phz_return y_path({2'b00,1'b1,3'b000,1'b1,z[12],~z[11],y7_n,z[11],y5_out},y_choice,,,y_result);
 ph1_return y_capture(1'b1,y_result,1'b0,y_d);
 wire y_tail=|z[7:5];
 wire y_upper=~(z[4]|y_tail);
 wire y_lower=(|z[9:8]) & ~y_tail;
 wire y_enabled=~(|z[2:0]);
 wire y_e=~z[3] & (~y_enabled|y_upper);
 wire y_east=z[3] | (y_enabled&~y_lower);
 wire y_s5=z[3] | ~z[10];
 wire y_select=z[11] ? y_s5 : y_e;
 // Exercise both halves separately and together. Invert all nine
 // unshared X inputs on alternate sweeps to expose crossed returns.
 wire [8:0] x_stage=z[8:0]^{9{z[10]}};
 wire ret_y,ret_x,ret_left,ret_result;
 py_returns ret02({x_stage,z[9:0]},z[11],z[12],z[13],ret_y,ret_x,ret_left,ret_result);
 wire ry=~(&z[9:0]);
 wire rx=~(&{x_stage,z[9]});
 wire rleft=ry & z[11] & z[12];
 wire rout=rleft | (rx & z[13]);
 // Sweep nine Y and five X inverter inputs. Low asserts the line.
 wire [5:0] channel_data;
 wire chan_c=z[3]^z[8],chan_end=z[9]^z[4];
 paired_channel channel_dut(z[13:0],chan_c,chan_end,channel_data);
 wire chan_m2=(z[8:6]==0) && (z[10] || (z[9] && !(&{z[4],z[2:0]})));
 wire chan_m3=(&z[13:10]) && !(&z[5:0]);
 wire [5:0] channel_ref={chan_m2 & (chan_m3 | ~chan_end),~chan_m3 & (~chan_c | ~chan_m2),
                         ~chan_m3,chan_m3,~chan_m2,chan_m2};
 // Both clock values are visited for each z. Use the extra bit
 // as a free PSVA input for this combinational check.
 wire [5:0] fanout;
 ph1_fanout ph1_dut({clk,z[13:0]},fanout);
 wire nq1_local=~z[0];
 wire [5:0] fanout_ref=~{(z[12]&z[13])|(nq1_local&clk),
    nq1_local|(z[10]&z[11]),nq1_local&(|z[9:8]),
    (nq1_local&z[5])|(z[6]&z[7]),nq1_local|(|z[4:3]),nq1_local&(|z[2:1])};
 wire [6:0] ph2_data;
 ph2_fanout ph2_dut(z[12:0],ph2_data);
 wire nq2_local=~z[0];
 wire [6:0] ph2_expected={nq2_local&z[5]&z[6],z[0] ? z[12] : (z[3]&z[4]),
    ~((z[9]&z[10])|(nq2_local&z[11])),~(nq2_local|z[7]|z[8]),
    ~(nq2_local&z[5]&z[6]),~(nq2_local&z[3]&z[4]),~(nq2_local&z[1]&z[2])};
 wire [6:0] phc_data;
 phc_select phc_dut({clk,z[13:0]},phc_data);
 wire uv_one=z[5]&~z[6];
 wire state_c=~uv_one|z[8];
 wire pst_value=z[1] ? state_c : (~z[3]&~z[9]);
 wire phc_pair=uv_one & (z[1] ? (z[12]&z[13]&z[3]) : (z[8]&~z[7]&clk));
 wire phc_prod=pst_value&z[4]&z[2]&~z[7];
 wire phc_pass=~z[2]&(phc_pair|(z[3]&(z[1] ? z[10] : z[11])));
 wire [6:0] phc_expected={z[0]&(phc_prod|phc_pass),phc_pass,phc_prod,phc_pair,
                          pst_value,state_c|z[7],state_c};
 // Exercise the wired feedback, including simultaneous selections.
 reg qclk,qctl,qtip,qt;
 reg [1:0] qblock;
 reg [3:0] qsel,qold,qnext;
 reg [3:1] qext;
 wire [3:0] qword;
 wire [3:0] qdata;
 wire qx,qy;
 integer qi;
 pwq_state pwq_dut(qclk,qctl,qsel,qext,qtip,qt,qblock,qword,qdata,qx,qy);
 task check_pwq;
  input [3:0] state;
  reg flag;
  begin
   flag=!(|qblock) && (qt ? state[0] : !(|state[2:0]));
   if(qword!==state || qx!==flag || qy!==~flag)
    $fatal(1,"PWQ state/decode %d expected %b %b saw %b %b %b",qi,state,flag,qword,qx,qy);
  end
 endtask
 initial begin
  qclk=0;qctl=0;qsel=1;qext=7;qtip=0;qt=0;qblock=0;qi=0;#4;
  check_pwq(0);
  qctl=1;
  for(qi=0;qi<4096;qi=qi+1)begin
   // Load three bits and a one. Shift through Q0 to preload any word.
   qold=qi[3:0];qext=qold[2:0];qsel=1;#3;
   qclk=1;#3;check_pwq({qold[2:0],1'b1});
   qclk=0;qtip=qold[3];qsel=2;#3;
   qclk=1;#3;
   {qtip,qext,qsel}=qi[11:4];
   {qt,qblock}=qi[6:4];#3;
   qnext[0]=qsel[0] | (qsel[1] & qold[1]) | (qsel[2] & qold[0]);
   qnext[3:1]=({3{qsel[0]}} & qext[3:1]) | ({3{qsel[1]}} & {qtip,qold[3:2]})
              | ({3{qsel[2]}} & qold[3:1]) | ({3{qsel[3]}} & qold[2:0]);
   check_pwq(qold);
   if(qdata!==qnext)$fatal(1,"PWQ data %d %b %b",qi,qdata,qnext);
   qclk=0;#3;check_pwq(qold);
   qclk=1;#3;check_pwq(qnext);
   qclk=0;#3;
  end
  qctl=0;#3;check_pwq(0);
  $display("PASS PWQ shared clear, boundary load and shift, 4096 state, external, tip and select combinations through PWC");
 end
 // Treat Q4 as the physical high terminal. The candidate routes use
 // the low terminals for both shifts across the Q3/Q4 boundary.
 reg fclk,fctl,fy,fa,fb;
 reg [3:1] fx;
 reg [3:0] fs;
 reg [4:0] fold,fnext;
 wire [4:0] fq,fd;
 integer fi,fj;
 pwq_five five(fclk,fctl,fs,fx,fy,fa,fb,fq,fd);
 initial begin
  fclk=0;fctl=0;fs=0;fx=0;fy=0;fa=0;fb=0;#4;
  if(fq!==0)$fatal(1,"PWQ five clear");
  fctl=1;
  for(fi=0;fi<1024;fi=fi+1)begin
   fold=fi[4:0];
   // Load Q1..4 then shift toward Q0 to set any five-bit state.
   fs=1;fx=fold[2:0];fy=1;fa=~fold[3];#3;fclk=1;#3;
   if(fq!=={~fold[3],fold[2:0],1'b1})$fatal(1,"PWQ preload %d",fi);
   fclk=0;fs=2;fy=0;fb=fold[4];#3;fclk=1;#3;
   fs=fi[8:5];fy=fi[9];
   for(fj=0;fj<32;fj=fj+1)begin
    {fx,fa,fb}=fj^fi[4:0];#3;
    fnext={fy & fa,4'b0000};
    if(fs[0])fnext[3:0]={fx,1'b1};
    if(fs[1])fnext=fnext | {fb,~fold[4],fold[3:1]};
    if(fs[2])fnext=fnext | fold;
    if(fs[3])fnext=fnext | {~fold[3],fold[2:0],1'b0};
    if(fq!==fold || fd!==fnext)$fatal(1,"PWQ five %d %d Q %b/%b D %b/%b",fi,fj,fq,fold,fd,fnext);
   end
   fclk=0;#3;
   if(fq!==fold)$fatal(1,"PWQ five hold %d",fi);
   fclk=1;#3;
   if(fq!==fnext)$fatal(1,"PWQ five capture %d",fi);
   fclk=0;#3;
  end
  fctl=0;#3;
  if(fq!==0)$fatal(1,"PWQ five final clear");
  $display("PASS PWQ fifth candidate, complemented shifts, 32768 data cases, 1024 captures");
 end
 // Connected mode controls. Keep the two PWC outputs separate.
 reg [9:0] mode_in;
 wire [3:0] mode_sel,mode_q,mode_d;
 wire mode_y,mode_p,mode_n,mode_xout,mode_yout;
 reg mode_clk,mode_ctl,mode_tip,phase_bit,mode_flag;
 reg [3:1] mode_ext;
 reg [3:0] mode_old,mode_next,mode_expected;
 reg [15:0] mode_seen;
 integer mi;
 pws_modes controls(mode_in,mode_sel,mode_y,mode_p,mode_n);
 // Keep the tip-cut test and exercise both provisional inputs in
 // parallel. I is also the input to PWSA, so hold excludes a Y load.
 reg [4:0] link_old,link_next;
 reg link_sense;
 wire link_parallel;
 wire [4:0] link_q,link_d;
 integer link_holds,link_shifts;
 pwq_east east_source(link_sense,link_parallel);
 reg [14:0] load_x;
 reg [4:1] load_ref;
 reg [15:0] load_seen;
 wire [4:1] load_data,load_copy;
 wire load_y;
 pwq_loads loads_dut(load_x,mode_in[0],load_data,load_copy,load_y);
 pwq_five pwq_joined(mode_clk,mode_ctl,mode_sel,load_data[3:1],load_y,mode_in[2],link_parallel,link_q,link_d);
 pwq_state controlled(mode_clk,mode_ctl,mode_sel,mode_ext,mode_tip,mode_in[0],2'b00,mode_q,mode_d,mode_xout,mode_yout);
 initial begin
  load_x=0;load_seen=0;link_old=0;link_sense=0;link_holds=0;link_shifts=0;
  mode_clk=0;mode_ctl=0;mode_in=0;mode_ext=0;mode_tip=0;mode_seen=0;mode_old=0;#4;
  mode_ctl=1;
  for(mi=0;mi<4096;mi=mi+1)begin
   load_x[14:9]=(mi*1037+mi/7+73)>>5;
   load_x[8:0]={mi[2:0],mi[8:3]} ^ {3{mi[11:9]}};
   link_sense=mi[10];
   mode_in=(mi*349+195)&1023;
   {mode_ext,mode_tip}=(mi*7+mi/13)&15;#3;
   phase_bit=(mode_in[4]?mode_in[6]:mode_in[5]) && !(|mode_in[9:7]);
   mode_expected={phase_bit && !mode_in[0],!phase_bit && !mode_in[2],
                  phase_bit && !mode_in[1],mode_in[1] && mode_in[2]};
   if(mode_p!==phase_bit || mode_n!==~phase_bit || mode_sel!==mode_expected ||
      mode_y!==!(mode_in[0]|mode_in[3]))$fatal(1,"PWS control %h %b",mode_in,mode_sel);
   mode_seen[mode_sel]=1;
   mode_next=0;
   if(mode_expected[0])mode_next=mode_next | {mode_ext,1'b1};
   if(mode_expected[1])mode_next=mode_next | {mode_tip,mode_old[3:1]};
   if(mode_expected[2])mode_next=mode_next | mode_old;
   if(mode_expected[3])mode_next=mode_next | {mode_old[2:0],1'b0};
   load_ref[1]=|(load_x[2:0]&load_x[5:3]);
   load_ref[2]=|(load_x[2:0]&load_x[8:6]);
   load_ref[3]=|(load_x[2:0]&load_x[11:9]);
   load_ref[4]=|(load_x[2:0]&load_x[14:12]);
   link_next={mode_in[2] && !(mode_in[0]|load_ref[4]),4'b0000};
   if(load_data!==load_ref || load_copy!==load_ref || load_y!==!(mode_in[0]|load_ref[4]))$fatal(1,"PWL mismatch %h",load_x);
   if(mode_expected[0])link_next[3:0]={load_ref[3:1],1'b1};
   if(mode_expected==1)load_seen[link_next[4:1]]=1;
   if(mode_expected[1])link_next=link_next | {~link_sense,~link_old[4],link_old[3:1]};
   if(mode_expected[2])begin
    link_next=link_next | link_old;
    if(link_d!==link_old)$fatal(1,"PWQ shared I hold %d",mi);
    link_holds=link_holds+1;
   end
   if(mode_expected[3])link_next=link_next | {~link_old[3],link_old[2:0],1'b0};
   if(mode_expected==2)begin
    if(link_d[4]!==~link_sense)$fatal(1,"PWQ east input %d",mi);
    link_shifts=link_shifts+1;
   end
   if(link_parallel!==~link_sense || link_q!==link_old || link_d!==link_next)$fatal(1,"PWQ links %d",mi);
   if(mode_q!==mode_old || mode_d!==mode_next)$fatal(1,"PWS D %d",mi);
   mode_clk=1;#3;
   mode_flag=mode_in[0]?mode_next[0]:!(|mode_next[2:0]);
   if(mode_q!==mode_next || mode_xout!==mode_flag || mode_yout!==~mode_flag)$fatal(1,"PWS capture %d",mi);
   if(link_q!==link_next)$fatal(1,"PWQ links capture %d",mi);
   link_old=link_next;
   mode_old=mode_next;mode_clk=0;#3;
  end
  if(load_seen!==16'hffff)$fatal(1,"PWL capture coverage %b",load_seen);
  $display("PASS PWL four selectors, copies and PWSD, all 16 isolated PWQ loads");
  if(!link_holds || !link_shifts)$fatal(1,"PWQ link coverage");
  $display("PASS PWQ shared I and EW1Y, 4096 cycles, %0d holds and %0d isolated east shifts",link_holds,link_shifts);
  if(mode_seen!==16'h0717)$fatal(1,"PWS mode coverage %h",mode_seen);
  $display("PASS 01D3 and F5 through PWS, PWQ state and both PWC outputs, 4096 cycles, seven control words");
 end
 wire [8:0] pwc_data;
 pwc_decode pwc_dut(z[11:0],pwc_data);
 wire pwc_gate=~|z[5:4];
 wire pwc_flag=pwc_gate && (z[3:0]==0 || (z[3] && z[0]));
 wire pwc_5=z[7] & (pwc_flag|z[9]);
 wire pwc_7=z[6] & ~pwc_flag & z[10];
 wire pwc_3=z[11] | (~z[6] & (z[7]|z[8])) | pwc_5 | pwc_7;
 wire [8:0] pwc_expected={pwc_3,pwc_7,pwc_5,~pwc_flag,pwc_flag,~pwc_flag,z[0]&z[3],~|z[3:0],pwc_gate};
 wire [5:0] lane5_seen;
 lane5_state lane5_dut(z[12:0],lane5_seen);
 wire branch_or=z[0]|z[11]|z[12];
 wire [5:0] lane5_ref={branch_or|z[1],branch_or,z[1]&~(z[0]|z[9]|z[10]),
                      &z[2:0],~(z[0]&(&z[8:6])),~(z[0]|(|z[5:3]))};
 wire phase_b,phase_c,phase_first,phase_e,phase_a;
 phase_paths phase_dut(z[12:0],phase_b,phase_c,phase_first,phase_e,phase_a);
 wire bypass_ref=z[2] & z[9] & (z[7] | z[10] | (&z[12:11]));
 wire phase_left=z[2] | (&z[4:3]);
 wire phase_right=&z[7:5];
 wire phase_ref=z[0] & (z[1] ? phase_right : phase_left);
 // Sweep ten Y and four X inverter inputs with varying side gates.
 wire [7:0] west_data;
 wire [6:0] west_side=z[6:0]^z[13:7];
 pyw_decode west_chain(z[13:0],west_side,west_data);
 wire west_b=z[9] && z[8:0]!=9'h1ff;
 wire west_v=z[9] && {z[8:4],z[2:0]}!=8'hff;
 wire west_m=z[13:10]==4'hf && z[5:0]!=6'h3f;
 wire [7:0] west_expected={~(west_side[5]|(west_side[6]&~west_m)),
    ~(west_m|(&west_side[4:3])),~(west_b&west_side[2]),~(west_b&(&west_side[1:0])),
    ~west_m,west_m,west_v,west_b};
 wire mix_t,mix_n,mix_v,mix_i;
 mixed_decode mix(z[9:0],mix_t,mix_n,mix_v,mix_i);
 // Code positions count upward for high X outputs and low Y outputs.
 wire [9:0] mixed_word={~z[9:6],z[5:4],~z[3],z[2:0]};
 wire mixed_high=mixed_word >= 10'd969;
 wire third5,fourth5,fifth5,inv5,inv_y,inv_x;
 // EE0-3, EM3-0, EW0-1 X inverters and EW1Y. PS3 and PS4
 // reductions remain free controls in this isolated switch test.
 wire [3:0] ps_side=z[3:0]^z[13:10];
 wire ps_r,ps_k;
 ps5_decode chain5(z[12:0],ret_y,ret_x,ps_side,third5,fourth5,fifth5,inv5,inv_y,inv_x,ps_r,ps_k);
 // The proposed order is an encoding for checking the decoder.
 // The scans do not yet establish numerical significance.
 wire [9:0] xs5=~z[9:0];
 wire [9:0] packed_x={xs5[9:4],xs5[0],xs5[1],xs5[2],xs5[3]};
 wire exp3=packed_x >= (z[11] ? 10'd96 : 10'd64);
 wire exp4=(packed_x >= 10'd64) | ~z[12];
 wire exp5=({~z[10],packed_x[8:0]} >= 10'd413);
 // Independently count the enabled EE5I terms in the column 02
 // equations for each return pair, with complementary C1 signals.
 wire ret_f,ret_w;
 column02 ret_ref(z[0],z[1],~z[2],z[2],z[3],z[4],z[5],z[6],z[7],z[8],z[9],z[10],z[11],z[12],ret_f,,ret_w,);
 integer active02[0:3];
 // Four EE X stages and EM3X drive the two reductions.
 wire x4_local,x_mid,x4,x7,x_ew2;
 py_x_decode x_driver(z[11:0],x4_local,x_mid,x4,x7,x_ew2);
 wire x_all=&z[8:4];
 wire x_block7=z[9] | ~(&{z[8],z[5:4]});
 wire x_block4=x_block7 | ~(&z[7:6]);
 wire x4_ref=z[3] | (y_enabled & x_block4);
 wire x7_ref=z[3] | (y_enabled & x_block7);

 // Use the existing column 01 transistors, SB2 and lane 6 sources.
 // Compare the adjacent s4 line as the alternate enable for PHZQ.
 wire common_e,common_y,common_s5,reg_out,reg_d;
 py_channel shared_decoder({source_inputs[8],common_inputs[1:0],source_inputs[4],z[6:4],py_in[3:0]},
                          ,,common_e,,common_y,common_s5);
 phz_return reg_path({2'b00,1'b1,3'b000,1'b1,dut.a.c3_lo,dut.a.c1_lo,common_e,
                      dut.a.c1_hi,ext6[4]},,,,reg_out);
 ph1_return reg_capture(1'b1,reg_out,1'b0,reg_d);
 wire common_tail=source_inputs[4] | (|z[6:5]);
 wire common_e_ref=~py_in[3] & ((|py_in[2:0]) | ~(common_tail | z[4]));
 wire py_selected=q_r[0] ? s_ref[4] : common_e_ref;
 integer s4_diff;
 reg [7:0] linked_seen;
 integer z_changes;
 // Suppress PHJA's first product and isolate PHJO.in2.
 phj_bottom vx_pair(1'b1,1'b1,{3'b000,valt,2'b00},vx_j);
 wire prod_d4,prod_vd,prod_j;
 ph4_data prod4({9'b000000001,ps.w_PHV3_y,7'b0010001},1'b0,prod_d4);
 phd_control prodd({ps.w_PHV3_y,7'b0,1'b1,6'b0},,,prod_vd);
 phj_bottom prodj(1'b1,1'b0,{5'b0,ps.w_PHV3_y},prod_j);
 ph2_io prod2(1'b0,1'b1,{1'b1,ext6[0],2'b11,3'b000},prod_q2,prod_nq2,prod_d2);
 phl_west prod_l(1'b0,1'b1,prod_q2,1'b1,1'b0,1'b1,1'b0,1'b1,ext6[0],prod_west);
 ph5_data prod5(1'b0,1'b1,1'b0,prod_q2,prod_west,prod_d5);
 lane6_products prod6(1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,
                      {3'b0,1'b1,ext6[0]},prod_back,);
 phk_previous k5(1'b0,1'b1,~q3_probe,q5_probe,~q5_probe,dut.c1_return,1'b0,1'b0,q[0],1'b1,product5);
 phl_west l5(1'b0,1'b1,1'b1,q3_probe,~q5_probe,dut.c1_return,1'b0,1'b1,1'b1,west5);
 ph5_data next5(1'b0,1'b1,product5,1'b1,west5,d5);
 column02 comb_ref(.s6(~q_r[0]),.s7(q_r[0]),.*,.g08(a),.g36(b),.g69(c),.g11(d));
 reg [7:0] seen;
 wire [14:0] got={tap,q,out_p,out_n,g08,g36,g69,g11};
 wire [14:0] expected={tap_r,q_r,p,n,a,b,c,d};
 task check;
 begin
 #3;
 if(got!==expected || ^got===1'bx)$fatal(1,"pair12 %d got %b expected %b",z,got,expected);
 if(dut.a.c1_lo!==~q_r[0])$fatal(1,"01C1 complementary output %d",z);
 if(q_r[0] && u1172 && {g08,g11}!==2'b10)$fatal(1,"C1 upper decode");
 if(reversed!={a,b,c,d})differences=differences+1;
 if(~d5!==(q_r[0] ? (q3_probe | ~q5_probe) : ~q3_probe))$fatal(1,"C1 southern prediction");
 south_seen[{q_r[0],q3_probe,q5_probe}]=1;
 if({py7,py4}!=={py7_ref,py4_ref})$fatal(1,"PY dual NOR mismatch %b",py_in);
 if({z_choice,z_top,z_bottom,z_out}!=={z_mux,z_upper,z_lower,z_expect})
    $fatal(1,"PHZ stack %h",z);
 if(z_join!==(z[13]|(z_expect&z[12])) || z_cut!==z[13] || vx_j!==~expected_upper)
    $fatal(1,"PHZ or PHJO return %h",z);
 if(channel_data!==channel_ref)$fatal(1,"paired channels %h got %b expected %b",z,channel_data,channel_ref);
 if(pwc_data!==pwc_expected)$fatal(1,"04G04 to SW3 %h %b %b",z[11:0],pwc_data,pwc_expected);
 if(lane5_seen!==lane5_ref)$fatal(1,"lane 5 to PH4 %h %b %b",z[12:0],lane5_seen,lane5_ref);
 if(phc_data!==phc_expected)$fatal(1,"PST selector to PHCJ %h %b %b",{clk,z[13:0]},phc_data,phc_expected);
 if(ph2_data!==ph2_expected)$fatal(1,"PH2X through PSTN %h %b %b",z[12:0],ph2_data,ph2_expected);
 if(fanout!==fanout_ref)$fatal(1,"PH1X through PSVA %h %b %b",{clk,z[13:0]},fanout,fanout_ref);
 if({phase_b,phase_c,phase_first,phase_e,phase_a}!==
    {~z[1]&phase_left,z[1]&phase_right,phase_ref,bypass_ref,z[8]&(phase_ref|bypass_ref)})
    $fatal(1,"PH3 select %h",z);
 if(west_data!==west_expected)$fatal(1,"western channel %h got %h expected %h",z,west_data,west_expected);
 if({mix_t,mix_n,mix_v,mix_i}!=={(mixed_word[5:0]>=6'd9),mixed_high,~mixed_high,mixed_high})
    $fatal(1,"mixed X/Y chain %b",mixed_word);
 if({ps_r,ps_k}!=={ps_side[0]&~exp3,(&ps_side[3:1])&~exp3})
    $fatal(1,"PS3 complement to PHR and PHK %h",z);
 if({third5,fourth5,fifth5,inv5,inv_y,inv_x}!=={exp3,exp4,exp5,~exp5,~ry,~rx})
    $fatal(1,"X bank through PS3/4/5 and three inverter taps %h",z);
 if({ret_y,ret_x,ret_left,ret_result}!=={ry,rx,rleft,rout})$fatal(1,"PYN/PYX to 02G56 %h",z);
 if({x4_local,x_mid,x4,x7,x_ew2}!=={~x_block4,x_all,x4_ref,x7_ref,(~z[10]|z[11])} ||
    (x7 && !x4))$fatal(1,"X inputs to PY4, PY7, PYM or EW2 %h",z);
 if({y7_local,ye_local,y7_n,y7_inv,ye_out,y5_out,y_choice,y_d}!==
    {y_upper,y_lower,y_e,~y_e,y_east,y_s5,y_select,z[12]&y_select})
    $fatal(1,"PY7/PYE/PS5 channel to PH1 %h",z);
 if(common_s5!==ext6[4] || common_e!==common_e_ref || dut.a.c3_lo!==~q_r[2] ||
    reg_d!==(~q_r[2]&py_selected))$fatal(1,"C3.lo and C1 to PH1 %h",z);
 if(py_in[3] && (common_y!==1'b1 || reg_d!==(q_r[0]&~q_r[2])))$fatal(1,"SB2 PH1 restriction");
 linked_seen[{q_r[2],q_r[0],py_in[3]}]=1;
 if(reg_d!=(ext6[3]&py_selected))s4_diff=s4_diff+1;
 if(z_join!=z_cut)z_changes=z_changes+1;
 if({prod_d2,prod_d5,prod_back}!=={3{s_ref[0]}} ||
    {prod_d4,prod_vd,prod_j}!=={3{expected_en&expected_second}})$fatal(1,"PHV shared product %d",z);
 if({vcp,vcn,vmx,vsense,vupper,valt,vlower,vlower_inv}!==
    {state_word[9],~state_word[9],(state_word[9] ? state_word[7] : state_word[8]),
     ~expected_en,expected_upper,~expected_upper,(state_word[3]&~(state_word[1]&state_word[2])),~state_word[0]})
    $fatal(1,"PHVR transfer or controls %b",state_word);
 state_seen[state_word]=1;
 if({ucp,ucn,umx,usense,uupper,ualt,ulower,ulower_inv,second,copy_second}!==
    {uword[9],~uword[9],(uword[9] ? uword[7] : uword[8]),~expected_second,expected_uupper,~expected_uupper,
     (uword[3]&~(uword[1]&uword[2])),~uword[0],expected_second,expected_second})
    $fatal(1,"PHUR transfer or controls %b",uword);
 second_seen[uword]=1;
 control_seen[{expected_en,expected_second,state_word[3],state_word[4],uword[4]}]=1;
 if(terms!=={expected_second&expected_en,~expected_uupper&expected_en,expected_second&~expected_upper})
    $fatal(1,"PHV selector mismatch %b %b",state_word,uword);
 if(first_loads!=={5{~expected_second|expected_upper}})
    $fatal(1,"PHV1 shared PSY_b input %b",first_loads);
 if((terms[2]^ext6[0])!==(expected_en&(~expected_uupper^source_inputs[5])))
    $fatal(1,"PHV2 alternate versus split");
 if(state_word[3] && state_word[4] && uword[4] &&
    {terms,1'b0}!==((4'b0001 << {expected_en,expected_second}) & 4'b1110))
    $fatal(1,"PHV conditional decode");
 if((split_step^ps.w_PHV3_y)!==(expected_en&(source_inputs[6]^expected_second)))
    $fatal(1,"PHV3 channel split");
 split_seen[{expected_en,expected_second,source_inputs[6]}]=1;
 if({en,copy_en}!=={2{expected_en}} ||
    any_high!==(q_r[0] | source_inputs[0] | ~expected_uupper | expected_en) ||
    aux04!==(source_inputs[2] ? (source_inputs[3]&expected_en) : (source_inputs[4]&expected_second)))
   $fatal(1,"PHV feed or 04U2 mismatch %d",z);
 feed_seen[{q_r[0],expected_en,expected_second,source_inputs[6:0]}]=1;
 product_seen[{expected_en,expected_second,source_inputs[5]}]=1;
 if(ext6!==s_ref)$fatal(1,"Lane 6 source mismatch %b %b %b",source_inputs,ext6,s_ref);
 py_seen[py_in]=1;
 px_expected[0]=~(u1147|u1126|u1056|u963|py4_ref|q_r[0]);
 px_expected[1]=~(open_pins[0]|u1126) &
   (q_r[0] ? ~(u1147|u1056|u963|u1007) : ~(u1172|u1077|open_pins[1]|u985));
 px_expected[2]=local6 | returned6;
 if(back6!==back_ref || inv6!==~px_expected[2])$fatal(1,"PZ6 product mismatch %d",z);
 if(py_in[3] && ({ext6[1],ext6[4]}!==2'b01 || (!q_r[0] && back6!==0)))
   $fatal(1,"SB2 did not suppress the expected lane 6 inputs %d",z);
 if(!clk)begin
   paths6=paths6 | isolated6;
   if(py_in[3])paths6_sb2=paths6_sb2 | isolated6;
 end
 px_expected[3]=~(u1077|u1172|u1100|u1007) &
   ((u985 & (q_r[2] | (py7_ref & ~q_r[0]))) | (u963 & q_r[0]));
 if(px_pulse!==(clk ? 4'b0 : px_expected))$fatal(1,"01 to PX to PB %d",z);
 if(px_pulse[2] && (px_pulse[0] || px_pulse[1]))$fatal(1,"Joined 4/6 or 5/6 overlap %d",z);
 if(!clk && independent[2] && independent[0])$fatal(1,"Split 4/6 overlap %d",z);
 if(!clk && independent[2:1]==2'b11 && px_pulse[2:1]==2'b10)saw56=1;
 px_seen=px_seen | px_pulse;
 if(tap!==(active_taps & {6{q[1]}}))$fatal(1,"tap decode mismatch");
 if(pick[4]!==~tap[4] || pick[3]!==(s4 ? ~s5 : (q[1]&s635&s681&s705)))
   $fatal(1,"tap5 to SN2 mismatch at %h",z);
 mux_seen[{s4,s5,tap[4]}]=1;
 if(wt!=={~(u963|s7),s4|~s6,s4|~s5,~s4,~tap[5]} ||
    linked!=={~(u963|s7),s4|~s6,s4|(q[1]&s612&s681&s705),~s4,~tap[5]})
    $fatal(1,"tap6 bank mismatch at %h",z);
 wt_seen[wt_in]=1;
 seen[q]=1;
 end
 endtask
 initial begin
 use_pad=0;pad_changes=0;pad_gate=0;use_front=0;front_changes=0;
 use_phm=0;
 s4_diff=0;linked_seen=0;z_changes=0;control_seen=0;second_seen=0;split_seen=0;state_seen=0;feed_seen=0;product_seen=0;differences=0;south_seen=0;wt_seen=0;mux_seen=0;seed=674;clk=0;ctl=0;seen=0;px_seen=0;py_seen=0;paths6=0;paths6_sb2=0;saw56=0;
 for(z=0;z<4;z=z+1)active02[z]=0;
 for(z=0;z<16384;z=z+1)begin
 {s4,s5,s6,s7,u963,u985,u1007,u1033,u1056,u1077,u1100,u1126,u1147,u1172}=(z*10177+39)&16383;
 {d2,ext,select_stimulus}=$random(seed);
 {py_in,open_pins}=(z*13+z/19)&255;
 source_inputs=$random(seed);
 common_inputs=z[3:0];
 ctl=z%59!=0;check;clk=~clk;check;
 if(z<8192)active02[z[1:0]]=active02[z[1:0]]+(ret_f & ret_w);
 end
 if(active02[0]!==1440 || active02[1]!==1335 || active02[2]!==920 || active02[3]!==865)
    $fatal(1,"EE5I control counts");
 $display("PASS EE5I high for 1440, 1335, 920, 865 of 2048 controls at (s4,s5) = 00, 10, 01, 11");
 if(!(&wt_seen))$fatal(1,"missing WT combinations %h",wt_seen);
 $display("PASS proposed tap6 inverter and four neighbors, 64 input words, separate and linked A1");
 if(!(&mux_seen))$fatal(1,"missing SN2 combinations %b",mux_seen);
 $display("PASS proposed tap5 to SN2B, all eight selector combinations");
 if(!(&seen))$fatal(1,"states %b",seen);
 $display("PASS 01-02 ten shared controls, 32768 settled points, all eight register states");
 if(z_changes==0)$fatal(1,"PHZ cut never differs");
 if(s4_diff==0 || !(&linked_seen))$fatal(1,"C3.lo competing enable");
 $display("PASS C1/C3 and SB2 through PHZ, s4 substitution differs at %0d of 32768 points",s4_diff);
 $display("PASS 04G04 via PWC to SW3, SW5 and SW7, 4096 words");
 $display("PASS PH4_end to lane 5, lane 6, SW7, PH4U and PHT, 8192 words");
 $display("PASS PH2 through both PST inputs to PHCJ, 32768 words");
 $display("PASS PH2X through PSTN to five gates, PST selector and PH3 bypass, 8192 words");
 $display("PASS PH1X through PSVA to six gates, 32768 words");
 $display("PASS two channel pairs to PH4M and PHDA, 16384 words and PH3 selection with PHV3 bypass through PHE_a, 8192 words");
 $display("PASS western decoder, two PSQ taps and four channel loads, 16384 input words");
 $display("PASS mixed X/Y decoder and both inverter taps, 1024 words at thresholds 9 and 969");
 $display("PASS PS3-5 thresholds 64/96/413, EW1Y, two free reductions, three inverted taps and PS3 complement to PH3/PH5, 8192 words");
 $display("PASS PYN/PYX through 02G53-56, 16384 patterned words with shared EW1Y");
 $display("PASS five X inverters to PY4, PY7 and PYM, separate EW1I to EW2N, 4096 words");
 $display("PASS PY7 and PYE decoders, PS5 and sensitized PH1, all 8192 words");
 $display("PASS VX through PHJO, PHZ and PH1 all 16384 input words, %0d differ with PH1_m tied low",z_changes/2);
 if(!(&control_seen))$fatal(1,"PHV controls missing %h",control_seen);
 $display("PASS PHV1/2/3, five PSY_b loads and PHVF with both alternate outputs, all 32 sense and control words");
 if(!(&second_seen))$fatal(1,"PHUR input coverage");
 if(!(&split_seen))$fatal(1,"PHV3 split cases %b",split_seen);
 $display("PASS PHUR open feedback, 1024 combinations, all eight PHV3 joined and split cases");
 if(!(&state_seen))$fatal(1,"PHVR coverage");
 $display("PASS PHVR open feedback, both control inputs independent, all 1024 combinations");
 if(!(&feed_seen))$fatal(1,"PHV feed missing combinations");
 $display("PASS PHVD and PHUD to column 04 auxiliary output, PHV copy, C1 OR and two products, all 1024 combinations");
 if(!(&product_seen))$fatal(1,"PHV coverage");
 $display("PASS PHV2 to PH2, PH5 and PZ6 and PHV3 to PH4, PHD and PHJ, all eight input words");
 if(!(&south_seen) || differences==0)$fatal(1,"C1 test coverage");
 $display("PASS C1 to 02, reversed polarity changes outputs at %0d of 32768 points, all eight C1/q3/q5 southern cases",differences);
 if(px_seen!==4'hf)$fatal(1,"PX inactive lanes %b",px_seen);
 if(!(&py_seen))$fatal(1,"PY missing input words %h",py_seen);
 if(paths6!==15)$fatal(1,"Missing lane 6 path %b",paths6);
 if(paths6_sb2!==4'b1010)$fatal(1,"Unexpected lane 6 paths with SB2 high %b",paths6_sb2);
 $display("PASS SB2 high leaves only PZ6A and the second lower group active in isolation");
 if(!saw56)$fatal(1,"PX5 split did not distinguish lane 5/6 overlap");
 $display("PASS simultaneous lane 5/6 requests observed with PX5I input independent and excluded with proposed join");
 $display("PASS all 64 PY inputs, all four PZ6 paths, column 01 state and ten controls through PX and PB, tentative PX5 join, 32768 settled points");
 // Exercise the return tree independently of register capture and tap enable.
 for(z=0;z<4096;z=z+1)begin : test_returns
   reg [5:0] active,returns;
   {select_stimulus,ext}=z[11:0];#1;
   active={s612&s681&s705,s635&s681&s705,s612&s658&s728,
           s635&s658&s728,s612&s681&s728,s635&s681&s728};
   returns=active & ~ext;
   #3;
   if({dut.a.ret6,dut.a.ret5,dut.a.ret4,dut.a.ret3,dut.a.ret2,dut.a.ret1}!==returns ||
      dut.a.a1!==~(|returns[2:0]) || dut.a.a2!==~(|returns[5:3]) ||
      dut.a.d1!== (|returns)) $fatal(1,"Return path mismatch at %h",z);
 end
 $display("PASS 01 six return inputs and six selects, 4096 patterns through D1");
 // Treat the three PHM state pairs and their controls as open
 // inputs. Compute the expected match bit-by-bit in channel order.
 use_phm=1;
 for(z=0;z<16384;z=z+1)begin : test_phm
   reg [2:0] val,x;
   reg [5:0] chosen;
   integer row;
   {phm_phase,phm_aux,phm_ctl,val,ext}=z[13:0];
   phm_mn=phm_phase ? val : ~val;
   phm_sn=~phm_mn;
   x=~{3{phm_aux}} | (~val & phm_ctl);
   for(row=0;row<6;row=row+1)
     chosen[row]=(row[0] ? val[2] : x[2]) & (row[1] ? val[1] : x[1]) & (row[2] ? val[0] : x[0]);
   #3;
   if(pv_copy!==val || {s612,s658,s705}!==val || {s635,s681,s728}!==x ||
      {dut.a.dec6,dut.a.dec5,dut.a.dec4,dut.a.dec3,dut.a.dec2,dut.a.dec1}!==~chosen ||
      dut.a.d1!== (|(chosen & ~ext)) || tap!==(chosen & {6{q[1]}}))
     $fatal(1,"PHM to column 01 mismatch at %h",z);
   if(phm_aux && &phm_ctl && chosen!==(6'b1 << {val[0],val[1],val[2]}))
     $fatal(1,"PHM select order %b",val);
 end
 // Exercise the five X inputs through PHM and column 01. If X and
 // Y were one net, the selected channel could not distinguish them.
 use_pad=1;phm_phase=1;phm_ctl=7;phm_aux=1;ext[5]=0;
 for(z=0;z<8192;z=z+1)begin : test_pad
   reg [2:0] index;
   reg expected;
   index=z[2:0];pad_gate=z[12:3];
   phm_mn={index[0],index[1],index[2]};phm_sn=~phm_mn;
   expected=(index<5) ? pad_gate[index] : (index==5);
   #3;
   if(pad_value!==~pad_gate || read_copy!=={4{pad_gate[7]}} || dut.a.d1!==expected)
     $fatal(1,"Pad receiver mismatch %h",z);
   if(index<5 && pad_gate[index]!=pad_gate[index+5])pad_changes=pad_changes+1;
 end
 if(pad_changes!=2560)$fatal(1,"Pad receiver rival count");
 $display("PASS EIO five paired paths through PHM, D1 and four read loads, 8192 settings, 2560 distinguish swapped paths");
 // Drive the five physical sense candidates. The shared WT wire and
 // five controls are independent of these contacts. Check both forced
 // levels and the alternative assignment of the p and n banks.
 use_front=1;
 for(z=0;z<16384;z=z+1)begin : test_front
   reg [2:0] index;
   reg [4:0] x_value,y_value;
   reg expected,reverse_x;
   {side_drive,pad_ctl,pad_sense,index}=z[13:0];
   phm_mn={index[0],index[1],index[2]};phm_sn=~phm_mn;
   x_value=pad_sense | {5{side_drive}};
   y_value=pad_sense & pad_ctl;
   expected=(index<5) ? ~x_value[index] : (index==5);
   reverse_x=(index<5) ? ~(pad_sense[index]&side_drive) : (index==5);
   #3;
   if(pad_value!=={y_value,x_value} || read_copy!=={4{~y_value[2]}} ||
      dut.a.d1!==expected || side_n!==~side_drive)
     $fatal(1,"Shared pad input mismatch %h",z);
   if(dut.a.d1!=reverse_x)front_changes=front_changes+1;
   if(index<5 && !side_drive && pad_ctl[index] && pad_value[index]!=pad_value[index+5])
     $fatal(1,"Two transparent returns disagree %h",z);
 end
 if(front_changes!=5120)$fatal(1,"Pad polarity rival count");
 $display("PASS EIO common sense and WTJ, five controls through PHM/D1, 16384 settings, 5120 distinguish reversed supply order");
 use_front=0;
 use_pad=0;
 use_phm=0;
 $display("PASS PHM3-5 D/X to six column 01 decoders, taps and D1, 16384 settled points");
 check_pv;
 // Initialize PR7 low before its first rising edge. Separate clock groups
 // and change every data input during hold, including PR7's data.
 ck0=0;ck12=0;pq_in=1;word=0;#3;
 ck0=1;ck12=1;pq_in=0;#3;
 pq_in=1;word[7]=1;#3;pq_in=0;held=word;check_bank;
 for(z=0;z<1024;z=z+1)begin
   ck0=0;ck12=0;pq_in=1;check_bank;
   word=(z*397+71)&1023;check_bank;
   ck0=1;held[0]=word[0];check_bank;
   ck12=1;held[2:1]=word[2:1];check_bank;
   if(!held[7] && word[7])held[6:3]=word[6:3];
   held[9:7]=word[9:7];pq_in=0;check_bank;
   word=~word;check_bank;
 end
 $display("PASS compact register hypothesis, 1024 words, separate clocks, PR7 rising capture and hold");
 end
endmodule
// Conditional transfer experiment. Sequence the three phases and
// the PWQ clock externally. Their relative timing remains unresolved.
module tbPWQReturn;
 tbPWTiming shared_timing();
 reg north,clk,ctl,t,h,i,phase;
 reg [1:0] pointer;
 reg inhibit;
 wire [2:0] xyz,phases;
 wire [2:0] choose={xyz[0],xyz[1],xyz[2]};
 // With F2 clear, the write phases have the same ordering as X,Y,Z.
 // The three PWL enables tap those signals ahead of the rotation.
 mos34 decoder(.r({4'b0,pointer}),.f(3'b000),.p(1'b1),.g03_in(inhibit),
  .t(t),.h(h),.i(i),.s1(1'b0),.s2(1'b0),.u1(1'b0),.lane930(1'b0),
  .ci(1'b0),.g04a(1'b0),.a2(1'b0),.b2(1'b0),.xyz(xyz),.rot(phases));
 reg [3:0] src,expected;
 wire [3:0] pd,sel,b,c,bn,cn;
 wire [9:0] q,qn;
 wire [4:1] data,copy;
 wire [4:0] state,next_q;
 wire y,from_z,p,n;
 reg [4:0] serial;
 integer j,step,lane;
 compact_sources drivers(~src,src,t,h,pd);
 compact_bank compact(1'b0,1'b0,north,{phases,pd,3'b000},q,qn);
 pwq_banks words(q[9],q[8],pd,b,c,bn,cn);
 pwq_loads feeds({q[3],c[0],b[0],q[4],c[1],b[1],q[5],c[2],b[2],q[6],c[3],b[3],choose},t,data,copy,y);
 pws_modes controls({4'b0000,phase,1'b0,data[4],i,h,t},sel,from_z,p,n);
 pwq_five receiver(clk,ctl,sel,data[3:1],from_z,i,1'b0,state,next_q);
 initial begin
  clk=0;ctl=0;north=1;pointer=0;src=0;t=0;h=1;i=1;phase=0;inhibit=1;#4;
  north=0;#4;ctl=1;
  for(j=0;j<4096;j=j+1)begin
   t=0;h=1;i=1;phase=0;
   north=1;inhibit=0;pointer=0;src=j[3:0];#4;north=0;#4;
   if(b!==j[3:0] || (j>0 && {q[6:3],c}!==((j-1)>>4)))$fatal(1,"PR9 capture %d",j);
   north=1;pointer=1;src=j[7:4];#4;north=0;#4;
   if({c,b}!==j[7:0] || (j>0 && q[6:3]!==((j-1)>>8)))$fatal(1,"PR8 capture %d",j);
   north=1;pointer=2;src=j[11:8];#4;north=0;#4;
   src=~src;#4;
   if(pd!==~j[11:8] || {q[6:3],c,b}!==j[11:0] || {qn[6:3],cn,bn}!==~j[11:0])$fatal(1,"bank hold %d",j);
   for(lane=0;lane<4;lane=lane+1)begin
    t=0;h=1;i=1;phase=0;pointer=lane;
    expected=lane==3 ? j[7:4]|j[11:8] : j>>(4*lane);#4;
    if(sel!==1 || y!==from_z || {q[6:3],c,b}!==j[11:0])$fatal(1,"bank select %d %d",j,lane);
    clk=1;#4;
    if(state!=={~expected[0],expected[1],expected[2],expected[3],1'b1})$fatal(1,"PWQ parallel %d %d %b",j,lane,state);
    serial=state[0];
    clk=0;t=1;h=0;i=0;phase=1;#4;
    for(step=0;step<4;step=step+1)begin
     if(sel!==2)$fatal(1,"PWQ shift mode %b",sel);
     clk=1;#4;serial={serial[3:0],state[0]};clk=0;#4;
    end
    if(serial!=={1'b1,expected})$fatal(1,"PWQ serial %d %d %b",j,lane,serial);
   end
  end
  $display("PASS 03 pointer and 04 writes through PD, three banks and PWQ, 4096 contents x 4 codes including D OR PR, Q0 gives 1 then bits 6,5,4,3");
 end
endmodule
// Hold the pointer fixed across a write so a change of bank cannot
// masquerade as an edge reversal. The column 03/04 clock is separate.
module tbPWTiming;
 // C3 and PK use the two modeled clock paths. PJ has its own clock.
 reg [1:0] wa_in;
 reg [5:0] wc_in;
 wire wa_n,wa_ctl,wa_inv,wa_copy;
 reg use_pad;
 wire pad_a,south_a,south_b,mid_a,mid_b;
 reg use_outer;
 south_inputs bottom(wa_in[0],wc_in[4],mid_a,mid_b,south_a,south_b);
 pad_source pad_driver(wa_in[0],pad_a);
 wa_control wa_driver(use_outer ? south_a : use_pad ? pad_a : wa_in[0],wa_in[1],wa_n,wa_ctl,wa_inv,wa_copy);
 reg [2:0] wc_d;
 reg wc_j;
 wire wc_clk,wc_k;
 wire [2:0] wc_q;
 wire [3:0] wc_buf;
 west_qualifier wc_source({wc_in[5:3],wa_ctl,wc_in[1:0]},,,,,wc_clk,,wc_k);
 common_control wc(wa_ctl,wc_clk,wc_j,wc_k,wc_d,wc_q,wc_buf);
 initial begin : test_wc
  integer word,phase,clamp,differences;
  reg expected,other;
  differences=0;
  use_outer=0;use_pad=0;wc_d=0;wc_j=0;
  for(word=0;word<128;word=word+1)begin
   wa_in=word[1:0];wc_in={word[6:4],1'b0,word[3:2]};#4;
   expected=&wa_in;
   if({wa_n,wa_ctl,wa_inv,wa_copy,wc_buf}!=={~expected,expected,~expected,expected,{4{expected}}})
    $fatal(1,"WA polarity or buffer mismatch");
   other=~(&wc_in[1:0]);
   if(wc_clk!==((expected|other)&wc_in[5]) || wc_k!==wc_clk)$fatal(1,"WA clock path");
   if(wc_clk!=((~expected|other)&wc_in[5]))differences=differences+1;
  end
  if(differences!=16)$fatal(1,"WA raw NAND alternative");
  $display("PASS WA through shared control, four buffers and clock, 128 words, 16 distinguish raw NAND");
  // Drive the same circuit through the conditional pad inverter.
  use_pad=1;
  differences=0;
  for(word=0;word<128;word=word+1)begin
   wa_in=word[1:0];wc_in={word[6:4],1'b0,word[3:2]};#4;
   expected=(~wa_in[0])&wa_in[1];
   other=~(&wc_in[1:0]);
   if({pad_a,wa_ctl,wa_copy,wc_buf}!=={~wa_in[0],expected,expected,{4{expected}}})
    $fatal(1,"WIA through WA");
   if(wc_clk!==((expected|other)&wc_in[5]) || wc_k!==wc_clk)$fatal(1,"WIA clock path");
   if(wc_clk!=(((&wa_in)|other)&wc_in[5]))differences=differences+1;
  end
  if(differences!=8)$fatal(1,"WIA polarity alternative");
  $display("PASS WIA pad hypothesis through WA and clock, 128 words, 8 distinguish bypass");
  use_pad=0;use_outer=1;
  for(word=0;word<128;word=word+1)begin
   wa_in=word[1:0];wc_in={word[6:4],1'b0,word[3:2]};#4;
   if({mid_a,mid_b,south_a,south_b}!=={~wa_in[0],~wc_in[4],wa_in[0],wc_in[4]})
    $fatal(1,"south input stages");
   expected=&wa_in;
   if({wa_ctl,wa_copy,wc_buf}!=={6{expected}} || wc_clk!==((expected|~(&wc_in[1:0]))&wc_in[5]))
    $fatal(1,"south pad to shared control");
  end
  $display("PASS WIP/WIA and WIQ/WIB, 128 words, middle inversion, both outputs and WA clock");
  use_outer=0;
  for(clamp=0;clamp<3;clamp=clamp+1)
   for(phase=0;phase<2;phase=phase+1)
    for(word=0;word<8;word=word+1)begin
    wa_in=clamp[1:0];wc_in=6'b000011;wc_j=0;wc_d=word[2:0];#4;
    if({wc_q,wc_buf}!==7'b0)$fatal(1,"WC initial clear");
    wa_in=2'b11;#4;
    if({wc_q,wc_buf}!==7'b0001111)$fatal(1,"WC release");
    wc_in[5]=1;#4;
    if(wc_q!=={wc_d[2],1'b0,wc_d[0]})$fatal(1,"WC linked clock");
    wc_j=1;#4;
    if(wc_q!==wc_d)$fatal(1,"WC separate PJ edge");
    wc_in[0]=0;wc_in[5]=phase[0];wc_j=phase[0];wc_d=~wc_d;#4;
    if(wc_q!==word[2:0])$fatal(1,"WC hold");
    wa_in=clamp[1:0];#4;
    if({wc_q,wc_buf}!==7'b0 || wc_clk!==phase[0] || wc_k!==phase[0])
     $fatal(1,"WC clear without clock edge");
   end
  $display("PASS WC common control, C3 PJ4 PK4 and four buffers, 8 states cleared in both clock phases by all 3 low-producing input words");
 end
 reg [5:0] wv_in;
 wire en,mid,local_phase,wz,qualified,cap,bank;
 west_qualifier qualify(wv_in,en,mid,local_phase,wz,qualified,cap,bank);
 initial begin : test_wv
  integer word,rivals;
  reg allow,gate_m,expected;
  rivals=0;
  for(word=0;word<64;word=word+1)begin
   wv_in=word[5:0];#4;
   allow=wv_in[2]|~(wv_in[0]&wv_in[1]);
   gate_m=~(allow&wv_in[4]);
   expected=allow&wv_in[5];
   if({en,mid,local_phase,wz,qualified,cap,bank}!==
      {allow,gate_m,wv_in[3]&gate_m,~expected,expected,expected,expected})
    $fatal(1,"WV qualifier mismatch at %b",wv_in);
   if(qualified!=(allow|wv_in[5]))rivals=rivals+1;
  end
  if(rivals!=32)$fatal(1,"WV terminal gate rival count");
  $display("PASS WV shared control through WUH and WZ to PWQ/PK, 64 words, 32 distinguish terminal NOR");
 end
 // Probe the five separate boundary nodes. No assumed feedback
 // between the two clock pairs or into the WZA tree.
 reg [4:0] wu_in;
 wire wu_a,wu_b,wu_c,wu_d,wu_e,wu_f,wu_g,wu_h,wu_j,wu_n;
 west_inputs upstream(wu_in,wu_a,wu_b,wu_c,wu_d,wu_e,wu_f,wu_g,wu_h,wu_j,wu_n);
 initial begin : test_wu
  integer word;
  reg both;
  for(word=0;word<32;word=word+1)begin
   wu_in=word[4:0];#2;
   both=wu_in[0]&wu_in[2];
   if({wu_a,wu_b,wu_c,wu_d,wu_e,wu_f,wu_g,wu_h,wu_j,wu_n}!==
      {~wu_in[0],~wu_in[1],wu_in[1],~wu_in[1],~wu_in[2],~wu_in[3],~both,both,~wu_in[4],both})
    $fatal(1,"WU input cone mismatch at %b",wu_in);
  end
  $display("PASS WU two independent clock input pairs, NOR and companion outputs, all 32 input words");
 end
 reg source,u1126,u1172,inhibit,advance;
 wire clk,wa,wb,stub,side_n;
 west_clock trunk(source,u1126,wa,wb,clk,stub,side_n);
 reg [1:0] pointer;
 reg [3:0] src;
 wire qclk,kclk,ctl;
 wire [2:0] xyz,phases;
 wire [2:0] choose={xyz[0],xyz[1],xyz[2]};
 wire [3:0] pd,sel,b,c,bn,cn;
 wire [9:0] q,qn;
 wire [4:1] data,copy;
 wire [4:0] state,next_q;
 wire y,from_z,p,n;
 wire [6:1] r;
 wire [3:1] f;
 wire t=0,h=1,i=1;
 integer lane,j,k,distinguished;
 pw_timing timing(clk,u1126,u1172,qclk,kclk,ctl);
 sequential34 counters(.t(t),.h(h),.i(i),.s1(1'b1),.s2(1'b1),.u1(1'b0),
  .lane930(advance),.clkA_south(advance),.ci(1'b0),.g03_in(1'b0),
  .g04a(1'b0),.a2(1'b0),.b2(1'b0),.data4(1'b0),.data6(1'b0),
  .ctlA(ctl),.ctlB(1'b0),.ctlC(1'b0),.r(r),.f(f));
 mos34 decoder(.r({4'b0,pointer}),.f(3'b000),.p(1'b1),.g03_in(inhibit),
  .t(t),.h(h),.i(i),.s1(1'b0),.s2(1'b0),.u1(1'b0),.lane930(1'b0),
  .ci(1'b0),.g04a(1'b0),.a2(1'b0),.b2(1'b0),.xyz(xyz),.rot(phases));
 compact_sources drivers(~src,src,t,h,pd);
 compact_bank compact(1'b0,1'b0,clk,{phases,pd,3'b000},q,qn);
 pwq_banks words(q[9],q[8],pd,b,c,bn,cn);
 pwq_loads feeds({q[3],c[0],b[0],q[4],c[1],b[1],q[5],c[2],b[2],q[6],c[3],b[3],choose},t,data,copy,y);
 pws_modes controls({u1126,2'b00,u1172,2'b00,data[4],i,h,t},sel,from_z,p,n);
 pwq_five receiver(qclk,ctl,sel,data[3:1],from_z,i,1'b0,state,next_q);
 function automatic [4:0] encoded(input [3:0] d);
  encoded={~d[0],d[1],d[2],d[3],1'b1};
 endfunction
 task edge_check(input level);
 begin
  source=~level;#4;
  if({wa,wb,clk,stub,side_n}!=={level,~level,level,~level,~u1126})
   $fatal(1,"WZ clock tree or adjacent inverter");
  if({qclk,kclk,ctl}!=={level,level,~(u1126&u1172)})$fatal(1,"PWT polarity");
 end
 endtask
 task cycle(input stop,input [3:0] word);
 begin
  inhibit=stop;src=word;#4;
  edge_check(1);edge_check(0);
 end
 endtask
 initial begin
  distinguished=0;advance=0;pointer=0;src=0;inhibit=1;u1126=1;u1172=1;
  edge_check(1);edge_check(0);
  {u1126,u1172}=0;#4;
  for(lane=0;lane<3;lane=lane+1)begin
   pointer=lane;cycle(0,0);
  end
  for(lane=0;lane<3;lane=lane+1)for(j=0;j<256;j=j+1)begin
   pointer=lane;cycle(1,0);cycle(0,j[7:4]);cycle(1,j[7:4]);
   src=j[3:0];inhibit=0;#4;edge_check(1);
   if(sel!==1 || state!==encoded(j[7:4]))$fatal(1,"PWT before write %d %h %b",lane,j,state);
   edge_check(0);
   if(state!==encoded(j[7:4]) || next_q!==encoded(j[3:0]) ||
      {data[1],data[2],data[3],data[4]}!==j[3:0])$fatal(1,"PWT after write %d %h %b %b",lane,j,state,next_q);
   if(state!==next_q)distinguished=distinguished+1;
   edge_check(1);
   if(state!==encoded(j[3:0]))$fatal(1,"PWT recapture %d %h",lane,j);
   edge_check(0);
  end
  if(distinguished!=720)$fatal(1,"PWT edge coverage");
  // 1110 encodes to five ones. One and two pointer advances together
  // put every affected bit high before testing clear at each level.
  cycle(1,0);cycle(0,14);cycle(1,14);
  for(k=0;k<4;k=k+1)begin
   {u1126,u1172}=0;#4;
   repeat(1+k[1])begin advance=1;#4;advance=0;#4;end
   edge_check(0);edge_check(1);edge_check(k[0]);
   for(j=0;j<4;j=j+1)begin
    {u1126,u1172}=j[1:0];edge_check(k[0]);
    if(j==3 && {state,r[2:1],f[3:2]}!==0)$fatal(1,"PWT clear");
    if(j<3 && {state,r[2:1],f[3:2]}!=={5'b11111,k[1]?4'b1011:4'b0110})
     $fatal(1,"PWT false clear or setup %d %d %b %b %b",k,j,state,r,f);
   end
  end
  $display("PASS WZ three parallel drivers through PWT two clock buffers, 768 same-bank transitions, 720 distinguish opposite edges, shared clear at both clock levels");
 end
endmodule
