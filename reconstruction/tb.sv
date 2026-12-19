module tb02;
 reg s4,s5,s6,s7,u963,u985,u1007,u1033,u1056,u1077,u1100,u1126,u1147,u1172;
 wire g69,g08,g36,g11;
 wire [3:0] refval;
 mos02 dut(.*);
 column02 rtl(.*,.g69(refval[3]),.g08(refval[2]),.g36(refval[1]),.g11(refval[0]));
 integer z;
 // Exercise the proposed physical W and F links with column 02 switch output.
 // The reference uses the independent Boolean expression in column02.
 wire [135:0] east;
 wire [3:0] end_cell;
 reg [69:0] stimulus;
 wire [10:0] gated={end_cell[3],east[39],east[35],east[31],east[27],east[23],
                    east[19],east[15],east[11],east[7],east[3]};
 east_slices bank(stimulus,16'b0,16'b0,east,1'b0,1'b0,1'b0,1'b0,,,{g69,g36},end_cell);
 integer enabled=0;
 reg [3:0] seenWF=0;
 integer passedF=0;
 initial begin
 for(z=0;z<16384;z=z+1) begin
 {s4,s5,s6,s7,u963,u985,u1007,u1033,u1056,u1077,u1100,u1126,u1147,u1172}=z;
 stimulus=0;
 {stimulus[21],stimulus[68],stimulus[61],stimulus[42],stimulus[35],stimulus[28],
  stimulus[33],stimulus[14],stimulus[7],stimulus[0],stimulus[5]}=z[10:0];
 #1;
 if(gated!==({11{refval[1]}} & ~z[10:0]) || end_cell[2] !== (refval[1]&refval[3]))
  $fatal(1,"G36/G69 channel mismatch %d",z);
 enabled=enabled+refval[1];
 seenWF[{g36,g69}]=1;
 passedF=passedF+end_cell[2];
 if({g69,g08,g36,g11}!==refval || ^refval===1'bx)$fatal(1,"02 mismatch %d",z);
 end
 if(seenWF!==4'hf) $fatal(1,"W,F combinations seen %b",seenWF);
 $display("PASS 02 16384 input words, four outputs, G36 to eleven NORs, G36/G69 to EE5H, enabled %0d EE5I high %0d",enabled,passedF);
 end
endmodule
module tb34;
 reg [6:1] r;
 reg [3:1] f;
 reg t,h,i,s1,s2,p,u1,lane930,ci,g03_in,g04a,a2,b2;
 wire d1,d2,df2,df3,e,j,k,fall4,fall6,aux,g04,ca,cb;
 wire [2:0] xyz,uvw,rot;
 wire [6:1] d;
 wire [3:1] df;
 wire [2:0] xr,ur,rr;
 wire er,jr,kr,fr4,fr6,gr,ar;
 wire u2_raw=~(f[3]&t&a2 | p&h&b2);
 mos34 dut(.*);
 columns34 rtl(.*,.data4(1'b0),.data6(1'b0),.g04b(u1),.g04_out(gr),.g18_out(ar),.xyz(xr),.rot(rr),.uvw(ur),.e(er),.j(jr),.k(kr),.fall4(fr4),.fall6(fr6));
 integer z;
 wire [21:0] observed={d1,d2,df2,df3,e,j,k,fall4,fall6,aux,g04,ca,cb,xyz,uvw,rot};
 wire [21:0] expected={d[1],d[2],df[2],df[3],er,jr,kr,fr4,fr6,ar,gr,lane930,~ci,xr,ur,rr};
 // Follow the three physical lanes in die order. A second instance
 // isolates the uncertain PR7 crossing while retaining the other two.
 reg north_clk,open7,prior_open;
 reg [15:0] loaded;
 reg [3:0] word,held,alt_held;
 reg [2:0] phase,prior;
 reg [7:0] observed_codes;
 wire [9:0] captured,alternate;
 reg [3:0] second,expected_word;
 reg enable_a,enable_c;
 wire [3:0] source_data;
 compact_sources drivers(word,second,enable_a,enable_c,source_data);
 compact_bank linked(1'b0,1'b0,north_clk,{rot,source_data,3'b0},captured,);
 compact_bank split(1'b0,1'b0,north_clk,{rot[2:1],open7,word,3'b0},alternate,);
 // Candidate common T/H lines from the southern channel.
 wire [3:0] shared_data;
 wire [9:0] shared_q;
 reg expected_load;
 wire [3:0] direct,forwarded;
 compact_buffers buffer_path(~second,direct,forwarded);
 reg [3:0] arm,local_in;
 reg e1,e2;
 wire [3:0] product_n,mask_n,received;
 north_receivers receivers(forwarded,arm,local_in,e1,e2,product_n,mask_n,received);
 reg return_clk;
 reg [3:0] return_feedback;
 wire [3:0] master,return_cp,return_cn;
 wire return_buffered;
 northern_clock return_source(return_clk,,return_buffered);
 return_inputs return_path(return_buffered,received,return_feedback,master,return_cp,return_cn);
 compact_sources shared_select(word,direct,t,h,shared_data);
 compact_bank shared_bank(1'b0,1'b0,north_clk,{rot,shared_data,3'b0},shared_q,);
 wire [3:0] b_word,d_word;
 reg [11:0] stored;
 pwq_banks western(shared_q[9],shared_q[8],shared_data,b_word,d_word,,);
 integer pos,sel,strobes;
 initial begin
 north_clk=1;word=0;open7=0;
 second=0;enable_a=1;enable_c=0;
 for(z=0;z<65536;z=z+1)begin
 {r,f,t,h,i,s1,s2,p,g03_in}=z;
 {g04a,u1,lane930,ci,a2,b2}=z[8:3];#1;
 if(observed!==expected || ^observed===1'bx)$fatal(1,"34 mismatch %d %b %b",z,observed,expected);
 end
 $display("PASS 03-04 65536 main words, 22 observed bits, auxiliary inputs correlated");
 // Initialize both strobes low then high, with zero data. Test phase
 // rotation by indexing a single bit, independently of the AOI equations.
 r=0;f=0;p=1;t=1;i=0;h=0;#3;north_clk=0;#3;
 north_clk=1;r[2:1]=2;i=1;open7=1;#3;north_clk=0;#3;
 prior=1;prior_open=1;held=0;alt_held=0;observed_codes=0;strobes=0;loaded=0;
 for(z=0;z<768;z=z+1)begin
  north_clk=1;#2;
  pos=(z/2)%3;sel=(z/6)%4;
  r[2:1]=pos;{f[2],f[3]}=sel;p=~f[3];i=z[0];
  phase=i ? (3'b100 >> ((pos+(sel==2 ? 1 : sel==3 ? 2 : 0))%3)) : 3'b000;
  word=(z/24)^z;open7=z[3]^z[8];#3;
  if(captured[9:3]!=={prior,held})$fatal(1,"Premature phase capture %d",z);
  if(alternate[9:3]!=={prior[2:1],prior_open,alt_held})$fatal(1,"Premature alternative capture %d",z);
  if(!prior[0] && phase[0])begin held=word;strobes=strobes+1;loaded[word]=1;end
  if(!prior_open && open7)alt_held=word;
  north_clk=0;#3;
  if(captured[9:3]!=={phase,held} || alternate[9:3]!=={phase[2:1],open7,alt_held})
   $fatal(1,"04 to compact mismatch %d got %b expected %b",z,captured[9:3],{phase,held});
  observed_codes[captured[9:7]]=1;
  prior=phase;prior_open=open7;
 end
 if(observed_codes!==8'h17 || strobes!=128 || loaded!==16'hffff)$fatal(1,"Unexpected phase coverage");
 $display("PASS 04 to PR9/8/7, 768 captures, 128 four-bit loads, independent PR7 alternative");
 // Break the hypothetical P = ~Q link and force the otherwise excluded
 // equal pairs. With f2 set, both rotation arms turn on or both turn off.
 i=1;
 for(z=0;z<12;z=z+1)begin
  north_clk=1;#2;
  pos=z%3;r[2:1]=pos;f[2]=z/6;f[3]=(z/3)%2;p=f[3];#3;
  phase=3'b100 >> pos;
  if(f[2])phase=p ? 3'b000 : ~phase;
  north_clk=0;#3;
  if(captured[9:7]!==phase)$fatal(1,"P=Q alternative %d",z);
 end
 $display("PASS 12 independent P=Q controls, f2 selects double or empty versus unchanged");
 // Use column 04 to lower and raise PR7 for every input combination.
 // Keep both control lines independent, including their overlap.
 r=0;r[2:1]=2;f=0;p=1;
 for(z=0;z<1024;z=z+1)begin
  north_clk=1;i=0;#3;north_clk=0;#3;
  if(captured[7]!==0)$fatal(1,"PR7 did not clear");
  north_clk=1;i=1;{enable_a,enable_c,word,second}=z;
  case ({enable_a,enable_c})
   0:expected_word=0;
   1:expected_word=second;
   2:expected_word=word;
   3:expected_word=word|second;
  endcase
  #3;
  if(source_data!==expected_word)$fatal(1,"PD driver mismatch %d",z);
  north_clk=0;#3;
  if(captured[9:3]!=={3'b001,expected_word})$fatal(1,"PD capture mismatch %d",z);
  word=~word;second=~second;enable_a=~enable_a;enable_c=~enable_c;#3;
  if(captured[6:3]!==expected_word)$fatal(1,"PD hold mismatch %d",z);
 end
 $display("PASS four PD drivers to PR3-6 through PR7, 1024 captures and holds, four enable modes");
 // Prime a nonzero value before the all-disabled tests. Hold the
 // rotation at PR7 and vary both possible phase qualifiers.
 north_clk=1;t=0;h=0;#3;north_clk=0;#3;
 north_clk=1;t=1;i=1;word=4'ha;#3;north_clk=0;#3;
 held=4'ha;strobes=0;
 for(z=0;z<4096;z=z+1)begin
  north_clk=1;t=0;h=0;#3;north_clk=0;#3;
  if(shared_q[9:3]!=={3'b000,held})$fatal(1,"Shared control hold %d",z);
  north_clk=1;{i,g03_in,t,h,word,second}=z;
  case ({t,h})
   0:begin expected_word=0;expected_load=0;end
   1:begin expected_word=second;expected_load=~g03_in;end
   2:begin expected_word=word;expected_load=i;end
   3:begin expected_word=word|second;expected_load=i|~g03_in;end
  endcase
  #3;
  if(direct!==second || forwarded!==second)$fatal(1,"Buffer polarity or fanout %d",z);
  if(shared_data!==expected_word || shared_q[6:3]!==held)$fatal(1,"Shared control data %d",z);
  if(expected_load)begin held=expected_word;strobes=strobes+1;end
  north_clk=0;#3;
  if(shared_q[9:3]!=={2'b00,expected_load,held})$fatal(1,"Shared control capture %d",z);
 end
 if(strobes!=1792)$fatal(1,"Shared control load count %d",strobes);
 $display("PASS PF direct and buffered outputs, shared T/H at PD and 04, 4096 cases, 1792 loads and 2304 holds with rotation fixed");
 // Clear all phases and initialize the three words via the physical
 // rotation path. The pass through PF is exercised when H is asserted.
 north_clk=1;t=0;h=0;i=1;g03_in=0;word=0;second=0;#3;north_clk=0;#3;
 for(pos=0;pos<3;pos=pos+1)begin
  north_clk=1;r[2:1]=pos;t=1;#3;north_clk=0;#3;
 end
 stored=0;
 if({shared_q[6:3],d_word,b_word}!==stored)$fatal(1,"Three-word initialization");
 // Rotate the write phase, then resample it high with other data.
 // A level enable would overwrite the selected word on that second cycle.
 for(z=0;z<576;z=z+1)begin
  north_clk=1;t=0;h=0;#3;north_clk=0;#3;
  pos=z%3;sel=(z/3)%4;
  north_clk=1;r[2:1]=pos;{f[2],f[3]}=sel;p=~f[3];
  {t,h}=1+(z/12)%3;word=z/36;second=~word;
  phase=3'b100 >> ((pos+(sel==2 ? 1 : sel==3 ? 2 : 0))%3);
  expected_word=(t ? word : 4'b0)|(h ? second : 4'b0);
  #3;
  if({shared_q[9:3],d_word,b_word}!=={3'b000,stored})$fatal(1,"Early bank load %d",z);
  if(phase[2])stored[3:0]=expected_word;
  if(phase[1])stored[7:4]=expected_word;
  if(phase[0])stored[11:8]=expected_word;
  north_clk=0;#3;
  if({shared_q[9:3],d_word,b_word}!=={phase,stored})$fatal(1,"Rotated write %d",z);
  north_clk=1;word=0;second=0;#3;north_clk=0;#3;
  if({shared_q[9:3],d_word,b_word}!=={phase,stored})$fatal(1,"Repeated phase %d",z);
 end
 $display("PASS column 04 rotation and shared PD controls to three banks, 576 writes and 576 repeated-phase holds");
 // Keep the two unassigned inputs of each B gate independent. Exercise
 // all bit permutations with the actual PF output stages in the path.
 for(z=0;z<16384;z=z+1)begin
  {e1,e2,arm,local_in,second}=z;
  expected_word=((e1 && e2) ? second : 4'b0) | ~(arm | local_in);
  return_clk=0;return_feedback=~expected_word;
  #3;
  if(product_n!==((e1 && e2) ? ~second : 4'hf) || mask_n!==~(arm|local_in) ||
     received!==expected_word || direct!==second)$fatal(1,"PF to northern row %d",z);
  if({return_cp,return_cn,master}!=={8'h0f,expected_word})$fatal(1,"PL data path %d",z);
  return_clk=1;#3;
  if({return_cp,return_cn,master}!=={8'hf0,return_feedback})$fatal(1,"PL feedback path %d",z);
  // Change the data path and the open feedback independently.
  second=~second;return_feedback=z[7:4];#2;
  if(master!==z[7:4])$fatal(1,"PL isolation %d",z);
 end
 $display("PASS four PF to PN to PL paths with northern clock pair, 16384 patterns, both phases, independent master feedback");
 end
endmodule
module tbMask;
 reg [3:0] arm;
 reg [4:0] e1,e2;
 reg [12:0] d,local_in;
 wire [12:0] a,b,y;
 mask_receivers dut(arm,e1,e2,d,local_in,a,b,y);
 wire [12:0] local_n,linked;
 reg [4:0] sel,act;
 reg [7:0] ctl;
 wire [4:0] enabled,selected,active;
 mask_controls controls(ctl[6],ctl[5],ctl[7],ctl[4:0],enabled,selected,active);
 function automatic [12:0] expand(input [4:0] g);
   expand={g[2],{2{g[4]}},{2{g[3]}},g[2],{4{g[1]}},{3{g[0]}}};
 endfunction
 mask_local l(d,sel,act,local_n);
 mask_receivers chain(.arm(arm),.e1(e1),.e2(e2),.d(d),.local_in(local_n),.y(linked));
 // Independent physical order. Reverse the left-to-right concatenations
 // so PU1 is bit 0, PV8 is bit 12.
 wire [4:0] en=e1&e2;
 wire [12:0] allow={en[2],{2{en[4]}},{2{en[3]}},en[2],{4{en[1]}},{3{en[0]}}};
 wire [12:0] bus={arm[2],arm[3],arm[2],arm[3],arm[0],arm[3],arm[3],
                  arm[2],arm[1],arm[0],arm[0],arm[2],arm[3]};
 integer i,j;
 // The central three have a different N/A orientation and L pin order.
 // Leave B.in2 free in the ledger. Try the neighboring connection separately.
 reg [2:0] md,ma,mb;
 reg m1,m2,ms,mc;
 wire [2:0] ml,my,alternative;
 wire [2:0] copied;
 middle_buffers feeds(~md,copied,);
 middle_receivers mid(copied,ma,mb,m1,m2,ms,mc,ml,my);
 middle_receivers trial(copied,ma,ml,m1,m2,ms,mc,,alternative);
 wire [2:0] product=md & {3{m1&m2}};
 wire [2:0] load=(md | {3{ms}}) & {3{mc}};
 // Exercise both clock trees and the full physical return path. No
 // assignment from mx to mn, sn or mf until those connections are traced.
 reg phase,aux;
 reg [2:0] mf,mn,sn,ca,cb,drive,lin;
 wire mclk,jclk;
 wire [2:0] hi,lo,alt,cp,cn,mx,lc,lout,copy_m,return_d;
 phm_clocks clk_pair(phase,mclk,jclk);
 phm_alts upper(lo,alt);
 middle_buffers states(hi,copy_m,);
 middle_receivers back(copy_m,ma,mb,m1,m2,ms,mc,,return_d);
 phm3_partial state3(mclk,return_d[0],mf[0],mn[0],sn[0],ca[0],aux,hi[0],lo[0],cp[0],cn[0],mx[0],
                     cb[0],drive[0],lin[0],lc[0],lout[0]);
 phm4_partial state4(mclk,return_d[1],mf[1],mn[1],sn[1],ca[1],aux,hi[1],lo[1],cp[1],cn[1],mx[1],
                     cb[1],drive[1],lin[1],lc[1],lout[1]);
 phm5_partial state5(mclk,return_d[2],mf[2],mn[2],sn[2],ca[2],aux,hi[2],lo[2],cp[2],cn[2],mx[2],
                     cb[2],drive[2],lin[2],lc[2],lout[2]);
 wire [2:0] expect_copy=phase ? mn : sn;
 wire [2:0] expect_d=(expect_copy & {3{m1&m2}}) | ~(ma|mb);
 wire [2:0] expect_lo={3{aux}} & (expect_copy | ~ca);
 integer changes;
 reg [31:0] seen[0:12];
 reg [63:0] complete[0:12];
 wire [12:0] s=expand(sel),c=expand(act),g1=expand(e1),g2=expand(e2);
 initial begin
  changes=0;
  for(i=0;i<8192;i=i+1)begin
   {md,ma,mb,m1,m2,ms,mc}=i[12:0];#2;
   if(copied!==md || ml!==~load || my!==(product|~(ma|mb)) || alternative!==(product|(~ma&load)))
    $fatal(1,"PV3-5 mismatch %d",i);
   if(my!==alternative)changes=changes+1;
  end
  for(i=0;i<8192;i=i+1)begin
   {mn,ma,mb,m1,m2,ms,mc}=i[12:0];
   sn=~mn; mf=i[2:0]; ca=i[8:6]; cb=i[11:9]; drive=i[5:3]; lin=~ca; aux=i[0];
   for(j=0;j<2;j=j+1)begin
    phase=j[0];#2;
    if({mclk,jclk,cp,cn}!=={{5{phase}},{3{~phase}}} ||
       hi!==~expect_copy || copy_m!==expect_copy || return_d!==expect_d ||
       mx!==(phase ? mf : expect_d) || lo!==expect_lo || alt!==~expect_lo ||
       lc!==({3{aux}}&~(drive&cb)) || lout!==~lin)
     $fatal(1,"PHM3-5 transfer mismatch %d phase %b",i,phase);
   end
  end
  $display("PASS PHM3-5 through PV3-5 to master inputs, two clock drivers, 16384 settled points");
  if(changes!=4228)$fatal(1,"PV3-5 sensitivity %d",changes);
  $display("PASS PV3-5 via PHM buffers, 8192 inputs, %0d distinguish open B inputs from local returns",changes);
  for(i=0;i<256;i=i+1)begin
   ctl=i[7:0];#2;
   if(enabled!==((ctl[6]|ctl[5]) ? ~ctl[4:0] : 5'b11111) || selected!=={5{~ctl[5]}} ||
      active!==((|ctl[7:5]) ? ctl[4:0] : 5'b0))
    $fatal(1,"Five control groups %b",ctl);
  end
  $display("PASS five Q/I/J/K/G/V groups on three shared tracks, all 256 control words");
  for(j=0;j<13;j=j+1)begin seen[j]=0;complete[j]=0;end
  for(i=0;i<65536;i=i+1)begin
   {arm,e1,e2}=i[13:0];
   d=(i*173)^({13{i[14]}});local_in=(i*313)^({13{i[15]}});
   sel={5{i[15]}}^i[9:5];
   act={5{i[14]}}^i[14:10]^i[7:3];
   #2;
   if(a!==(allow&d) || b!==~(bus|local_in) || y!==((allow&d)|~(bus|local_in)))
    $fatal(1,"Mask channel disagreement %d",i);
   if(local_n!==~((d|s)&c) || linked!==((allow&d)|(~bus&c&(d|s))))
    $fatal(1,"Local stripe disagreement %d",i);
   for(j=0;j<13;j=j+1)begin
    complete[j][{g1[j],g2[j],d[j],bus[j],s[j],c[j]}]=1;
    // Enumerate the two physical control bits separately.
    case(j)
     0,1,2:seen[j][{e1[0],e2[0],d[j],bus[j],local_in[j]}]=1;
     3,4,5,6:seen[j][{e1[1],e2[1],d[j],bus[j],local_in[j]}]=1;
     7,12:seen[j][{e1[2],e2[2],d[j],bus[j],local_in[j]}]=1;
     8,9:seen[j][{e1[3],e2[3],d[j],bus[j],local_in[j]}]=1;
     10,11:seen[j][{e1[4],e2[4],d[j],bus[j],local_in[j]}]=1;
    endcase
   end
  end
  for(j=0;j<13;j=j+1)if(seen[j]!==32'hffffffff)$fatal(1,"Missing input tuple %d",j);
  for(j=0;j<13;j=j+1)if(!(&complete[j]))$fatal(1,"Missing L tuple %d %h",j,complete[j]);
  $display("PASS 13 PU/PV groups on four PN tracks and five enable pairs, 65536 patterns, all 32 original and 64 linked tuples per group");
 end
endmodule
module tbSouthFeedback;
 reg clk,ctl,clk_k;
 reg [3:0] bits,force_bit,source;
 reg decode,c1,c3,s4,s5,m5,b5,n6,s7;
 reg [8:0] u;
 wire [3:0] decoded;
 wire other;
 reg [4:0] ext6;
 reg u1033,join6;
 wire inv6,back6;
 reg want_back,want6,entry6;
 lane6_products pz(c1,~c1,c3,u[0],u[1],u[2],u1033,u[3],u[4],u[5],u[8],s5,ext6,back6,inv6);
 reg first5,second5,select7;
 reg [15:0] seen;
 reg clk01;
 wire [3:0] pulse;
 wire [12:0] result;
 wire [3:0] q,qn,d,qk,qkn,dk,set_bit;
 wire any_d,zero_d;
 phw_control sense(dk,qn,any_d,zero_d);
 integer before_count;
 // Let the PU4..7 NAND path pass data. Suppress the local NOR term.
 mask_receivers masks(4'hf,5'h1f,5'h1f,{6'b0,bits,3'b0},13'h1fff,,,result);
 eastern_decode front(clk01,c1,~c1,c3,u,s4,s5,m5,b5,join6?inv6:n6,s7,other,decoded);
 south_feedback bank(clk,ctl,clk_k,result[6:3],force_bit,decode?decoded:source,clk01,q,qn,d,qk,qkn,dk,set_bit,pulse);
 integer i;
 reg [3:0] old,expected;
 initial begin
  decode=0;join6=0;clk=0;ctl=0;clk_k=0;source=0;clk01=0;bits=0;force_bit=15;#4;
  if(q!==0)$fatal(1,"PJ control did not clear state");
  ctl=1;
  for(i=0;i<4096;i=i+1)begin
   old=i[11:8];bits=0;force_bit=old;#3;
   clk=1;#3;
   if(q!==old || qn!==~old)$fatal(1,"PJ preload %d",i);
   bits=i[7:4];force_bit=i[3:0];#3;
   expected=(old & bits) | force_bit;
   if(q!==old || d!==expected || set_bit!==force_bit || qk!==0)$fatal(1,"PJ high phase %d",i);
   clk=0;#3;
   if(q!==old || d!==expected)$fatal(1,"PJ low phase %d",i);
   clk=1;#3;
   if(q!==expected || qn!==~expected)$fatal(1,"PJ capture %d",i);
   clk=0;#3;
  end
  ctl=0;#3;
  if(q!==0)$fatal(1,"PJ clear after all ones");
  $display("PASS PU4..7 through PJ feedback, 4096 old state, mask and set combinations, control clear");
  bits=0;
  // Preload PK while PJ is clear. Then load PJ without clocking PK.
  // The second data path must respond to PJ even when PK is holding.
  before_count=0;
  for(i=0;i<8192;i=i+1)begin
   ctl=0;force_bit=0;old=i[11:8];source=old;clk01=0;#3;
   if(q!==0 || qk!==0)$fatal(1,"Shared clear %d",i);
   ctl=1;#3;clk_k=1;#3;
   if(qk!==old || qkn!==~old || q!==0)$fatal(1,"PK preload %d",i);
   force_bit=i[7:4];source=i[3:0];clk01=i[12];#3;clk=1;#3;
   expected=source & {1'b1,~clk01,2'b11};
   if(pulse!==expected)$fatal(1,"PB to PK lane order or PB6 NAND %d",i);
   expected=(old | expected) & ~force_bit;
   if(q!==force_bit || qk!==old || dk!==expected)$fatal(1,"PJ to PK %d",i);
   if({any_d,zero_d}!=={(|(old|pulse|force_bit)),!(|(old|pulse|force_bit))})$fatal(1,"PHW before PK capture %d",i);
   if((|(old|force_bit))!=(|(expected|force_bit)))before_count=before_count+1;
   clk_k=0;#3;
   if(qk!==old || dk!==expected || zero_d!==((expected|force_bit)==0))$fatal(1,"PK hold %d",i);
   clk_k=1;#3;
   if(qk!==expected || qkn!==~expected || q!==force_bit)$fatal(1,"PK capture %d",i);
   clk=0;clk_k=0;#3;
  end
  if(before_count==0)$fatal(1,"PHW never distinguished input from state");
  $display("PASS PHW sensed PJ and PK data before capture, %0d cases differ from stored zero test",before_count);
  $display("PASS PB and PJ to PK, 8192 source, 01I2 clock and state combinations, separate clocks and shared clear");
  // Hold both banks at zero. Check all column 01 controls, state,
  // open inputs and both levels at the unresolved PX5 side contact.
  decode=1;ctl=0;force_bit=0;seen=0;#4;ctl=1;
  for(i=0;i<262144;i=i+1)begin
   {clk01,c1,c3,s4,s5,m5,b5,n6,s7,u}=i[17:0];#3;
   first5=~(u[8]|u[4]|c1|m5|u[1]);
   second5=~(u[7]|u[3]|~c1|u[0]|u[2]);
   select7=(c3|(s7 & ~c1)) & u[1] | (u[0] & c1);
   expected[0]=~(u[7]|u[6]|u[3]|u[0]|s4|c1|clk01);
   expected[1]=(first5|b5) & ~(clk01|s5|u[6]);
   expected[2]=~n6;
   expected[3]=select7 & ~(u[4]|u[8]|u[5]|u[2]|clk01);
   if(other!==second5 || decoded!==expected)$fatal(1,"PX front %d %b %b",i,decoded,expected);
   if(clk01)expected=0;
   if(pulse!==expected || dk!==expected || q!==0 || qk!==0)$fatal(1,"PX to PK %d",i);
   seen[pulse]=1;
  end
  if(seen!==16'hffff)$fatal(1,"PX missing words %h",seen);
  $display("PASS PX through PB to PK data, 262144 combinations, high clock suppressed all lanes, all 16 words with PX5 open");
  join6=1;u[6]=0;b5=1;
  for(i=0;i<131072;i=i+1)begin
   {clk01,c1,c3,u[0],u[1],u[2],u1033,u[3],u[4],u[5],u[8],s5,ext6}=i[16:0];#3;
   want_back=c1 ? (u1033 & u[4] & ext6[2]) : (u[3] & ext6[0] & ext6[1]);
   entry6=(ext6[3] & s5 & u[5] & u[8]) | ~(c3 | u[8] | ext6[4] | u[2] | u[5]);
   want6=(c1 & u[3] & u[1] & entry6) | (want_back & u[8] & u[5] & u[0]);
   if(pz.w_PZ6_entry!==entry6 || dk[1]!==~(clk01|s5))$fatal(1,"Shared lane 5 input %d",i);
   if(back6!==want_back || decoded[2]!==want6 || dk[2]!==(!clk01 & want6))
     $fatal(1,"PZ6 selection or PK6 data %d",i);
  end
  $display("PASS PZ6 to PK6 and shared lane 5 input, all 131072 patterns with complementary C1 and both clock levels");
 end
endmodule
module tbseq #(parameter JOIN=0);
 reg t,h,i,s1,s2,u1,lane930,ci,g03_in,g04a,a2,b2;
 reg data4,data6,ctlA,ctlB,ctlC,clkA_south;
 wire d1,d2,df2,df3,e,j,k,fall4,fall6,aux,g04,ca,cb;
 wire [2:0] xyz,uvw,rot;
 wire [6:1] r;
 wire [3:1] f;
 reg [6:1] rr;
 reg [3:1] ff;
 wire [6:1] d;
 wire [3:1] df;
 wire [2:0] xr,ur,ro;
 wire er,jr,kr,fr4,fr6,gr,ar;
 wire u2_raw=~(ff[3]&t&a2 | ~ff[3]&h&b2);
 sequential34 dut(.*,.s1(JOIN ? f[2] : s1),.s2(JOIN ? f[2] : s2),.g04a(JOIN ? f[2] : g04a),.g03_in(JOIN ? ~r[3] : g03_in));
 columns34 rtl(.*,.s1(JOIN ? ff[2] : s1),.s2(JOIN ? ff[2] : s2),.g04a(JOIN ? ff[2] : g04a),.g03_in(JOIN ? ~rr[3] : g03_in),.r(rr),.f(ff),.p(~ff[3]),.g04b(u1),.g04_out(gr),.g18_out(ar),.xyz(xr),.rot(ro),.uvw(ur),.e(er),.j(jr),.k(kr),.fall4(fr4),.fall6(fr6));
 integer z,seed,count;
 reg [511:0] seen;
 // Sample the settled state using an independent clock. Its relationship
 // to the column clocks is unknown. Check the first real strobe onward.
 reg sample_n,valid;
 reg [2:0] last_phase;
 reg [3:0] last_word;
 wire [9:0] bank;
 compact_bank sampled(1'b0,1'b0,sample_n,{rot,z[3:0],3'b0},bank,);
 // Keep independent data on the four shared PD output tracks.
 // Read through the physical selectors on both sides of each sample.
 wire [3:0] bword,dword;
 wire [4:1] data,copy;
 wire [3:0] selected={data[1],data[2],data[3],data[4]};
 wire [3:0] duplicate={copy[1],copy[2],copy[3],copy[4]};
 pwq_banks other(bank[9],bank[8],z[3:0],bword,dword,,);
 pwq_loads readout({bank[3],dword[0],bword[0],bank[4],dword[1],bword[1],
                    bank[5],dword[2],bword[2],bank[6],dword[3],bword[3],
                    xyz[0],xyz[1],xyz[2]},t,data,copy,);
 reg [3:0] words[0:2];
 reg [2:0] known;
 reg [8:0] combinations;
 integer rd,wr,reads,changed;
 task check_read;
 begin
  if(known[rd])begin
   if(selected!==words[rd] || duplicate!==words[rd])$fatal(1,"Bank read %d %d",z,rd);
   reads=reads+1;
  end
 end
 endtask
 integer loads;
 task compare;
 begin
 #3;
 if({r,f,xyz,uvw,rot,e,fall4,fall6,g04,aux}!=={rr,ff,xr,ur,ro,er,fr4,fr6,gr,ar} || ^{r,f}===1'bx)
 $fatal(1,"seq %d %d expected %b %b got %b %b",z,count,rr,ff,r,f);
 seen[{rr,ff}]=1;count=count+1;
 end
 endtask
 initial begin
 known=0;combinations=0;reads=0;changed=0;
 seed=1293;seen=0;count=0;sample_n=1;valid=0;loads=0;
 {rr,ff}=0;{ctlA,ctlB,ctlC}=0;{clkA_south,lane930,ci}=0;
 {t,h,i,s1,s2,u1,g03_in,g04a,a2,b2,data4,data6}=0;
 compare;
 for(z=0;z<8192;z=z+1)begin
 {t,h,i,s1,s2,u1,g03_in,g04a,a2,b2,data4,data6}=$random(seed);
 ctlA=z%31!=0;ctlB=z%29!=0;ctlC=z%41!=0;
 if(!ctlA){rr[2:1],ff[3:2]}=0;
 if(!ctlB)ff[1]=0;
 if(!ctlC)rr[6:3]=0;
 compare;
 if(ctlB)ff[1]=data4;
 ci=1;compare;
 if(JOIN && ctlA)ff[3]=df[3];
 if(ctlA){rr[2:1],ff[2]}={d[2:1],df[2]};
 if(ctlC)rr[3]=rr[4];
 if(JOIN && ctlC)rr[5]=rr[6];
 lane930=1;if(JOIN)clkA_south=1;compare;
 if(!JOIN && ctlC)rr[5]=rr[6];
 if(!JOIN && ctlA)ff[3]=df[3];
 clkA_south=1;compare;
 if(ctlC){rr[4],rr[6]}={data4,data6};
 ci=0;compare;
 {clkA_south,lane930}=0;compare;
 // Predict the read position from R2:R1 before the rotation.
 rd=rr[2:1];
 if(rd>2 || xyz!==(3'b100>>rd))$fatal(1,"Read code %d",z);
 check_read;
 wr=(rd+(ff[2] ? (ff[3] ? 2 : 1) : 0))%3;
 if(rot!==(er ? (3'b100>>wr) : 3'b000))$fatal(1,"Write index %d",z);
 if(z && er && !last_phase[2-wr])begin
  combinations[3*rd+wr]=1;
  if(known[rd] && rd==wr && words[rd]!=z[3:0])changed=changed+1;
  words[wr]=z[3:0];known[wr]=1;
 end
 if(z && bank[9:7]!==last_phase)$fatal(1,"Phase changed between samples");
 if(z && !last_phase[0] && ro[0])begin last_word=z[3:0];valid=1;loads=loads+1;end
 sample_n=0;#3;
 if(^ro===1'bx || $countones(ro)>1 || bank[9:7]!==ro || (valid && bank[6:3]!==last_word))
  $fatal(1,"Sequential phase or data mismatch %d",z);
 check_read;
 last_phase=ro;sample_n=1;#2;
 end
 if(!loads)$fatal(1,"No sequential data captures");
 if(combinations!==9'h1ff || !changed)$fatal(1,"Read/write coverage %b",combinations);
 $display("PASS sequential 03 to PWL JOIN=%d all 9 read/write pairs, %d reads, %d changed on same-bank writes",JOIN,reads,changed);
 $display("PASS sequential 04 to compact JOIN=%d 8192 samples %d loads",JOIN,loads);
 $display("PASS sequential 9 registers JOIN=%d %d settled points %d distinct states",JOIN,count,$countones(seen));
 end
endmodule

// Conditional layout only. No connection to the state model.
// PtYPuP / sYsNtu with gate order ABuBA. Interchanging the last
// A and B changes neither the parallel P pair nor the series N path.
module candidate_data(input wire a,b,output wire y);
 supply1 hi; supply0 lo;
 wire pt,nt,u,s;
 pmos p1(pt,hi,a);
 tranif0 p2(pt,y,b);
 pmos p3(y,hi,u);
 pmos p4(u,hi,b);
 pmos p5(u,hi,a);
 tranif1 n1(s,y,a);
 tranif1 n2(y,s,b);
 nmos n3(s,lo,u);
 nmos n4(nt,lo,b);
 tranif1 n5(nt,u,a);
endmodule
module tbEast;
 wire [10:0] proposed_d;
 reg [3:0] seen_data[0:10];
 genvar bit_no;
 wire [3:0] tail_out;
 reg [10:0] pattern;
 reg [69:0] d;
 reg [15:0] tap,parallel_word;
 wire [19:0] controls;
 wire [135:0] o;
 reg [8:0] b;
 wire [10:0] nor_bank={tail_out[3],o[39],o[35],o[31],o[27],o[23],o[19],o[15],o[11],o[7],o[3]};
 for(bit_no=0;bit_no<10;bit_no=bit_no+1) begin: data_test
  candidate_data cell_test(o[4*bit_no+2],nor_bank[bit_no],proposed_d[bit_no]);
 end
 candidate_data last_test(tail_out[2],nor_bank[10],proposed_d[10]);
 reg a,n,j,k;
 integer v,i;
 wire [3:0] stages;
 wire sa4_drive;
 east_slices dut(d,tap,{parallel_word[15:4],sa4_drive,parallel_word[2:0]},o,v[5],v[2],v[3],v[4],stages,controls,v[2:1],tail_out);
 wire py4,py7,s1,s2,s3,s4,s5;
 paired_nor py({dut.w_SB2_parallel,dut.w_SB3_parallel,dut.w_SB4_parallel,v[0]},v[2],v[3],py4,py7,s2);
 wire [3:0] ps_common={dut.w_SC3_parallel,dut.w_EE0_Y,dut.w_SD2_parallel,dut.w_EE1_A_in3};
 wire [8:0] ps_inputs={pattern[8],dut.w_SC2_parallel,dut.w_SD3_parallel,pattern[5:3],dut.w_EW1_X,dut.w_EW0_X,pattern[0]};
 wire [1:0] ps_arms={dut.w_SB4_parallel,dut.w_SC1_parallel};
 reg [20:0] south;
 lane6_sources ps({pattern[10:9],ps_inputs},ps_common,dut.w_SB2_parallel,dut.w_SB3_parallel,ps_arms,south,s1,s3,s4,s5);
 assign sa4_drive=ps.w_PSX_d;
 wire [10:0] west_result;
 wire [5:2] choice_result;
 west_logic west_loads({3'b0,v[1],sa4_drive,v[0],6'b0},west_result);
 west_choices wm_loads(v[2],1'b0,1'b0,1'b0,1'b0,1'b0,4'b0,
                      {1'b0,sa4_drive,2'b0},{1'b0,v[3],2'b0},choice_result,,,,,);
 reg [31:0] observed;
 initial begin
  for(i=0;i<11;i=i+1)seen_data[i]=0;
  for(v=0;v<128;v=v+1) begin
   tap={16{v[0]}} ^ 16'h9352;
   parallel_word={16{v[2]^v[1]}} ^ 16'h36ac;
   south[11]=~parallel_word[3];
   for(i=0;i<10;i=i+1) begin
    d[7*i+:7]=v^(i*37);
    if(i<4) begin d[7*i+1]=d[1]; d[7*i+3]=d[3]; end
   end
   #1;
   if(tail_out!=={v[1]&~d[21],v[1]&v[2],~(v[1]&v[2]),~v[1]})
    $fatal(1,"EE5 inputs %b observed %b",{d[21],v[2:1]},tail_out);
   if(proposed_d[10] !== (v[1] ? (d[21]^v[2]) : 1'b1)) $fatal(1,"conditional EM4 data %d",v);
   seen_data[10][{tail_out[2],tail_out[3]}]=1;
   if(stages!=={2{v[5],~v[5]}}) $fatal(1,"clock buffers %b",stages);
   if(controls!=={2{v[3],~v[3],v[4],~v[4],~v[4],~v[2],v[2],~v[2],v[3],~v[3]}})
    $fatal(1,"control buffers %b",controls);
   for(i=0;i<26;i=i+1) begin
    if(i<10) begin
     b=d[7*i+:7];
     // EE2..4 and EM1..3 share the third AOI terminal with a load line.
     if(i>=1 && i<=3) b[2]=parallel_word[12+i];
     if(i>=4 && i<=6) b[2]=parallel_word[4+i];
     if((i>=1 && i<=3)||(i>=5 && i<=7)) b[5]=d[7*(i-1)];
     b[6]=~v[1];
     a=~((b[0]&b[1])|(b[2]&b[3]));
     n=~(a|b[4]);
     if(proposed_d[i] !== (v[1] ? (b[5]^~n) : n)) $fatal(1,"conditional data %d %d",i,v);
     seen_data[i][o[4*i+2+:2]]=1;
     if(o[4*i+:4]!=={~(b[5]|b[6]),~n,n,a}) $fatal(1,"east %d stimulus %b got %b",i,b,o[4*i+:4]);
    end else begin
     j=(tap[i-10]|~v[4])&v[3];
     k=(parallel_word[i-10]|~v[2])&v[3];
     if(o[40+6*(i-10)+:6]!=={~(parallel_word[i-10]&v[2]),~k,k,~j,j,~(tap[i-10]&v[4])}) $fatal(1,"southeast %d stimulus %b",i,b);
    end
   end
  end
  for(i=0;i<11;i=i+1)
   if(seen_data[i]!==4'hf)$fatal(1,"conditional cell %d combinations %b",i,seen_data[i]);
  $display("PASS conditional XNOR layout on eleven I/B pairs, all four combinations per pair");
  // Drive the measured EW inverter paths, observing both SB load gates
  // and both PY branches. Vary select and allow with the two local inputs.
  for(i=0;i<64;i=i+1)begin
   v=i;
   parallel_word[5]=i[5];
   parallel_word[6]=i[4];
   parallel_word[7]=i[1];
   #2;
   if(py4!==(i[5] | ~(i[4] | i[2] | (|i[1:0]))) ||
      py7!==(i[5] | ~(i[4] | i[3] | (|i[1:0]))))$fatal(1,"EW to PY %d",i);
   if(o[75]!==~(i[5]&i[2]) || o[81]!==~(i[4]&i[2]) ||
      o[87]!==~(i[1]&i[2]) || o[85]!==((i[1]|~i[2])&i[3]) ||
      o[73]!==((i[5]|~i[2])&i[3]) || o[79]!==((i[4]|~i[2])&i[3]))
     $fatal(1,"SB loads with PY branches %d",i);
  end
  $display("PASS EW1Y, EW0Y and EM0Y to both PY gates and SB2 through SB4 load pairs, 64 combinations");
  // All upstream combinations affecting s3 and s4, including the two
  // intermediate NAND outputs, even where a later input masks them.
  for(i=0;i<2048;i=i+1)begin : test_ps
   reg upper,lower;
   {parallel_word[10],d[6],parallel_word[13],d[2],pattern[7:6],pattern[4:0]}=i[10:0];
   {parallel_word[9],parallel_word[14]}=pattern[7:6];
   {d[68],d[61]}=pattern[2:1];
   upper=|{i[10:7],i[5]};
   lower=|{i[10:7],i[6]};
   #2;
   if(ps_common!==i[10:7] || ps_inputs[7:6]!==i[6:5])$fatal(1,"Northern Y branch order %d",i);
   if(ps.w_PSR_l!==~(|i[10:9]) || ps.w_PSR_k!==~(|{i[8:7],i[5]}) ||
      ps.w_PSR_zero!==~upper || ps.w_PSR_zero!==ps.w_PS3_v)$fatal(1,"PSR zero detector %d",i);
   if({ps.w_PS3_in,ps.w_PS4_in}!=={upper,lower})$fatal(1,"PS shared NOR inputs %d",i);
   if(s3!==((|i[2:0]) | (i[3] & (i[4] | ~upper))) ||
      s4!==((|i[3:0]) | ~lower) || (s3 && !s4))$fatal(1,"PS outputs %d",i);
  end
  $display("PASS two five-input OR functions through s3 and s4, all 2048 input patterns");
  $display("PASS EE0Y, EE1Y, EE2Y, EM3Y and EE3Y through PSR and PS3, matching zero detection");
  // Independent reduction of the two proposed outputs. Only SD3 can
  // distinguish them when the bypass and every other input are low.
  observed=0;
  for(i=0;i<1024;i=i+1)begin : test_psq
   reg first,second;
   {parallel_word[5],parallel_word[14],parallel_word[6],parallel_word[7],parallel_word[8],parallel_word[9],
    parallel_word[10],d[6],parallel_word[13],d[2]}=i[9:0];
   #2;
   first=i[9] | ~(|i[8:0]);
   second=i[9] | ~(|i[7:0]);
   if(ps_arms!==i[6:5] || ps.w_PSQ_top!==~(|i[7:4]) || ps.w_PSQ_bottom!==~(|i[3:0]) ||
      {ps.w_PSQ_an,ps.w_PSQ_bn}!=={~first,~second} ||
      {ps.w_PSQ_first,ps.w_PSQ_second}!=={first,second})$fatal(1,"PSQ outputs %d",i);
   if(ps.w_PSQ_first!==ps.w_PSQ_second)begin
    if(i!=256)$fatal(1,"Unexpected PSQ split %d",i);
    observed=observed+1;
   end
  end
  if(observed!=1)$fatal(1,"Missing PSQ split");
  $display("PASS PSQ with EM0Y through EM3Y and SB2 bypass, outputs differ in one of 1024 patterns");
  // Keep the two register-end signals independent, including both
  // equal-level cases. Exercise the parallel loads and western taps.
  for(i=0;i<1024;i=i+1)begin : test_pst
   reg high,other,product,result;
   v=i;
   {south[11],south[1],south[20:18],south[5]}=i[9:4];
   #2;
   high=~i[9];
   other=~i[8];
   product=other & i[6] & i[5];
   result=product | (i[7]&i[4]);
   if({sa4_drive,ps.w_PSW_c,ps.w_PST_n,ps.w_PST_product,ps.w_PST_an,ps.w_PST_result} !==
       {high,other,~product,product,~result,result})$fatal(1,"PST buffers or product %d",i);
   if(dut.w_SA4_parallel!==high || o[63]!==~(high&i[2]) || o[61]!==((high|~i[2])&i[3]) ||
      west_result[5]!== (i[0]&high&~i[1]) || choice_result[4]!== ~(i[2]?high:i[3]))
     $fatal(1,"PST to SA4, SX2 and WM4 %d",i);
  end
  $display("PASS PST output pair, NAND and AOI, SA4 parallel loads, SX2 and WM4, 1024 patterns");
  // Reach all three detector pairs through the northern drivers. Reuse
  // bits across disjoint cones while exhausting each cone separately.
  for(i=0;i<1536;i=i+1)begin : test_south_receivers
   reg first,second;
   reg [2:0] expected;
   reg other,sum,xg,yg,v,vg,lower;
   south={i[4:2],i[8],i[5:3],i[2:1],i[0],i[5:3],i[7:0]};
   south[0]=~i[0];south[10]=~i[5];
   parallel_word[5]=0;
   parallel_word[14]=(i[10:9]==1);
   {parallel_word[6],parallel_word[7],parallel_word[8],parallel_word[9],
    parallel_word[10],d[6],parallel_word[13]}=0;
   d[2]=(i[10:9]==0);
   #2;
   first=(i[10:9]==2);
   second=(i[10:9]!=0);
   expected={second | (i[6]&i[7]), (i[3]&i[4]) | (i[5]&second), first & i[2] & ~i[1] & i[0]};
   if({ps.w_PSQ_first,ps.w_PSQ_second}!=={first,second} ||
      {ps.w_PSY_n,ps.w_PSX_n,ps.w_PSW_n}!==~expected ||
      {ps.w_PSY_out,ps.w_PSX_out,ps.w_PSW_out}!==expected)$fatal(1,"PSQ southern loads %d",i);
   other=~south[10] & (&south[9:8]);
   sum=other | expected[0];
   xg=expected[1] & ~south[11];
   yg=south[12] | (south[13] & expected[2]);
   v=(south[14]&south[15]) | (south[12]&south[16]);
   vg=v & ~south[11];
   lower=south[6]&south[7]&south[17];
   if({ps.w_PSW_t,ps.w_PSW_sum,ps.w_PSX_g,ps.w_PSY_g,ps.w_PSV_out,ps.w_PSV_g,ps.w_PSW_u}
        !=={other,sum,xg,yg,v,vg,lower} ||
      {ps.w_PSW_tn,ps.w_PSW_rn,ps.w_PSX_gn,ps.w_PSY_gn,ps.w_PSV_n,ps.w_PSV_gn,ps.w_PSW_un}
        !==~{other,sum,xg,yg,v,vg,lower})$fatal(1,"PS southern second stage %d",i);
  end
  $display("PASS PSQ southern paths, three detector pairs by 512 patterns, ten drains and ten buffered outputs");
  // With the common lines low the two distinct controls realize every
  // combination at the two NAND outputs.
  {parallel_word[10],d[6],parallel_word[13],d[2]}=0;
  observed=0;
  for(i=0;i<131072;i=i+1)begin
   pattern[10:9]=i[16:15];
   {parallel_word[5],parallel_word[6],v[3:0],pattern[8:0]}=i[14:0];
   parallel_word[7]=v[1];
   {parallel_word[9],parallel_word[14]}=pattern[7:6];
   {d[68],d[61]}=pattern[2:1];
   #2;
   if(ps_inputs!==pattern[8:0] || {o[39],o[35]}!==({2{v[1]}} & ~pattern[2:1]))
     $fatal(1,"EW X fanout to NOR and lane 6 %d",i);
   if((|pattern[2:1]) && {s3,s4}!==2'b11)$fatal(1,"EW X did not assert s3 and s4 %d",i);
   if(s1!==(pattern[10]&pattern[5]) || ps.w_PHV3_y!==(&pattern[10:9]) || s2!==~py4 || s5!==(i[14]|~pattern[8]) ||
      s3!==((|pattern[2:0]) | (pattern[3] & (pattern[4] | ~pattern[6]))) ||
      s4!==((|pattern[3:0]) | ~pattern[7]))$fatal(1,"Lane 6 sources %d",i);
   if(s3 && !s4)$fatal(1,"Shared controls violated %d",i);
   observed[{s5,s4,s3,s2,s1}]=1;
  end
  if(observed!==32'hff0fff0f)$fatal(1,"Lane 6 reachable words %h",observed);
  $display("PASS five lane 6 sources, 131072 input patterns, 24 words, s3 implies s4 and s2 complements PY4I");
  $display("PASS EW0X and EW1X to both lane 6 groups and their respective EW NOR loads");
  // The ten NORs and the end gate have one common inhibit.
  // Change each X independently to catch swapped or duplicated branches.
  for(i=0;i<12;i=i+1) begin
   pattern=11'b1<<i;
   d=0;
   {d[21],d[68],d[61],d[42],d[35],d[28],d[33],d[14],d[7],d[0],d[5]}=pattern;
   v=0; #1;
   if(nor_bank!==11'b0) $fatal(1,"shared inhibit %b",nor_bank);
   v=2; #1;
   if(nor_bank!==~pattern) $fatal(1,"NOR branch %d got %b",i,nor_bank);
  end
  $display("PASS eleven X-to-NOR paths, twelve patterns in both enable states");
  // Sensitize the third AOI terminal and the load NAND together.
  // EE1 has an unresolved gap, so its independent stimulus stays low.
  d=0; v=12;
  for(i=0;i<10;i=i+1) d[7*i+3]=1;
  for(i=0;i<16;i=i+1) begin
   parallel_word=16'h0001<<i;
   south[11]=~parallel_word[3];
   #1;
   if({o[12],o[8],o[4],o[24],o[20],o[16]} !== ~{parallel_word[15:13],parallel_word[10:8]} || o[0]!==1'b1)
    $fatal(1,"AOI load sharing bit %d",i);
   if(o[45+6*i]!==1'b0) $fatal(1,"load NAND bit %d",i);
  end
  $display("PASS six shared AOI and parallel inputs, 16 walking patterns, EE1 isolated");
  $display("PASS east 26 slices, 128 north and 32 south stimulus patterns, 136 logic and 24 buffer outputs, EE5 four gates over eight input combinations");
 end
endmodule

// Test both storage nodes with local feedback and the modeled rising edge.
// Change D during both phases.
// The slave sense output is active low.
module tbExtended;
 reg clk=0,d=0;
 wire [47:0] mx,q;
 extended_bank dut(clk,d,mx,q);
 integer i;
 initial begin
  for(i=0;i<8;i=i+1) begin
   d=i[0]; #3;
   if(mx!=={48{d}}) $fatal(1,"extended master load %h",mx);
   clk=1; #3;
   if(q!=={48{~d}}) $fatal(1,"extended transfer %h",q);
   d=~d; #3;
   if(mx!=={48{~d}} || q!=={48{d}}) $fatal(1,"extended master hold %h %h",mx,q);
   clk=0; #3;
   if(mx!=={48{d}} || q!=={48{d}}) $fatal(1,"extended slave hold %h %h",mx,q);
  end
  $display("PASS 48 DFF_EXT closed switch paths, load, transfer and both holds");
  $finish;
 end
endmodule
// Check phase selection and neighboring outputs with the feedback paths cut.
module tbPartial #(parameter SWAP=0);
 reg ca,cb,serial_in;
 reg [15:0] mn,mf,sn,aux,lower_in,h,drive;
 wire [15:0] mx,sx,s,lo,aux_n,cp,cn,hi,lower_out,upper_control,lower_control;
 reg [15:0] phase,expected_m,expected_s,d;
 integer v;
 east_partial #(.SWAP(SWAP)) dut(ca,cb,serial_in,mn,mf,sn,aux,lower_in,h,drive,mx,sx,s,lo,aux_n,cp,cn,hi,lower_out,upper_control,lower_control);
 initial begin
  for(v=0;v<2048;v=v+1) begin
   {ca,cb,serial_in}=v[2:0];
   mn={16{v[3]}} ^ 16'ha591;
   mf={16{v[4]}} ^ 16'h124f;
   sn={8{v[6:5]}} ^ (16'h0001 << v[10:7]);
   h={16{v[9]}} ^ 16'h52b4;
   drive={16{v[10]}} ^ 16'h3c67;
   lower_in={16{v[8]}} ^ 16'hacc3;
   aux={16{v[7]}} ^ 16'h53ab;
   #1;
   phase={{8{cb}},{8{ca}}};
   expected_s=(phase & mn) | (~phase & sn);
   d={serial_in,(SWAP ? expected_s[15:1] : ~sn[15:1])};
   expected_m=(phase & mf) | (~phase & d);
   if(cp!==phase || cn!==~phase || mx!==expected_m || sx!==expected_s ||
      s!==~expected_s || lo!==(SWAP ? ~sn : expected_s) || hi!==(SWAP ? expected_s : ~sn) || aux_n!==~aux || lower_out!==~lower_in ||
      upper_control!==(aux & (expected_s | ~h)) || lower_control!==(aux & (~drive | ~h)))
    $fatal(1,"partial stage mismatch %d, mx %h/%h, sx %h/%h",v,mx,expected_m,sx,expected_s);
  end
  $display("PASS 16 partial blocks, 544 switch candidates, 2048 vectors, exposed feedback, SWAP=%0d",SWAP);
 end
endmodule

// Close the two candidate feedback paths through the actual switch model.
// REVERSE exchanges the inverter and logic gate at the master stage.
module tbFeedback #(parameter SWAP=0, REVERSE=0);
 reg clk,serial_in;
 reg [15:0] parallel_word,expected;
 reg select_in,allow_in;
 wire [15:0] h=~(parallel_word & {16{select_in}});
 wire [15:0] aux=(parallel_word | {16{~select_in}}) & {16{allow_in}};
 wire [15:0] mx,sx,s,lo,aux_n,cp,cn,hi,lower_out,upper_control,lower_control;
 wire [15:0] mn=REVERSE ? lower_out : lower_control;
 wire [15:0] mf=REVERSE ? lower_control : lower_out;
 wire [15:0] drive=REVERSE ? lower_out : mx;
 wire [15:0] lower_in=REVERSE ? mx : lower_control;
 // One shared mode line and one common qualifier feed both banks.
 // Connect the actual tap to U and G, observing J and G as opposite loads.
 reg read_in;
 // Test the WJ1 branch with static decoder inputs during a pulse.
 reg [1:0] address;
 wire [3:0] products;
 wire a_pad,a_mid,b_pad,b_mid;
 right_input right_rim(address[1],a_mid,a_pad);
 south_inputs rim(1'b0,address[0],,b_mid,,b_pad);
 west_decode west(a_pad,b_pad,,,products);
 wire qualify=products[0];
 reg wy_third;
 wire side;
 west_side_control control_wy(a_pad,b_pad,products[1],products[2],wy_third,,,,side,);
 wire [4:0] sense={1'b0,clk,read_in,1'b0,serial_in};
 wire [4:0] expected_x=sense|{5{(address[1]^address[0])|wy_third}};
 wire [9:0] received_gates,receiver_out;
 pad_inputs front_end(sense,{1'b1,qualify,qualify,2'b11},side,received_gates,);
 wire [3:0] read_branches;
 pad_receivers source(received_gates,receiver_out,read_branches);
 wire [19:0] controls;
 wire [135:0] o;
 wire [3:0] stages;
 wire [15:0] k_net,h_net,j_net,g_net;

 for(genvar b=0;b<16;b=b+1) begin
  assign {h_net[b],k_net[b],j_net[b],g_net[b]}={o[45+6*b],o[43+6*b],o[41+6*b],o[40+6*b]};
 end
 // Candidate SA1 tap buffer to EQ2, on the same EP_f line as the two pad controls.
 wire [4:0] pad_result;
 pad_EQ tap_path({1'b0,hi[0],2'b00,qualify,2'b00},3'b000,pad_result);
 east_slices periphery(70'b0,hi,parallel_word,o,receiver_out[8],select_in,allow_in,receiver_out[7],stages,controls,2'b0,);
 east_partial #(.SWAP(SWAP)) dut(stages[1],stages[3],receiver_out[5],mn,mf,upper_control,k_net,lower_in,h_net,drive,
   mx,sx,s,lo,aux_n,cp,cn,hi,lower_out,upper_control,lower_control);
 integer i;
 task check;
 begin
  #3;
  if(a_pad!==address[1] || a_mid!==~address[1] || b_pad!==address[0] || b_mid!==~address[0] || !qualify || receiver_out!=={sense,expected_x} || receiver_out[8]!==clk || stages!=={2{clk,~clk}} || receiver_out[5]!==serial_in || receiver_out[7]!==read_in || read_branches!=={4{~read_in}})
   $fatal(1,"SD4 entry, shared read or clock pad mismatch");
  if(tap_path.w_EQ_e_n!==~expected[0] || tap_path.w_EQ_e!==expected[0] ||
     pad_result[1]!==~expected[0]) $fatal(1,"SA1 to EQ2 mismatch");
  if(hi!==expected || lo!==~expected || j_net!==((read_in ? expected : 16'hffff) & {16{allow_in}}) || g_net!==(read_in ? ~expected : 16'hffff) || k_net!==aux || h_net!==h)
   $fatal(1,"feedback step %d phase %b expected %h hi %h lo %h mx %h sx %h",i,clk,expected,hi,lo,mx,sx);
 end
 endtask
 initial begin
  wy_third=0;address=3;clk=0;serial_in=0;read_in=0;select_in=0;allow_in=0;parallel_word=0;
  expected=SWAP ? 0 : '1;check;
  allow_in=1;
  for(i=0;i<16;i=i+1) begin
   parallel_word=16'h0001<<i;select_in=1;
   expected=SWAP ? parallel_word : ~parallel_word;check;
   select_in=0;read_in=1;check;
   read_in=0;check;
  end
  // Both mixed selections force X high. Try each value on the
  // open WY input while the two Y paths are masked.
  for(i=0;i<6;i=i+1) begin
   address=i%3;wy_third=i>=3;#3;
   read_in=1;serial_in=~expected[15];#3;
   clk=1;#3;
   if(a_pad!==address[1] || a_mid!==~address[1] || b_pad!==address[0] || b_mid!==~address[0] || qualify!==0 || receiver_out[4:0]!==expected_x || receiver_out[8:7]!==0 ||
      stages!==4'b0101 || read_branches!==4'hf || pad_result[1]!==1 ||
      hi!==expected || lo!==~expected) $fatal(1,"WJ1 masking %d",i);
   clk=0;read_in=0;#3;
   if(receiver_out[4:0]!==expected_x || hi!==expected || lo!==~expected) $fatal(1,"masked pulse changed state");
  end
  address=3;check;
  read_in=1;
  for(i=0;i<80;i=i+1) begin
   if(i%20==0) begin
    select_in=1;parallel_word=16'ha395 ^ (i*1171);expected=SWAP ? parallel_word : ~parallel_word;check;
    select_in=0;check;
   end
   wy_third=i[0];serial_in=^(i & 13);check;
   clk=1;expected={serial_in,expected[15:1]} ^ {16{SWAP[0]}};check;
   serial_in=~serial_in;check;
   clk=0;check;
  end
  // Hold a preset through a rising edge. Reversing the lower pair
  // predicts equal outputs here and a complemented word on release.
  parallel_word=16'h2ca7;select_in=1;expected=SWAP ? parallel_word : ~parallel_word;check;
  clk=1;#3;
  if(REVERSE) begin
   if(hi!==~aux || lo!==~aux) $fatal(1,"reverse preset mismatch");
   expected=~expected;
  end else check;
  select_in=0;check;
  clk=0;check;
  $display("PASS feedback via WJ1 from WIR/WIC, WIQ/WIB, WY and EIO1/3/4, 6 masked pulses, 16 walking loads, 80 shifts, SWAP=%0d REVERSE=%0d, high-phase preset retained=%0d",SWAP,REVERSE,!REVERSE);
 end
endmodule

// The shared arms deliberately occupy one bit each in the test vector.
module tbPHD;
 reg [14:0] u;
 wire t1,b,d;
 phd_control dut(u,t1,b,d);
 reg [2:0] outer;
 wire de;
 phe_data neighbor(outer[0],outer[1],outer[2],u[7],u[8],de);
 integer j;
 integer i;
 reg wide,a,t,o,want_b;
 initial begin
  for(i=0;i<32768;i=i+1)begin
   u=i[14:0];#1;
   wide=(u[10]&u[2]&u[3]&u[0]) | (u[1]&u[4]&u[5]&u[6]);
   a=u[11] | (u[1]&u[12]);
   t=a & u[2] & u[7];
   o=(u[13]|u[14]) & u[6];
   want_b=u[6] | (u[8]&u[9]);
   if({dut.w_PHD_un,t1,dut.w_PHD_an,dut.w_PHD_ab,dut.w_PHD_tn,dut.w_PHD_tj,
       dut.w_PHD_on,dut.w_PHD_ol,dut.w_PHD_nn,d,dut.w_PHD_mn,b} !==
      {~wide,wide,~a,a,~t,t,~o,o,~(t|o),t|o,~want_b,want_b})
    $fatal(1,"PHD returns %h",u);
   if(!u[0] && t1 && !(u[5] && b))$fatal(1,"PHD low PH4 branch %h",u);
  end
  $display("PASS PHD, 12 gate outputs, 32768 input words, both PH5 returns and PHCT feed");
  // Exercise both shared controls and all three unknown eastern inputs.
  // Force the common term in PSV_d and silence the other term.
  for(j=0;j<32;j=j+1)begin
   u=0;u[11]=1;u[2]=1;u[9]=1;
   {u[8],u[7],outer}=j[4:0];#1;
   if({b,d}!==j[4:3] || neighbor.w_PHE_select!==~j[2] ||
      neighbor.w_PHE_n!==~(j[4]&j[3]&~j[2]) || neighbor.w_PHE_product!==(j[4]&j[3]&~j[2]) ||
      de!==~((|j[1:0]) | (j[4]&j[3]&~j[2])))
    $fatal(1,"PHE data and shared controls %d",j);
  end
  $display("PASS PHE, all 32 data patterns with shared PHC gate and enable visible at both PSV inputs");
 end
endmodule

module tbPHC;
 reg [15:0] u;
 wire result;
 phc_branch dut(u,result);
 integer i,j;
 reg pst,prod,xg,pair_in,bypass;
 reg [3:0] response;
 integer totals[0:15];
 initial begin
  // First release the relation between the two PH4 output buffers.
  for(i=0;i<65536;i=i+1)begin
   u=i[15:0];#1;
   pst=(~u[0] & u[1] & u[2]) | (u[3] & u[4]);
   prod=pst & ~u[5] & u[6] & u[7];
   xg=~u[9] & ((u[10]&u[11]) | (u[4]&u[12]));
   pair_in=u[14]&u[15];
   bypass=u[13] & (xg | pair_in);
   if({dut.w_PST_result,dut.w_PSW_b,dut.w_PHC_n,dut.w_PHC_product,
       dut.w_PSX_g,dut.w_PHC_tn,dut.w_PHC_pair,dut.w_PHC_an,dut.w_PHC_bypass,dut.w_PHC_on,result}
       !== {pst,~u[5],~prod,prod,xg,~pair_in,pair_in,~bypass,bypass,~(u[8] & (bypass | prod)),u[8] & (bypass | prod)})
    $fatal(1,"PHC branch %h",u);
  end
  // Test all four settled (PSTY, PH5Y) levels for fixed side inputs.
  for(i=0;i<16;i=i+1)totals[i]=0;
  for(i=0;i<8192;i=i+1)begin
   {u[15:10],u[8:6],u[4:1]}=i[12:0];
   for(j=0;j<4;j=j+1)begin
    u[0]=j[1];u[9]=~j[1];u[5]=~j[0];#1;
    if(result!==0 && result!==1)$fatal(1,"PHC floating %h",u);
    response[3-j]=result;
   end
   totals[response]=totals[response]+1;
  end
  if(totals[0]!=6703 || totals[3]!=585 || totals[15]!=512 ||
     totals[5]!=164 || totals[4]!=141 || totals[7]!=87)$fatal(1,"PHC response");
  $display("PASS PHC via PST, PH5Y and PSX, 65536 patterns and six functions across 8192 settings");
 end
endmodule

module tbPHW;
 reg [7:0] u;
 wire x,y;
 phw_control gates(u[3:0],~u[7:4],x,y);
 // Sensitize the possible connection through PH4_y only. The
 // production ledger leaves PHW_y and PH4_y electrically separate.
 // Enable both receiving products with PSY_b, PHC_d, z, step, t3
 // and s2 high. Hold PH1_m, x, outer and s3 low.
 reg q1,q2,q3,q4,q5;
 wire data1,data4,en4;
 ph1_io candidate(~q1,q1,y,1'b1,1'b0,1'b1,~q2,~q4,q3,q5,,en4,data1);
 wire [16:0] controls={~q2,3'b000,q2,2'b00,~q3,3'b111,y,q4,3'b001,en4};
 ph4_data other(controls,q4,data4);
 integer j;
 reg on;
 initial begin
  for(j=0;j<8192;j=j+1)begin
   {q1,q2,q3,q4,q5,u}=j[12:0];#3;
   on=~(|u);
   if({gates.w_PHW_i,gates.w_PHW_nn,gates.w_PHW_en,gates.w_PHW_tn,gates.w_PHW_in,gates.w_PHW_n,x,y,data1,data4}!==
      {(|u[7:4]),~(|u[3:1]),~((|u[7:4])|u[0]),~on,on,~on,~on,on,
       (~q4 & ~q2 & (q1 ? (q3 & q5) : on)),(~q1 & (q4 | on))})
    $fatal(1,"PHW logic or conditional PH1 and PH4 transfer %d",j);
  end
  $display("PASS PHW dual outputs, 256 PJ and PK data words x 32 PH states under candidate join to PH1 and PH4");
 end
endmodule

module tbPH4;
 reg [17:0] u;
 wire d;
 ph4_data dut(u[16:0],u[17],d);
 integer i;
 reg s,left,ab,top,mh,bottom,zero,vout,sel;
 initial begin
  for(i=0;i<262144;i=i+1)begin
   u=i[17:0];#1;
   s=u[2] | (u[0] & u[1]);
   left=u[17] & u[16] & s;
   ab=u[4] | (u[5] & u[6]);
   top=ab & u[7] & u[8];
   mh=u[15] | (u[14] & u[13]);
   bottom=u[4] & u[9] & mh;
   zero=~(u[9] | u[10] | u[6] | u[11]);
   vout=u[12] & (zero | bottom);
   sel=u[0] & (top | vout);
   if({dut.w_SX3_in1,dut.w_SX3_y,dut.w_SX2_n,dut.w_SX1_y,
       dut.w_PH4_an,dut.w_PH4_ab,dut.w_PH4_tn,dut.w_PH4_product,
       dut.w_PH4_mn,dut.w_PH4_mh,dut.w_PH4_et,dut.w_PH4_other,
       dut.w_PH4_zero,dut.w_PH4_vn,dut.w_PH4_vout,dut.w_PH4_on,
       dut.w_PH4_select,dut.w_PH4_n,d} !==
      {~s,s,~left,left,~ab,ab,~top,top,~mh,mh,~bottom,bottom,
       zero,~vout,vout,~sel,sel,~(left|sel|u[3]),left|sel|u[3]})
    $fatal(1,"PH4 input logic %h d=%b sx=%b select=%b",u,d,dut.w_SX1_y,dut.w_PH4_select);
  end
  $display("PASS PH4 data, both product chains, zero detector and SX return, 262144 combinations, 19 outputs");
 end
endmodule

// PH1 through PH4 return to SA1 through SA4. Leave the uncertain SB1
// parallel continuation disconnected. The G/J pairs assume the channel joins.
module tbPHCycle #(parameter REVERSE=0);
 reg clk,read_en,allow;
 reg [1:0] data,tap,expected;
 wire [135:0] o;
 wire [4:0] hi,lo,cp,cn,mx,lower_out,lower_control;
 wire [4:0] mn=REVERSE ? lower_out : lower_control;
 wire [4:0] mf=REVERSE ? lower_control : lower_out;
 wire [4:0] drive=REVERSE ? lower_out : mx;
 wire [4:0] lower_in=REVERSE ? mx : lower_control;
 wire [4:0] g={o[40],o[46],o[52],o[64],o[58]},aux={o[41],o[47],o[53],o[65],o[59]};
 reg linked;
 reg [6:0] inputs5;
 reg [3:0] west;
 reg use4;
 reg [16:0] u4;
 reg join2,tap2,expected2;
 reg [6:0] u2;
 wire q2,nq2,d2;
 reg join1,tap1,expected1;
 reg [1:0] u1;
 wire q1,nq1,d1;
 wire q_gate=join1 ? nq1 : u2[3];
 ph2_io io2(hi[3],lo[3],{u2[6:4],q_gate,u2[2:0]},q2,nq2,d2);
 wire shared_v=join2 ? q2 : u4[12];
 reg join_h=0;
 reg join3,tap3,expected3;
 reg [6:0] u3;
 wire d3,d4,d5,q3,nq3,a3;
 ph3_outputs buffers(hi[2],lo[2],q3,nq3);
 // PHFA.in1 and PH4V.in1 share the track at x 25844–25848.
 // The southern return shares PSY_d with PHFB. Older isolated
 // experiments keep that branch cut along with PHE_c.
 ph3_first first({u3[4],join_h ? ps.w_PSY_d : u3[3],u3[2:1],shared_v},a3);
 wire [4:0] selected={join1 ? d1 : 1'b0,d2,join3 ? d3 : 1'b0,linked ? d5 : data[1],use4 ? d4 : data[0]};
 ph_partial bank(clk,selected,mf,mn,lo,g,aux,hi,lo,cp,cn,mx,drive,lower_in,lower_control,lower_out);
 // The isolated tests can still cut both inputs to PSVA. With
 // full_path high the new gates feed both PSVA and the PHCT branch.
 reg full_path;
 reg [18:0] side;
 reg join_g=0,other_g=0,try_psq=0;
 reg [2:0] hh=0;
 reg [3:0] return_controls=0;
 reg join_k=0,sw8_k=0,east_k=0,h_k=0;
 reg join_l=0,sw1_l=0;
 wire outer5,west5_in;
 reg join_j=0;
 reg [5:1] bottom_inputs=0;
 wire lower_result,returned,bottom_result;
 wire [3:0] return_pins=join_j ? {side[3],bottom_result,ps.w_PSW_b,ps.w_PSW_c} : return_controls;
 integer different;
 wire pre_g;
 wire enable1=join1 ? q1 : side[6];
 wire en4=join1 ? nq1 : u4[0];
 wire shared_c=join2 ? q2 : side[1];
 wire shared_a=join2 ? nq2 : side[4];
 wire shared_w=join2 ? nq2 : west[0];
 wire t1,vb,vd,common_result;
 wire gate3=join3 ? nq3 : side[5];
 wire c3=join3 ? q3 : side[7];
 // Same two nets used by PH4A, PSYA, PSWU and PHCT.
 ph1_io io1(hi[4],lo[4],u4[5],side[0],u1[1],side[3],nq2,ps.w_PSW_c,q3,ps.w_PSW_b,q1,nq1,d1);
 wire [10:0] west1;
 wire [4:0] sn1;
 west_logic sw1({sw8_k,2'b00,next4.w_SX3_in1,ps.w_PSX_d,nq2,q1,2'b00,sw1_l,q3,side[3]},west1);
 north_selectors select1({3'b000,q1,2'b01},sn1);
 phh_data products(ps.w_PSW_b,ps.w_PSW_g,nq3,side[16],ps.w_PSY_d,ps.w_PSY_g,
                   {ps.w_PST_b,hh[1],ps.w_PSW_f},lower_result);
 phg_select choose(ps.w_PSX_d,ps.w_PSW_c,inputs5[1],side[8],side[0],side[2],try_psq ? ps.w_PSQ_second : other_g,side[16],pre_g);
 wire [5:1] lower_inputs=join_k ? {q3,u4[11],q1,bottom_inputs[2:1]} : bottom_inputs;
 wire b5=join_k ? q2 : inputs5[5];
 phj_bottom bottom(ps.w_PSY_d,b5,{lower_inputs,side[12]},bottom_result);
 phh_return return_path(lower_result,return_pins,returned);
 phe_data next3(a3,join_h ? returned : u3[5],join_g ? pre_g : u3[6],gate3,enable1,d3);
 wire [14:0] controls={side[12:8],c3,enable1,gate3,shared_a,inputs5[1],side[3:2],shared_c,u4[11],ps.w_PSX_d};
 phd_control lower(controls,t1,vb,vd);
 wire [20:0] south={side[18:16],h_k,full_path ? vd : inputs5[3],full_path ? vb : inputs5[2],
                    inputs5[1],join_g & side[8],inputs5[0],hi[0],lo[1],west[2:1],side[2],side[0],shared_c,side[13],shared_a,shared_w,lo[0],hi[1]};
 phc_branch common({side[0],t1,gate3,ps.w_PSQ_second,side[13],shared_a,hi[0],enable1,
                    side[3],c3,hi[1],shared_c,side[18:16],lo[0]},common_result);
 lane6_sources ps(11'b0,4'b0,west[3],1'b1,2'b0,south,,,,);
 wire [8:1] branches4=join_g ? {side[16],side[12],side[3],u4[5],ps.w_PSX_d,u4[3:2],side[11]} : u4[8:1];
 ph4_data next4({join2 ? nq2 : u4[16],u4[15:13],shared_v,u4[11:10],join3 ? nq3 : u4[9],branches4,en4},ps.w_PSX_d,d4);
 phk_previous previous(q1,nq1,nq3,ps.w_PSW_b,ps.w_PSW_g,side[3],ps.w_PSW_u,
                       ps.w_PSQ_second,sw1.w_SW8_in3,east_k,outer5);
 phl_west western(q1,nq1,q2,q3,ps.w_PSW_g,side[3],ps.w_PSW_sum,sw1.w_SW1_in3,io2.w_PH2_q3,west5_in);
 ph5_data next5(ps.w_PSV_g,ps.w_PSW_c,join_k ? outer5 : inputs5[4],b5,join_l ? west5_in : inputs5[6],d5);
 east_slices gates(70'b0,{11'b0,tap,tap3,tap2,tap1},{12'b0,ps.w_PSX_d,q3,shared_c,q1},o,1'b0,1'b1,allow,read_en,,,2'b0,);
 integer i;
 task check;
 begin
  #3;
  if(join1 && {q1,nq1,lo[4],hi[4],o[43],o[45],enable1,en4}!==
      {expected1,~expected1,expected1,~expected1,expected1,~expected1,expected1,~expected1})
   $fatal(1,"PH1 read or capture %d",i);
  if(join2 && {q2,nq2,lo[3],hi[3]}!=={expected2,~expected2,expected2,~expected2})
   $fatal(1,"PH2 read or capture %d tap %b expect %b got %b %b",i,tap2,expected2,q2,nq2);
  if(join3 && {shared_c,o[49],o[51]}!=={shared_v,shared_v,~shared_v})
   $fatal(1,"SA2 shared parallel %d",i);
  if(join3 && {q3,nq3,lo[2],hi[2],o[55],o[57]}!==
      {expected3,~expected3,expected3,~expected3,expected3,~expected3})
   $fatal(1,"PH3 read or capture %d tap %b expect %b got %b %b",i,tap3,expected3,q3,nq3);
  if(lo[1:0]!==expected || hi[1:0]!==~expected || {ps.w_PSW_b,ps.w_PSX_d}!==expected ||
     {ps.w_PSW_g,ps.w_PSW_c}!==~expected || o[63]!==~expected[0] || o[61]!==expected[0])
   $fatal(1,"PH step %d clk %b read %b d %b tap %b expect %b lo %b hi %b SA4 H/K %b%b",i,clk,read_en,data,tap,expected,lo,hi,o[63],o[61]);
 end
 endtask
 initial begin
  join1=0;tap1=0;u1=0;join2=0;tap2=0;u2=0;join3=0;tap3=0;u3=0;full_path=0;side=0;use4=0;u4=0;linked=0;inputs5=0;west=0;clk=0;allow=0;read_en=0;data=0;tap=0;#3;
  allow=1;expected=0;check;
  for(i=0;i<16;i=i+1)begin
   tap=i[3:2];data=i[1:0];read_en=1;expected=tap;check;
   read_en=0;check;
   clk=1;expected=~data;check;
   data=~data;check;
   clk=0;check;
  end
  linked=1;
  for(i=0;i<1024;i=i+1)begin : test_path
   reg v,p,want;
   {data[0],tap,inputs5}=i[9:0];
   read_en=1;expected=tap;check;
   read_en=0;check;
   v=(inputs5[1]&inputs5[2]) | (inputs5[0]&inputs5[3]);
   p=inputs5[4]&inputs5[5];
   want=inputs5[6] | (tap[0] ? v : p);
   if(d5!==want)$fatal(1,"PH5 D selector %d",i);
   clk=1;expected=~{want,data[0]};check;
   clk=0;check;
  end
  // SB3 forces the common NOR low. SB2 now controls PSQ_first.
  for(i=0;i<64;i=i+1)begin
   {tap,west}=i[5:0];read_en=1;expected=tap;check;
   if(ps.w_PSW_sum!==(tap[1] ? (west[3] & ~tap[0] & west[0]) : (&west[2:1])))
    $fatal(1,"PH5 W selector %d",i);
  end
  // Drive both registers through their proposed D networks. Generate
  // a repeatable spread of commands and run several cycles per read.
  west=0;use4=1;
  for(i=0;i<1024;i=i+1)begin : test_feedback
   reg left,top,bottom,zero,want4,want5;
   u4=(i*17'h12b57) ^ (i<<4);
   inputs5=(i*7'd75) ^ (i>>3);
   if(i%4==0)begin
    tap=i[5:4];read_en=1;expected=tap;check;
    read_en=0;
   end
   check;
   left=expected[0] & u4[16] & (u4[2] | (u4[0] & u4[1]));
   top=(u4[4] | (u4[5] & u4[6])) & u4[7] & u4[8];
   bottom=u4[4] & u4[9] & (u4[15] | (u4[14] & u4[13]));
   zero=~(u4[9] | u4[10] | u4[6] | u4[11]);
   want4=u4[3] | left | (u4[0] & (top | (u4[12] & (bottom | zero))));
   want5=inputs5[6] | (expected[0] ?
     ((inputs5[1]&inputs5[2]) | (inputs5[0]&inputs5[3])) : (inputs5[4]&inputs5[5]));
   if({d5,d4}!=={want5,want4})$fatal(1,"PH4/5 previous state %d",i);
   clk=1;expected=~{want5,want4};check;
   clk=0;check;
  end
  // One joint word for the shared tracks. Sweep both gate groups
  // with four captures per read using the live register outputs.
  full_path=1;
  for(i=0;i<4096;i=i+1)begin : test_lower
   reg want_b,want_d,want_t,sel,want5,pst,xg,want_c;
   side=(i*19'h389f3) ^ (i<<7);
   west[3]=side[14];west[0]=side[15];
   inputs5=(i*7'd93) ^ (i>>4);
   u4=(i*17'h15b37) ^ (i>>2);
   if(i%4==0)begin
    tap=i[3:2];read_en=1;expected=tap;check;
    read_en=0;
   end
   check;
   want_b=side[4] | (side[6]&side[7]);
   want_d=(side[4] & (side[11]|side[12])) |
          (side[5] & side[1] & (side[9] | (u4[11]&side[10])));
   want_t=(expected[0]&side[1]&side[2]&side[8]) | (u4[11]&side[3]&inputs5[1]&side[4]);
   sel=(inputs5[1]&want_b) | (inputs5[0]&want_d);
   want5=inputs5[6] | (expected[0] ? sel : (inputs5[4]&inputs5[5]));
   pst=(~expected[0]&side[16]&side[17]) | (side[18]&side[1]);
   xg=expected[0] & ((side[4]&side[13]) | (side[1]&side[14]));
   want_c=side[6] & ((pst & expected[1] & side[7] & side[3]) | (side[5] & (xg | (want_t & side[0]))));
   if({t1,vb,vd,ps.w_PSV_out,ps.w_PSX_g,d5,common_result} !==
      {want_t,want_b,want_d,sel,xg,want5,want_c})$fatal(1,"PHD to PH5 and PHC %d",i);
   clk=1;expected=~{want5,d4};check;
   clk=0;check;
  end
  $display("PASS PHD to PH5 and PHC shared branches, 1024 reads and 4096 captures, REVERSE=%d",REVERSE);
  // Drive PH3 from its two OAI pairs and NOR. The two PH3 outputs
  // replace three formerly independent inputs on the other paths.
  join3=1;
  for(i=0;i<2048;i=i+1)begin : test_three
   reg left,top,bottom,zero,w3,w4,w5,a,b,t,sel,pst,xg,wc;
   {tap3,tap,side[6],u3}=i[10:0];
   side[5:0]=(i*37)^(i>>3);side[1]=u3[0];
   side[18:7]=(i*1171)^(i<<3);
   west[3]=side[14];west[0]=side[15];
   u4=(i*17'h1b197)^(i>>2);u4[12]=u3[0];inputs5=(i*89)^(i>>1);
   read_en=1;expected=tap;expected3=tap3;check;
   read_en=0;check;
   a=u3[3] & (u3[4] | (u3[0] & (u3[1]|u3[2])));
   w3=a | u3[5] | (~u3[6] & ~tap3 & side[6]);
   left=tap[0] & u4[16] & (u4[2] | (u4[0]&u4[1]));
   top=(u4[4] | (u4[5]&u4[6])) & u4[7] & u4[8];
   bottom=u4[4] & ~tap3 & (u4[15] | (u4[14]&u4[13]));
   zero=tap3 & ~(u4[10] | u4[6] | u4[11]);
   w4=~(u4[3] | left | (u4[0] & (top | (u4[12] & (bottom | zero)))));
   b=side[4] | (side[6]&tap3);
   t=(side[4] & (side[11]|side[12])) | (~tap3 & side[1] & (side[9] | (u4[11]&side[10])));
   sel=(inputs5[1]&b) | (inputs5[0]&t);
   w5=~(inputs5[6] | (tap[0] ? sel : (inputs5[4]&inputs5[5])));
   pst=(~tap[0]&side[16]&side[17]) | (side[18]&side[1]);
   xg=tap[0] & ((side[4]&side[13]) | (side[1]&side[14]));
   wc=side[6] & (tap3 ? (pst&tap[1]&side[3]) : (xg | (t1&side[0])));
   if({a3,d3,d4,d5,vb,vd,common_result}!=={a,~w3,~w4,~w5,b,t,wc})
    $fatal(1,"PH3 shared path %d",i);
   clk=1;expected3=w3;expected={w5,w4};check;
   u3=~u3;u4[12]=u3[0];side[1]=u3[0];check;
   clk=0;check;
  end
  // A local witness for the two interstage transfers. Hold the
  // independent controls fixed and rotate the starting bits.
  u3=1;side=0;side[1]=1;side[6]=1;west=0;inputs5=7'b0110000;
  u4=0;u4[0]=1;u4[4]=1;u4[10]=1;u4[12]=u3[0];u4[15]=1;
  for(i=0;i<8;i=i+1)begin
   {tap3,tap}=i[2:0];read_en=1;expected3=tap3;expected=tap;check;
   read_en=0;check;
   repeat(16)begin
    clk=1;expected={expected[0],expected3};expected3=~expected3;check;
    clk=0;check;
   end
  end
  $display("PASS PH3/4/5, 2048 reads and captures with SA3 return, 128 transfers from eight seeds, REVERSE=%d",REVERSE);
  // Change only the SA2 wire at all of its taps. PH4 should now
  // capture a one even as PH3 toggles. PH5 still follows PH4.
  u3[0]=0;u4[12]=0;side[1]=0;
  for(i=0;i<8;i=i+1)begin
   {tap3,tap}=i[2:0];read_en=1;expected3=tap3;expected=tap;check;
   read_en=0;check;
   repeat(16)begin
    clk=1;expected={expected[0],1'b1};expected3=~expected3;check;
    clk=0;check;
   end
  end
  $display("PASS SA2 low blocks PH3 transfer for 128 captures, REVERSE=%d",REVERSE);
  // PH2 enables the copy into PH4 and supplies one term of PH3 D.
  // Read every starting word and exercise each PH2 input word. Change
  // PH2 D while high and check three further captures without reading.
  // The other PH2 output reaches SX2. With s3 high this
  // selects toggle when q2 is low and copy when it is high.
  join2=1;u4[2]=1;side=0;west=0;west[3]=1;
  side[2]=1;side[3]=1;side[6]=1;side[8]=1;side[9]=1;side[18]=1;
  u3=0;u3[6]=1;u3[3]=1;u3[1]=1;
  for(i=0;i<2048;i=i+1)begin : test_four
   reg w2,w3,w4,w5,shared_result,mux;
   {tap2,tap3,tap,u2}=i[10:0];
   read_en=1;expected2=tap2;expected3=tap3;expected=tap;check;
   read_en=0;check;
   repeat(4)begin
    w2=~((u2[0]&u2[1])|u2[2]|(&u2[6:3]));
    if(io2.w_PH2_other!==(&u2[6:3]))$fatal(1,"PH2 four-input product %d",i);
    w3=expected2;w4=expected2 ? expected3 : ~expected[0];w5=expected[0];
    side[13]=u2[2];check;
    mux=expected2 ? 1'b1 : side[13];
    shared_result=expected3 ? (expected2 & expected[1]) : (mux & expected[0]);
    if({ps.w_PSQ_first,ps.w_PSQ_second,ps.w_PSX_out,ps.w_PSW_out}!==
       {2'b11,mux,(~expected2 & ~expected[0] & expected[1])})
     $fatal(1,"PH2 detector selection %d",i);
    if({d2,d3,d4,d5,common_result,vb,vd,t1}!==
       {~w2,~w3,~w4,~w5,shared_result,(~expected2|expected3),(~expected3&expected2),(expected2&expected[0])})
     $fatal(1,"PH2 selection %d q=%b%b%b control=%h D=%b%b%b%b shared=%b%b%b%b",i,expected2,expected3,expected,u2,d2,d3,d4,d5,common_result,vb,vd,t1);
    clk=1;expected2=w2;expected3=w3;expected={w5,w4};check;
    u2={u2[5:0],~u2[6]};check;
    clk=0;check;
   end
  end
  $display("PASS PH2 through PH5, 16 seeds x 128 data words, 8192 captures, eight SA2 and six complementary loads, REVERSE=%d",REVERSE);
  // Constrain the two enables to opposite outputs of PH1.
  // PH2 to PH4 transfer tests above deliberately isolate this source.
  join1=1; u3[6]=0; u4[1]=1;
  for(i=0;i<8192;i=i+1)begin : test_five
   reg w1,w2,w3,w4,w5,shared_result,s,prod,term;
   u2=0;
   {tap1,tap2,tap3,tap,u4[5],side[0],u1[1],side[3],side[13],u4[2],u2[2],u1[0]}=i[12:0];
   u2[6:4]={3{u1[0]}};
   read_en=1;expected1=tap1;expected2=tap2;expected3=tap3;expected=tap;check;
   read_en=0;check;
   repeat(3)begin
    term=expected1 ? expected3 & expected[1] : u4[5] & side[0];
    prod=term & ~expected[0] & ~expected2 & side[3];
    w1=~((expected1 & u1[1]) | prod);
    w2=~(u2[2] | (~expected1 & u1[0]));
    w3=expected2 | (expected1 & ~expected3);
    s=u4[2] | ~expected1;
    w4=~((expected[0] & ~expected2 & s) | (~expected1 & expected2 & ~expected3));
    w5=expected[0];
    shared_result=expected1 & (expected3 ? (expected2 & expected[1] & side[3]) :
                   (expected[0] & (side[13] | expected2)));
    if({io1.w_PH1_term,io1.w_PH1_product,d1,d2,d3,d4,d5,common_result,vb,west1[2],west1[5],sn1[1]}!==
       {term,prod,~w1,~w2,~w3,~w4,~w5,shared_result,(~expected2|(expected1&expected3)),
        (expected1|(side[3]&expected3)),(~expected2 & expected[0] & s),~expected1})
     $fatal(1,"PH1 shared controls %d q=%b%b%b%b input=%b d=%b%b%b%b%b shared=%b",i,
            expected1,expected2,expected3,expected,u1,d1,d2,d3,d4,d5,common_result);
    clk=1;expected1=w1;expected2=w2;expected3=w3;expected={w5,w4};check;
    {u4[5],side[0],u1[1],side[3],side[13],u4[2],u2[2],u1[0]}=
      {side[0],u1[1],side[3],side[13],u4[2],u2[2],u1[0],~u4[5]};
    u2[6:4]={3{u1[0]}};check;
    clk=0;check;
   end
  end
  $display("PASS PH1 through PH5, 32 seeds x 256 control words, 24576 captures with PH1 feedback and PH2 gate, REVERSE=%d",REVERSE);
  // Attach all seven new gates. Use the same raw signals at each
  // measured tap. Vary all ten controls and five storage bits.
  join_g=1;side=0;west=0;u1=0;u2=0;u4=0;u3=0;
  u3[1]=1;u3[3]=1;u4[10]=1;u4[15]=1;inputs5=7'b0110000;
  for(i=0;i<32768;i=i+1)begin : test_shared
   reg w1,w3,w4,w5,sel,ab,low_arm,high_arm;
   {tap1,tap2,tap3,tap,side[11],side[12],side[16],side[8],inputs5[1],
    side[0],side[2],other_g,u4[5],side[3]}=i[14:0];
   read_en=1;expected1=tap1;expected2=tap2;expected3=tap3;expected=tap;check;
   read_en=0;check;
   ab=other_g | (side[0]&side[2]);
   low_arm=inputs5[1] & ~tap[0];
   high_arm=side[8] & tap[0] & ab;
   sel=side[16] | (tap[0] ? side[8]&ab : inputs5[1]);
   w1=~(~tap[0] & ~tap2 & side[3] & (tap1 ? tap3&tap[1] : u4[5]&side[0]));
   w3=tap2 | (tap1 & ~tap3 & sel);
   w4=~(~tap1 & ((tap[0] & ~tap2 & side[11]) | ((tap[0] | (u4[5]&side[3])) & side[12] & side[16]) |
                 (tap2 & tap[0] & ~tap3)));
   w5=tap[0] & ~(inputs5[1] & (~tap2 | (tap1 & tap3)));
   if({choose.w_PHG_di,choose.w_PHG_ab,choose.w_PHG_product,pre_g,next3.w_PHE_select,
       d1,d2,d3,d4,d5}!=={low_arm,ab,high_arm,~sel,sel,~w1,1'b0,~w3,~w4,~w5})
    $fatal(1,"PHG shared pattern %d select %b D %b",i,next3.w_PHE_select,{d1,d2,d3,d4,d5});
   clk=1;expected1=w1;expected2=1;expected3=w3;expected={w5,w4};check;
   clk=0;check;
  end
  $display("PASS PHG selector, PH4 feedback and ten controls, 32768 five-register captures, REVERSE=%d",REVERSE);
  // SB3 high makes PSQ_second follow SB2. Compare the candidate
  // shared stripe with an independent, opposing value on PHGA.in1.
  tap1=1;tap2=0;side=0;inputs5[1]=0;different=0;
  for(i=0;i<4096;i=i+1)begin : test_phh
   reg y,s,independent,common_ab;
   {tap3,tap,side[16],inputs5[0],side[8],side[0],side[2],west[3],hh}=i[11:0];
   other_g=~west[3];try_psq=0;
   west[1]=1;west[2]=hh[0];side[17]=hh[2];
   read_en=1;expected1=1;expected2=0;expected3=tap3;expected=tap;check;
   read_en=0;check;
   common_ab=west[3] | (side[0]&side[2]);
   y=inputs5[0] | (side[8]&common_ab);
   s=inputs5[0] | (tap[1] ? hh[2] : &hh[1:0]);
   independent=d3;
   if(d3!==~(~tap3 & (side[16] | (tap[0]&side[8]&(other_g | (side[0]&side[2]))))))
    $fatal(1,"PHGA independent input %d",i);
   try_psq=1;check;
   if({ps.w_PSQ_second,choose.w_PHG_ab,ps.w_PSY_out,ps.w_PSY_g,d3}!==
      {west[3],common_ab,common_ab,y,~(~tap3 & (side[16] | (tap[0]&side[8]&common_ab)))})
    $fatal(1,"PHGA trial via PSQ %d",i);
   if(d3!=independent)different=different+1;
   if({ps.w_PSW_t,ps.w_PST_product}!=={(~tap[1]&hh[0]),(side[16]&~tap[0]&hh[2])})
    $fatal(1,"PHH shared PSWT or PSTN input %d",i);
   if({products.w_PHH_triple,products.w_PHH_pair,products.w_PHH_sum,lower_result}!==
      {(~tap[1]&(&hh[1:0])),(tap[1]&hh[2]),s,((~tap3&y)|(side[16]&s))})
    $fatal(1,"PHH products %d",i);
  end
  if(different!=192)$fatal(1,"PHGA alternatives %d",different);
  $display("PASS PHH outputs and trial PHGA join, 4096 reads, 192 changed PH3 inputs, REVERSE=%d",REVERSE);
  // With q1 and q2 low, the southern return alone chooses next q3.
  // PST_b and T3 high, PHH_b and PSY_d low, SB2 high.
  join_h=1;side=0;side[16]=1;side[17]=1;west=4'b1000;hh=0;
  tap1=0;tap2=0;inputs5=7'b0110000;
  for(i=0;i<256;i=i+1)begin : test_return
   reg v,r;
   {tap3,tap,side[8],return_controls}=i[7:0];
   read_en=1;expected1=0;expected2=0;expected3=tap3;expected=tap;check;
   read_en=0;check;
   v=tap[1] | (~tap3 & side[8]);
   r=return_controls[3] & ((v & return_controls[0]) | (&return_controls[2:1]));
   if({first.w_PHF_d,lower_result,returned,d3}!=={ps.w_PSY_d,v,r,~r})$fatal(1,"PHH return %d",i);
   clk=1;expected1=1;expected2=1;expected3=r;expected={tap[0],1'b1};check;
   clk=0;check;
  end
  $display("PASS PHH return through PHEN, 256 PH3 captures, REVERSE=%d",REVERSE);
  // Close the bottom branch. Vary all eight PHJ controls, the
  // enable and q4/q5. Check q3 independently at capture. Sample the
  // neighboring D ports only to track their incidental changes.
  join_j=1;tap3=1;
  for(i=0;i<2048;i=i+1)begin : test_bottom
   reg v,r,d;
   {tap,side[3],inputs5[0],inputs5[5],bottom_inputs,side[12]}=i[10:0];
   read_en=1;expected1=0;expected2=0;expected3=tap3;expected=tap;check;
   read_en=0;check;
   d=inputs5[0];
   v=(d & side[12]) | (inputs5[5] & ((d & (|bottom_inputs[2:1])) | (&bottom_inputs[5:3])));
   r=side[3] & (((tap[1] | d) & ~tap[0]) | (v & tap[1]));
   if({bottom.w_PHJ_b,lower.w_PHD_o2,return_path.w_PHH_en,io1.w_PHC_d}!==
      {next4.w_PH4_step,next4.w_PH4_step,next4.w_PH4_z,next4.w_PH4_z})
    $fatal(1,"PHJ shared controls %d",i);
   if({ps.w_PSY_d,a3,bottom_result,lower_result,returned,d3}!=={d,1'b0,v,(tap[1]|d),r,~r})
    $fatal(1,"PHJ return %d got %b",i,{ps.w_PSY_d,a3,bottom_result,lower_result,returned,d3});
   expected=~{d5,d4};expected1=~d1;expected2=~d2;expected3=r;
   clk=1;check;clk=0;check;
  end
  $display("PASS PHJ bottom branch, shared PHC_d and PH4_step, PH4/5 taps, 2048 PH3 captures, REVERSE=%d",REVERSE);
  // Attach all three stepped arms and PH2Y. With T3, PSY_d,
  // PSY_e, PSV_a and PH5_west low only the bottom product can set q3.
  join_k=1;side=0;west=0;inputs5=0;u3=0;other_g=0;try_psq=0;
  different=0;
  for(i=0;i<2048;i=i+1)begin : test_lower_inputs
   reg left_term,right_term,value,w3,w5;
   {tap1,tap2,tap3,tap,west[3],side[3],u4[11],sw8_k,east_k,h_k}=i[10:0];
   side[0]=h_k;side[2]=h_k;
   read_en=1;expected1=tap1;expected2=tap2;expected3=tap3;expected=tap;check;
   read_en=0;check;
   left_term=tap1 & side[3] & (h_k | west[3]);
   right_term=~tap1 & tap[1] & sw8_k & east_k;
   value=(~tap[1] & tap1) | (~tap3 & (left_term | right_term));
   w3=side[3] & tap[1] & tap2 & tap1 & u4[11] & tap3;
   w5=~(~tap[0] & tap2 & value);
   if({ps.w_PSW_u,ps.w_PSQ_second,previous.w_PHK_left,previous.w_PHK_right,outer5}!==
      {h_k,west[3],left_term,right_term,value})$fatal(1,"PHK products %d",i);
   if({bottom.w_PHJ_r,bottom.w_PHJ_s,bottom.w_PHJ_t,bottom.w_PH5_b,next5.w_PH5_b}!==
      {tap1,u4[11],tap3,tap2,tap2})$fatal(1,"PHK PHJ taps %d",i);
   if({a3,pre_g,lower_result,returned,d3,d5}!=={1'b0,1'b1,1'b0,w3,~w3,~w5})
    $fatal(1,"PHK D %d got %b",i,{a3,pre_g,lower_result,returned,d3,d5});
   if(w3)different=different+1;
   expected={w5,~d4};expected1=~d1;expected2=~d2;expected3=w3;
   clk=1;check;clk=0;check;
  end
  if(different!=32)$fatal(1,"PHK PH3 high count %d",different);
  $display("PASS PHK and stepped PHJ inputs, 2048 PH3 and PH5 captures, REVERSE=%d",REVERSE);
  // Connect the western PH5 input. With PSV_g low, the two PH5
  // products see opposite q3 phases except for the direct q1 & ~q5 path.
  join_l=1;side=0;west=0;u2=0;sw8_k=1;east_k=1;h_k=0;
  different=0;
  for(i=0;i<4096;i=i+1)begin : test_west_input
   reg p,any5,sum,sel,west5,outer,w5;
   {tap1,tap2,tap3,tap,side[3],sw1_l,u2[5],west[3:1],h_k}=i[11:0];
   side[0]=h_k;side[2]=h_k;
   read_en=1;expected1=tap1;expected2=tap2;expected3=tap3;expected=tap;check;
   read_en=0;check;
   p=sw1_l & ~tap1 & u2[5];
   any5=p | ~tap[1];
   sum=tap[1] ? (west[3] & ~tap[0] & ~tap2) : (&west[2:1]);
   sel=(tap2 & any5) | (tap1 & sum);
   west5=side[3] & tap3 & sel;
   outer=(tap1 & ~tap[1]) | (~tap3 & ((tap1 & side[3] & (h_k | west[3])) | (~tap1 & tap[1])));
   w5=~(west5 | (~tap[0] & tap2 & outer));
   if({western.w_PHL_product,western.w_PHL_any,ps.w_PSW_sum,western.w_PHL_select,west5_in}!=={p,any5,sum,sel,west5})
    $fatal(1,"PHL gates %d",i);
   if({ps.w_PSV_g,outer5,d5}!=={1'b0,outer,~w5})$fatal(1,"PHL PH5 D %d",i);
   if(tap1 && tap2 && tap3 && side[3] && w5!==tap[1])$fatal(1,"PHL hold %d",i);
   if(west5 && ~(~tap[0] & tap2 & outer))different=different+1;
   expected={w5,~d4};expected1=~d1;expected2=~d2;expected3=~d3;
   clk=1;check;clk=0;check;
  end
  if(different!=288)$fatal(1,"PHL distinct captures %d",different);
  $display("PASS PHL west input with PSWK and PHK, 4096 PH5 captures, REVERSE=%d",REVERSE);
  join_l=0;sw1_l=0;u2=0;
  join_k=0;sw8_k=0;h_k=0;east_k=0;
  join_j=0;
  join_h=0;try_psq=0;join_g=0;
  join1=0;tap1=0;
  join2=0;tap2=0;
  join3=0;full_path=0;side=0;west=0;
  // Isolate feedback. The previous PSTY value goes through SX
  // into D4, while D5 selects its complement. Vary only the seed.
  u4=0;u4[16]=1;u4[2]=1;inputs5=7'b0110000;
  for(i=0;i<4;i=i+1)begin
   tap=i[1:0];read_en=1;expected=tap;check;
   read_en=0;check;
   repeat(16)begin
    clk=1;expected={expected[0],~expected[0]};check;
    clk=0;check;
   end
  end
  $display("PASS PH4 toggle and PH5 previous bit, 4 seeds, 64 captures, REVERSE=%d",REVERSE);
  $display("PASS PH4/5 connected paths, 256 reads and 1024 consecutive captures, REVERSE=%d",REVERSE);
  $display("PASS PH5 W selector, 64 read patterns, REVERSE=%d",REVERSE);
  $display("PASS PH5 D from both PH4 branches, 1024 linked captures, REVERSE=%d",REVERSE);
  $display("PASS PH4/5 conditional read, capture and hold, SA4 H/K return, 16 tap/data pairs, REVERSE=%d",REVERSE);
 end
endmodule

// Exercise both assignments of the observed buffer turns. Port order is
// EE1..3, EM1..4, EE0, EM0, EW0, EW1. EM4 crosses the channel to EE4, EE1 stops before SD1.
module tbNorth;
 integer v,i,j;
 reg [10:0] mn,sn,ctl,ret;
 wire clk=v[2];
 wire [10:0] load_data={11{v[0]}} ^ (11'b1 << v[10:7]);
 wire [10:0] feedback={11{v[1]}} ^ 11'h4ca;
 wire [10:0] cp,cn,mx;
 wire [10:0] hi,lo;
 wire [135:0] o;
 wire [15:0] tap={16{v[3]}} ^ 16'h569a ^ (16'h0101<<v[10:8]);
 wire read_enable=v[11];
 wire [10:0] g={o[70],o[76],o[82],ctl[7],o[130],o[100],o[94],o[88],o[124],o[118],ctl[0]};
 wire [10:0] aux={o[71],o[77],o[83],~ret[7],o[131],o[101],~ret[4],o[89],o[125],o[119],~ret[0]};
 // Second pass only. Follow each conditional data output back to the
 // input switch of its proposed destination. Leave mn, sn and mf open.
 wire [10:0] proposed_d;
 wire [10:0] input_d=v[12] ? proposed_d : load_data;
 wire [10:0] lower_control,lower_out;
 wire [10:0] lower_g={g[10:7],v[8],g[5:0]};
 north_partial bank(clk,input_d,feedback,mn,sn,g,aux,hi,lo,cp,cn,mx,v[8],mn,sn,lower_control,lower_out);
 wire [10:0] selected=clk ? mn : sn;
 // Both arms connected gives a mux. EM2 has only G connected.
 wire [10:0] local_result=~((~selected & ctl) | ret);
 wire [10:0] ctrl_out={read_enable ? {tap[5],tap[6],tap[7]} : selected[10:8],local_result[7],read_enable ? tap[15] : selected[6],read_enable ? tap[10] : selected[5],
   (selected[4] | (read_enable & tap[9])) & ~ret[4],
   read_enable ? tap[8] : selected[3],read_enable ? tap[14:13] : selected[2:1],local_result[0]};
 reg swap;
 wire [10:0] x=swap ? ~hi : ~lo;
 wire [10:0] paired_y=swap ? ~lo : ~hi;
 wire [10:0] y={paired_y[10:7],paired_y[6:4],v[8],paired_y[2:0]}; // EM1 center unresolved
 wire [10:0] want_x=swap ? selected : ~ctrl_out;
 wire [10:0] expected_pair=swap ? ~ctrl_out : selected;
 wire [10:0] want_y={expected_pair[10:7],expected_pair[6:4],v[8],expected_pair[2:0]};
 // The east_slices interface expects post-buffer test levels.
 wire [15:0] word={y[6],y[2:1],2'b00,y[5:3],y[8],v[4],y[10],5'b0};
 reg [69:0] d;
 wire [3:0] end_gates;
 east_slices loads(d,tap,word,o,1'b0,1'b1,1'b1,read_enable,,,v[10:9],end_gates);
 always @* begin
  d=0;
  d[6]=y[7];
  {d[68],d[61],d[33],d[5]}=x[10:7];
  for(i=0;i<7;i=i+1) begin
   j=(i==6) ? 3 : (i>=3) ? i+1 : i;
   d[7*j]=x[i]; d[7*j+2]=y[i];
   d[7*j+1]=v[5]; d[7*j+3]=v[6];
  end
 end
 genvar lane;
 for(lane=0;lane<10;lane=lane+1) begin: return_path
  localparam integer dest=(lane==0)?7:(lane==4)?8:(lane>=8)?lane+1:(lane>4)?lane-2:lane-1;
  candidate_data data_test(o[4*lane+2],o[4*lane+3],proposed_d[dest]);
 end
 candidate_data em4_test(end_gates[2],end_gates[3],proposed_d[6]);
 // Reference in register order. The last three ordinary AOI inputs
 // have no modeled X/Y pair here and are held low.
 wire [10:0] want_i={2'b11,~((want_x[3]&v[5])|(want_y[3]&v[6])),
     ~((want_x[0]&v[5])|(want_y[0]&v[6])),v[9]&v[10],1'b1,
     ~((want_x[5:4]&{2{v[5]}})|(want_y[5:4]&{2{v[6]}})),
     ~((want_x[6]&v[5])|(want_y[6]&v[6])),
     ~((want_x[2:1]&{2{v[5]}})|(want_y[2:1]&{2{v[6]}}))};
 wire [10:0] want_d=v[9] ? (want_x ^ want_i) : ~want_i;
 integer b,a;
 initial begin
  for(v=0;v<8192;v=v+1) begin
   swap=v[7];mn={11{v[0]}} ^ (11'b1<<v[10:7]);sn={11{v[1]}} ^ 11'h536;
   ctl={11{v[3]}} ^ 11'h356;ret={11{v[4]}} ^ 11'h619;
   #1;
   if(cp!=={11{clk}} || cn!=={11{~clk}} || mx!==(clk ? feedback : (v[12] ? want_d : load_data)))
    $fatal(1,"northern clock or input switches %d",v);
   if(proposed_d!==want_d)$fatal(1,"conditional data return %d %b %b",v,proposed_d,want_d);
   if(lower_control!==(aux & ~(mn & lower_g)) || lower_out!==~sn)$fatal(1,"lower bank %d",v);
   if(hi!==~selected || lo!==ctrl_out) $fatal(1,"northern transfer %d",v);
   for(b=0;b<7;b=b+1) begin
    a=(b==6) ? 3 : (b>=3) ? b+1 : b;
    if(o[4*a]!==~((want_x[b]&v[5])|(want_y[b]&v[6]))) $fatal(1,"northern AOI %d %d",b,v);
   end
   if({o[39],o[35],o[19],o[3],end_gates[3],o[31],o[27],o[23],o[15],o[11],o[7]}!==({11{v[9]}} & ~want_x))
    $fatal(1,"northern gated X returns %d",v);
   if({o[87],o[81],o[75]}!==~{want_y[8],v[4],want_y[10]} || loads.w_EE0_Y!==want_y[7])
    $fatal(1,"SB4–SB2 load paths or EE0 output %d",v);
   if({o[135],o[129],o[123],o[117],o[105],o[99],o[93]}!==~{want_y[6],want_y[2:1],1'b0,want_y[5:3]})
    $fatal(1,"north to register inputs %d",v);
  end
  $display("PASS eleven shared clock and input sections, eleven northern transfer and control sections, 4096 independent and 4096 conditional data patterns, eight paired returns, eleven gated X paths, both buffer assignments");
 end
endmodule

// Conditional closures. Neither ordering is imposed on the device table.
// Eight proposed pairs use actual G/J switches. Only this closed test
// also assumes the short offset from SD4 G reaches EM4 ctl_b.
module tbNorthCycle #(parameter REVERSE=0);
 reg clk,init,read_en,w,f;
 // Use only the shared clock. No data path from the eleven blocks
 // to these seven cells has been assigned.
 reg [6:0] pr_data,pr_expected;
 wire [9:0] pr_q,pr_qn;
 compact_bank compact(1'b0,1'b0,clk,{pr_data,3'b0},pr_q,pr_qn);
 reg [15:0] tap;
 reg [10:0] expected,prior;
 wire [135:0] o;
 wire [3:0] tail_out;
 wire [10:0] hi,lo,mx,cp,cn,lower_out,lower_control;
 wire [10:0] mn=REVERSE ? lower_out : lower_control;
 wire [10:0] mf=REVERSE ? lower_control : lower_out;
 wire [10:0] drive=REVERSE ? lower_out : mx;
 wire [10:0] lower_in=REVERSE ? mx : lower_control;
 wire [10:0] g={o[70],o[76],o[82],1'b1,o[130],o[100],1'b1,o[88],o[124],o[118],1'b1};
 wire [10:0] aux=init ? 11'b0 : {o[71],o[77],o[83],1'b1,o[131],o[101],1'b1,o[89],o[125],o[119],1'b1};
 wire [10:0] data;
 north_partial bank(clk,data,mf,mn,lo,g,aux,hi,lo,cp,cn,mx,g[6],drive,lower_in,lower_control,lower_out);
 // X is the inverted upper control. Hold the AOI enables low so
 // ordinary I is high. This isolates the feedback polarity.
 reg [69:0] d;
 always @* begin
  d=0;
  {d[68],d[61],d[33],d[5],d[21],d[42],d[35],d[28],d[14],d[7],d[0]}=~lo;
 end
 east_slices gates(d,tap,16'b0,o,1'b0,1'b0,1'b1,read_en,,,{f,w},tail_out);
 for(genvar b=0;b<10;b=b+1)begin: path
  localparam integer dest=(b==0)?7:(b==4)?8:(b>=8)?b+1:(b>4)?b-2:b-1;
  candidate_data pair_gate(o[4*b+2],o[4*b+3],data[dest]);
 end
 candidate_data last_gate(tail_out[2],tail_out[3],data[6]);
 integer i;
 localparam [10:0] mask=11'b11101101110;
 wire [10:0] loaded={tap[5],tap[6],tap[7],1'b0,tap[15],tap[10],1'b0,tap[8],tap[14],tap[13],1'b0};
 task check;
 begin
  #3;
  if(lo!==expected || hi!==~expected || ^expected===1'bx)
   $fatal(1,"north cycle %d clk %b read %b reverse %d lo %b hi %b expected %b",i,clk,read_en,REVERSE,lo,hi,expected);
 end
 endtask
 initial begin
  clk=0;init=1;read_en=0;tap=0;w=0;f=0;expected=0;#3;
  init=0;check;
  for(i=0;i<64;i=i+1)begin
   pr_data={i[2:0],i[3:0]^4'ha};
   tap=(16'h1<<i[3:0]) ^ (i*101);
   read_en=1;#3;
   expected=(expected & ~mask) | loaded;check;
   read_en=0;w=i[1];f=i[0];check;
   prior=expected;
   // Independently predict captured upper control from the previous word.
   expected=w ? ~prior : 11'h7bf;
   if(w && !f) expected[6]=prior[6];
   clk=1;check;
   if(i>=2 && pr_q[9:3]!==pr_expected)$fatal(1,"Compact bank changed on north rising edge");
   w=~w;f=~f;check;
   if(!pr_expected[4] && pr_data[4])pr_expected[3:0]=pr_data[3:0];
   pr_expected[6:4]=pr_data[6:4];
   clk=0;check;
   if(i>=1 && (pr_q[9:3]!==pr_expected || pr_qn[9:3]!==~pr_expected))
    $fatal(1,"Inverted north phase or PR7 gate mismatch at %d",i);
  end
  $display("PASS shared north clock, 11 direct and 3 inverted candidates, 4 via PR7, REVERSE=%d",REVERSE);
  // Force the eight routed inputs across the active edge, then release.
  w=1;f=1;read_en=1;#3;
  expected=(expected & ~mask) | loaded;check;
  clk=1;#3;
  expected=(~expected & ~mask) | loaded;
  if(lo!==expected || hi!==(REVERSE ? (~expected ^ mask) : ~expected))$fatal(1,"north forced edge");
  read_en=0;
  if(REVERSE)expected=expected ^ mask;
  check;
  $display("PASS conditional north cycles, 11 closed blocks, 64 captures, 8 stage loads, REVERSE=%d retained mask %h",REVERSE,REVERSE ? 11'b0 : mask);
 end
endmodule

module tbMatrixInputs;
 reg [7:0] d;
 wire [7:0] n;
 matrix_inputs dut(d,n);
 integer i;
 initial begin
  for (i=0;i<256;i=i+1) begin
   d=i; #2;
   if(n !== ~d) $fatal(1,"matrix input d=%b n=%b",d,n);
  end
  $display("PASS conditional matrix inverter pairs, 256 input words");
  $finish;
 end
endmodule

module tbProcessorControls;
 reg [6:0] d;
 wire [4:0] y;
 processor_controls bank(d,y);
 integer i;
 initial begin
  for (i=0;i<128;i=i+1) begin
   d=i; #2;
   if(y !== {(|d[6:5]),~(|d[6:5]),(|d[4:3]),~(|d[4:3]),~(&d[2:0])})
    $fatal(1,"processor controls d=%b y=%b",d,y);
  end
  $display("PASS conditional processor controls, 128 vectors");
  $finish;
 end
endmodule

// Conditional direction at the two repeated banks. The buried ROM
// crossing is excluded. Drive the existing selector and decoder models.
module tbWestChoices;
 reg sel,other,b,c,d,e;
 reg [3:0] t;
 reg [5:2] hi,lo;
 wire [5:2] y,n;
 wire [7:3] h;
 wire wx_nor,wx_y,wx_out;
 west_choices bank(sel,other,b,c,d,e,t,hi,lo,y,n,h,wx_nor,wx_y,wx_out);
 integer i;
 initial begin
  for(i=0;i<262144;i=i+1) begin
   {sel,other,b,c,d,e,t,hi,lo}=i;
   #2;
   if (y !== ~(sel ? hi : lo) || n !== {4{~sel}})
    $fatal(1,"WM selection %b",i);
   if (h !== {~(b & e),~(other & t[0]),~(|t[3:1]),~(c & d),~(other | b)})
    $fatal(1,"WH gates %b",i);
   if (wx_nor !== ~(b | d) || wx_y !== (b | d) || wx_out !== ~(b | d))
    $fatal(1,"Middle pad candidates %b",i);
  end
  $display("PASS four western selectors and eight gates, tentative WX link, 262144 patterns");
  $finish;
 end
endmodule

module tbWestRepeaters;
 reg src,d2,d4,sel,alt,b,a;
 reg [2:0] local_a;
 wire shared,wd0,wn,row_line,w2,w3,w4,an,bn;
 wire [4:0] chosen;
 wire [3:0] et;
 wire [11:0] copies;
 west_repeaters bank(src,d2,d4,shared,wd0,wn,row_line,w2,w3,w4);
 north_selectors mux({3'b000,alt,shared,sel},chosen);
 four_way_controls first(a,b,shared,et,an,bn);
 mirror_controls others(local_a,b,shared,copies);
 integer i;
 initial begin
  for(i=0;i<1024;i=i+1) begin
   {src,d2,d4,sel,alt,b,a,local_a}=i;
   #2;
   if ({shared,wd0,wn,row_line,w2,w3,w4} !== {src,~src,~src,src,~d2,src,~d4})
    $fatal(1,"western inverter direction %b",i);
   if (chosen[1] !== (sel ? ~alt : ~src)) $fatal(1,"SN1 selection %b",i);
   if (et[2] !== (~src | b) || {copies[10],copies[6],copies[2]} !== {3{~src | b}})
    $fatal(1,"shared decoder arm %b",i);
  end
  $display("PASS conditional western driver and repeaters, SN1 and four decoder arms, 1024 patterns");
  $finish;
 end
endmodule

module tbFourWay;
reg a,b,alternate_a;
wire [3:0] n;
wire an,bn;
four_way_controls dut(a,b,alternate_a,n,an,bn);
reg [1:0] pad_address;
reg [2:0] other_data;
wire et1_data=other_data[0];
wire et3_data,et4_data;
west_et_data approaches(other_data[1],other_data[2],et3_data,et4_data);
wire any_pad;
west_side_control wy(pad_address[1],pad_address[0],1'b0,1'b0,1'b0,,any_pad,,,);
wire et_result=|(~n & {et4_data,et3_data,any_pad,et1_data});
reg [2:0] local_a;
wire [11:0] mirrored;
// The order across the rail remains provisional. Drive the four
// paths independently in measured west-to-east order Z, U, V, T.
reg [2:0] zuv_input;
wire u7,v7,z7;
reg [2:0] uvz5;
wire v5,z5;
west_vz5_data vz5(uvz5[1],uvz5[0],v5,z5);
// EUX.in5 is driven at the measured contact, with unknown upstream polarity.
wire [3:0] active5=~{n[2],mirrored[6],mirrored[2],mirrored[10]};
wire [3:0] contribution5=active5 & {et3_data,v5,uvz5[2],z5};
west_uvz_data uvz(zuv_input[1],zuv_input[2],zuv_input[0],u7,v7,z7);
wire [3:0] active7=~{n[3],mirrored[7],mirrored[3],mirrored[11]};
wire [3:0] contribution7=active7 & {et4_data,v7,u7,z7};
mirror_controls copies(local_a,b,alternate_a,mirrored);
integer i,j;
reg [3:0] expected;
integer none,overlap;
initial begin
  none=0;
  overlap=0;
  for (i=0;i<8;i=i+1) begin
    {alternate_a,b,a}=i;
    #2;
    expected={~a & ~b,alternate_a & ~b,~a & b,a & b};
    if ({an,bn,n} !== {~a,~b,~expected}) $fatal(1,"ET controls %b",i);
    if (alternate_a==a) begin
      if (~n !== (4'b1000 >> {b,a})) $fatal(1,"ET select order");
      // Conditional AND-OR interpretation of the unresolved central block.
      for (j=0;j<16;j=j+1)
        if ((|(~n & j[3:0])) !== j[3-{b,a}]) $fatal(1,"ET data order");
    end else if (n==4'b1111) none=none+1;
    else if ((~n & (~n-4'b1))!=4'b0) overlap=overlap+1;
  end
  if (none!=1 || overlap!=1) $fatal(1,"ET independent input cases");
  $display("PASS ET eight controls, 64 conditional selections, one missing and one double selection if independent");
  // ETX.in4 lies beside ET2. ETX.in5 and in7 appear to come from
  // separate inverters. The internal AND-OR combination is conditional.
  for(i=0;i<256;i=i+1) begin
    {other_data,alternate_a,b,a,pad_address}=i;
    #3;
    if({et4_data,et3_data}!==~other_data[2:1]) $fatal(1,"ETX.in5,in7 polarity %d",i);
    if(any_pad!==(pad_address!=0)) $fatal(1,"WY to ETX.in4 %d",i);
    if(!a && b) begin
      if(n!==4'b1101 || et_result!==(pad_address!=0))
        $fatal(1,"ET2 selection of WY %d",i);
    end else if(et_result!==(other_data[0] & a & b | ~other_data[1] & alternate_a & ~b | ~other_data[2] & ~a & ~b))
      $fatal(1,"WY leaked into another arm %d",i);
  end
  $display("PASS WY to ETX.in4, in5 and in7, 256 conditional selections, ET2 independent of alternate A");
  for (i=0;i<32;i=i+1) begin
    {alternate_a,b,local_a}=i;
    #2;
    for (j=0;j<3;j=j+1) begin
      a=local_a[j];
      #2;
      if (mirrored[4*j+:4] !== ~{~a&~b,alternate_a&~b,~a&b,a&b})
        $fatal(1,"Mirror %d stimulus %b",j,i);
      if (alternate_a==a &&
          (~mirrored[4*j+:4] !== (4'b1000 >> {b,a}) ||
           mirrored[4*j+:4] !== n))
        $fatal(1,"Mirror order %d stimulus %b",j,i);
    end
  end
  $display("PASS three mirrored banks, 32 shared and independent control patterns");
  for (i=0;i<1024;i=i+1) begin
    {other_data[2],zuv_input,alternate_a,b,a,local_a}=i;
    #3;
    if ({et4_data,v7,u7,z7}!==~{other_data[2],zuv_input})
      $fatal(1,"in7 lane polarity %d",i);
    if (active7!==({4{!b}} & ~{a,local_a[1],local_a[0],local_a[2]}))
      $fatal(1,"in7 local select %d",i);
    if (contribution7!==~({other_data[2],zuv_input}|{a,local_a[1],local_a[0],local_a[2]}|{4{b}}))
      $fatal(1,"in7 lane order %d",i);
  end
  $display("PASS EZX, EUX, EVX, ETX in7, 1024 independent lane and control patterns under adjacent enable hypothesis");
  // Exercise both adjacent terms together, including the cases
  // where independent local and alternate A select both or neither.
  for (i=0;i<16384;i=i+1) begin
    {other_data[2:1],zuv_input,uvz5,alternate_a,b,a,local_a}=i;
    #3;
    if ({et3_data,v5,z5}!==~{other_data[1],uvz5[1:0]}) $fatal(1,"in5 polarity %d",i);
    if (active5!=={4{alternate_a && !b}}) $fatal(1,"in5 common gate %d",i);
    expected=({4{alternate_a && !b}} & {~other_data[1],~uvz5[1],uvz5[2],~uvz5[0]}) |
      ~({other_data[2],zuv_input}|{a,local_a[1],local_a[0],local_a[2]}|{4{b}});
    if ((contribution5 | contribution7)!==expected) $fatal(1,"in5 and in7 terms %d",i);
  end
  $display("PASS four conditional in5 and in7 terms, 16384 patterns, EUX.in5 driven at the contact");
  $finish;
end
endmodule

// Two possible internal orders. The two middle enables stay independent.
// The measured WAC branch supplies aux in both interpretations.
module mb_trial #(parameter REVERSE=0)(
 input wire feed,d,a,b,aux,
 output wire hi,lo,mx,x,y,copied,clk,cp,cn);
 wire lower_control,lower_out;
 wire mn=REVERSE ? lower_out : lower_control;
 wire mf=REVERSE ? lower_control : lower_out;
 wire drive=REVERSE ? lower_out : mx;
 wire lower_in=REVERSE ? mx : lower_control;
 mb_buffers buffers(feed,hi,lo,clk,y,x,copied);
 mb_partial bank(clk,d,mf,mn,lo,a,aux,hi,lo,cp,cn,mx,b,drive,lower_in,lower_control,lower_out);
endmodule

// Load both banks, then change only one detector at a time.
// The stimulus represents the complementary shift-register drains.
// Physical order is left to right. A and B have no assigned polarity.
// Drive one endpoint at a time to expose shorts and floating nodes.
module tbMLBuffers;
reg [3:0] flags;
reg south,z1,x2;
wire [1:0] sel;
wire d2;
ml_control dut(flags,south,z1,x2,sel,d2);
integer i,k;
reg enabled,load,count_n;
initial begin
 // Enter each state from each single-bit neighbor, including all flag inputs.
 for(i=0;i<128;i=i+1) for(k=0;k<7;k=k+1) begin
  {flags,south,z1,x2}=i^(1<<k); #2;
  {flags,south,z1,x2}=i; #2;
  enabled=(flags==0);
  load=enabled && !south;
  count_n=enabled && z1;
  if({dut.w_ML_flag,dut.w_ML_flag_n,dut.w_ML_load_raw,dut.w_ML_load_n,
      dut.w_ML_count_raw,dut.w_ML_count_n,sel,d2} !==
     {enabled,!enabled,load,!load,!count_n,count_n,!count_n,load,count_n || !x2})
   $fatal(1,"ML buffer path state %d changed bit %d",i,k);
 end
 $display("PASS ML buffer contacts, six internal nodes and three outputs, 896 directed transitions");
 $finish;
end
endmodule

module tbRamColumnPass;
reg [3:0] sel;
reg [63:0] fd, expected;
reg [15:0] pd, seen;
wire [63:0] feeds;
wire [15:0] pair_w;
assign feeds=fd;
assign pair_w=pd;
ram_column_pass dut(sel,feeds,pair_w);
integer mask, lane, col, polarity, bitpos;
function integer pos(input integer lane_id, input integer selection);
 pos=8*(lane_id/2)+2*((lane_id<8)?3-selection:selection)+(lane_id%2);
endfunction
initial begin
 for(mask=0;mask<16;mask=mask+1) begin
  sel=mask;
  for(lane=0;lane<16;lane=lane+1)
   for(polarity=0;polarity<2;polarity=polarity+1) begin
    fd='z; pd='z; pd[lane]=polarity[0]; expected='z;
    for(col=0;col<4;col=col+1)
     if(sel[col]) expected[pos(lane,col)]=polarity[0];
    #1;
    if(feeds!==expected || pair_w!==pd) $fatal(1,"reverse route mask %h lane %d",mask,lane);
    pd='z;
    for(col=0;col<4;col=col+1) begin
     bitpos=pos(lane,col);
     fd='z; fd[bitpos]=polarity[0]; seen='z;
     if(sel[col]) seen[lane]=polarity[0];
     #1;
     if(pair_w!==seen || feeds!==(sel[col]?expected:fd)) $fatal(1,"forward route mask %h lane %d col %d",mask,lane,col);
    end
   end
 end
 sel=3; fd='z; pd='z;
 for(lane=0;lane<16;lane=lane+1) begin
  fd[pos(lane,0)]=0; fd[pos(lane,1)]=1;
 end
 #1;
 if(pair_w!==16'hxxxx) $fatal(1,"opposed drives should contend");
 $display("PASS RAM column pass hypothesis, 16 select masks, 2560 endpoint trials and overlapping drives");
 $finish;
end
endmodule

module tbLatchBanks;
reg clk,clear,sample_clear,d,flag,s;
reg [7:0] data;
wire sampled,lo,n,inv,strobe,tn,td,tq,tlo,f,i,g,all_high;
wire [7:0] y,bar,byte_q,byte_n;
wire [4:0] west_q,west_n;
wire hold_west,inhibit_west;
integer k;
ml_sample sample(clk,sample_clear,d,flag,sampled,lo,n,inv);
wire [6:0] ri_out;
reg [4:0] rb,rc;
reg rt,rs;
wire [4:0] ry;
wire [3:0] driven_b;
ri_drivers input_row(rb[3:0],driven_b);
ri_bank memory_row(rt,rs,{rb[4],driven_b},{rc[4:3],data[3],rc[1:0]},ry);
ml_ri rom_inputs({data[7:3],west_q[0],west_q[1]},ri_out);
ml_west_latches west(inv,clear,data[4:0],strobe,west_q,west_n,all_high,hold_west,inhibit_west);
ml_bottom bottom(clk,clear,1'b1,s,tn,td,tq,tlo);
ml_t_decode dec(tlo,s,1'b0,1'b0,f,i,g,bar,y);
ml_latches bank(clear,y,bar,data,byte_q,byte_n);
wire [7:0] ram_arms;
ml_ram_arms physical_order(byte_q,ram_arms);
task check_banks(input [7:0] word,input [4:0] part,input [1:0] enables);
 begin
  #3;
  if (ram_arms !== {word[4],word[5],word[6],word[7],word[3:0]})
    $fatal(1,"RAM group ordering at %h, arms %h",word,ram_arms);
  if (ri_out !== ~{data[7:3],part[0],part[1]}) $fatal(1,"ROM inverter bank at %h",k);
  if ({all_high,hold_west,inhibit_west} !== {&part,~&part,&part}) $fatal(1,"five-bit detector on %h at %h",part,k);
  if ({byte_q,byte_n,west_q,west_n,g,strobe} !== {word,~word,part,~part,enables} || n!==strobe)
    $fatal(1,"bank mismatch at %h, byte %h west %h strobes %b",k,byte_q,west_q,{g,strobe});
 end
endtask
initial begin
 for(k=0;k<256;k=k+1) begin
  clk=0; clear=0; sample_clear=0; d=1; s=1; flag=0; data=k;
  check_banks(0,0,0);
  clear=1; sample_clear=1; #3; clk=1; #3; clk=0; #3;
  d=0; s=0; check_banks(k,k,3);
  flag=1; #3; data=~k; check_banks(~k,k,2);
  s=1; #3; flag=0; check_banks(~k,~k,1);
  data=k; check_banks(~k,k,1);
  clk=1; #3; data=~k; check_banks(~k,k,0);
  clear=0; check_banks(0,0,0);
 end
 // The third stripe and the ROM inverter share the same stimulus.
 for(k=0;k<4096;k=k+1) begin
  {rt,rs,rb,rc}=k;
  data[3]=rc[2]; #3;
  case ({rt,rs})
   0: if(ry!==5'b11111) $fatal(1,"RI disabled %h",k);
   1: if(ry!==~rc || ry[2]!==ri_out[2]) $fatal(1,"RI C %h",k);
   2: if(ry!=={~rb[4],rb[3:0]}) $fatal(1,"RI B %h",k);
   3: if(ry!==({~rb[4],rb[3:0]} & ~rc)) $fatal(1,"RI both %h",k);
  endcase
  if(ri_out[2]!==~rc[2]) $fatal(1,"RI shared input %h",k);
 end
 $display("PASS RIB, four RBI drivers and MLRI3 shared stripe, 4096 patterns");
 $display("PASS MLW and MLT shared returns, 256 bytes, both, either, hold, clear, five-bit detector and seven ROM inverters");
 $finish;
end
endmodule

// The control bits have complementary outputs. Exercise all settings
// of their two enables, including both asserted and neither asserted.
module tbIndex;
reg clk,ctl,e,f,g,wr;
reg [1:0] src,old,expected;
reg [3:0] data;
wire j3,dec,c,r,w,j1,u,first,second,z;
wire [1:0] q,qn,d;
integer k,i,writes;
reg from_shift=0,serial=0;
wire [3:0] bottom,top,top_n;
wire sample;
ml_parallel lower(clk,ctl,{bottom[2:0],serial},bottom,);
ml_extension upper(clk,ctl,bottom[3],1'b1,1'b0,4'b0,top,top_n,);
ml_j_inputs conditions(1'b0,1'b1,1'b0,e,f,from_shift ? top[3] : g,j3,dec,c,r,w,j1,u);
ml_write strobe(j1,sample);
ml_index bits(clk,ctl,j1,from_shift ? sample : wr,from_shift ? {top[2],top_n[1]} : src,q,qn,d);
wire [3:0] inverted;
reg [5:0] count_word;
reg check_decode=0;
wire [3:0] decoded;
ml_decode comparator(count_word,~count_word[0],decoded);
ml_data drivers(check_decode ? decoded : data,inverted);
ml_selectors tree(inverted,{q[0],qn[0]},{q[1],qn[1]},first,second,z);
// Conditional W tap. Drive both sides from the actual S4 storage cell.
reg wg,wflag,ws,wt,wr_line,we,wl,wlo,wthird;
wire pad_next,enable_w;
wire [7:0] latch_w;
ml_g_return selected_output(~clk,ctl,wg,wflag,q[0],qn[0],ws,wt,wr_line,we,wl,,,,pad_next,,,,);
ml_t_decode selected_capture(wlo,ws,wthird,q[0],,,enable_w,,latch_w);
task check_index(input [1:0] state);
 begin
  #3;
  if (q!==state || qn!==~state || z!==~data[{~state[1],state[0]}] || inverted!==~data)
   $fatal(1,"selector %h expected %b saw %b/%b z=%b",k,state,q,qn,z);
 end
endtask
initial begin
 for(k=0;k<2048;k=k+1) begin
  {src,wg,wflag,ws,wt,wr_line,we,wl,wlo,wthird}=k;
  clk=0; ctl=0; e=0; f=0; g=1; wr=1; #3;
  ctl=1; #3; clk=1; #3;
  if(q!==src || pad_next!==(src[0] ? (wg & wflag) : (ws & wt & wr_line & ~(we & wl))))
    $fatal(1,"S4 output selection %h",k);
  if({enable_w,latch_w}!=={9{~(wlo | ws | wthird | src[0])}} || (enable_w & pad_next))
    $fatal(1,"S4 capture exclusion %h",k);
 end
 $display("PASS S4 complementary outputs to MLUA and MLTF, 2048 clocked cases");
 for(k=0;k<4096;k=k+1) begin
  clk=0; ctl=0; e=0; f=0; g=1; wr=1; src=k[1:0]; data=k[7:4];
  check_index(0);
  ctl=1; #3; clk=1; check_index(src);
  clk=0; #3;
  {e,f,g,wr,data,src,old}=k;
  expected=({2{e|f|~g}} & old) | ({2{wr}} & src);
  check_index(old);
  if (d!==expected || j1!==(e|f|~g)) $fatal(1,"index feedback %h",k);
  clk=1; check_index(expected);
  src=~src; wr=~wr; data=~data; check_index(expected);
 end
 $display("PASS ML selector, two stored controls through J1 and four western inverters, 4096 transitions");
 // Seed all four prior selections independently, then shift an entire byte
 // with the same clock as the selector. Compare with the pre-edge byte.
 writes=0;
 for(k=0;k<4096;k=k+1) begin
  from_shift=0; clk=0; ctl=0; serial=0; e=0; f=0; g=1; wr=1;
  old=k[11:10]; src=old; data=4'b1010; check_index(0);
  ctl=1; #3; clk=1; check_index(old);
  from_shift=1; {e,f}=k[9:8];
  for(i=7;i>=0;i=i-1) begin
   clk=0; serial=k[i]; check_index(old);
   if(sample!==0 || d!==old) $fatal(1,"early selector write %h %d",k,i);
   clk=1; check_index(old);
  end
  clk=0; serial=~k[0]; #3;
  if({top,bottom}!==k[7:0] || sample!==(k[7]&~k[9]&~k[8])) $fatal(1,"selector write %h",k);
  expected=sample ? {k[6],~k[5]} : old;
  if(sample) writes=writes+1;
  if(d!==expected) $fatal(1,"pre-edge decode %h",k);
  clk=1; check_index(expected);
  if(sample===1'bx || {top,bottom}!=={k[6:0],~k[0]}) $fatal(1,"shift after selector %h",k);
  if(k[7] && !k[9] && !k[8]) begin
   for(i=0;i<4;i=i+1) begin
    data=1<<i; check_index(expected);
    if(z!==(i[1:0]!=~k[6:5])) $fatal(1,"western selection %h %d",k,i);
   end
  end
 end
 if(writes!=512) $fatal(1,"selector write count %d",writes);
 $display("PASS ML serial selector, all bytes x four phases x four old values, 512 writes and 3584 holds");
 check_decode=1;
 for(k=0;k<256;k=k+1) begin
  // Shift 1, the two mode bits and five zeros before capturing S5/S4.
  clk=0; ctl=0; e=0; f=0; serial=0; count_word=k[5:0]; #3;
  ctl=1;
  for(i=7;i>=0;i=i-1) begin
   serial=(i==7) || (i==6 && k[7]) || (i==5 && k[6]); #3;
   clk=1; #3; clk=0; #3;
  end
  if(sample!==1) $fatal(1,"missing counter selection %h",k);
  clk=1; #3;
  if(q!=={k[7],~k[6]} || z!==((k[7] && (|k[5:2])) || (k[1:0]!={1'b0,k[6]})))
    $fatal(1,"mode %b count %d selected %b output %b",k[7:6],count_word,q,z);
 end
 $display("PASS ML counter decoder, four serial modes x 64 counts with proposed MLX2 side branch");
 $finish;
end
endmodule

module tbPad;
// Pin numbers follow the proposed package orientation. Keep CLK_PIF
// independent of both controller senses and the two board straps.
reg p9,p10,p12,p20,p22;
wire mk_mid,mk_pin,mk_pre,mk_bar;
wire [3:0] mode;
wire test_a,test_b,mode_side;
wire [9:0] mode_gate,mode_rx;
wire mk_clk,mk_e,mk_g,mk_j;
reg ml_ctl,ml_z1,ml_b,ml_d2;
reg [1:0] ml_select;
reg [2:0] ml_a,ml_w,ml_next;
reg [4:0] ml_expected,ml_word;
wire [4:0] ml_q,ml_qn,ml_d;
wire [3:0] ml_zero;
integer ml_state;
reg [3:0] ml_func,ml_after;
reg [5:0] ml_inc,ml_dec;
reg ml_dec_ok,ml_inc_ok;
reg [15:0] ml_dec_functions,ml_inc_functions;
mk_clock clock_pad(p9,mk_mid,mk_pin,mk_pre,mk_bar,mk_clk,mk_e,mk_g,mk_j);
wire ml_first,ml_first_n;
wire [2:0] ml_xw;
wire ml_xb,ml_x2;
reg ml_closed=0;
reg [3:0] ml_flags;
reg ml_south,ml_bit_test,ml_ret_test;
wire [1:0] ml_drivers;
wire ml_from_nand;
reg mlb_bus=0;
wire mlb2_q,mlb2_lo;
reg mlr_join=0;
wire mla_r;
wire [3:0] ml_bus_flags={mlb_bus ? mlb2_q : ml_flags[3],ml_flags[2:1],mlr_join ? mla_r : ml_flags[0]};
ml_control controls_ml(ml_bus_flags,ml_south,ml_closed ? ml_first : ml_bit_test,
                       ml_closed ? ml_x2 : ml_ret_test,ml_drivers,ml_from_nand);
ml_feedback feedback_ml(ml_qn,ml_zero,ml_first_n,ml_xw,ml_xb,ml_x2);
reg ml_top_a=0,ml_use_wa=0;
reg [1:0] ml_wa;
reg [6:0] ml_full;
reg [5:0] ml_alt;
wire ml_top,ml_top_n,ml_d6,ml_zero6,ml_w6,ml_wai;
wa_control clear_ml(ml_wa[0],ml_wa[1],,ml_wai,,);
wire ml_clear=ml_use_wa ? ml_wai : ml_ctl;
// Drive the two open NAND inputs before the first pad edge. An X on
// this feedback model can keep the switch simulator in a delta cycle.
reg [1:0] mlt_inputs=0;
wire mlt_n,mlt_d,mlt_q,mlt_lo;
ml_bottom mlt_bottom(mk_bar,ml_clear,mlt_inputs[0],mlt_inputs[1],mlt_n,mlt_d,mlt_q,mlt_lo);
reg mla_clock=0,mla_ctl=0,mla_use=0;
reg [3:0] mla_data;
wire [3:0] mla_q,mla_qn;
reg mla_join=0;
reg [1:0] mla_enable;
reg [2:0] mla_last;
reg [3:0] mla_expected;
reg mla_chain=0,mla_s,mla_north,mla_input;
wire mla_d1,mla_right,mla_first;
reg mla_mask_join=0;
reg [2:0] mla_external;
wire mla_k0,mla_source_s;
reg mla_use_j=0;
reg [2:0] mla_jin;
wire mla_j,mla_jn;
reg mla_drive=0;
reg [5:0] mla_abhefg;
reg mlg_join=0;
reg [3:0] mlg_parallel;
wire [3:0] mlg_q,mlg_qn,mlg_d;
wire mla_start=mlg_join ? mlg_q[3] : mla_abhefg[0];
reg mla_predicted_j;
wire mla_j3,mla_d,mla_c,mla_w,mla_j1,mla_j2,mla_m0,mla_m1,mla_sum;
reg mla_full=0;
reg [3:0] mla_nor;
reg [1:0] mla_side;
reg mla_local,mla_term,mla_swap;
integer mla_swaps,mla_enables,mla_without_w;
reg mla_top;
wire mla_dec_n,mla_dec;
reg mlg_sample=0;
wire mlw_inv,mly_strobe;
wire [4:0] mly_q;
reg mlb_clock=0,mlb_ctl=0,mlb_join=0,mlb_t,mlb_w;
reg mlb_common=0;
wire mlb_ck=mlb_common ? mk_clk : mlb_clock;
wire mlb_clear=mlb_common ? ml_clear : mlb_ctl;
reg [1:0] mlb_data;
wire mlb_e,mlb_l0,mlb_f,mlb_l3,mlb_n4;
reg mlb_feedback=0;
reg [3:0] mlb_abcz;
reg [7:0] mls_in;
wire mls_first,mls_second,mls_result;
reg [1:0] mls_expected;
ml_selectors mls_tree(mls_in[3:0],mls_in[5:4],mls_in[7:6],mls_first,mls_second,mls_result);
wire mlb_f_next,mlb_next,mlb_n2,mlb_n5,mlb_hold_e,mlb4_w5,mlb_inhibit;
reg mlb_close_b=0;
wire mlb_shared=mlb_close_b ? mlb_inhibit : mlb_abcz[2];
reg mlb5_link=0,mlb2_return=0;
reg mlb_u,mlb_a,mlb_b;
ml_neighbors mlb_nors(mla_d,mlb_u,mlb5_link ? mlb4_w5 : mlb_a,mlb2_return ? mlb_n2 : mlb_b,mlb_n4,mlb_n2,mlb_n5,mlb_hold_e,mlb_inhibit);
ml_b0 mlb_write(mlb5_link ? mlb_hold_e : mlb_abcz[3],mlb_e,mlb_shared,mlb_l3,mlb_close_b ? mlb_e : mlb_abcz[1],mlb_abcz[0],mlb_next);
ml_b3 mlb_write_f(mlb_e,mlb_inhibit,mlb_hold_e,mlb_f,mlb_f_next);
ml_pair mlb_state(mlb_ck,mlb_clear,mlb_feedback ? mlb_next : mlb_data[0],mlb_close_b ? mlb_f_next : mlb_data[1],mlb_t,mlg_sample ? mlg_qn[3] : mlb_w,mlb_e,mlb_l0,mlb_f,mlb_l3,mlb_n4);
wire [3:0] mlb_lines=mlb_join ? {mlb_l3,mla_nor[2:1],mlb_l0} : mla_nor;
ml_j_upper mla_upper(mla_top,mlb_lines[3],mla_d,mla_dec_n,mla_dec);
ml_j_south mla_south_select(mlb_lines,mlb_bus ? {mlb2_lo,mla_side[0]} : mla_side,ml_bus_flags[3:1],mla_m0,mla_m1,mla_sum,mla_j2);
reg mlb1_join=0,mlb1_allow,mlb1_expected;
reg [3:0] mlb1_select;
wire mlb1_q,mlb1_qn,mlb1_n4,mlb1_n3,mlb1_d;
reg mlb1_lower=0,mlb1_side,mlb1_aux;
wire mlb1_bottom,mlb1_s,mlb1_p;
reg mlb4_join=0,mlb4_seed,mlb4_expected,mlb4_gate,mlb4_line,mlb4_east;
reg [2:0] mlb4_ctrl,mlb4_step;
wire mlb4_q,mlb4_lo,mlb4_h,mlb4_i,mlb4_j,mlb4_u,mlb4_n6;
wire mlb4_aux=mlb4_join ? mlb4_q : mlb1_aux;
reg mly_join=0,mly_inv=1;
wire mly_hold,mly_inhibit;
ml_west_latches mly_bank(mlg_sample ? mlw_inv : mly_inv,mlg_sample ? ml_clear : mla_ctl,
    {mlg_qn[0],mla_qn},mly_strobe,mly_q,,,mly_hold,mly_inhibit);
wire [6:0] ri_lines;
wire [4:0] ram_counter;
// Select the C side independently of the untraced control drivers.
ri_bank ram_c(1'b0,1'b1,5'b0,{ml_qn[0],ml_qn[2],ml_qn[3],ml_top_n,1'b0},ram_counter);
ml_ri ri_bank({ml_qn[1],ml_qn[4],ml_qn[0],ml_qn[2],ml_qn[3],mly_q[0],mly_q[1]},ri_lines);
wire mlb_west=mly_join ? mly_hold : mlb1_select[1];
ml_mj_tap mlb4_source(mlb4_ctrl[2],mlb4_ctrl[1],mlb_west,mlb4_n6);
reg mlb2_join=0,mlb2_seed,mlb2_expected;
wire mlb2_top,mlb2_u,mlb2_v,mlb2_x,mlb2_y,mlb2_d;
ml_b4 mlb4_state(mlb_ck,mlb_clear,mlb4_join ? mlb1_p : mlb4_seed,mlb2_q,mlb4_u,mly_join ? mly_inhibit : mlb4_ctrl[0],mlb4_n6,mla_r,
    mlb4_q,mlb4_lo,mlb4_h,mlb4_i,mlb4_j,mlb4_w5);
// During seeding, A selects the H path. Restore the physically shared
// signals before the edge being checked.
ml_b2 mlb2_state(mlb_ck,mlb_clear,mlb2_join ? mlb1_q : 1'b1,mlb2_join ? mlb1_qn : 1'b0,
    mlb2_join ? mla_start : 1'b1,mlb4_join ? mlb4_lo : mlb2_join ? mla_abhefg[3] : ~mlb2_seed,
    mlb2_join ? mla_r : 1'b1,mlb2_join ? mlb4_aux : 1'b1,mlb2_join ? mlb_shared : 1'b0,
    mlb2_q,mlb2_lo,mlb2_top,mlb2_u,mlb2_v,mlb2_x,mlb2_y,mlb2_d);
ml_lower mlb1_gates(mlb2_join ? mlb2_q : mlb1_side,mlb1_qn,mlb4_aux,mlb_shared,mlb1_bottom,mlb1_s,mlb1_p);
ml_b1 mlb1_state(mlb_ck,mlb_clear,mlb2_join ? mlb2_top : mlb1_select[3],mlb1_lower ? mlb1_bottom : mlb1_select[2],mlb_west,
    mlb1_select[0],mlb_shared,mla_r,mlb1_q,mlb1_qn,mlb1_n4,mlb1_n3,mlb1_d);
ml_j_inputs mla_condition(mlb1_join ? mlb1_q : mla_abhefg[5],mlb1_join ? mlb1_qn : mla_abhefg[4],mlb4_join ? mlb4_h : mla_abhefg[3],
    mlb_join ? mlb_e : mla_abhefg[2],mlb_join ? mlb_f : mla_abhefg[1],mla_start,mla_j3,mla_d,mla_c,mla_r,mla_w,mla_j1,mlb4_u);
ml_j_driver mla_east({mla_drive ? mla_j3 : mla_jin[2],mla_full ? {mla_j2,mla_j1} : mla_jin[1:0]},mla_j,mla_jn);
ml_mask mla_gate(mla_external[0],mla_external[1],mla_use_j ? mla_j : mla_external[2],mla_k0,mla_source_s);
reg mx_join=0;
reg [7:0] mx_north;
reg [7:0] boot_image [0:1983];
reg [7:0] boot_sample,boot_stream;
wire [7:0] boot_candidate;
integer boot_file,boot_length,boot_shift;
boot_plane_trial trial_lanes(boot_sample,boot_candidate);
reg mx_from_west=0;
reg [2:0] mx_hb;
wire mx_enabled;
wire [7:0] mx_direct,mx_gated;
wire [7:0] mx_byte=mx_from_west ? mx_gated : mx_direct;
ml_hb mx_driver(mx_hb[0],mx_hb[1],mx_hb[2],,,,mx_enabled);
mx_west mx_bus(mx_north,mx_enabled,mx_gated);
mx_parallel mx_exits(mx_north,mx_direct);
wire address_mid,address_line;
address_receiver address_pad(mla_north,address_mid,address_line);
ml_first mla_low(address_line,mx_join ? mx_byte[0] : mla_input,mla_mask_join ? mla_source_s : mla_s,mla_d1,mla_right,mla_first);
reg mla_return=0;
integer mla_shifts,mla_zero,mla_forced,mla_rivals;
reg [2:0] mla_serial;
wire [1:0] mla_sel=mla_chain ? {mla_right,mla_return ? mla_jn : mla_enable[0]} : mla_enable;
wire [2:0] mla_next;
reg mla_link=0,mla_common=0;
integer mla_changes;
reg [2:0] mla_k;
wire mla_transfer,mla_mask_n;
wire [2:0] mla_controls={mla_common ? ml_flags[1] : mla_k[2],mla_k[1],mla_mask_join ? mla_k0 : mla_k[0]};
ml_shift_link mla_bridge(mla_qn[1],mla_controls,mla_transfer,mla_mask_n);
ml_source mla_mux(mla_sel,{mla_q[2],mla_link ? mla_transfer : mla_data[2],mla_q[0]},mx_join ? mx_byte[3:1] : mla_last,mla_next);
wire [3:0] mla_in=mla_join ? {mla_next,mla_chain ? mla_d1 : mla_data[0]} : mla_data;
reg mlu_join=0,mlu_expected;
reg [5:0] mlu_input=0;
wire mlu_n,mlu_b,mlu_k,mlu_d,mlu_q,mlu_lo,mlu_drive,mlu_pad;
reg mlt_join=0,mlt_third=0,mlt_expected;
integer mlt_hits;
wire mlt_f,mlt_inv,mlt_g;
wire [7:0] mlt_bar,mlt_y;
ml_t_decode mlt_decode(mlt_lo,mlt_inputs[1],mlt_third,mlu_input[5],mlt_f,mlt_inv,mlt_g,mlt_bar,mlt_y);
wire mlu_clk=mlu_join ? mk_clk : mla_clock;
wire mlu_ctl=mlu_join ? ml_clear : mla_ctl;
ml_g_return mlu(mk_bar,mlu_join && ml_clear,mlu_join && mlg_q[3],mlu_join && ml_bus_flags[0],
    mlu_input[5],mlu_join && mla_external[1],mlt_join ? mlt_inputs[1] : mlu_input[4],mlu_input[3],mlu_input[2],mlu_input[1],mlu_input[0],
    mlu_n,mlu_b,mlu_k,mlu_d,mlu_q,mlu_lo,mlu_drive,mlu_pad);
ml_extension mlg_bank(mlu_clk,mlu_ctl,mla_q[3],mla_sel[0],mla_sel[1],mx_join ? mx_byte[7:4] : mlg_parallel,mlg_q,mlg_qn,mlg_d);
ml_parallel ml_loads(mlu_clk,mlu_ctl,mla_in,mla_q,mla_qn);
// Compare both transfer polarities with the same measured source bank.
reg mlw_ctl=0,mlw_d=0;
wire mlw_q,mlw_lo,mlw_n;
ml_sample mlw(mk_bar,mlg_sample ? ml_clear : mlw_ctl,mlg_sample ? mlg_qn[3] : mlw_d,ml_bus_flags[0],mlw_q,mlw_lo,mlw_n,mlw_inv);
reg mlw_expected;
reg mlv_run=0;
wire [7:0] mlv_q,mlv_qn,mlv_alt,mlv_altn;
wire [7:0] mlv_word={mlg_qn,mla_qn};
wire [7:0] mlv_y=mlv_run ? mlt_y : 8'h00;
wire [7:0] mlv_bar=mlv_run ? mlt_bar : 8'hff;
wire mlv_clear=mlv_run && ml_clear;
ml_latches mlv(mlv_clear,mlv_y,mlv_bar,mlv_word,mlv_q,mlv_qn);
ml_latches mlv_other(mlv_clear,mlv_bar,mlv_y,mlv_word,mlv_alt,mlv_altn);
wire [3:0] ml_load_a=mla_use ? mla_qn : {ml_top_a,ml_a};
wire [5:0] ml_count={ml_top,ml_q[3:2],ml_q[0],ml_q[4],ml_q[1]};
ml_six top_ml(mk_clk,ml_clear,ml_load_a[3],ml_closed ? ml_drivers : 2'b01,
              ml_q,ml_first,ml_top,ml_top_n,ml_d6,ml_zero6,ml_w6);
ml_bank ml(mk_clk,ml_clear,ml_closed ? ml_from_nand : ml_d2,ml_closed ? ml_xb : ml_b,ml_z1,ml_load_a[2:0],ml_closed ? ml_xw : ml_w,
           ml_closed ? ml_drivers : ml_select,ml_q,ml_qn,ml_d,ml_zero,ml_first,ml_first_n);
right_input test1(p12,,test_a);
south_inputs test0(1'b0,p10,,,,test_b);
west_decode mode_decode(test_a,test_b,,,mode);
west_side_control mode_control(test_a,test_b,mode[1],mode[2],1'b0,,,,mode_side,);
pad_inputs mode_front({1'b0,p22,p20,2'b0},{1'b1,mode[0],mode[0],2'b11},mode_side,mode_gate,);
pad_receivers mode_outputs(mode_gate,mode_rx,);

reg [5:0] d;
reg [2:0] mask;
wire [4:0] y;
wire [2:0] t = {y[4],y[3],y[1]} ^ mask;
pad_logic dut(d,t,y);
wire n2 = ~(d[4] & d[5]);
wire n4 = ~(d[0] & d[2]);
wire n5 = ~(d[1] & d[3]);
wire n3 = ~|({n5,n4,n2} ^ mask);
reg [6:0] w;
wire [4:0] q,r;
wire [2:0] tq = {q[4],q[3],q[1]} ^ mask;
wire [2:0] tr = {r[4],r[3],r[1]} ^ mask;
pad_EQ west_top(w,tq,q);
pad_ER west_bottom(w,tr,r);
wire w2 = ~(w[5] & w[2]);
wire w4 = ~(w[0] & w[3]);
wire w5 = ~(w[1] & w[4]);
wire w3 = ~|({w5,w4,w2} ^ mask);
// All four inputs remain independent. Check the decoder interpretation
// only on the subset where the two pairs are complementary.
reg [3:0] factors;
wire [3:0] product,bar;
west_products rows(factors,product,bar);
wire [4:0] picked; wire [7:3] wh;
wire [5:2] unused_y,unused_n;
wire wxn,wxy,wxi;
reg md5_row,mx_a,mx_b,mx_d,mx_en,mx_data,mx_arm;
wire mx_y,mx_enable,mx_active;
upper_mode_receiver upper(md5_row,mx_a,mx_b,mx_d,mx_en,mx_data,mx_arm,mx_y,mx_enable,mx_active);
wire pass_data=mx_data & mx_en;
wire selected_result=(mx_a|mx_b) ? (~mx_arm & (mx_data | ~mx_b)) : (pass_data | (mx_d & ~mx_arm));
reg mb_feed,mb_a,mb_b,mb_u,mb_v;
wire mb_aux;
wa_control mb_control(mb_u,mb_v,,,,mb_aux);
wire [1:0] mb_hi,mb_lo,mb_mx,mb_x,mb_y,mb_copy,mb_clk,mb_cp,mb_cn;
for(genvar rev=0;rev<2;rev=rev+1) begin: mb_orders
 mb_trial #(.REVERSE(rev)) dut(mb_feed,mx_y,mb_a,mb_b,mb_aux,mb_hi[rev],mb_lo[rev],
      mb_mx[rev],mb_x[rev],mb_y[rev],mb_copy[rev],mb_clk[rev],mb_cp[rev],mb_cn[rev]);
end
reg mb_expected;
integer mb_differences;
reg [1:0] mb_hold;
reg [1:0] mc_d;
wire [1:0] mc_q,mc_qn;
mc_pair mc(mb_clk[0],mb_aux,mc_d,mc_q,mc_qn);
// The ME2 and ME3 contacts repeat in rows 4 and 8. Try a shared
// rail at both center squares. Try 04G18 on the lower MD8 arm.
// Leave the two read wires undriven when both paths are open.
reg md_common,md_center_drive;
wire md_center=md_center_drive;
reg [9:0] md_input;
wire [9:0] md_sel;
md_controls md(md_common,md_input,md_sel);
reg md8_upper_bit,mg_ci;
reg mh_ctl,mh_3,mh_46,mh_57,mh_src,mh_d3,mh_d6,mh_w,mh_e,mh_join;
reg [6:0] mh_next;
integer mh_delta;
wire [6:0] mh_q,mh_qn;
wire mh_d2,mh_d4,mh_bar;
wire mh_east=mh_join ? mh_qn[1] : mh_e;
// Keep the isolated MH stimulus, then close the proposed MJ path.
reg mj_join=0, mj_order, mj_d, mj_clock, mj_ctl, mj_direct=0;
wire [1:0] mj_src,mj_x,mj_aux,mj_s,mj_upper,mj_mx,mj_out,mj_lower;
wire mh_input=mj_join ? mj_src[mj_order] : mh_src;
reg [1:0] mj_arms;
wire mj_tap;
ml_mj_tap mj_east(mh_input,mj_arms[0],mj_arms[1],mj_tap);
for(genvar rev=0;rev<2;rev=rev+1) begin: mj_orders
 wire mf=rev ? mj_lower[rev] : mj_out[rev];
 wire complementary=rev ? mj_out[rev] : mj_lower[rev];
 wire mn=mj_direct ? mf : complementary;
 wire drive=rev ? mj_out[rev] : mj_mx[rev];
 wire lower_in=rev ? mj_mx[rev] : mj_lower[rev];
 mj_gates g(mh_ctl,mh_q[5],mj_s[rev],mj_upper[rev],mj_aux[rev],mj_src[rev],mj_x[rev]);
 mj_partial r(mj_clock,mj_d,mf,mn,mj_upper[rev],mj_ctl,mj_aux[rev],
              mj_s[rev],mj_upper[rev],,,mj_mx[rev],drive,lower_in,mj_lower[rev],mj_out[rev]);
end
reg [1:0] mj_expected;
mh_bank mh(mg_ci,mh_3,mh_46,mh_57,mh_ctl,mh_input,mh_d3,mh_d6,mh_w,mh_east,
           mh_q,mh_qn,mh_d2,mh_d4,mh_bar);
reg [4:0] md8_controls;
wire md8_feed,mg_cb;
wire [7:4] mg_n;
phv_aux md8_select(md8_controls[4],md8_controls[3],md8_controls[2],md8_controls[1],md8_controls[0],md8_feed);
south_phase mg(mg_ci,mg_cb,mg_n);
wire md8_inverted;
wire [1:0] md8_data;
assign md8_data[0]=md8_upper_bit;
md8_buffer mf(md8_feed,md8_inverted,md8_data[1]);
wire [1:0] md_inner,md8_inner;
wire [3:2] me_bus;
tranif1 md_12727(me_bus[2],md_inner[0],md_sel[4]);
tranif1 md_12752(md_inner[0],md_center,mc_q[0]);
tranif1 md_12781(md_center,md_inner[1],mc_q[1]);
tranif1 md_12804(md_inner[1],me_bus[3],md_sel[4]);
tranif1 md_13408(me_bus[2],md8_inner[0],md_sel[8]);
tranif1 md8_upper(md8_inner[0],md_center,md8_data[0]);
tranif1 md8_lower(md_center,md8_inner[1],md8_data[1]);
tranif1 md_13485(md8_inner[1],me_bus[3],md_sel[8]);
integer mx_changes;
west_choices tied(1'b0,product[1],product[2],1'b0,product[0],1'b0,
                  4'b0,4'b0,4'b0,unused_y,unused_n,wh,wxn,wxy,wxi);
north_selectors sn({w[4:3],product[1],3'b0},picked);
wire [3:0] expected_rows={factors[2]&factors[3],factors[2]&factors[1],
                          factors[0]&factors[3],factors[0]&factors[1]};
wire [3:0] decoded;
wire c_inv,d_inv;
west_decode decoder(factors[0],factors[1],c_inv,d_inv,decoded);
reg [4:0] pad_bits;
reg third;
wire neither,either,side_n,side,back,wtj;
wire [9:0] wires_in,sensed;
wire [3:0] reads;
west_side_control wy(factors[0],factors[1],decoded[1],decoded[2],third,neither,either,side_n,side,back);
pad_inputs pad_front(pad_bits,{1'b1,decoded[0],decoded[0],2'b11},side,wires_in,wtj);
pad_receivers pad_return(wires_in,sensed,reads);
wire expect_side=(factors[0]^factors[1])|third;
wire [4:0] expect_y=pad_bits & {1'b1,{2{&factors[1:0]}},2'b11};
integer j;
initial begin
  for (j=0; j<512; j=j+1) begin
    {mask,d}=j;
    #2;
    if (y !== {n5,n4,n3,n2,~(d[0]|d[1])})
      $fatal(1,"R1 bank mask %b inputs %b outputs %b",mask,d,y);
  end
  $display("PASS R1 pad bank 64 input patterns under eight strap polarities");
  for(j=0;j<32;j=j+1) begin
    {p10,p12,p20,p22,p9}=j;
    #3;
    if({mk_mid,mk_pin,mk_pre,mk_bar,mk_clk,mk_e,mk_g,mk_j}!=={~p9,p9,~p9,p9,{3{~p9}},p9})
      $fatal(1,"Pin 9 conditional distribution %d",j);
    if(mode!==(4'b1000 >> {p12,p10}) || mode_rx[8:7]!==({p22,p20} & {2{p12 & p10}}))
      $fatal(1,"Read or clock selection %d",j);
  end
  $display("PASS MK conditional pin 9 chain and separate read/clock enable, 32 combinations of pins 9/10/12/20/22");
  // Exercise all 32 seeds, both levels of the first inverter input and
  // 1024 input words. The two selector tracks vary independently.
  for(j=0;j<65536;j=j+1) begin
    {p12,p10}=j[12:11];
    ml_ctl=1; p9=1; ml_z1=j[10]; ml_select=3; ml_w=0;
    ml_a=~{j[14],j[13],j[11]}; ml_d2=j[12]; ml_b=~j[15]; #3;
    p9=0; #3;
    if(ml_q!==j[15:11] || ml_qn!==~j[15:11]) $fatal(1,"ML seed %d",j);
    // Ascending significance is a hypothesis from the repeated branches.
    ml_word={j[13],j[11],j[15],j[12],j[10]};
    if({ml_first,ml_first_n}!=={ml_z1,~ml_z1} || ml_zero!=={ml_word==0,ml_word[3:0]==0,ml_word[2:0]==0,ml_word[1:0]==0} ||
       ml.w_ML_l!==(~|ml_word[1:0]) || ml.w_ML_k!==(~|ml_word[4:2]))
      $fatal(1,"ML shared detector inputs %d",j);
    {ml_select,ml_a,ml_w,ml_b,ml_d2}=j[9:0]; #3;
    case(ml_select)
      0: ml_next=7;
      1: ml_next=~ml_a;
      2: ml_next=~ml_w;
      3: ml_next=~(ml_a|ml_w);
    endcase
    ml_expected={!(ml_select[1] && ml_b),ml_next[2:1],ml_d2,ml_next[0]};
    if(ml_q!==j[15:11] || ml_d!==ml_expected) $fatal(1,"ML data logic %d",j);
    p9=1; #3;
    if(ml_q!==j[15:11]) $fatal(1,"ML opposite edge %d",j);
    p9=0; #3;
    if(ml_q!==ml_expected || ml_qn!==~ml_expected) $fatal(1,"ML capture %d",j);
    ml_ctl=0; #3;
    if(ml_q!==0 || ml_qn!==5'h1f || ml_zero!=={4{~ml_z1}}) $fatal(1,"ML common clear %d",j);
  end
  $display("PASS ML five proposed registers, three input inverters, four nested zero tests, three AOI22 paths and NAND2 over 65536 trials");
  // Conditional diagnostic only. Try every two-input function at the
  // disconnected 04U1 boundaries. Neither low bit is predicted here.
  ml_dec_functions=0; ml_inc_functions=0;
  for(j=0;j<16;j=j+1) begin
    ml_func=j; ml_dec_ok=1; ml_inc_ok=1;
    for(ml_state=0;ml_state<64;ml_state=ml_state+1) begin
      ml_ctl=1; p9=1; ml_select=3; ml_w=0;
      ml_z1=ml_state[0]; ml_d2=ml_state[1]; ml_b=~ml_state[2];
      ml_a=~ml_state[5:3]; #3;
      p9=0; #3;
      if({ml_q[3:2],ml_q[0],ml_q[4],ml_q[1],ml_z1}!==ml_state[5:0])
        $fatal(1,"ML conditional seed %d",ml_state);
      ml_select=2;
      ml_b   =ml_func[{ml_qn[4],ml_zero[0]}];
      ml_w[0]=ml_func[{ml_qn[0],ml_zero[1]}];
      ml_w[1]=ml_func[{ml_qn[2],ml_zero[2]}];
      ml_w[2]=ml_func[{ml_qn[3],ml_zero[3]}];
      #3; p9=1; #3; p9=0; #3;
      ml_after={ml_q[3:2],ml_q[0],ml_q[4]};
      ml_dec=ml_state-1; ml_inc=ml_state+1;
      if(ml_after!==ml_dec[5:2]) ml_dec_ok=0;
      if(ml_after!==ml_inc[5:2]) ml_inc_ok=0;
    end
    ml_dec_functions[j]=ml_dec_ok; ml_inc_functions[j]=ml_inc_ok;
  end
  if(ml_dec_functions!==16'h0040 || ml_inc_functions!==0)
    $fatal(1,"ML conditional detector test %h %h",ml_dec_functions,ml_inc_functions);
  $display("PASS ML conditional upper four bits, 16 possible functions x 64 states, only XOR fits decrement under assumed wiring");
  // Test both selector drivers before closing the feedback network.
  for(j=0;j<128;j=j+1) begin
    {ml_flags,ml_south,ml_bit_test,ml_ret_test}=j[6:0]; #3;
    if(ml_drivers!=={(ml_flags!=0)||!ml_bit_test,(ml_flags==0)&&!ml_south} ||
       ml_from_nand!==(!ml_ret_test || ((ml_flags==0)&&ml_bit_test)))
      $fatal(1,"ML selector and second data gate %d",j);
  end
  $display("PASS ML selector drivers and second NAND, 128 input combinations");
  // Exercise all six physical returns. The lowest lane stays external.
  ml_flags=1; ml_south=0;
  for(ml_state=0;ml_state<128;ml_state=ml_state+1) begin
    ml_closed=0; ml_ctl=1; p9=1; ml_select=3; ml_w=0; ml_top_a=~ml_state[6];
    ml_z1=ml_state[0]; ml_d2=ml_state[1]; ml_b=~ml_state[2];
    ml_a=~ml_state[5:3]; #3; p9=0; #3;
    if({ml_top,ml_q[3:2],ml_q[0],ml_q[4],ml_q[1],ml_first}!==ml_state[6:0])
      $fatal(1,"ML feedback seed %d",ml_state);
    ml_closed=1; ml_full=ml_state-1; #3;
    if(ram_counter[4:1]!=={ml_state[3],ml_state[4],ml_state[5],ml_state[6]})
      $fatal(1,"RIB C counter ml_state %d",ml_state);
    if(ri_lines[6:2]!=={ml_state[1],ml_state[2],ml_state[3],ml_state[4],ml_state[5]})
      $fatal(1,"RI counter taps before edge %d",ml_state);
    if(ml_top_n!==~ml_top || ml_zero6!==(ml_state[5:0]==0) ||
       top_ml.w_ML6_k!==(ml_state[5:3]==0) || top_ml.w_ML6_l!==(ml_state[2:0]==0))
      $fatal(1,"ML six input detector %d",ml_state);
    // With all four NOR inputs low, the first lane controls feedback.
    // Test the independent load signal too, including simultaneous enables.
    ml_flags=0;
    for(j=0;j<32;j=j+1) begin
      {ml_top_a,ml_south,ml_a}=j[4:0]; #3;
      ml_alt=ml_state[0] ? 6'b111111 : ml_full[6:1];
      if(!ml_south) ml_alt[5:2]=ml_alt[5:2] & ~{ml_top_a,ml_a};
      if({ml_d6,ml_d[3:2],ml_d[0],ml_d[4],ml_d[1]}!==ml_alt)
        $fatal(1,"ML alternate data %d %d",ml_state,j);
    end
    ml_flags=1; #3;
    if({ml_w6,ml_xw,ml_xb,ml_x2}!==~ml_full[6:1])
      $fatal(1,"ML physical return polarity %d %b",ml_state,{ml_w6,ml_xw,ml_xb,ml_x2});
    if({ml_d6,ml_d[3:2],ml_d[0],ml_d[4],ml_d[1]}!==ml_full[6:1])
      $fatal(1,"ML feedback to D %d",ml_state);
    p9=1; #3; p9=0; #3;
    if({ml_top,ml_q[3:2],ml_q[0],ml_q[4],ml_q[1]}!==ml_full[6:1])
      $fatal(1,"ML closed upper state %d",ml_state);
    if(ram_counter[4:1]!=={ml_full[3],ml_full[4],ml_full[5],ml_full[6]})
      $fatal(1,"RIB C counter ml_full %d",ml_state);
    if(ri_lines[6:2]!=={ml_full[1],ml_full[2],ml_full[3],ml_full[4],ml_full[5]})
      $fatal(1,"RI counter taps after edge %d",ml_state);
  end
  $display("PASS RIB2-5 C inputs, upper counter bits across 128 clock edges");
  $display("PASS MLRI3 through MLRI7, five counter bits across 128 clock edges");
  $display("PASS ML shared selectors with feedback, 4096 alternate input and state combinations");
  // Last seed 127 holds 63. Alternate a hold edge and a decrement edge.
  for(j=0;j<128;j=j+1) begin
    ml_z1=~j[0]; #3; p9=1; #3; p9=0; #3;
    if({ml_top,ml_q[3:2],ml_q[0],ml_q[4],ml_q[1]}!==((63-((j+1)>>1))&63))
      $fatal(1,"ML consecutive feedback edges %d",j);
  end
  ml_closed=0;
  $display("PASS ML six closed data paths over 128 seeds and 128 consecutive hold/decrement edges, four ROM taps, lowest lane external");

  // Exercise the proposed WAI connection separately from direct control.
  ml_use_wa=1; ml_select=3; ml_w=0; ml_a=0; ml_top_a=0; ml_b=0; ml_d2=1;
  for(j=0;j<4;j=j+1) begin
    ml_wa=3; #3; p9=1; #3; p9=0; #3;
    if({ml_top,ml_q}!==6'h3f) $fatal(1,"ML WAI preload");
    ml_wa=j[1:0]; #3;
    if({ml_top,ml_q}!=={6{&ml_wa}} || {ml_top_n,ml_qn}!=={6{~&ml_wa}})
      $fatal(1,"ML conditional WAI clear %d",j);
  end
  // Three adjacent taps. Exercise the conditional shared clear and
  // complementary clocks using the pad chain and the actual last bit.
  mla_chain=0; mla_join=0; mla_data=0; mla_enable=2; mlg_parallel=0;
  ml_use_wa=1; ml_wa=0; p9=1; #3; mlu_join=1; #3;
  for(j=0;j<512;j=j+1) begin
    ml_wa=3; mlg_parallel={j[8],3'b0}; ml_flags={3'b0,j[7]};
    mla_external[1]=j[5]; mlu_input={j[6],j[4:0]}; #3;
    p9=0; #3;
    mlu_expected=(!j[6] || (j[8] && j[7])) &&
                 (!j[5] || (j[4] && j[3] && j[2] && !(j[1] && j[0])));
    if(mlg_q[3]!==j[8] || mlu_d!==mlu_expected ||
       {mlu_n,mlu_b,mlu_k}!=={~&j[8:7],~&j[2:0],!( (&j[4:2]) && !( &j[1:0]))})
      $fatal(1,"MLU data %h %b %b",j,mlg_q,mlu_d);
    p9=1; #3; mlu_input={mlu_expected,5'b0}; ml_flags=0; mla_external[1]=0; #3;
    // Common drain before the large fingers, not a package voltage.
    if({mlu_drive,mlu_pad}!=={mlu_expected,!mlu_expected}) $fatal(1,"MLUP/MLUD capture %h",j);
    if({mlu_q,mlu_lo,mlu_d}!=={mlu_expected,!mlu_expected,!mlu_expected}) $fatal(1,"MLU sample %h",j);
    mlg_parallel=~mlg_parallel; #3; p9=0; #3;
    if({mlu_drive,mlu_pad}!=={mlu_expected,!mlu_expected}) $fatal(1,"MLUP/MLUD hold %h",j);
    if({mlu_q,mlu_lo,mlg_q[3]}!=={mlu_expected,!mlu_expected,!j[8]}) $fatal(1,"MLU hold %h",j);
    ml_wa=j[1:0]; #3;
    if({mlu_drive,mlu_pad}!=={mlu_expected && (&j[1:0]),!(mlu_expected && (&j[1:0]))}) $fatal(1,"MLUP/MLUD clear %h",j);
    if(mlu_q!==(mlu_expected && (&j[1:0])) || (ml_wa!=3 && {mlg_q,mla_q}!==0))
      $fatal(1,"MLU clear %h",j);
    p9=1; #3;
  end
  ml_wa=0; #3; mlu_join=0; #3; p9=0; #3;
  $display("PASS ML G return, MLUP and conditional MLUD bond drive, 512 combinations through the byte bank, opposite pin 9 phases, hold and WAI clear");
  // The bottom cell uses the earlier MK_bar clock phase. Change the data after
  // sampling and exercise the shared clear while its clock is high.
  for(j=0;j<16;j=j+1) begin
    ml_wa=3; mlt_inputs=j[1:0]; #3;
    if({mlt_n,mlt_d}!=={~&j[1:0],&j[1:0]}) $fatal(1,"MLT data pair %h",j);
    p9=1; #3; mlt_inputs={2{~&j[1:0]}}; #3;
    if({mlt_q,mlt_lo}!=={&j[1:0],~&j[1:0]}) $fatal(1,"MLT hold %h",j);
    ml_wa=j[3:2]; #3;
    if({mlt_q,mlt_lo}!=={&j[3:0],~&j[3:0]}) $fatal(1,"MLT clear %h",j);
    p9=0; #3;
    if({mlt_q,mlt_lo}!=={&j[3:0],~&j[3:0]} || !mk_clk || mk_bar)
      $fatal(1,"MLT must hold on counter edge %h",j);
  end
  $display("PASS ML bottom register, NAND and inverter, 16 data and clear cases on opposite pin 9 phases");
  // Both bottom registers see the same S and the same edge. Qualify
  // the old sample with the new level before clocking it away.
  // Change the clock selection only with clear asserted and the
  // register data stable, as in the independent byte-bank check.
  ml_wa=0; p9=1; mlt_inputs=0; mlu_input=0; mla_external[1]=0; ml_flags=0; mlg_parallel=0; #3;
  mlt_join=1; mlu_join=1; mlt_hits=0; #3;
  for(j=0;j<256;j=j+1) begin
    ml_wa=3; mlt_inputs=j[1:0]; #3; p9=0; #3; p9=1; #3;
    mlt_inputs=j[3:2]; mlt_third=j[4]; mla_external[1]=j[6];
    mlu_input={j[5],1'b0,j[7],3'b100}; #3;
    mlt_expected=(&j[1:0]) && !j[3] && !j[4] && !j[5];
    if(mlt_f!==mlt_expected || mlt_inv!==!mlt_expected || mlt_g!==mlt_expected ||
       mlt_bar!=={8{!mlt_expected}} || mlt_y!=={8{mlt_expected}})
      $fatal(1,"MLT qualified return %h %b %b",j,mlt_f,mlt_y);
    if(mlt_expected) mlt_hits=mlt_hits+1;
    p9=0; #3;
    if(mlt_y!=={8{mlt_expected}}) $fatal(1,"MLT wrong phase %h",j);
    p9=1; #3;
    if(mlt_q!==(&j[3:2]) || mlt_y!==0 || mlt_bar!==8'hff ||
       mlu_pad!==(j[5] || (j[6] && !(j[3] && j[7]))))
      $fatal(1,"MLT replacement or shared pad data %h %b %b",j,mlt_y,mlu_pad);
    ml_wa=0; #3;
    if(mlt_y!==0 || mlt_q!==0 || mlu_pad!==1) $fatal(1,"MLT decode clear %h",j);
  end
  if(mlt_hits!=8) $fatal(1,"MLT expected 8 active cases, got %d",mlt_hits);
  // Vary data both inside and outside the active interval. The two
  // hypotheses disagree as soon as the source bank captures a byte.
  mlv_run=1; mlt_third=0; mlu_input=0; mla_external[1]=0; #3;
  for(j=0;j<256;j=j+1) begin
    ml_wa=3; mlt_inputs=3; {mlg_parallel,mla_data}=j[7:0]; #3;
    p9=0; #3; p9=1; #3;
    if(mlv_word!==~j[7:0] || mlt_g!==0 || mlv_q!==0 || mlv_alt!==~j[7:0])
      $fatal(1,"MLV initial or reversed phase %h %h %h %h",j,mlv_word,mlv_q,mlv_alt);
    mlt_inputs=0; #3;
    if(mlt_g!==1 || mlv_q!==~j[7:0] || mlv_qn!==j[7:0]) $fatal(1,"MLV open %h",j);
    {mlg_parallel,mla_data}=~j[7:0]; #3; p9=0; #3;
    if(mlv_q!==j[7:0] || mlv_qn!==~j[7:0] || mlv_alt!==~j[7:0] || mlv_altn!==j[7:0])
      $fatal(1,"MLV transparency %h %h %h",j,mlv_q,mlv_alt);
    p9=1; #3; {mlg_parallel,mla_data}=j[7:0]; #3; p9=0; #3;
    if(mlt_g!==0 || mlv_q!==j[7:0] || mlv_qn!==~j[7:0] || mlv_alt!==~j[7:0])
      $fatal(1,"MLV hold %h",j);
    ml_wa=0; #3; p9=1; #3;
    if({mlv_q,mlv_alt,mlv_qn,mlv_altn}!==32'h0000ffff) $fatal(1,"MLV clear %h",j);
  end
  // Actual fourth G-stage complement feeds the sampler and MLB4.
  // Change the byte on the falling edge, then sample G-bar on the rise.
  mlg_sample=1; mlv_run=0; mlb_ctl=1; mlb_clock=0; #3;
  for(j=0;j<2048;j=j+1) begin
    ml_wa=3; ml_flags[0]=j[7]; mlb_data=j[9:8]; mlb_t=j[10];
    {mlg_parallel,mla_data}={j[6],7'b0}; #3; p9=0; mlb_clock=1; #3;
    p9=1; mlb_clock=0; #3;
    {mlg_parallel,mla_data}={j[5],2'b00,j[4:0]}; #3; p9=0; #3;
    mlw_expected=!j[6] && j[5] && !j[7];
    if(mlw_q!==!j[6] || mly_strobe!==mlw_expected ||
       mly_q!==(mlw_expected ? ~j[4:0] : 5'b0) ||
       mly_inhibit!==(&mly_q) || mly_hold!==!mly_inhibit ||
       mlb_n4!==(j[8] && !j[9] && !j[10] && j[5]) ||
       mlu_n!==!(j[5] && j[7]) || (mly_strobe && !mlu_n))
      $fatal(1,"ML G fanout %h stored=%b strobe=%b Q=%b MLB4=%b MLUN=%b",j,mlw_q,mly_strobe,mly_q,mlb_n4,mlu_n);
    p9=1; #3;
    if(mlw_q!==!j[5] || mly_strobe!==0) $fatal(1,"ML G replacement %h",j);
    {mlg_parallel,mla_data}={j[5],2'b00,~j[4:0]}; #3; p9=0; #3;
    if(mly_strobe!==0 || mly_q!==(mlw_expected ? ~j[4:0] : 5'b0))
      $fatal(1,"ML G five-bit hold %h",j);
    ml_wa=0; #3; p9=1; #3;
    if(mly_q!==0 || mlw_q!==0) $fatal(1,"ML G clear %h",j);
  end
  // Join both stored source bits through JN, JP, JQ and JR.
  // W=1 and O=0 expose the G & R term at the pad register.
  mlr_join=1; mlb_join=1; ml_south=0; ml_bit_test=1; ml_ret_test=1;
  mla_external[1]=0; mlu_input=6'b100000; #3;
  for(j=0;j<4096;j=j+1) begin
    ml_wa=3; mlb_data=j[8:7]; ml_flags={j[11:9],!(|j[8:7])};
    {mlg_parallel,mla_data}={j[6],7'b0}; #3; p9=0; mlb_clock=1; #3;
    p9=1; mlb_clock=0; #3;
    {mlg_parallel,mla_data}={j[5],2'b00,j[4:0]}; #3; p9=0; #3;
    mlw_expected=!j[6] && j[5] && !(|j[8:7]);
    mlu_expected=j[5] && (|j[8:7]);
    if(mla_r!==( |j[8:7]) || mly_strobe!==mlw_expected ||
       mly_q!==(mlw_expected ? ~j[4:0] : 5'b0) || mlu_d!==mlu_expected ||
       ml_drivers!=={ |j[11:7],!(|j[11:7])} || ml_from_nand!==!(|j[11:7]))
      $fatal(1,"ML R fanout %h R=%b Y=%b U=%b counter=%b",j,mla_r,mly_strobe,mlu_d,ml_drivers);
    p9=1; #3;
    if(mlu_pad!==!mlu_expected || mly_strobe!==0 ||
       mly_q!==(mlw_expected ? ~j[4:0] : 5'b0)) $fatal(1,"ML R capture %h",j);
    ml_wa=0; #3;
  end
  mlr_join=0; mlb_join=0; ml_flags=0; mlu_input=0; #3;
  $display("PASS ML E and F through R to five-bit enable, pad register and counter controls, 4096 cases");
  // Clear during an open transfer without another sampling edge.
  ml_flags[0]=0; ml_wa=3; {mlg_parallel,mla_data}=0; #3; p9=0; #3; p9=1; #3;
  {mlg_parallel,mla_data}=8'h80; #3; p9=0; #3;
  if({mlw_q,mly_strobe,mly_q}!==7'h7f) $fatal(1,"ML G open before clear");
  ml_wa=0; #3;
  if({mlw_q,mly_strobe,mly_q,mlg_q}!==0) $fatal(1,"ML G shared asynchronous clear");
  p9=1; #3; mlg_sample=0; mlb_ctl=0; ml_flags[0]=0; #3;
  $display("PASS ML G complement to MLW and MLB4, 2048 transitions, five-bit capture, hold, shared clear during transfer and MLUN exclusion");
  mlv_run=0; mla_data=0; mlg_parallel=0; #3;
  $display("PASS ML eight proposed latches, all 256 bytes through the register bank, transparency, hold, clear and opposite enable");
  mlt_join=0; mlu_join=0; mlt_inputs=0; mlu_input=0; mla_external[1]=0; #3; p9=0; #3;
  $display("PASS ML shared S and W, 256 transitions, 8 qualified returns, eight paired taps, pad capture and clear");
  // Independent clear. Test both sides of the sampled edge, including
  // changes in the live flag while the stored bit stays set.
  for(j=0;j<8;j=j+1) begin
    p9=0; mlw_d=j[2]; ml_flags[0]=j[0]; #3;
    mlw_ctl=1; #3; p9=1; #3; mlw_d=j[1]; #3;
    mlw_expected=j[2] && !j[1] && !j[0];
    if({mlw_q,mlw_lo,mlw_n,mlw_inv}!=={j[2],~j[2],mlw_expected,~mlw_expected})
      $fatal(1,"MLW sample %h",j);
    p9=0; #3;
    if(mlw_n!==mlw_expected) $fatal(1,"MLW phase %h",j);
    ml_flags[0]=~j[0]; #3;
    if(mlw_n!==(j[2] && !j[1] && j[0])) $fatal(1,"MLW qualifier %h",j);
    p9=1; #3;
    if(mlw_n!==0 || mlw_q!==j[1]) $fatal(1,"MLW replacement %h",j);
    mlw_ctl=0; #3;
    if({mlw_q,mlw_lo,mlw_n,mlw_inv}!==4'b0101) $fatal(1,"MLW clear %h",j);
  end
  p9=0; ml_flags[0]=0; #3;
  $display("PASS MLW eight sampled/live/flag combinations, opposite edge, flag reversal and clear");
  ml_use_wa=0;
  $display("PASS ML proposed WAI clear, all four input pairs and six registers");
  // Exercise the proposed links with independent source and counter clocks.
  mla_use=1; ml_closed=1; ml_ctl=1; ml_south=0; mla_data=15; #3;
  if({mla_q,mla_qn}!==8'h0f) $fatal(1,"ML parallel clear %b %b",mla_q,mla_qn);
  mla_ctl=1;
  for(j=0;j<256;j=j+1) begin
    ml_flags=0; ml_z1=1; mla_clock=0; mla_data=j[7:4]; #3;
    mla_clock=1; #3; p9=1; #3; p9=0; #3;
    if(ml_count!=={j[7:4],2'b11}) $fatal(1,"ML first load %h %b %b",j,mla_q,ml_count);
    mla_data=j[3:0]; #3; mla_clock=0; #3;
    if(mla_q!==j[7:4]) $fatal(1,"ML source hold %h",j);
    mla_clock=1; #3; p9=1; #3;
    if(mla_q!==j[3:0] || mla_qn!==~j[3:0] || ml_count!=={j[7:4],2'b11})
      $fatal(1,"ML independent source edge %h",j);
    p9=0; #3;
    if(ml_count!=={j[3:0],2'b11}) $fatal(1,"ML second load %h",j);
    ml_flags=1; ml_z1=0; #3; p9=1; #3; p9=0; #3;
    if(ml_count!=={j[3:0],2'b10}) $fatal(1,"ML loaded decrement %h",j);
  end
  // Hold the 4 and 1 input boundaries independent. The neighboring
  // Q values must be captured before the pulse changes either one.
  for(j=0;j<2048;j=j+1) begin
    mla_join=0; mla_clock=0; mla_data=j[3:0]; #3; mla_clock=1; #3;
    mla_clock=0; mla_join=1; mla_enable=j[5:4]; mla_last=j[8:6];
    mla_data[0]=j[9]; mla_data[2]=j[10]; ml_flags=0; ml_z1=1; #3;
    mla_expected={(({j[2],j[10],j[0]} & {3{j[4]}}) | (j[8:6] & {3{j[5]}})),j[9]};
    if(mla_in!==mla_expected || mla_q!==j[3:0]) $fatal(1,"ML data selectors %h",j);
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML transfer to adjacent lanes %h",j);
    p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML selected word to counter %h",j);
  end
  mla_join=0;
  $display("PASS ML three proposed input selectors through four source registers to counter, 2048 combinations");
  // Test both controls independently. A high S selects inverted
  // north for the first register and suppresses all four last inputs.
  for(j=0;j<4096;j=j+1) begin
    mla_join=0; mla_chain=0; mla_clock=0; mla_data=j[3:0]; #3;
    mla_clock=1; #3; mla_clock=0; mla_chain=1; mla_join=1;
    {mla_input,mla_north,mla_data[2],mla_last,mla_s,mla_enable[0]}=j[11:4]; #3;
    mla_expected[0]=j[5] ? !j[10] : j[11];
    mla_expected[3:1]=(j[4] ? {j[2],j[9],j[0]} : 3'b000) | (j[5] ? 3'b000 : j[8:6]);
    if({address_mid,address_line}!=={~j[10],j[10]}) $fatal(1,"address receiver polarity %h",j);
    if(mla_right!==!j[5] || mla_first!==!j[10] || mla_in!==mla_expected || mla_q!==j[3:0])
      $fatal(1,"ML low source polarity or selection %h",j);
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML four source transfers %h",j);
    p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML four selects into counter %h",j);
  end
  mla_join=0; mla_chain=0;
  $display("PASS ML address receiver through four selectors, capture and parallel load, 4096 settings");
  // Check all joint inputs independently of the direct-port tests.
  mla_link=1;
  for(j=0;j<16384;j=j+1) begin
    mla_join=0; mla_clock=0; mla_data=j[3:0]; #3;
    mla_clock=1; #3; mla_clock=0; mla_chain=1; mla_join=1;
    {mla_k,mla_input,mla_north,mla_last,mla_s,mla_enable[0]}=j[13:4]; #3;
    mla_expected[0]=j[5] ? !j[9] : j[10];
    mla_expected[3:1]=(j[4] ? j[2:0] : 3'b000) | (j[5] ? 3'b000 : j[8:6]);
    if(j[4] && j[13:11]==7) mla_expected[2]=1;
    if(mla_mask_n!==(j[13:11]!=7) || mla_transfer!==(j[1] || j[13:11]==7) || mla_in!==mla_expected)
      $fatal(1,"ML middle NAND transfer %h",j);
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML full word capture %h",j);
    p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML selected shift to count %h",j);
  end
  // Flush any previous word in four edges. Alternate data in the
  // unused parallel path to detect unintended coupling.
  mla_s=1; mla_enable[0]=1; mla_k=0;
  for(j=0;j<16;j=j+1) begin
    for(ml_state=3;ml_state>=0;ml_state=ml_state-1) begin
      mla_clock=0; mla_north=!j[ml_state]; mla_input=~mla_input; mla_last=~mla_last;
      #3; mla_clock=1; #3;
    end
    if(mla_q!==j[3:0]) $fatal(1,"ML serial order %h %b",j,mla_q);
    p9=1; #3; p9=0; #3;
    if(ml_count!=={j[3:0],2'b11}) $fatal(1,"ML serial word to counter %h",j);
  end
  $display("PASS ML proposed middle NAND pair, 16384 joint settings and 16 serial words to counter");
  // Connect the lower bus tap. Oppose the disconnected input so a
  // stale independent k2 cannot pass this comparison by coincidence.
  mla_common=1; mla_s=1; mla_enable[0]=1; mla_north=1;
  mla_changes=0;
  for(j=0;j<4096;j=j+1) begin
    mla_join=0; mla_clock=0; mla_data=j[3:0]; ml_flags=0; ml_south=0; ml_z1=1; #3;
    mla_clock=1; #3; p9=1; #3; p9=0; #3;
    if(ml_count!=={j[3:0],2'b11}) $fatal(1,"ML shared flag seed %d",j);
    mla_clock=0; mla_join=1; ml_flags=j[7:4]; mla_k={!j[5],j[9:8]};
    ml_south=j[10]; ml_z1=j[11]; #3;
    mla_expected={j[2],j[1] | (j[5] & j[8] & j[9]),j[0],1'b0};
    if(mla_in!==mla_expected || (!mla_mask_n && ml_drivers!==2'b10))
      $fatal(1,"ML shared flag mux or exclusion %d",j);
    if(mla_transfer!==(j[1] | (!j[5] & j[8] & j[9]))) mla_changes=mla_changes+1;
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML shared flag shift %d",j);
    ml_alt={j[3:0],1'b1,j[11]};
    if(j[7:4]==0) begin
      if(j[11]) ml_alt=6'h3f;
      if(!j[10]) ml_alt[5:2]=ml_alt[5:2] & mla_expected;
    end
    p9=1; #3; p9=0; #3;
    if(ml_count!==ml_alt) $fatal(1,"ML shared flag feedback %d %b %b",j,ml_alt,ml_count);
    // Drop the shared flag without clocking the source bank again.
    ml_flags=0; ml_south=0; ml_z1=1; #3; p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML delayed word %d",j);
  end
  if(mla_changes!=512) $fatal(1,"ML independent flag rival %d",mla_changes);
  $display("PASS ML shared MLCF input 2 and MLA4K input 3, 4096 shifts and delayed loads, 512 opposed-input differences");
  // Exercise all combinations of the old word and eleven external
  // inputs. Compute the parallel select directly from O1, O2 and J.
  mla_mask_join=1; mla_changes=0;
  for(j=0;j<32768;j=j+1) begin
    mla_join=0; mla_clock=0; mla_data=j[3:0]; #3;
    mla_clock=1; #3; mla_clock=0; mla_join=1;
    mla_external=j[6:4]; ml_flags={2'b00,j[8],1'b0};
    mla_k={~j[8],j[7],|j[5:4]}; mla_s=(j[6:4]==4);
    {mla_last,mla_input,mla_north,mla_enable[0]}=j[14:9]; #3;
    mla_expected[0]=(j[6:4]==4) ? j[11] : !j[10];
    mla_expected[3:1]=(j[9] ? j[2:0] : 3'b000) | ((j[6:4]==4) ? j[14:12] : 3'b000);
    if(j[9] && j[8:7]==3 && j[5:4]==0) mla_expected[2]=1;
    if(mla_k0!==(j[5:4]==0) || mla_right!==(j[6:4]==4) ||
       mla_mask_n!==!(j[8:7]==3 && j[5:4]==0) || mla_in!==mla_expected)
      $fatal(1,"ML NOR fanout or NAND polarity %h",j);
    if(mla_right && !mla_mask_n) mla_changes=mla_changes+1;
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML coupled controls capture %h",j);
    ml_flags=0; #3; p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML coupled controls delayed load %h",j);
  end
  if(mla_changes!=1024) $fatal(1,"ML simultaneous selects %d",mla_changes);
  $display("PASS ML NOR fanout to override and NAND select, 32768 captures and loads, 1024 simultaneous selects");
  // Select J from the eastern buffer. Drive the unused port opposite
  // to the expected level and test both polarities of the return.
  mla_use_j=1; mla_changes=0;
  for(j=0;j<4096;j=j+1) begin
    mla_join=0; mla_clock=0; mla_data=j[3:0]; #3;
    mla_clock=1; #3; mla_clock=0; mla_join=1;
    mla_jin=j[6:4]; mla_external={&j[6:4],j[8:7]};
    mla_enable[0]=j[9]; mla_last=~j[2:0]; mla_input=1; mla_north=1;
    mla_k={~j[11],j[10],|j[8:7]}; ml_flags={2'b00,j[11],1'b0}; #3;
    mla_expected[0]=(j[8:7]==0 && j[6:4]!=7);
    mla_expected[3:1]=(j[9] ? j[2:0] : 3'b000) | (mla_expected[0] ? ~j[2:0] : 3'b000);
    if(j[11:9]==7 && j[8:7]==0) mla_expected[2]=1;
    if(mla_jn!==(&j[6:4]) || mla_j!==(j[6:4]!=7) || mla_in!==mla_expected)
      $fatal(1,"ML eastern driver %h",j);
    if(mla_right!==(j[8:7]==0 && j[6:4]==7)) mla_changes=mla_changes+1;
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML eastern control capture %h",j);
    ml_flags=0; #3; p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML eastern control delayed load %h",j);
  end
  if(mla_changes!=1024) $fatal(1,"ML eastern return rival %d",mla_changes);
  $display("PASS ML eastern NAND and three inverters, 4096 captures and loads, 1024 opposite-polarity differences");
  // Exercise the J3 route, with the other selects held inactive.
  // j[11:4] = j1,j2,a,b,h,e,f,g. Use a reduced expression for J.
  mla_drive=1; mla_changes=0;
  mla_enable[0]=0; mla_k=0; ml_flags=0; mla_input=1; mla_north=1;
  for(j=0;j<4096;j=j+1) begin
    mla_join=0; mla_clock=0; mla_data=j[3:0]; #3;
    mla_clock=1; #3; mla_clock=0; mla_join=1;
    mla_abhefg=j[9:4]; mla_last=~j[2:0];
    mla_predicted_j=(j[11:10]!=3 || (j[9] && j[7:5]==4));
    mla_jin={j[9] && j[7:5]==4,j[10],j[11]};
    mla_external={~mla_predicted_j,2'b00}; #3;
    mla_expected=mla_predicted_j ? {~j[2:0],1'b1} : 4'b0;
    if(mla_d!==!(j[8] && j[7]) || mla_w!==(j[6:5]!=0 || !j[4]) ||
       mla_c!==(j[6:5]==0) || mla_r!==(j[6:5]!=0) ||
       mla_j3!==!(j[9] && j[7:5]==4) || mla_j!==mla_predicted_j ||
       mla_jn!==~mla_predicted_j || mla_right!==mla_predicted_j || mla_in!==mla_expected)
      $fatal(1,"ML eastern input network %h",j);
    if(mla_j!==(j[11:10]!=3 || (j[9] && j[7] && j[6:5]!=0))) mla_changes=mla_changes+1;
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML eastern input capture %h",j);
    p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML eastern input load %h",j);
  end
  if(mla_changes!=256) $fatal(1,"ML C polarity rival %d",mla_changes);
  $display("PASS ML shared NAND inputs and NOR branches, 4096 captures and loads, 256 C polarity differences");
  // Drive all three J inputs from their proposed sources. The three
  // lower controls are shared with the counter and flag 2 also feeds K.
  // j[14:0] = b, flags[4:2], s[1:0], l[3:0], a,h,e,f,g.
  mla_full=1; mla_changes=0; mla_swaps=0; mla_enables=0; mla_without_w=0;
  for(j=0;j<32768;j=j+1) begin
    mla_join=0; mla_clock=0; mla_data=j[8:5]; #3;
    mla_clock=1; #3; mla_clock=0; mla_join=1;
    mla_abhefg={j[4],j[14],j[3:0]}; mla_last=~j[7:5];
    mla_side=j[10:9]; mla_nor=j[8:5]; ml_flags={j[13:11],1'b0};
    mla_term=(j[6:5]==0 && j[9] && j[13]) || (j[8:7]==0 && j[10] && j[11]);
    mla_swap=(j[6:5]==0 && j[9] && j[11]) || (j[8:7]==0 && j[10] && j[13]);
    mla_local=j[2:1]==0 && (j[0] || j[4:3]==3);
    mla_predicted_j=mla_local || (j[12] && mla_term);
    mla_external={~mla_predicted_j,2'b00}; #3;
    mla_expected=mla_predicted_j ? {~j[7:5],1'b1} : 4'b0;
    if(mla_m0!==(j[6:5]==0) || mla_m1!==(j[8:7]==0) || mla_sum!==mla_term ||
       mla_j2!==!(j[12] && mla_term) || mla_j1!==!(j[0] && j[2:1]==0) ||
       mla_j3!==!(j[4:3]==3 && j[2:1]==0) || mla_j!==mla_predicted_j ||
       mla_jn!==~mla_predicted_j || mla_right!==mla_predicted_j || mla_in!==mla_expected)
      $fatal(1,"ML complete J input paths %h",j);
    if(mla_j) mla_enables=mla_enables+1;
    if(mla_j!==mla_local) mla_changes=mla_changes+1;
    if(mla_j!==(mla_local || (j[12] && mla_swap))) mla_swaps=mla_swaps+1;
    if(mla_j!==(!mla_j3 || !mla_j2)) mla_without_w=mla_without_w+1;
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML shared J capture %h",j);
    ml_flags=0; #3; p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML shared J delayed load %h",j);
  end
  if(mla_enables!=6794 || mla_changes!=1674 || mla_swaps!=1512 || mla_without_w!=2886)
    $fatal(1,"ML shared J alternatives %d %d %d %d",mla_enables,mla_changes,mla_swaps,mla_without_w);
  $display("PASS ML three J inputs, 32768 captures and loads, 6794 enables, 1674 southern, 1512 swapped flags, 2886 W differences");
  // Close the westbound MLJI return. Test all old words, X inputs,
  // O inputs, K controls, northern bits and three upper parallel bits.
  mla_full=0; mla_drive=0; mla_return=1;
  mla_shifts=0; mla_zero=0; mla_forced=0; mla_rivals=0; mla_swaps=0;
  for(j=0;j<32768;j=j+1) begin
    mla_join=0; mla_clock=0; mla_data=j[3:0]; #3;
    mla_clock=1; #3; mla_clock=0; mla_join=1;
    mla_jin=j[6:4]; mla_external={&j[6:4],j[8:7]};
    mla_enable[0]=!(&j[6:4]); mla_last=j[14:12]; mla_input=j[3]; mla_north=j[11];
    mla_k={~j[10],j[9],|j[8:7]}; ml_flags={2'b00,j[10],1'b0}; #3;
    mla_serial={j[2],j[1] | (j[10:9]==3 && j[8:7]==0),j[0]};
    if(j[6:4]==7) begin
      mla_expected={mla_serial,!j[11]}; mla_shifts=mla_shifts+1;
      if(mla_serial!=j[2:0]) mla_forced=mla_forced+1;
    end else if(j[8:7]==0) mla_expected={j[14:12],j[3]};
    else begin
      mla_expected={3'b0,!j[11]}; mla_zero=mla_zero+1;
      if(|mla_serial) mla_rivals=mla_rivals+1; // L=S instead of !J
    end
    if(mla_expected[3:1]!==(((j[6:4]!=7) ? mla_serial : 3'b0) |
       ((j[6:4]!=7 && j[8:7]==0) ? j[14:12] : 3'b0))) mla_swaps=mla_swaps+1;
    if(mla_sel!=={(j[8:7]==0 && j[6:4]!=7),(j[6:4]==7)} || mla_in!==mla_expected)
      $fatal(1,"ML return select or data %h %b %b %b",j,mla_sel,mla_in,mla_expected);
    mla_clock=1; #3;
    if(mla_q!==mla_expected) $fatal(1,"ML return capture %h",j);
    ml_flags=0; #3; p9=1; #3; p9=0; #3;
    if(ml_count!=={mla_expected,2'b11}) $fatal(1,"ML return delayed load %h",j);
  end
  if(mla_shifts!=4096 || mla_zero!=21504 || mla_forced!=128 || mla_rivals!=18816 || mla_swaps!=26828)
    $fatal(1,"ML return counts %d %d %d %d %d",mla_shifts,mla_zero,mla_forced,mla_rivals,mla_swaps);
  $display("PASS ML inverted J return, 4096 shifts (128 changed), 7168 parallel, 21504 upper clear, 18816 S and %0d J differences",mla_swaps);
  // D and L0 change tracks at different heights. C starts below
  // L0's second turn. Test all three assignments to the NOR.
  mla_swaps=0; mla_rivals=0;
  for(j=0;j<512;j=j+1) begin
    mla_abhefg=j[5:0]; mla_nor[3]=j[6]; mla_top=j[7]; mla_nor[0]=j[8]; #3;
    mla_term=(j[7:6]==0 && j[4:3]==3);
    if(mla_dec_n!==mla_term || mla_dec!==!mla_term)
      $fatal(1,"ML upper NOR or its buffer %h",j);
    if(mla_dec!==(j[7] || j[6] || (j[2:1]==0))) mla_swaps=mla_swaps+1;
    if(mla_dec!==(j[7] || j[6] || j[8])) mla_rivals=mla_rivals+1;
  end
  if(mla_swaps!=80 || mla_rivals!=64) $fatal(1,"ML C and L0 alternatives %d %d",mla_swaps,mla_rivals);
  $display("PASS ML upper L3 tap and D lane change, 512 patterns, 80 C and 64 L0 substitutions differ");
  // Use two captured bits for all four drain connections. Test hold
  // with the opposite inputs, then every ordered state transition.
  mla_full=1; mla_drive=1; mlb_join=1; mlb_ctl=0; mlb_clock=0; #3;
  if({mlb_f,mlb_e,mlb_l3,mlb_l0}!==4'b0011) $fatal(1,"ML pair clear");
  mlb_ctl=1;
  for(j=0;j<16;j=j+1) begin
    mlb_data=j[3:2]; #3; mlb_clock=1; #3; mlb_data=~j[3:2]; #3;
    if({mlb_f,mlb_e}!==j[3:2]) $fatal(1,"ML pair high hold");
    mlb_clock=0; mlb_data=j[1:0]; #3;
    if({mlb_f,mlb_e}!==j[3:2]) $fatal(1,"ML pair low hold");
    mlb_clock=1; #3; mlb_clock=0; #3;
    if({mlb_f,mlb_e,mlb_l3,mlb_l0}!=={j[1:0],~j[1:0]}) $fatal(1,"ML pair capture");
  end
  mla_enables=0; mla_changes=0; mla_rivals=0;
  for(j=0;j<32768;j=j+1) begin
    mlb_data=j[1:0]; {mlb_w,mlb_t}=j[3:2]; mla_nor[2:1]=j[5:4];
    mla_side=j[7:6]; ml_flags={j[10:8],1'b0};
    mla_abhefg={j[14:12],2'bxx,j[11]}; mla_top=0;
    #3; mlb_clock=1; #3; mlb_clock=0; #3;
    mla_term=(j[0] && !j[4] && j[6] && j[10]) || (j[1] && !j[5] && j[7] && j[8]);
    mla_local=j[1:0]==0 && (j[11] || (j[14] && j[12]));
    mla_predicted_j=mla_local || (j[9] && mla_term);
    if(mla_m0!==(j[0] && !j[4]) || mla_m1!==(j[1] && !j[5]) ||
       mla_dec!==(!j[1] || !(j[13] && j[12])) || mlb_n4!==(j[3:0]==1) ||
       mla_j!==mla_predicted_j || mla_sum!==mla_term ||
       mla_jn!==~mla_predicted_j || (mla_local && mla_sum))
      $fatal(1,"ML paired drain selection %h",j);
    if(mla_local) mla_enables=mla_enables+1;
    if(mla_j && !mla_local) mla_changes=mla_changes+1;
    if(mlb_n4) mla_rivals=mla_rivals+1;
  end
  mlb_ctl=0; #3;
  if({mlb_f,mlb_e,mlb_l3,mlb_l0}!==4'b0011) $fatal(1,"ML pair clear from 11");
  $display("PASS ML shared pair, 16 transitions and 32768 cases, %0d local, %0d southern, %0d NOR4",mla_enables,mla_changes,mla_rivals);
  // Exhaust the three stored bits, D0/A shared control, H and next F.
  // Seed the A bit via the set arm. Release it before evaluating feedback.
  mlb1_join=1; mlb_ctl=1; mla_rivals=0; mla_changes=0; mla_enables=0;
  for(j=0;j<8192;j=j+1) begin
    mlb_feedback=0; mlb_data=j[1:0]; mlb_abcz[2]=!j[2]; mlb1_select=4'b1000; #3;
    mlb_clock=1; #3; mlb_clock=0; #3;
    mlb_feedback=1; mlb_data[1]=j[12]; mlb_abcz=j[6:3]; mlb1_select=j[10:7]; mla_abhefg[3]=j[11]; #3;
    mlb1_allow=(j[8:7]==0 && j[1:0]==0);
    mlb1_expected=!j[5] && (j[10:9]!=0 || (j[2] && mlb1_allow));
    mla_term=(j[6] && j[0]) || (j[5] && !j[1]) || (j[4:3]==3);
    if({mlb1_q,mlb1_qn}!=={j[2],~j[2]} || mlb1_n4!==(j[2] && mlb1_allow) ||
       mlb1_n3!==!(j[10:9]!=0 || (j[2] && mlb1_allow)) || mlb1_d!==mlb1_expected ||
       mla_r!==(j[1:0]!=0) || mla_d!==!(!j[2] && j[11]) || mla_j3!==!(j[2] && j[11] && j[1:0]==0))
      $fatal(1,"ML B1 feedback before edge %h",j);
    if(mlb1_d!==(!j[5] && (j[10:9]!=0 || (!j[2] && mlb1_allow)))) mla_rivals=mla_rivals+1;
    if(mlb1_d!==(!j[5] && (j[10:9]!=0 || (j[2] && j[8:7]==0)))) mla_changes=mla_changes+1;
    if(mlb1_d!==(!j[5] && j[10:9]!=0)) mla_enables=mla_enables+1;
    mlb_clock=1; #3; mlb_abcz[2]=~mlb_abcz[2]; mlb1_select=~mlb1_select; #3;
    if({mlb_f,mlb_e,mlb1_q,mlb1_qn}!=={j[12],mla_term,mlb1_expected,~mlb1_expected})
      $fatal(1,"ML B1 simultaneous capture and hold %h",j);
    mlb_clock=0; #3;
  end
  if(mla_rivals!=64 || mla_changes!=96 || mla_enables!=32) $fatal(1,"ML B1 rival counts");
  $display("PASS ML B1 shared three-bit capture, 8192 cases, %0d swapped, %0d missing R, %0d feedback-only",mla_rivals,mla_changes,mla_enables);
  // Attach the lower NOR arms. R and side run past each other.
  mlb1_lower=1; mla_rivals=0; mla_changes=0; mla_enables=0;
  for(j=0;j<512;j=j+1) begin
    mlb_feedback=0; mlb_data=j[1:0]; mlb_abcz[2]=!j[2]; mlb1_select=4'b1000; #3;
    mlb_clock=1; #3; mlb_clock=0; #3;
    mlb1_select={j[3],1'b0,j[5],j[6]}; mlb1_side=j[4]; mlb1_aux=j[7]; mlb_abcz[2]=j[8]; #3;
    mlb1_allow=(j[6:5]==0 && j[1:0]==0);
    mla_term=j[2] && !j[4];
    mlb1_expected=!j[8] && (j[3] || mla_term || (j[2] && mlb1_allow));
    if(mlb1_bottom!==mla_term || mlb1_s!==!(j[7] || mla_term) ||
       mlb1_p!==(!j[8] && (j[7] || mla_term)) || mlb1_d!==mlb1_expected)
      $fatal(1,"ML lower feedback before capture %h",j);
    if(mlb1_d!==(!j[8] && (j[3] || (j[2] && j[1:0]==0)))) mla_rivals=mla_rivals+1;
    if(mlb1_d!==(!j[8] && (j[3] || (j[2] && mlb1_allow)))) mla_changes=mla_changes+1;
    if(mlb1_d!==(!j[8] && (j[3] || mla_term))) mla_enables=mla_enables+1;
    mlb_clock=1; #3;
    if(mlb1_q!==mlb1_expected) $fatal(1,"ML lower feedback after capture %h",j);
    mlb_clock=0; #3;
  end
  if(mla_rivals!=30 || mla_changes!=30 || mla_enables!=2) $fatal(1,"ML lower rival counts");
  $display("PASS ML B1 lower NORs, 512 captures, %0d substituted R, %0d missing lower, %0d missing NOR4",mla_rivals,mla_changes,mla_enables);
  mla_rivals=0; mla_changes=0; mla_enables=0;
  for(j=0;j<16384;j=j+1) begin
    mlb2_join=0; mlb2_seed=j[3]; mlb_feedback=0; mlb_data=j[1:0];
    mlb_abcz[2]=!j[2]; mlb1_select=4'b1000; #3; mlb_clock=1; #3; mlb_clock=0; #3;
    mlb_feedback=1; mlb_data[1]=j[13]; mlb_abcz=j[7:4]; mlb1_select[1:0]=j[9:8];
    mla_abhefg[0]=j[10]; mla_abhefg[3]=j[11]; mlb1_aux=j[12]; mlb2_join=1; #3;
    mlb1_allow=(j[9:8]==0 && j[1:0]==0);
    mla_term=(j[7] && j[0]) || (j[6] && !j[1]) || (j[5:4]==3);
    mlb1_expected=!j[6] && (j[3] ? (!j[12] || (j[2] && mlb1_allow)) : j[2]);
    mlb2_expected=!j[6] && (j[2] ? !j[11] : (!j[12] && (j[10] || j[3] || j[1:0]!=0)));
    if({mlb2_q,mlb2_lo,mlb1_q,mlb1_qn,mlb_f,mlb_e}!=={j[3],~j[3],j[2],~j[2],j[1:0]} ||
       mlb2_top!==(j[3] && !j[12]) || mlb2_u!==!(j[10] || j[3] || j[1:0]!=0) ||
       mlb2_v!==(!j[2] && !j[12] && !mlb2_u) || mlb2_y!==(j[2] && !j[11]) ||
       mlb2_x!==!(mlb2_v || mlb2_y) || mlb2_d!==mlb2_expected || mlb1_d!==mlb1_expected ||
       mlb1_p!==(!j[6] && (j[12] || (j[2] && !j[3]))))
      $fatal(1,"ML B2 feedback before edge %h",j);
    if(mlb1_d!==(!j[6] && ((!j[3] && (!j[12] || j[2])) || (j[2] && mlb1_allow)))) mla_rivals=mla_rivals+1;
    if(mlb2_d!==(!j[6] && mlb2_v)) mla_changes=mla_changes+1;
    if(mlb2_d!==(!j[6] && (mlb2_y || (!j[2] && !j[12] && (j[3] || j[1:0]!=0))))) mla_enables=mla_enables+1;
    mlb_clock=1; #3; mlb_abcz=~mlb_abcz; mlb_data=~mlb_data; mlb1_aux=~mlb1_aux; mla_abhefg=~mla_abhefg; #3;
    if({mlb2_q,mlb2_lo,mlb1_q,mlb1_qn,mlb_f,mlb_e}!=={mlb2_expected,~mlb2_expected,mlb1_expected,~mlb1_expected,j[13],mla_term})
      $fatal(1,"ML B2 shared capture and hold %h",j);
    mlb_clock=0; #3;
  end
  $display("PASS ML B2 four registers, 16384 captures, %0d wrong set polarity, %0d missing Y, %0d missing G",mla_rivals,mla_changes,mla_enables);
  if(mla_rivals!=3008 || mla_changes!=2048 || mla_enables!=128) $fatal(1,"ML B2 rival counts");
  // Couple Q4 to the two returns previously driven separately.
  // Include E and F on the common edge, and one shared west lane
  // on the NOR4 and the adjacent B6. P is sampled before the edge.
  mla_rivals=0; mla_changes=0; mla_enables=0;
  for(j=0;j<65536;j=j+1) begin
    mlb4_join=0; mlb4_seed=j[4]; mlb2_join=0; mlb2_seed=j[3]; mlb_feedback=0;
    mlb_data=j[1:0]; mlb_abcz[2]=!j[2]; mlb1_select=4'b1000; #3;
    mlb_clock=1; #3; mlb_clock=0; #3;
    mlb_feedback=1; mlb_data[1]=j[15]; mlb_abcz=j[8:5]; mlb1_select[1:0]=j[10:9];
    mla_abhefg[0]=j[11]; mlb4_ctrl=j[14:12]; mlb2_join=1; mlb4_join=1; #3;
    mlb1_allow=(j[10:9]==0 && j[1:0]==0);
    mla_term=(j[8] && j[0]) || (j[7] && !j[1]) || (j[6:5]==3);
    mlb1_expected=!j[7] && (j[3] ? (!j[4] || (j[2] && mlb1_allow)) : j[2]);
    mlb2_expected=!j[7] && (j[2] ? j[4] : (!j[4] && (j[11] || j[3] || j[1:0]!=0)));
    mlb4_expected=!j[7] && (j[4] || (j[2] && !j[3]));
    mlb4_gate=j[4] && !j[3];
    mlb4_line=j[2] && mlb4_gate && !j[12];
    mlb4_east=j[14:13]==0 && !j[10];
    if({mlb4_q,mlb4_lo,mlb2_q,mlb1_q,mlb_f,mlb_e}!=={j[4],~j[4],j[3:0]} ||
       mlb4_h!==mlb4_gate || mlb4_u!==!(j[2] && mlb4_gate) || mla_d!==(j[2] || !mlb4_gate) ||
       mla_j3!==!(j[2] && mlb4_gate && j[1:0]==0) || mlb4_n6!==mlb4_east ||
       mlb4_i!==mlb4_line || mlb4_j!==!(mlb4_east || mlb4_line) ||
       mlb4_w5!==(j[1:0]==0 && (mlb4_east || mlb4_line)) ||
       mlb1_d!==mlb1_expected || mlb2_d!==mlb2_expected || mlb1_p!==mlb4_expected)
       $fatal(1,"ML B4 coupled bank before capture %h",j);
    // Independent state table in Q1,Q2,Q4 order.
    case ({j[2],j[3],j[4]})
      3'b000: mlb4_step=(j[11] || j[1:0]!=0) ? 3'b010 : 3'b000;
      3'b010: mlb4_step=3'b110;
      3'b110: mlb4_step=3'b100;
      3'b100: mlb4_step=3'b101;
      3'b101: mlb4_step=3'b111;
      3'b111: mlb4_step=mlb1_allow ? 3'b111 : 3'b011;
      3'b011: mlb4_step=3'b001;
      3'b001: mlb4_step=3'b001;
    endcase
    if({mlb1_d,mlb2_d,mlb1_p}!==(j[7] ? 3'b000 : mlb4_step))
      $fatal(1,"ML state table %h",j);
    if(mlb2_d!==(!j[7] && (j[2] ? !mlb4_h : mlb2_v))) mla_rivals=mla_rivals+1;
    if(mlb1_p!==(!j[7] && j[4])) mla_changes=mla_changes+1;
    if(mlb4_w5!==(j[1:0]==0 && mlb4_line)) mla_enables=mla_enables+1;
    mlb_clock=1; #3; mlb_abcz=~mlb_abcz; mlb_data=~mlb_data; mlb4_ctrl=~mlb4_ctrl; #3;
    if({mlb4_q,mlb4_lo,mlb2_q,mlb2_lo,mlb1_q,mlb1_qn,mlb_f,mlb_e}!==
       {mlb4_expected,~mlb4_expected,mlb2_expected,~mlb2_expected,mlb1_expected,~mlb1_expected,j[15],mla_term})
      $fatal(1,"ML B4 shared capture and hold %h",j);
    mlb_clock=0; #3;
  end
  if(mla_rivals!=12288 || mla_changes!=4096 || mla_enables!=1920) $fatal(1,"ML B4 rival counts");
  $display("PASS ML B4 five registers, 65536 captures, %0d H substituted at Y, %0d hold-only P, %0d missing B6",mla_rivals,mla_changes,mla_enables);
  // No state injection after clear. Hold twice at 111, release
  // with the western input, wait at 001, then return via inhibit.
  mlb_ctl=0; mlb_data=0; mlb_abcz=0; mlb1_select=0; mlb4_ctrl=0; mla_abhefg[0]=0; #3;
  mlb_ctl=1;
  for(j=0;j<12;j=j+1) begin
    mla_abhefg[0]=(j==1); mlb1_select[1]=(j==8); mlb_abcz[2]=(j==11); #3;
    mlb_clock=1; #3;
    case(j)
      0,11: mlb4_step=3'b000;
      1: mlb4_step=3'b010;
      2: mlb4_step=3'b110;
      3: mlb4_step=3'b100;
      4: mlb4_step=3'b101;
      5,6,7: mlb4_step=3'b111;
      8: mlb4_step=3'b011;
      9,10: mlb4_step=3'b001;
    endcase
    if({mlb1_q,mlb2_q,mlb4_q}!==mlb4_step || mla_j3!==(j!=4) || mla_d!==(j!=9 && j!=10))
      $fatal(1,"ML Gray sequence edge %d",j);
    mlb_clock=0; #3;
  end
  $display("PASS ML Gray sequence from clear, eight states, start, wait, release, terminal, inhibit and two decodes");
  // Use the recovered selector chain at the two G loads. The two
  // clocks are deliberately independent. Hold E,F and inhibit low.
  mlg_join=1; mla_join=1; mla_chain=1; mla_link=1; mla_return=0; mla_mask_join=0; mla_common=0;
  mla_k=0; mla_clock=0; mla_ctl=0; mlb_ctl=0; mlb_abcz=0; mlb1_select=0;
  mla_enable=1; mla_input=0; mla_s=1; mla_last=0; mlg_parallel=0; #3;
  if({mlg_q,mla_q,mlg_qn,mla_qn}!==16'h00ff) $fatal(1,"ML eight-stage clear");
  mla_ctl=1; mlb_ctl=1;
  for(j=0;j<256;j=j+1) begin
    mla_s=1; mla_enable[0]=1;
    for(ml_state=7;ml_state>=0;ml_state=ml_state-1) begin
      mla_clock=0; mla_north=!j[ml_state]; mlg_parallel=~mlg_parallel; #3;
      if(mlg_d!=={mlg_q[2:0],mla_q[3]}) $fatal(1,"ML upper serial input %h",j);
      mla_clock=1; #3;
    end
    mla_abhefg[0]=~j[7]; #3;
    if({mlg_q,mla_q,mlg_qn,mla_qn}!=={j[7:0],~j[7:0]} || mlb2_d!==j[7] || mla_j1!==~j[7])
      $fatal(1,"ML serial start %h %b %b %b %b",j,mlg_q,mla_q,mlb2_d,mla_j1);
    mlb_clock=1; #3;
    if({mlb1_q,mlb2_q,mlb4_q}!=={1'b0,j[7],1'b0}) $fatal(1,"ML start edge %h",j);
    mlb_clock=0; mlb_ctl=0; #3; mlb_ctl=1;
    mla_clock=0; mla_s=0; mla_enable[0]=0;
    {mlg_parallel,mla_last,mla_input}=~j[7:0]; #3; mla_clock=1; #3;
    if({mlg_q,mla_q}!==~j[7:0]) $fatal(1,"ML parallel order %h %b %b",j,mlg_q,mla_q);
  end
  // Drive the physical northern rows in descending bit order.
  mx_join=1;
  for(j=0;j<256;j=j+1) begin
    mla_clock=0; mx_north=j[7:0]; #3; mla_clock=1; #3;
    if({mlg_q,mla_q,mlg_qn,mla_qn}!=={~j[7:0],j[7:0]}) $fatal(1,"MX parallel capture %h",j);
    mx_north=~j[7:0]; #3;
    if({mlg_q,mla_q}!==~j[7:0]) $fatal(1,"MX parallel hold %h",j);
    mla_clock=0; mla_s=1; mla_enable[0]=1; mla_north=j[7]; #3;
    mla_clock=1; #3;
    if({mlg_q,mla_q}!=={~j[6:0],~j[7]}) $fatal(1,"MX serial transfer %h",j);
    mla_s=0; mla_enable[0]=0;
  end
  $display("PASS MX eight northern exits, 256 parallel captures, holds and serial advances");
  mx_from_west=1;
  for(j=0;j<2048;j=j+1) begin
    mla_clock=0; mx_north=j[7:0]; mx_hb=j[10:8]; #3;
    mla_clock=1; #3;
    if({mlg_q,mla_q}!==((j[10] || (&j[9:8])) ? ~j[7:0] : 8'h00))
      $fatal(1,"MX west byte capture %h %h",j,{mlg_q,mla_q});
    mx_hb=~mx_hb; mx_north=~mx_north; #3;
    if({mlg_q,mla_q}!==((j[10] || (&j[9:8])) ? ~j[7:0] : 8'h00))
      $fatal(1,"MX west byte hold %h",j);
  end
  $display("PASS MX shared HB driver, 2048 west byte captures and holds");
  // The byte file supplies stimuli, not evidence for the sense polarity.
  boot_file=$fopen("../rom/pif.boot.bin","rb");
  if(!boot_file) $fatal(1,"missing boot image");
  boot_length=$fread(boot_image,boot_file);
  $fclose(boot_file);
  if(boot_length!=1984) $fatal(1,"boot image length");
  for(j=0;j<2048;j=j+1) begin
    boot_sample=j<1984 ? boot_image[j] : 8'hff;
    mla_clock=0; mx_hb=3'b100; mla_s=0; mla_enable[0]=0; #3;
    mx_north=boot_candidate; #3; mla_clock=1; #3;
    if({mlg_q,mla_q}!==boot_sample) $fatal(1,"plane capture at %d",j);
    mx_north=~mx_north; mx_hb=0; boot_stream=0;
    for(boot_shift=0;boot_shift<8;boot_shift=boot_shift+1) begin
      boot_stream={boot_stream[6:0],mlg_q[3]};
      mla_clock=0; mla_s=1; mla_enable[0]=1; mla_north=0; #3;
      mla_clock=1; #3;
    end
    if(boot_stream!==boot_sample) $fatal(1,"plane shift at %d",j);
  end
  mla_s=0; mla_enable[0]=0; mx_from_west=0; mx_join=0;
  $display("PASS conditional boot planes through MX and ML, 2048 captures and 16384 serial bits");
  // Start with G set. Capture the five complementary returns, then
  // change all five under hold. R, fourth and inhibit stay low.
  mly_join=1;
  for(j=0;j<32;j=j+1) begin
    mlb_ctl=0; mla_clock=0; {mlg_parallel,mla_last,mla_input}={3'b100,j[4:0]}; #3;
    mla_clock=1; #3; mly_inv=0; #3; mly_inv=1; #3;
    mla_clock=0; {mlg_parallel,mla_last,mla_input}={3'b100,~j[4:0]}; #3;
    mla_clock=1; mlb_ctl=1; #3;
    repeat(5) begin mlb_clock=1; #3; mlb_clock=0; #3; end
    if({mlb1_q,mlb2_q,mlb4_q}!==3'b111 || mly_hold!==(j!=0) || mly_inhibit!==(j==0)
        || mlb4_n6!==(j==0) || mlb1_n4!==(j==0)) $fatal(1,"MLY before wait %h",j);
    mlb_clock=1; #3; mlb_clock=0; #3;
    if({mlb1_q,mlb2_q,mlb4_q}!==((j==0) ? 3'b111 : 3'b011)) $fatal(1,"MLY wait %h",j);
    if(j==0) begin
      mly_inv=0; #3; mly_inv=1; #3; mlb_clock=1; #3; mlb_clock=0; #3;
      if({mlb1_q,mlb2_q,mlb4_q}!==3'b011) $fatal(1,"MLY release on new sample");
    end
  end
  $display("PASS MLY five shift returns, 32 held words, zero waits at 111, new nonzero sample releases");
  mly_join=0;
  // Close the G -> JW -> J -> MLJI / MLA4J return. Start empty,
  // keep E, F and the sequencer low until the byte is in place.
  mla_return=1; mla_common=1; mla_mask_join=1; mla_use_j=1; mla_drive=1; mla_full=1;
  mlb_bus=1; ml_flags=0; mla_k=0;
  for(j=0;j<512;j=j+1) begin
    mla_clock=0; mla_ctl=0; mlb_ctl=0; mla_external={2'b00,j[8]}; #3;
    mla_ctl=1; mlb_ctl=1;
    for(ml_state=7;ml_state>=0;ml_state=ml_state-1) begin
      mla_clock=0; mla_north=!j[ml_state]; #3;
      if(mla_sel!==2'b01 || mla_start!==0) $fatal(1,"ML early start %h",j);
      mla_clock=1; #3;
    end
    mla_clock=0; mla_north=0; {mlg_parallel,mla_last,mla_input}=~j[7:0]; #3;
    if({mlg_q,mla_q}!==j[7:0] || mla_sel!=={j[7] && !j[8],~j[7]})
      $fatal(1,"ML G feedback select %h",j);
    mlb_clock=1; #3; mlb_clock=0; #3;
    if({mlb1_q,mlb2_q,mlb4_q}!=={1'b0,j[7],1'b0}) $fatal(1,"ML G feedback state %h",j);
    mla_clock=1; #3;
    if({mlg_q,mla_q}!==(!j[7] ? {j[6:0],1'b1} : j[8] ? 8'h01 : ~j[7:0]))
      $fatal(1,"ML G ninth edge %h %b %b",j,mlg_q,mla_q);
  end
  mlb_ctl=0; #3; mlb_ctl=1;
  $display("PASS ML closed G feedback, 512 bytes and control settings, shift, reload or clear upper seven");
  // Common southern tracks. Clock the byte, both flags and the
  // sequencer from the pad path. No forced latch or state edges.
  mlb_common=1; mlu_join=1; ml_use_wa=1; ml_wa=0; p9=1;
  mlr_join=1; mlg_sample=1; mly_join=1; mlb_data=0; mlb_abcz=0;
  mlb1_select=0; mlb4_ctrl=0; ml_flags=0; mla_side=0; mla_nor=0;
  mlb_clock=0; mlb_ctl=0; mla_ctl=0; mla_clock=0; #3;
  for(j=0;j<512;j=j+1) begin
    p9=1; ml_wa=0; mla_external={2'b00,j[8]}; #3;
    ml_wa=3; #3;
    for(ml_state=7;ml_state>=0;ml_state=ml_state-1) begin
      mla_north=!j[ml_state]; #3;
      p9=0; #3;
      if({mlb1_q,mlb2_q,mlb4_q,mlb_e,mlb_f}!==0 ||
         {mlg_q,mla_q}!==(j[7:0]>>ml_state) ||
         mly_strobe!==(ml_state==0 && j[7]))
        $fatal(1,"ML common edge %h %d word=%b state=%b strobe=%b",j,ml_state,{mlg_q,mla_q},{mlb1_q,mlb2_q,mlb4_q},mly_strobe);
      p9=1; #3;
      if(mly_strobe!==0 || {mlb1_q,mlb2_q,mlb4_q}!==0)
        $fatal(1,"ML opposite edge %h",j);
    end
    mla_north=0; {mlg_parallel,mla_last,mla_input}=0; #3;
    p9=0; #3;
    if({mlb1_q,mlb2_q,mlb4_q}!=={1'b0,j[7],1'b0} ||
       {mlg_q,mla_q}!==(!j[7] ? {j[6:0],1'b1} : j[8] ? 8'h01 : 8'h00))
      $fatal(1,"ML common ninth edge %h",j);
    if(j[7]) begin
      mla_north=1;
      for(ml_state=10;ml_state<=15;ml_state=ml_state+1) begin
        p9=1; #3; p9=0; #3;
        case(ml_state)
          10: mlb4_step=3'b110;
          11: mlb4_step=3'b100;
          12: mlb4_step=3'b101;
          13: mlb4_step=3'b111;
          14: mlb4_step=(j[4:0]==0) ? 3'b111 : 3'b011;
          15: mlb4_step=(j[4:0]==0) ? 3'b111 : 3'b001;
        endcase
        if({mlb1_q,mlb2_q,mlb4_q}!==mlb4_step || mly_q!==~j[4:0])
          $fatal(1,"ML common wait %h %d %b %b",j,ml_state,{mlb1_q,mlb2_q,mlb4_q},mly_q);
      end
    end
    ml_wa=j%3; #3;
    if({mlg_q,mla_q,mlb1_q,mlb2_q,mlb4_q,mlb_e,mlb_f,mly_q}!==0)
      $fatal(1,"ML common clear %h",j);
  end
  // Repeat with the B5 fork driving E, F and all three state
  // inputs. Isolate the two western paths by changing the B6 middle
  // input. U and T high mask the other two sources of inhibit.
  mlb_close_b=1; mlb5_link=1; mlb2_return=1; mlb_t=1; mlb_u=1;
  mla_changes=0; mla_enables=0; mla_zero=0;
  for(j=0;j<1024;j=j+1) begin
    p9=1; ml_wa=0; mla_external={2'b00,j[8]}; mlb4_ctrl={1'b0,j[9],1'b0}; #3;
    ml_wa=3; #3;
    for(ml_state=7;ml_state>=0;ml_state=ml_state-1) begin
      mla_north=!j[ml_state]; #3; p9=0; #3;
      if({mlb1_q,mlb2_q,mlb4_q,mlb_e,mlb_f}!==0 || {mlg_q,mla_q}!==(j[7:0]>>ml_state))
        $fatal(1,"ML inhibit load %h %d",j,ml_state);
      p9=1; #3;
    end
    mla_north=0; {mlg_parallel,mla_last,mla_input}=0; #3;
    if(mlb_inhibit!==(j[7] && j[4:0]==0 && !j[9]) || mlb_hold_e!==!mlb_inhibit)
      $fatal(1,"ML B6 early inhibit %h",j);
    p9=0; #3;
    if(mlb_f!==0) $fatal(1,"F changed on first inhibit %h",j);
    if(!j[7]) begin
      if({mlb1_q,mlb2_q,mlb4_q,mlb_e}!==0) $fatal(1,"ML B5 idle %h",j);
    end else if(!j[9] && j[4:0]==0) begin
      if({mlb1_q,mlb2_q,mlb4_q,mlb_e}!==4'b0001) $fatal(1,"ML B6 set %h",j);
      mla_enables=mla_enables+1;
    end else begin
      if({mlb1_q,mlb2_q,mlb4_q,mlb_e}!==4'b0100) $fatal(1,"ML B5 start %h",j);
      mla_north=1;
      for(ml_state=10;ml_state<=15;ml_state=ml_state+1) begin
        p9=1; #3;
        if(mlb_inhibit!==(ml_state==13 && j[4:0]!=0)) $fatal(1,"ML B5 before %h %d",j,ml_state);
        p9=0; #3;
        case(ml_state)
          10: mlb4_step=3'b110;
          11: mlb4_step=3'b100;
          12: mlb4_step=3'b101;
          13: mlb4_step=j[4:0]==0 ? 3'b111 : 3'b000;
          14: mlb4_step=j[4:0]==0 ? 3'b111 : 3'b010;
          15: mlb4_step=j[4:0]==0 ? 3'b111 : 3'b110;
        endcase
        if(mlb_f!==0 || {mlb1_q,mlb2_q,mlb4_q,mlb_e}!=={mlb4_step,(ml_state>=13 && j[4:0]!=0)} || mly_q!==~j[4:0])
          $fatal(1,"ML B5 closed %h %d %b",j,ml_state,{mlb1_q,mlb2_q,mlb4_q,mlb_e});
      end
      if(j[4:0]==0) mla_zero=mla_zero+1;
      else mla_changes=mla_changes+1;
    end
  end
  if(mla_changes!=496 || mla_zero!=8 || mla_enables!=8) $fatal(1,"ML B5 outcome counts");
  $display("PASS ML B5 closed inhibit and EF feedback, 1024 trials, 512 idle, 496 restart from 101, 8 wait at 111, 8 early E");
  ml_wa=0; mlb_close_b=0; mlb5_link=0; mlb2_return=0; mlb4_ctrl=0; #3;
  // Establish E and F a cycle before G rises so that the test
  // does not depend on propagation order during a transparent window.
  mlu_input=6'b100000; mla_external=0;
  for(j=0;j<12;j=j+1) begin
    p9=1; ml_wa=0; mlb_data=0; mlb_abcz=0; #3;
    ml_wa=3;
    for(ml_state=0;ml_state<8;ml_state=ml_state+1) begin
      mla_north=(ml_state!=0);
      if(ml_state==6) begin mlb_data[1]=j[1]; mlb_abcz[1:0]={2{j[0]}}; end
      #3; p9=0; #3;
      if(ml_state==6 && {mlb_f,mlb_e,mlb1_q,mlb2_q,mlb4_q}!=={j[1:0],3'b000})
        $fatal(1,"ML common flags before G %d",j);
      if(ml_state==7 && (mlg_q[3]!==1 || mla_r!==( |j[1:0]) || mlb2_q!==( |j[1:0]) ||
          mly_strobe!==(j[1:0]==0) || mlu_d!==( |j[1:0])))
        $fatal(1,"ML common early R %d %b %b %b %b",j,mlg_q,mla_r,mlb2_q,mly_strobe);
      p9=1; #3;
    end
    if(mlu_pad!==(j[1:0]==0) || mly_q!==(j[1:0]==0 ? 5'h1f : 5'h00))
      $fatal(1,"ML common R pad capture %d",j);
    ml_wa=j/4; #3;
    if({mlb_f,mlb_e,mlb2_q,mlg_q,mla_q,mly_q}!==0) $fatal(1,"ML common flag clear %d",j);
  end
  mlu_input=0; mlb_abcz=0; mlb_data=0;
  $display("PASS ML shared E and F one cycle before G, 12 early starts or five-bit samples, pad captures and resets");
  mlb_common=0; ml_use_wa=0; mlu_join=0; mlr_join=0; mly_join=0;
  mlg_sample=0; mlb_ctl=1; #3;
  $display("PASS ML shared pin 9 and WAI, 512 serial trials, eighth-edge sample, ninth-edge start, 256 wait decisions");
  mlg_join=0; mla_clock=0; mla_ctl=0; mla_abhefg[0]=0;
  mla_mask_join=1; mla_return=1; mla_common=1;
  $display("PASS ML eight stages, all 256 serial and parallel bytes, both G loads and sequencer start");
  // Q2 crosses the edge of the bond on two distinct tracks.
  // Read its two physical outputs at the AOI and the long NOR return.
  mlb_bus=1; mlb4_join=0; mlb2_join=0; mlb_feedback=0;
  ml_closed=0; ml_bit_test=1; ml_ret_test=1;
  mla_changes=0; mla_rivals=0; mla_enables=0;
  for(j=0;j<1024;j=j+1) begin
    mlb_data=j[1:0]; mlb2_seed=j[2]; mla_nor[2:1]=j[4:3];
    mla_side={j[2],j[5]}; ml_flags={~j[2],j[8:6]}; ml_south=j[9]; #3;
    mlb_clock=1; #3; mlb_clock=0; #3;
    mla_term=j[2] ? (j[0] && !j[3] && j[5]) : (j[1] && !j[4] && j[7]);
    mla_swap=j[2] ? (j[1] && !j[4] && j[7]) : (j[0] && !j[3] && j[5]);
    mla_local=(!j[2] && j[8:6]==0);
    if({mlb2_q,mlb2_lo}!=={j[2],~j[2]} || mla_sum!==mla_term ||
        mla_j2!==!(j[8] && mla_term) || ml_from_nand!==mla_local ||
        ml_drivers!=={!mla_local,mla_local && !j[9]})
      $fatal(1,"ML Q2 southern selection %h",j);
    if(mla_swap!=mla_term) mla_changes=mla_changes+1;
    if(mla_local) mla_enables=mla_enables+1;
    if(!mla_j2) mla_rivals=mla_rivals+1;
  end
  if(mla_changes!=224 || mla_enables!=64 || mla_rivals!=64) $fatal(1,"ML Q2 southern counts");
  $display("PASS ML Q2 southern returns, 1024 cases, 224 swapped decisions, 64 zero tests, 64 low J2");
  mlb_bus=0; ml_closed=1; ml_south=0; mlb_feedback=1; mlb2_join=1; mlb4_join=1;
  mlb1_lower=0;
  mlb_ctl=0; #3;
  if({mlb4_q,mlb4_lo}!==2'b01) $fatal(1,"ML B4 shared clear");
  mlb4_join=0;
  if({mlb2_q,mlb2_lo}!==2'b01) $fatal(1,"ML B2 shared clear");
  mlb2_join=0;
  if({mlb1_q,mlb1_qn,mlb_e,mlb_f}!==4'b0100) $fatal(1,"ML B1 shared clear");
  mlb_feedback=0; mlb1_join=0;
  // Exhaust old state, independent external arms and new upper bit.
  // The lower input must see the stored upper complement before capture.
  mlb_ctl=1; mla_rivals=0; mla_changes=0;
  for(j=0;j<128;j=j+1) begin
    mlb_feedback=0; mlb_data=j[1:0]; mlb_abcz=j[5:2]; #3;
    mlb_clock=1; #3; mlb_clock=0; #3;
    mlb_data[1]=j[6]; mlb_feedback=1; #3;
    mla_term=(j[5] && j[0]) || (j[4] && !j[1]) || (j[3:2]==3);
    if(mlb_next!==mla_term) $fatal(1,"ML D0 before edge %h",j);
    if(mla_term!==((j[4] && !j[1]) || (j[3:2]==3))) mla_rivals=mla_rivals+1;
    if(mla_term!==((j[5] && j[0]) || (j[4] && j[1]) || (j[3:2]==3))) mla_changes=mla_changes+1;
    mlb_clock=1; #3;
    if({mlb_f,mlb_e}!=={j[6],mla_term}) $fatal(1,"ML D0 feedback %h",j);
    mlb_clock=0; #3;
  end
  if(mla_rivals!=18 || mla_changes!=36) $fatal(1,"ML D0 alternatives %d %d",mla_rivals,mla_changes);
  $display("PASS ML D0 conditional feedback, 128 captures, 18 omitted feedback and 36 opposite L3 differences");
  // Three independent open arms. Compare the false straight W
  // continuation and a possible central connection from the NOR2.
  mlb_feedback=0; mla_rivals=0; mla_changes=0;
  for(j=0;j<512;j=j+1) begin
    mlb_data=j[1:0]; {mlb_w,mlb_t}=j[3:2]; mla_abhefg[4:3]=j[5:4];
    {mlb_u,mlb_a,mlb_b}=j[8:6]; #3; mlb_clock=1; #3; mlb_clock=0; #3;
    if(mlb_n2!==(!j[8] && j[5:4]==3) || mlb_n5!==(j[7:6]==0 && j[3:0]!=1))
      $fatal(1,"ML adjacent NOR arms %h",j);
    if(mlb_n5!==!(mlb_w || mlb_b || mlb_n4)) mla_rivals=mla_rivals+1;
    if(mlb_n5!==!(mlb_a || mlb_n2 || mlb_n4)) mla_changes=mla_changes+1;
  end
  if(mla_rivals!=120 || mla_changes!=120) $fatal(1,"ML neighboring NOR alternatives");
  $display("PASS ML neighboring NORs, 512 patterns, 120 W substitutions and 120 central substitutions differ");
  // Close the two-inverter return from B5 to B0. Vary the
  // western source independently of the middle gate input.
  mlb_join=1; mlb5_link=1; mlb1_select=0; mlb1_aux=0;
  mla_rivals=0; mla_changes=0;
  for(j=0;j<1024;j=j+1) begin
    mlb_feedback=0; mlb_data=j[1:0]; {mlb_w,mlb_t}=j[3:2];
    mlb_b=j[4]; mlb_abcz={1'b0,j[7:5]}; mlb4_ctrl={j[9:8],1'b1};
    #3; mlb_clock=1; #3; mlb_clock=0; #3;
    mlb_feedback=1; #3;
    mla_term=(j[0] && !j[4] && (j[1] || j[2] || j[3])) ||
             (j[7] && !j[1]) || (j[6] && j[5]);
    if(mlb4_w5!==(j[1:0]==0 && j[9:8]==0) || mlb_hold_e!==mlb_n5 ||
       mlb_hold_e!==!(mlb4_w5 || j[4] || j[3:0]==1) || mlb_next!==mla_term)
      $fatal(1,"ML B5 return %h western=%b hold=%b next=%b",j,mlb4_w5,mlb_hold_e,mlb_next);
    if(mla_term!==((j[7] && !j[1]) || (j[6] && j[5]))) mla_rivals=mla_rivals+1;
    if(mla_term!==((j[0] && !mlb_hold_e) || (j[7] && !j[1]) || (j[6] && j[5]))) mla_changes=mla_changes+1;
    mlb_clock=1; #3;
    if(mlb_e!==mla_term) $fatal(1,"ML B5 feedback edge %h",j);
    mlb_clock=0; #3;
  end
  if(mla_rivals!=132 || mla_changes!=288) $fatal(1,"ML B5 rivals %d %d",mla_rivals,mla_changes);
  $display("PASS ML B5 buffered E feedback, 1024 captures, 132 lost holds and 288 wrong polarity differences");
  // Replace the independent B5 middle arm by the proposed B2
  // drain. Both D polarities and both B2 gate inputs participate.
  mlb2_return=1; mla_rivals=0;
  for(j=0;j<2048;j=j+1) begin
    mlb_feedback=0; mlb_data=j[1:0]; {mlb_w,mlb_t}=j[3:2];
    mlb_u=j[4]; mla_abhefg[4:3]=j[6:5]; mlb_abcz={1'b0,j[9:7]};
    mlb4_ctrl={j[10],2'b01}; #3; mlb_clock=1; #3; mlb_clock=0; #3;
    mlb_feedback=1; #3;
    mla_term=(j[0] && (j[4] || j[6:5]!=3) && (j[1] || j[2] || j[3])) ||
             (j[9] && !j[1]) || (j[8] && j[7]);
    if(mlb_n2!==(!j[4] && j[6:5]==3) || mlb_next!==mla_term)
      $fatal(1,"ML B2 drain %h D=%b next=%b",j,mla_d,mlb_next);
    if(mla_term!==((j[0] && (j[1] || j[2] || j[3])) || (j[9] && !j[1]) || (j[8] && j[7])))
      mla_rivals=mla_rivals+1;
    mlb_clock=1; #3;
    if(mlb_e!==mla_term) $fatal(1,"ML B2 feedback edge %h",j);
    mlb_clock=0; #3;
  end
  if(mla_rivals!=66) $fatal(1,"ML B2 omitted gate %d",mla_rivals);
  $display("PASS ML B2 drain to B5 and E, 2048 captures, 66 differ with middle input low");
  mlb2_return=0;
  mlb5_link=0; mlb_join=0; mlb_feedback=0;
  // Shared select pair followed by a second selection. Include both
  // enables high at each level, and the competing J1 projection.
  mla_rivals=0; mla_changes=0;
  for(j=0;j<512;j=j+1) begin
    mls_in=j[7:0]; #3;
    mls_expected[0]=|(j[1:0] & j[5:4]);
    mls_expected[1]=|(j[3:2] & j[5:4]);
    if({mls_second,mls_first}!==mls_expected ||
       mls_result!==((j[6] && mls_expected[1]) || (j[7] && mls_expected[0])))
      $fatal(1,"ML two-level selector %h",j);
    if(mls_result!==(|(mls_expected & j[7:6]))) mla_rivals=mla_rivals+1;
    if(mls_result!==((j[6] && ((j[2] && j[8]) || (j[3] && j[5]))) || (j[7] && mls_expected[0])))
      mla_changes=mla_changes+1;
  end
  if(mla_rivals==0 || mla_changes==0) $fatal(1,"ML selector alternatives");
  $display("PASS ML shared selector tree, 512 patterns, %0d swapped branches and %0d J1 differences",mla_rivals,mla_changes);
  mlb_ctl=0;
  mlb_join=0; mla_drive=0; mla_full=0;
  mla_return=0;
  mla_common=0; mla_mask_join=0; mla_use_j=0;
  mla_link=0; mla_join=0; mla_chain=0;
  mla_ctl=0; mla_use=0; ml_closed=0;
  $display("PASS ML proposed parallel source registers, 256 ordered word pairs, load and decrement");
  for (j=0; j<1024; j=j+1) begin
    {mask,w}=j;
    d={w[2],w[5:3],w[1:0]};
    #2;
    if (y !== {n5,n4,n3,n2,~(w[0]|w[1])} ||
        q !== {w5,w4,w3,w2,~(w[2]|w[0]|w[1])} ||
        r !== {w5,w4,w3,w2,~(w[6]|w[0]|w[1])})
      $fatal(1,"Shared pad input mismatch at %b",w);
    if (y[4:1] !== q[4:1] || y[4:1] !== r[4:1])
      $fatal(1,"Reflected bank mismatch with shared inputs");
  end
  $display("PASS EQ/ER 1024 combinations each, including shared tracks");
  for (j=0; j<256; j=j+1) begin
    factors=j[3:0];
    #2;
    w={j[7:4],product[0],product[2],product[1]};
    d={w[2],w[5:3],w[1:0]};
    #2;
    if (product !== expected_rows || bar !== ~expected_rows)
      $fatal(1,"Product gates %b",factors);
    if ((factors[0]!=factors[2]) && (factors[1]!=factors[3]) &&
        !$onehot(product)) $fatal(1,"Decoder subset %b",factors);
    if (wh[3] !== y[0] || wh[3] !== ~(expected_rows[1]|expected_rows[2]) ||
        wxn !== ~(expected_rows[0]|expected_rows[2]) || wxy !== ~wxn || wxi !== wxn ||
        picked[3] !== ~(expected_rows[1]?w[4]:~w[3]) ||
        q[0] !== ~(|expected_rows[2:0]) || r[0] !== ~(w[6]|expected_rows[1]|expected_rows[2]))
      $fatal(1,"Product to pad and selector mismatch %b",j);
  end
  $display("PASS four products and three shared tracks, 256 patterns, conditional one-hot subset");
  mx_changes=0;
  for(j=0;j<512;j=j+1) begin
    {mx_a,mx_b,mx_d,mx_en,mx_data,mx_arm,md5_row,factors[1:0]}=j;
    factors[3:2]=~factors[1:0];
    #3;
    if(wxi!==~factors[1] || mx_enable!==(~md5_row | ~(mx_a|mx_b)) ||
       mx_active!==(md5_row & (mx_a|mx_b|mx_d)) ||
       mx_y!==(md5_row ? selected_result : pass_data))
      $fatal(1,"Upper receiver or mode input mismatch %d",j);
    if(j[2:0]==4 && mx_y!=pass_data) mx_changes=mx_changes+1;
  end
  if(mx_changes!=19) $fatal(1,"Upper receiver difference count %d",mx_changes);
  $display("PASS MD5 to MX receiver, 512 words independent of both straps, MD5 changes output in 19 of 64 local settings");
  // Drive the two mirrored C1s through the same buffer and WAC as MB.
  for(j=0;j<64;j=j+1) begin
    mb_u=1; mb_v=1; mb_feed=0; mc_d=j[5:4]; #3;
    mb_feed=1; #3;
    if(mc_q!==j[5:4] || mc_qn!==~j[5:4]) $fatal(1,"MC seed %d",j);
    mb_feed=0; mc_d=j[3:2]; #3;
    if(mc_q!==j[5:4]) $fatal(1,"MC low hold %d",j);
    mb_feed=1; #3;
    if(mc_q!==j[3:2] || mc_qn!==~j[3:2]) $fatal(1,"MC capture %d",j);
    mc_d=~mc_d; #3;
    if(mc_q!==j[3:2]) $fatal(1,"MC high hold %d",j);
    {mb_u,mb_v}=j[1:0]; #3;
    if(mc_q!==((j[1:0]==3) ? j[3:2] : 2'b00)) $fatal(1,"MC control %d",j);
    mb_feed=0; #3;
    if(mc_q!==((j[1:0]==3) ? j[3:2] : 2'b00) || mc_qn!==~mc_q)
      $fatal(1,"MC clear/hold %d",j);
  end
  $display("PASS MC pair, 64 seed, data and WAC settings, rising capture, hold and clear");
  // Establish all seven bits using only the traced clock and data ports.
  // MH4 must first be set to admit a one at the NOR output.
  mh_delta=0;
  for(j=0;j<8192;j=j+1) begin
    {mh_57,mh_46,mh_3,mg_ci}=0; mh_ctl=0; mh_join=0;
    mh_w=1; mh_e=1; mh_src=~j[0]; mh_d3=j[2]; mh_d6=j[5]; #3;
    if(mh_q!==7'b0 || mh_qn!==7'h7f) $fatal(1,"MH clear %d",j);
    mh_ctl=1; #3; mh_46=1; mh_3=1; #3;
    mh_46=0; mh_3=0; #3;
    mg_ci=1; #3; mg_ci=0; mh_src=~j[1]; #3; mg_ci=1; #3;
    mg_ci=0; mh_w=j[3]; mh_src=j[6]; #3;
    mh_46=1; mh_57=1; #3;
    mh_46=0; mh_57=0; mh_src=j[4]; #3; mh_57=1; #3; mh_57=0; #3;
    if(mh_q!==j[6:0] || mh_qn!==~j[6:0]) $fatal(1,"MH seed %d %b",j,mh_q);
    {mh_join,mh_src,mh_d3,mh_d6,mh_w,mh_e}=j[12:7]; #3;
    mh_next={j[4],mh_d6,mh_src,mh_w & (mh_join ? ~j[1] : mh_e),mh_d3,j[3] & ~mh_src,j[1]};
    if(mh_d2!==mh_next[1] || mh_d4!==mh_next[3] || mh_bar!==~mh_next[3] || mh_q!==j[6:0])
      $fatal(1,"MH data or low hold %d",j);
    if(mh_join && mh_d4!=(mh_w & mh_e)) mh_delta=mh_delta+1;
    // Capture MH4 before changing MH2, then check the other clock groups.
    // MH2 sees the new MH4 value, MH1 and MH7 see their prior neighbors.
    mh_46=1; #3;
    if(mh_q!=={j[6],mh_next[5],j[4],mh_next[3],j[2:0]}) $fatal(1,"MH46 %d",j);
    mh_next[1]=mh_next[3] & ~mh_src;
    mg_ci=1; mh_57=1; mh_3=1; #3;
    if(mh_q!==mh_next || mh_qn!==~mh_next) $fatal(1,"MH capture %d",j);
    {mh_src,mh_d3,mh_d6,mh_w,mh_e}=~j[11:7]; #3;
    if(mh_q!==mh_next) $fatal(1,"MH high hold %d",j);
    mh_ctl=0; #3;
    if(mh_q!==7'b0 || mh_qn!==7'h7f) $fatal(1,"MH high clear %d",j);
  end
  if(mh_delta!=1024) $fatal(1,"MH feedback rival count %d",mh_delta);
  $display("PASS MH seven registers, 8192 settings, four clock groups, 1024 differences across weak feedback");
  mj_join=1;
  for(j=0;j<256;j=j+1) begin
    mj_direct=j[7];
    mj_arms=j[6:5];
    {mj_order,mj_ctl,mj_d,mh_d6,mh_w}=j[4:0];
    {mh_57,mh_46,mh_3,mg_ci}=0; mh_ctl=0; mh_join=0; mh_e=1; mj_clock=0; #3;
    if(mj_aux!==0 || mj_src!==0) $fatal(1,"MJ shared clear %d",j);
    mh_ctl=1; #3; mh_46=1; #3;
    if(mh_q[5]!==mh_d6 || mh_q[3]!==mh_w || mj_aux!=={2{mh_d6}})
      $fatal(1,"MJ auxiliary from MH6 %d",j);
    mj_clock=1; #3;
    mj_expected[0]=mh_d6 & (~mj_d | ~mj_ctl);
    mj_expected[1]=~(mh_d6 & (mj_d | ~mj_ctl));
    if(mj_direct) mj_expected=~mj_expected;
    if(mj_direct && mj_src[1]!==(mh_d6 & (mj_d | ~mj_ctl))) $fatal(1,"direct master return %d",j);
    if(mj_src!==mj_expected || mj_x!==~({2{mh_d6}} & (mj_expected | {2{~mj_ctl}})))
      $fatal(1,"MJ capture %d",j);
    mj_d=~mj_d; #3;
    if(mj_tap!==(!mj_expected[mj_order] && j[6:5]==0))
      $fatal(1,"MJ east NOR3 branch %d",j);
    if(mj_src!==mj_expected || mh_d2!==(mh_w & ~mj_expected[mj_order]))
      $fatal(1,"MJ hold or MH2 NOR %d",j);
    mh_57=1; mg_ci=1; #3;
    if(mh_q[4]!==mj_expected[mj_order] || mh_q[1]!==(mh_w & ~mj_expected[mj_order]))
      $fatal(1,"MJ to MH5 and MH2 %d",j);
    mj_clock=0; #3;
    if(mj_src!==({2{mh_d6}} & (mj_expected | {2{~mj_ctl}})))
      $fatal(1,"MJ low phase %d",j);
  end
  mj_join=0;
  $display("PASS MJ both orders and transfer polarities, 256 MH6 and MH4 to MJ to MH5, MH2 and eastern NOR3 trials");
  mb_u=1; mb_v=1;
  for(j=0;j<64;j=j+1) begin
    {mg_ci,md8_controls}=j[5:0]; #3;
    if({mg_cb,mg_n}!=={5{~j[5]}}) $fatal(1,"MG shared input %d",j);
    if(md8_data[1]!==((j[4]&j[3]&j[2]) | (~j[4]&j[1]&j[0])) || md8_inverted!==~md8_data[1])
      $fatal(1,"04G18 to lower MD8 %d",j);
  end
  $display("PASS 04G18 through MFI/MFJ, 03G17 input to four local inverters, 64 settings");
  for(j=0;j<65536;j=j+1) begin
    if(j[11:0]==0) begin
      md8_controls={j[12],1'b1,j[15],1'b1,j[15]};
      md8_upper_bit=j[14];
      mb_feed=0; mc_d=j[13:12]; #3;
      mb_feed=1; #3;
    end
    {md_center_drive,md_common,md_input}=j[11:0]; #2;
    if(md_sel!==(md_common ? md_input : 10'b0)) $fatal(1,"MD row %d",j);
    if(md8_data!==j[15:14] || md8_inverted!==~j[15]) $fatal(1,"MF buffer %d",j);
    if(me_bus[2]!==((j[10] && ((j[12] && j[4]) || (j[14] && j[8]))) ? j[11] : 1'bz) ||
       me_bus[3]!==((j[10] && ((j[13] && j[4]) || (j[15] && j[8]))) ? j[11] : 1'bz))
      $fatal(1,"ME shared readout %d",j);
  end
  $display("PASS MD ten controls, MC pair and MD8 lower buffer, 65536 settings with shared ME2/ME3 and either center level");
  // First establish both feedback orders on real receiver words.
  mb_a=1; mb_b=1; mb_u=1; mb_v=1;
  for(j=0;j<256;j=j+1) begin
    mb_feed=0;
    {mx_a,mx_b,mx_d,mx_en,mx_data,mx_arm,md5_row,factors[0]}=j;
    factors[3:2]=~factors[1:0];
    #3;
    mb_expected=md5_row ? selected_result : pass_data;
    if(mb_clk!==0 || mb_cp!==0 || mb_cn!==3 || mb_mx!=={2{mb_expected}})
       $fatal(1,"MB input phase %d",j);
    mb_feed=1; #3;
    if(mb_clk!==3 || mb_cp!==3 || mb_cn!==0 ||
       mb_hi!=={2{mb_expected}} || mb_lo!=={2{~mb_expected}} ||
       mb_x!==mb_hi || mb_y!==mb_lo || mb_copy!==mb_y)
       $fatal(1,"MB capture %d",j);
    mx_data=~mx_data; mx_d=~mx_d; #3;
    if(mb_hi!=={2{mb_expected}} || mb_mx!==mb_hi || mb_copy!==mb_lo)
       $fatal(1,"MB failed to hold %d",j);
  end
  // At high clock both orders isolate D. At low clock the upper
  // feedback is clamped by the return and the other control.
  mb_differences=0;
  for(j=0;j<32;j=j+1) begin
    mb_feed=0; mb_a=1; mb_b=1; mb_u=1; mb_v=1;
    md5_row=0; mx_en=1; mx_data=j[0]; #3;
    mb_feed=1; #3;
    {mb_a,mb_b,mb_u,mb_v}=j[4:1]; #3;
    if(mb_aux!==(mb_u & mb_v) || mb_hi[0]!==~(mb_aux & (~j[0] | ~mb_b)) ||
       mb_hi[1]!==(mb_aux & (j[0] | ~mb_b)))
       $fatal(1,"MB master clamp %d",j);
    if(mb_hi[0]!=mb_hi[1]) mb_differences=mb_differences+1;
    mb_hold=mb_hi; mb_feed=0; #3;
    if(mb_lo!==({2{mb_aux}} & (~mb_hold | {2{~mb_a}})) || mb_copy!==mb_lo || mb_hi!==~mb_lo)
       $fatal(1,"MB slave clamp %d",j);
  end
  if(mb_differences!=28) $fatal(1,"MB alternatives %d",mb_differences);
  $display("PASS MB both orders, 256 MD5/MX captures and holds, 32 control settings, %0d distinguish orders",mb_differences);
  // Check the switch-level decoder independently of the raw product
  // stimulus. EQ1 should reconstruct the missing fourth select.
  for (j=0; j<64; j=j+1) begin
    factors=j[1:0];
    #2;
    case(j[1:0])
      0: if(decoded!==4'b1000) $fatal(1,"WJ4");
      1: if(decoded!==4'b0010) $fatal(1,"WJ2");
      2: if(decoded!==4'b0100) $fatal(1,"WJ3");
      3: if(decoded!==4'b0001) $fatal(1,"WJ1");
    endcase
    if ({d_inv,c_inv} !== ~j[1:0]) $fatal(1,"WK inversion");
    w={j[5:2],decoded[0],decoded[2],decoded[1]};
    d={w[2],w[5:3],w[1:0]};
    #2;
    if (q[0]!==decoded[3] || r[0]!==((j[1]==j[0]) & ~w[6]) || y[0]!==(j[1]==j[0]))
      $fatal(1,"Fourth select or equality gate mismatch %b",j);
  end
  $display("PASS two inverter decoder, 64 patterns. EQ1 reproduces fourth select, ER1 gated equality");
  for(j=0;j<256;j=j+1) begin
    {pad_bits,third,factors[1:0]}=j;
    #3;
    if({neither,either}!=={~|factors[1:0],|factors[1:0]} ||
       {side_n,side,back,wtj}!=={~expect_side,expect_side,~expect_side,~expect_side} ||
       sensed!=={expect_y,pad_bits|{5{expect_side}}} || reads!=={4{~expect_y[2]}})
      $fatal(1,"WY pad control mismatch %d",j);
  end
  $display("PASS WY through WTJ and five paired pad returns, 256 patterns with independent third input");
  $finish;
end
endmodule

module tbWest;
 reg [11:0] d;
 wire [10:0] y;
 west_logic dut(d,y);
 wire [4:0] selected;
 // Independent inputs first, then test both possible interstage polarities.
 wire data1=d[6] ? (selected[1] ^ d[5]) : d[5];
 north_selectors mux({data1,d[4:0]},selected);
 wire first_n=~(d[0]?d[2]:d[1]);
 wire next_data=d[6] ? (first_n ^ d[5]) : d[5];
 wire a=d[0] & (d[1] | d[2]);
 wire f=(d[3] | d[4]) & d[1];
 wire g=&d[11:9];
 wire b=a | f | g | d[5];
 wire c=d[6] & d[7] & ~d[8];
 integer i;
 initial begin
  for(i=0;i<4096;i=i+1) begin
   d=i;
   #1;
   if(selected!=={~d[4],~(d[3]?next_data:~d[4]),~d[3],first_n,~d[0]})
    $fatal(1,"inverting selectors %b got %b",d[6:0],selected);
   if(y!=={~g,g,~f,~d[8],~c,c,f,~b,b,a,~a}) $fatal(1,"western paths %b got %b",d,y);
  end
  $display("PASS two northern inverting selectors, 64 independent and 64 coupled patterns, both polarities");
  $display("PASS western OAI, NOR and NAND paths, 4096 patterns, eleven gate outputs");
 end
endmodule

module tbMJControl;
// Compare capture through the two projected inverters to a tap after
// just one. Change data only after the receiving pair has settled.
reg zc_src,zc_clear,zc_bit,zc_enable;
wire zc_mid,zc_phase,zc_b;
wire [7:4] zc_local;
wire [6:0] zc_q,zc_alt;
integer zc_seq,zc_step;
clock12_buffer zc_driver(zc_src,zc_mid,zc_phase);
south_phase zc_loads(zc_phase,zc_b,zc_local);
mh_bank zc_pair(zc_phase,1'b0,zc_enable,1'b0,zc_clear,zc_bit,1'b0,1'b0,1'b1,1'b1,zc_q,,,,);
mh_bank zc_cut(zc_mid,1'b0,zc_enable,1'b0,zc_clear,zc_bit,1'b0,1'b0,1'b1,1'b1,zc_alt,,,,);
initial begin
 for(zc_seq=0;zc_seq<256;zc_seq=zc_seq+1) begin
  zc_clear=0; zc_bit=0; zc_src=0; zc_enable=0; #3; zc_clear=1; #3;
  zc_src=1; #3; zc_src=0; #3;
  if({zc_q[3],zc_alt[3],zc_q[1],zc_alt[1]}!==0) $fatal(1,"MH4 mask");
  zc_enable=1; #3;
  if({zc_q[3],zc_alt[3]}!==2'b11) $fatal(1,"MH4 enable");
  for(zc_step=0;zc_step<8;zc_step=zc_step+1) begin
   zc_bit=zc_seq[zc_step]; #3; zc_src=1; #3;
   if({zc_phase,zc_mid,zc_b,zc_local}!==7'b1000000) $fatal(1,"ZCO high");
   zc_bit=~zc_bit; #3; zc_src=0; #3;
   if({zc_phase,zc_mid,zc_b,zc_local}!==7'b0111111) $fatal(1,"ZCO low");
   if(zc_q[1]!==~zc_seq[zc_step] || zc_alt[1]!==zc_seq[zc_step]) $fatal(1,"ZCO capture");
   if(zc_step>0 && (zc_q[0]!==~zc_seq[zc_step-1] || zc_alt[0]!==zc_seq[zc_step-1]))
    $fatal(1,"ZCO delayed capture");
  end
 end
 $display("PASS ZCI and ZCO through MG4-7, 03G17 and MH2 to MH1, 2048 opposite-edge trials");
end
// Enumerate feedback fixed points without imposing a simulator race
// when both external clock candidates fall at the same instant.
reg [3:0] west_stim;
wire [1:0] west_response;
wire west_buffered;
northern_clock west_source(west_stim[2],,west_buffered);
west_clock_inputs west_decode(west_stim[3],west_buffered,west_stim[0],west_stim[1],
                              west_response[1],west_response[0]);
integer west_i,west_points;
reg [3:0] west_mask;
initial begin
 west_points=0;
 for(west_i=0;west_i<16;west_i=west_i+1) begin
  west_stim=west_i[3:0]; #2;
  if(west_response!==~(west_stim[3:2] | {west_stim[0],west_stim[1]}))
   $fatal(1,"WZ opposed gates %b %b",west_stim,west_response);
  if(west_stim[1:0]==0) west_mask=0;
  if(west_response==west_stim[1:0]) begin
   west_mask[west_response]=1;
   west_points=west_points+1;
  end
  if(west_stim[1:0]==3) begin
   case(west_stim[3:2])
    0: if(west_mask!==4'b0110) $fatal(1,"WZ hold");
    1: if(west_mask!==4'b0100) $fatal(1,"WZ PL");
    2: if(west_mask!==4'b0010) $fatal(1,"WZ MG");
    3: if(west_mask!==4'b0001) $fatal(1,"WZ overlap");
   endcase
  end
 end
 if(west_points!=5) $fatal(1,"WZ feedback total");
 $display("PASS WZL and WZR with northern clock pair, 16 independent stripe combinations, five fixed points if cross-coupled");
end
reg feedback,phase_d;
wire decoded;
wire [1:0] next_d;
reg predicted;
integer toggles=0;
reg clk6,ctl6,clk,d,d6,l1,top,f,west,other;
wire [6:0] q,qn;
wire ctl_n,ctl;
wire [1:0] src,x,aux,s,upper,mx,out,lower,tap,cut;
reg seed,hold_clk;
wire [1:0] retained,disconnected,pad_next;
wire [1:0] south_q,south_n;
reg clk3,data3;
wire d8,south_nor,south_any;
integer live_diff=0,opposite_or=0,opposite_sample=0;
wire [1:0] opposite_south;
wire opposite_any;
reg [4:0] h_field;
reg freeze;
wire empty_in,full_in,disable_h,nonzero_h,zero_h;
ml_west_latches held_field(freeze,ctl6,freeze ? h_field : ~h_field,,,,,full_in,empty_in);
// Integrated chain driven only by the pad model. Keep the separately
// stimulated registers below as controls for wrong-tap experiments.
reg h9pin,h9ctl,h9sel,h9e,h9f,h9qual,last8,new8;
wire bar9,fall9,m0h,m1h,hfeed,ha,hb,hany,hd8,hbusy,hidle;
wire [1:0] h89,h89_n;
integer ay_diff=0;
wire [6:0] hchain;
wire [3:0] hlines;
integer trailing=0,j,step;
mk_clock clock9(h9pin,,,,bar9,fall9,,,);
ml_j_south sample_terms({~h9f,h9sel,~h9sel,~h9e},2'b0,3'b0,m0h,m1h,,);
ml_hphase steering(m0h,m1h,h9qual,h9sel,~h9sel,hany,hfeed,ha,hb);
ml_south ends89(fall9,h9ctl,hchain[2],hfeed,h89,h89_n,hd8,,hany);
reg h4sample,h4src,h4g,h4want;
wire [6:0] hchain_n;
wire h4hold,h4west,h4next;
integer sets4=0;
ml_j_inputs hold4(1'b0,1'b0,1'b0,h9e,h9f,h4g,,,,,,h4hold,);
ml_h4_feedback feedback4(full_in,h4hold,hchain_n[3],h4west);
mh_bank middle3(h4sample,bar9,fall9,1'b0,h9ctl,h4src,h89[0],1'b0,h4west,hchain_n[1],hchain,hchain_n,,h4next,);
ml_hreturn history89(h89[0],h89[1],empty_in,full_in,,hbusy,hidle);
ml_hdecode history83(ha,hb,empty_in,full_in,hlines);
task check_stage(input mid);
 reg [3:0] want;
 begin
  want=(mid|new8) ? (4'b1 << {h9sel,h_field==0}) : 4'h0;
  if({hchain_n[2],h89_n[1]}!=={~mid,~last8}) $fatal(1,"H output comb polarity %d %d",j,step);
  if({bar9,fall9}!=={h9pin,~h9pin} || {h89[0],hchain[2],h89[1]}!=={new8,mid,last8} ||
    hany!==(new8|mid) || hlines!==want || {hbusy,hidle}!==((last8|new8) ? {h_field!=0,h_field==0} : 2'b00))
    $fatal(1,"H8-MH3-H9 %d step %d pad %b stages %b %b %b outputs %b %b",j,step,h9pin,h89[0],hchain[2],h89[1],hlines,{hbusy,hidle});
 end
endtask
ml_hreturn returning(data3,south_q[1],empty_in,full_in,disable_h,nonzero_h,zero_h);
integer changed_tap=0;
reg hr_clk,hr_d;
wire [1:0] hr_y,hr_mid,hr_n7,hr_x;
wire [1:0] hb_raw,hb_west,hb_n,hb_up;
reg hb_side;
wire hb_a;
wire [1:0] hf_n7,hf_n,hf_out,hf_bus,hf_return;
integer hf_low_phase=0,hf_high_phase=0,hf_extra=0;
integer hb_count=0,hb_joint=0,hb_mask=0;
ml_har a_return(hlines[1],hb_side,,hb_a);
integer hr_high=0,hr_count=0;
reg [2:0] hz_side;
wire hz_n,hz_out;
integer hz_high=0,hz_pass=0;
ml_hz hz(hz_side[2],zero_h,hz_side[1],hz_side[0],hz_n,hz_out);
for(genvar order=0;order<2;order=order+1) begin: hr_approach
 mb_trial #(.REVERSE(order)) mb(hr_clk,hr_d,1'b1,1'b1,1'b1,,,,hr_x[order],hr_y[order],,,,);
 ml_hb b_return(hlines[2],hr_x[order],hb_side,hb_raw[order],hb_west[order],hb_n[order],hb_up[order]);
 ml_hr live_return(hr_y[order],hbusy,,hf_n7[order]);
 ml_hf foot(hf_n7[order],hb_west[order],hf_n[order],hf_out[order],hf_bus[order],hf_return[order]);
 ml_hr gates(hr_y[order],nonzero_h,hr_mid[order],hr_n7[order]);
end
reg hc12,hc57,hc46,hclear,hs;
wire [6:0] hq,hn;
wire rise57_n,rise21_n;
integer hup=0,hdown=0;
// Third bus lane (PL) versus the adjacent PHU copy. Deliberately
// pulse each in a different data window while MH1/2 stay stopped.
reg phu_src57;
wire copy57,mclk57,pj57,alt_rise57;
wire [6:0] alt57,alt57n;
phu_feed alt_clock57(phu_src57,1'b0,,copy57,);
phm_clocks pl_fanout57(hc57,mclk57,pj57);
mh_bank alt_pair57(1'b0,1'b0,1'b0,copy57,hclear,hs,1'b0,1'b0,1'b1,1'b1,alt57,alt57n,,,);
ml_hedges alt_edge57(alt57[4],alt57n[6],1'b0,1'b1,alt_rise57,);
integer pair_diff57=0,edge_diff57=0;
reg prev57,prior_copy57;
mh_bank shift_pairs(hc12,1'b0,hc46,hc57,hclear,hs,1'b0,1'b0,1'b1,1'b1,hq,hn,,,);
ml_hedges edges(hq[4],hn[6],hq[1],hn[0],rise57_n,rise21_n);
wire [2:0] he_first,he_second;
ml_he landings(rise57_n,rise21_n,hs,he_first,he_second);
ml_south south(clk6,ctl6,q[2],other,south_q,south_n,d8,south_nor,south_any);
ml_south complement_tap(clk6,ctl6,qn[2],other,opposite_south,,,,opposite_any);
mh_bank mh(1'b0,clk3,clk6,1'b0,ctl6,src[0],data3,d6,1'b0,1'b0,q,qn,,,);
ml_mj_control decode(qn[5],l1,top,~f,ctl_n,ctl);
ml_j_upper decode_input(top,~f,phase_d,,decoded);
wire [1:0] alt_s,alt_x,alt_upper,alt_src,alt_lower,alt_out,alt_mx,alt_aux,alt_d;
reg predicted_alt;
integer polarity_delta=0,forced_clear=0,forced_set=0;
integer hold_changes=0;
reg cut_sn;
wire [1:0] cut_s,cut_upper;
reg held_x,held_alt;
for(genvar rev=0;rev<2;rev=rev+1) begin: orders
 // What if the western bend carries the hold node to the transfer pass gate?
 wire alt_mf=rev ? alt_lower[rev] : alt_out[rev];
 mj_gates ag(ctl6,q[5],alt_s[rev],alt_upper[rev],alt_aux[rev],alt_src[rev],alt_x[rev]);
 ml_mj_data af(alt_x[rev],decoded,alt_d[rev]);
 wire alt_drive=rev ? alt_out[rev] : alt_mx[rev];
 wire alt_in=rev ? alt_mx[rev] : alt_lower[rev];
 mj_partial ar(feedback ? bar9 : clk,feedback ? alt_d[rev] : d,alt_mf,alt_mf,alt_upper[rev],ctl,
               alt_aux[rev],alt_s[rev],alt_upper[rev],,,alt_mx[rev],alt_drive,alt_in,alt_lower[rev],alt_out[rev]);
 wire mn=rev ? out[rev] : lower[rev];
 wire mf=rev ? lower[rev] : out[rev];
 wire drive=rev ? out[rev] : mx[rev];
 wire lower_in=rev ? mx[rev] : lower[rev];
 mj_gates g(ctl6,q[5],s[rev],upper[rev],aux[rev],src[rev],x[rev]);
 ml_mj_data from_x(x[rev],decoded,next_d[rev]);
 mj_partial r(feedback ? bar9 : clk,feedback ? next_d[rev] : d,mf,mn,upper[rev],ctl,aux[rev],s[rev],upper[rev],,,mx[rev],
              drive,lower_in,lower[rev],out[rev]);
 // Drive only the slave return from a separate source. Keep the
 // transfer and clock identical to isolate the proposed connection.
 mj_partial break_hold(feedback ? bar9 : clk,1'b0,1'b0,mn,cut_sn,ctl,aux[rev],
                       cut_s[rev],cut_upper[rev],,,,1'b0,1'b0,,);
 ml_mj_tap joined(src[rev],qn[5],west,tap[rev]);
 ml_mj_tap split(src[rev],other,west,cut[rev]);
 // Seed Q1 high, then apply the 111 inputs with EF=00 and compare
 // the MJX return against a cut held low. Isolate the pad term at S=O=1.
 ml_b1 wait_bit(hold_clk,ctl6,seed,1'b0,west,x[rev],tap[rev]&~seed,1'b0,retained[rev],,,,);
 ml_b1 cut_bit(hold_clk,ctl6,seed,1'b0,west,1'b0,tap[rev]&~seed,1'b0,disconnected[rev],,,,);
 ml_g_return pad_term(hold_clk,ctl6,1'b0,1'b0,1'b0,1'b1,1'b1,1'b1,x[rev],qn[5],~west,,,,pad_next[rev],,,,);
end
// Order 1 with the master hold contact driven opposite the proposed
// drain. Preserve the inverter and the slave return on this copy.
wire break_mx,break_inv,break_gate,break_upper;
mj_partial break_master(clk,d,~lower[1],break_inv,break_upper,ctl,aux[1],,break_upper,,,break_mx,
                        break_inv,break_mx,break_gate,break_inv);
wire direct_tap,direct_wait,direct_split;
integer direct_delta=0;
ml_mj_tap direct_east(alt_src[1],qn[5],west,direct_tap);
ml_b1 direct_b1(hold_clk,ctl6,seed,1'b0,west,alt_x[1],direct_tap&~seed,1'b0,direct_wait,,,,);
ml_b1 direct_cut(hold_clk,ctl6,seed,1'b0,west,1'b0,direct_tap&~seed,1'b0,direct_split,,,,);
// Cut only the mx to lower inverter input on the direct circuit.
wire stuck_mx,stuck_inv,stuck_gate,stuck_upper,stuck_s,stuck_x;
mj_partial cut_inverter(clk,d,stuck_gate,stuck_gate,stuck_upper,ctl,aux[1],stuck_s,stuck_upper,,,stuck_mx,
                        stuck_inv,1'b0,stuck_gate,stuck_inv);
mj_gates stuck_gates(ctl6,q[5],stuck_s,stuck_upper,,,stuck_x);
// Stimulate both remote contacts independently, then exchange the
// two tracks at the central bus. No assumption about their drivers.
reg bus_c6,bus_ca,bus_reset,bus_first,bus_a,bus_h;
reg [1:0] bus_select;
for(genvar lane=0;lane<2;lane=lane+1) begin : bus_returns
 localparam bit crossed=(lane==1);
 wire [6:0] bus_hq;
 wire [3:0] bus_aq;
 wire [2:0] bus_next;
 ml_source selector(bus_select,{1'b0,bus_first,1'b0},{1'b0,crossed ? bus_h : bus_a,1'b0},bus_next);
 ml_parallel captured(bus_ca,bus_reset,{bus_next,1'b0},bus_aq,);
 mh_bank hbank(1'b0,1'b0,bus_c6,1'b0,bus_reset,1'b0,1'b0,crossed ? bus_a : bus_h,1'b0,1'b0,bus_hq,,,,);
end
// Northern product candidate through both paths out of MH6. Compare
// with the adjacent NAND drain while preserving the same clock.
reg d6a,d6b,d6s,d6e,d6f;
wire d6n,d6y,d6aux,d6ctl;
wire [6:0] d6q,d6qn,d6cut;
ml_d6 upper_product(d6a,d6b,d6n,d6y);
mh_bank product_capture(1'b0,1'b0,bus_c6,1'b0,bus_reset,1'b0,1'b0,d6y,1'b0,1'b0,d6q,d6qn,,,);
mh_bank nand_capture(1'b0,1'b0,bus_c6,1'b0,bus_reset,1'b0,1'b0,d6n,1'b0,1'b0,d6cut,,,,);
mj_gates product_aux(bus_reset,d6q[5],1'b0,1'b0,d6aux,,);
ml_mj_control product_ctl(d6qn[5],~d6s,d6e,~d6f,,d6ctl);
// Drive the recovered clock pair separately from the MH6 clock.
// Compare sampling the product before and after the local capture.
reg local_phase,local_bit,local_reset,early,late;
wire local_q,local_qn,local_product,opposite_product;
wire [6:0] early_q,late_q,opposite_q;
wire local_clk,raw_q,paired_clk,clk_mid,clk_buffered;
// Preserve the external phase stimulus for the other tests. During
// this sweep the three inputs drive both storage banks through RCKA.
reg [2:0] gate_stim;
reg test_gate;
reg [4:0] sm_inputs;
reg use_decoder;
wire c_bar,c_decoded;
sm_c_driver c_branch(sm_inputs[2:0],c_bar,c_decoded);
wire [2:0] gate_levels=use_decoder ? {sm_inputs[4:3],c_decoded} :
                       test_gate ? gate_stim : {~local_phase,2'b00};
wire opposite_rails;
sm_clock_gate alternate_source(sm_inputs[4],sm_inputs[3],&sm_inputs[2:0],opposite_rails);
integer c_rises,c_falls,c_differences,c_pulses,c_order;
reg c_between,c_up,c_down;
reg [4:0] c_stage;
function automatic expected_sm(input [4:0] state);
 // A low and B low, or the exceptional B-high case with C inputs zero.
 expected_sm=(state<=8);
endfunction
wire gate_result;
sm_clock_gate sm_source(gate_levels[2],gate_levels[1],gate_levels[0],gate_result);
northern_clock north_stage(gate_result,clk_mid,clk_buffered);
integer sm_rises=0,sm_falls=0;
reg was_high,is_high;
wire [1:0] paired_q;
// The southern bank has two inverters on the same proposed feed.
// Exercise both edges with data changing only during the high phase.
mb_buffers south_clock(clk_buffered,1'b0,1'b0,paired_clk,,,);
mc_pair south_storage(paired_clk,1'b1,{~local_bit,local_bit},paired_q,);
ml_d6_clock clock_inverter(clk_buffered,local_clk);
ml_d6_store prior_input(local_clk,local_bit,local_q,local_qn);
ml_d6_store bypass_clock(local_phase,local_bit,raw_q,);
integer clock_delta=0;
reg west57,previous57;
wire [6:0] linked57,fall57;
wire linked_m,linked_pj;
phm_clocks east_fanout(clk_buffered,linked_m,linked_pj);
mh_bank linked_pair(1'b0,1'b0,1'b0,clk_buffered,local_reset,west57,1'b0,1'b0,1'b0,1'b0,linked57,,,,);
mh_bank falling_pair(1'b0,1'b0,1'b0,local_clk,local_reset,west57,1'b0,1'b0,1'b0,1'b0,fall57,,,,);
integer western_changes=0;
ml_d6 coincident(local_bit,local_q,,local_product);
ml_d6 opposite_tap(local_bit,local_qn,,opposite_product);
mh_bank before_store(1'b0,1'b0,early,1'b0,local_reset,1'b0,1'b0,local_product,1'b0,1'b0,early_q,,,,);
mh_bank after_store(1'b0,1'b0,late,1'b0,local_reset,1'b0,1'b0,local_product,1'b0,1'b0,late_q,,,,);
mh_bank other_tap(1'b0,1'b0,early,1'b0,local_reset,1'b0,1'b0,opposite_product,1'b0,1'b0,opposite_q,,,,);
integer phase_delta=0,tap_delta=0,early_high=0;
integer product_low=0;
integer bus_h_delta=0,bus_a_delta=0;
integer inverter_changes=0;
integer master_changes=0;
integer rev_i,changed=0,disagree=0,wait_delta=0,hold_pair_delta=0;
reg expect_ctl;
reg [1:0] expected;
initial begin
 use_decoder=0; test_gate=1; local_reset=0; early=0; late=0; local_phase=0; west57=0;
 for(j=0;j<64;j=j+1) begin
  // Initialize both sampled bits low and leave the initial clock settled.
  local_bit=0; gate_stim=4; #3; gate_stim=0; #3; gate_stim=4; #3;
  gate_stim=j[5:3]; #3;
  was_high=j[5:3]<3;
  if(clk_buffered!==was_high || paired_q!==2'b10 || local_q!==0)
   $fatal(1,"SM gate setup %d",j);
  local_bit=1; #3; gate_stim=j[2:0]; #3;
  is_high=j[2:0]<3;
  if({gate_result,clk_mid,clk_buffered,paired_clk,local_clk}!=={is_high,~is_high,is_high,is_high,~is_high})
   $fatal(1,"SM gate polarity %d",j);
  if(paired_q!==((!was_high && is_high) ? 2'b01 : 2'b10) || local_q!==(was_high && !is_high))
   $fatal(1,"SM gate capture %d",j);
  if(paired_q[0]) sm_rises=sm_rises+1;
  if(local_q) sm_falls=sm_falls+1;
 end
 if(sm_rises!=15 || sm_falls!=15) $fatal(1,"SM gate transition coverage");
 $display("PASS SM5 edge AOI21 through RCKI and RCKY, 64 input transitions, 15 MC rises, 15 D6 falls, 34 holds");
 use_decoder=1;
 // Two settled arrival orders. A and B share one stimulus group,
 // while the three inputs behind the NOR and inverter form the other.
 for(c_order=0;c_order<2;c_order=c_order+1) begin
 c_rises=0; c_falls=0; c_differences=0; c_pulses=0;
 for(j=0;j<1024;j=j+1) begin
  local_bit=0; sm_inputs=16; #3; sm_inputs=0; #3; sm_inputs=16; #3;
  sm_inputs=j[9:5]; #3;
  was_high=expected_sm(j[9:5]);
  if(clk_buffered!==was_high || paired_q!==2'b10 || local_q!==0)
   $fatal(1,"C branch initial state %d",j);
  local_bit=1; #3;
  c_stage=c_order ? {j[9:8],j[2:0]} : {j[4:3],j[7:5]};
  sm_inputs=c_stage; #3;
  c_between=expected_sm(c_stage);
  if(clk_buffered!==c_between) $fatal(1,"C branch intermediate %d",j);
  sm_inputs=j[4:0]; #3;
  is_high=expected_sm(j[4:0]);
  if({c_bar,c_decoded}!=={j[2:0]==0,j[2:0]!=0} ||
     {gate_result,clk_mid,clk_buffered,paired_clk,local_clk}!=={is_high,~is_high,is_high,is_high,~is_high})
   $fatal(1,"C branch levels %d",j);
  c_up=(!was_high && c_between) || (!c_between && is_high);
  c_down=(was_high && !c_between) || (c_between && !is_high);
  if(paired_q!=={~c_up,c_up} || local_q!==c_down)
   $fatal(1,"C branch capture %d order %d",j,c_order);
  if(paired_q[0] && local_q) c_pulses=c_pulses+1;
  if(j==40 && (paired_q[0] && local_q)!==(c_order==0)) $fatal(1,"B rising before C falls");
  if(paired_q[0]) c_rises=c_rises+1;
  if(local_q) c_falls=c_falls+1;
  if(j<32) begin
   if(opposite_rails!==(j<15)) $fatal(1,"opposite C bank polarity");
   if(opposite_rails!=gate_result) c_differences=c_differences+1;
  end
 end
 if(c_rises!=228 || c_falls!=228 || c_pulses!=21 || c_differences!=6) $fatal(1,"C branch coverage");
 end
 $display("PASS SM5 C decoder, 1024 transitions per arrival order, 21 extra pulses each, six levels distinguish reversed rails");
 use_decoder=0;
 test_gate=0;
 for(j=0;j<32;j=j+1) begin
  local_reset=0; local_phase=1; early=0; late=0; local_bit=j[0]; #3;
  local_phase=0; #3; local_reset=1; #3;
  for(step=1;step<=4;step=step+1) begin
   local_phase=1; early=0; late=0; #3; local_bit=j[step]; #3;
   if(paired_clk!==1 || paired_q!=={~j[step-1],j[step-1]} || local_clk!==0 || raw_q!==j[step-1]) $fatal(1,"D6 clock high %d",j);
   if({local_q,local_qn}!=={j[step-1],~j[step-1]}) $fatal(1,"D6 local hold %d",j);
   early=1; #3; local_phase=0; #3; late=1; #3;
   if(paired_clk!==0 || paired_q!=={~j[step-1],j[step-1]} || local_clk!==1 || raw_q!==j[step-1]) $fatal(1,"D6 clock low %d",j);
   if(raw_q!=local_q) clock_delta=clock_delta+1;
   if(early_q[5]!==(j[step-1]&j[step]) || opposite_q[5]!==((~j[step-1])&j[step]) ||
      late_q[5]!==j[step] || local_q!==j[step]) $fatal(1,"D6 history %d step %d",j,step);
   if(early_q[5]!=late_q[5]) phase_delta=phase_delta+1;
   if(early_q[5]!=opposite_q[5]) tap_delta=tap_delta+1;
   if(early_q[5]) early_high=early_high+1;
  end
  {d6a,d6b,d6s,d6e,d6f}=j[4:0];
  {bus_select,bus_first,bus_h,bus_a}=j[4:0];
  bus_reset=0; bus_c6=0; bus_ca=0; #3; bus_reset=1; #3;
  bus_c6=1; #3;
  if({d6y,d6n,d6q[5],d6cut[5]}!=={2{j[4]&j[3],~(j[4]&j[3])}})
    $fatal(1,"D6 product or polarity %d",j);
  d6a=~d6a; d6b=~d6b; #3;
  if(d6aux!==(j[4]&j[3]) || d6ctl!==~(j[4]&j[3]&j[2]&~j[1]&j[0]))
    $fatal(1,"D6 held outputs %d",j);
  if(!d6ctl) product_low=product_low+1;
  if({bus_returns[0].bus_hq[5],bus_returns[1].bus_hq[5]}!=={bus_h,bus_a} || {bus_returns[0].bus_aq[2],bus_returns[1].bus_aq[2]}!==0)
    $fatal(1,"MH6 separate capture %d %b %b %b %b %b %b",j,bus_returns[0].bus_hq,bus_returns[1].bus_hq,bus_returns[0].bus_aq,bus_returns[1].bus_aq,bus_returns[0].hbank.d6,bus_returns[1].hbank.d6);
  bus_ca=1; #3;
  if({bus_returns[0].bus_aq[2],bus_returns[1].bus_aq[2]}!==({2{bus_select[0]&bus_first}} | ({2{bus_select[1]}} & {bus_a,bus_h})))
    $fatal(1,"MLA4 separate capture %d",j);
  if(bus_returns[0].bus_hq[5]!=bus_returns[1].bus_hq[5]) bus_h_delta=bus_h_delta+1;
  if(bus_returns[0].bus_aq[2]!=bus_returns[1].bus_aq[2]) bus_a_delta=bus_a_delta+1;
 end
 if(clock_delta!=64) $fatal(1,"D6 clock polarity");
 // Drive the two independent data paths at both edges. Compare the
 // direct MH clock against a connection after the MLD6C inversion.
 for(j=0;j<256;j=j+1) begin
  local_reset=0; local_phase=0; previous57=0; #3;
  local_reset=1;
  for(step=0;step<4;step=step+1) begin
   west57=j[step]; local_bit=j[step+4]; #3; local_phase=1; #3;
   if({clk_mid,clk_buffered,linked_m,linked_pj,paired_clk,local_clk}!==6'b011110 ||
      {linked57[6],linked57[4],paired_q}!=={previous57,west57,~local_bit,local_bit})
    $fatal(1,"PL and MB rising %d %d",j,step);
   previous57=west57; west57=~west57; local_bit=~local_bit; #3;
   local_phase=0; #3;
   if({clk_mid,clk_buffered,linked_m,linked_pj,paired_clk,local_clk}!==6'b100001 ||
      {linked57[4],fall57[4],paired_q,local_q}!=={previous57,west57,local_bit,~local_bit,local_bit})
    $fatal(1,"PL and MB falling %d %d",j,step);
   if(linked57[4]!=fall57[4]) western_changes=western_changes+1;
  end
 end
 if(western_changes!=1024) $fatal(1,"MH5 capture edge %d",western_changes);
 $display("PASS northern inverter pair to PL and MB shared clock, 1024 MH5/MH7 and MC captures, D6 opposite, inverted MH5 differs on all forced transitions");
 $display("PASS D6 and MC shared feed, 128 opposite-edge captures, bypass changes 64 stored bits");
 if(phase_delta!=32 || tap_delta!=64 || early_high!=32) $fatal(1,"D6 history counts");
 $display("PASS D6 local register to MH6, 32 histories, 128 captures, 32 timing and 64 polarity differences");
 if(product_low!=1) $fatal(1,"D6 product control count");
 $display("PASS D6 product through MH6 and both MJ controls, 32 captures, one low control, 32 NAND-tap differences");
 if(bus_h_delta!=16 || bus_a_delta!=6) $fatal(1,"bus lane exchange");
 $display("PASS MH6 and MLA4 separate captures, swapping inputs changes 16 and 6 of 32 respectively");
 for(j=0;j<128;j=j+1) begin
  {d6,l1,top,f,d,west,other}=j[6:0];
  feedback=0; phase_d=other;
  clk=0; clk6=0; ctl6=0; seed=1; hold_clk=0; clk3=0; data3=d; #3;
  if(south_q!==0 || south_n!==3 || q[3]!==0) $fatal(1,"south clear %d",j);
  if(ctl!==1 || aux!==0 || qn[5]!==1) $fatal(1,"MH6 clear %d",j);
  ctl6=1; #3; clk3=1; #3;
  if(q[2]!==d || south_q!==0 || d8!==~other || south_any!==d) $fatal(1,"MH3 before sample %d",j);
  clk3=0; #3; clk6=1; #3;
  if(south_q!=={d,~other} || south_n!=={~d,other} ||
     south_any!==(d | ~other) || south_nor!==(~d & other)) $fatal(1,"south capture %d",j);
  expect_ctl=~d6 | l1 | top | ~f;
  if({ctl_n,ctl}!=={~expect_ctl,expect_ctl} || aux!=={2{d6}})
    $fatal(1,"MJ decoded controls %d",j);
  // Probe the hold terminal while the master is transparent. The two
  // hypotheses diverge here even when the external feedback agrees.
  if(mx!=={2{d}} || orders[0].mf!==(~d6 | (expect_ctl & d)) ||
     orders[1].mf!==(d6 & (~expect_ctl | d))) $fatal(1,"MJ hold terminal %d",j);
  if(break_mx!==d || break_gate!==lower[1]) $fatal(1,"MJ master isolated while loading %d",j);
  if(orders[0].mf!=orders[1].mf) hold_pair_delta=hold_pair_delta+1;
  clk=1; #3;
  expected[0]=d6 & (~d | ~expect_ctl);
  expected[1]=~(d6 & (d | ~expect_ctl));
  if(alt_src!==~expected || alt_x!=={2{~d6 | (expect_ctl & ~d)}}) $fatal(1,"MJ direct transfer %d",j);
  if(stuck_inv!==1 || stuck_gate!==(d6 & ~expect_ctl) || stuck_x!=={~d6 | expect_ctl})
    $fatal(1,"MJ inverter stuck low %d",j);
  if(stuck_x!=alt_x[1]) inverter_changes=inverter_changes+1;
  if(alt_x!=x) polarity_delta=polarity_delta+1;
  if(src!==expected || tap!==({2{d6 & ~west}} & ~expected) ||
     cut!==({2{~other & ~west}} & ~expected)) $fatal(1,"MJ eastern paths %d",j);
  if(x!=={2{~d6 | (expect_ctl & d)}} || pad_next!=={2{(d6 & expect_ctl & d) | (~d6 & west)}})
    $fatal(1,"MJX and qualified pad term %d",j);
  if(expect_ctl) begin
   hold_clk=1; #3;
   if({retained,disconnected}!==4'hf) $fatal(1,"Q1 seed");
   hold_clk=0; seed=0; #3; hold_clk=1; #3;
   if(retained!=={2{~west & d6 & ~d}} || disconnected!=={2{~west & ~(d6 & d)}})
     $fatal(1,"MJX at 111 %d",j);
   if(retained!=disconnected) wait_delta=wait_delta+1;
   if(direct_wait!==(~west & d6 & d) || direct_split!==(~west & ~(d6 & ~d)) ||
      direct_tap!==(d6 & ~west & ~d)) $fatal(1,"direct MJ wait %d",j);
   if(direct_wait!=direct_split) direct_delta=direct_delta+1;
  end
  if(tap[0]!=tap[1]) disagree=disagree+1;
  for(rev_i=0;rev_i<2;rev_i=rev_i+1) if(tap[rev_i]!=cut[rev_i]) changed=changed+1;
  d=~d; d6=~d6; #3;
  data3=d; other=~other; #3; clk3=1; #3;
  if(south_q!=={~d,other} || south_n!=={d,~other} || d8!==~other || q[2]!==d ||
     south_any!==(d | other) || south_nor!==(~d & ~other)) $fatal(1,"south hold %d",j);
  if(south_any!=(|south_q)) live_diff=live_diff+1;
  // The OR sees the current MH3 output. H9 still holds the previous bit.
  if(opposite_south!=={d,other} || opposite_any!==(~d | other)) $fatal(1,"MH3 complement tap %d",j);
  if(opposite_any!=south_any) opposite_or=opposite_or+1;
  if(opposite_south[1]!=south_q[1]) opposite_sample=opposite_sample+1;
  if(src!==expected || q[5]!==~d6) $fatal(1,"MJ high hold %d",j);
  if(mx[1]!==~expected[1] || lower[1]!==mx[1] || break_mx!==~mx[1] ||
     break_gate!==(~d6 & (~expect_ctl | break_mx)) || break_upper!==(~d6 & (~expect_ctl | ~break_mx)))
    $fatal(1,"MJ master hold path %d",j);
  if(break_upper!=upper[1]) master_changes=master_changes+1;
  // Reconnect the proposed NAND only after seeding the register.
  // q[5] still holds the original d6 and the live d has been inverted.
  h9pin=1; #3; feedback=1; #3;
  predicted=d6 | (expect_ctl & ~d);
  predicted_alt=d6 | (expect_ctl & d);
  if(alt_src!==~expected) $fatal(1,"MJ alternative hold %d",j);
  for(step=0;step<3;step=step+1) begin
   if(x!=={2{predicted}} || next_d!=={2{~(predicted & (top | ~f | phase_d))}})
     $fatal(1,"MJ feedback input %d step %d",j,step);
   if(~d6 && expect_ctl && (top | ~f | phase_d)) toggles=toggles+1;
   if(alt_x!=={2{predicted_alt}} || alt_d!=={2{~(predicted_alt & (top | ~f | phase_d))}})
     $fatal(1,"MJ direct feedback %d step %d",j,step);
   held_x=predicted; held_alt=predicted_alt;
   cut_sn=held_x; #3;
   if(cut_s!==s || cut_upper!==upper) $fatal(1,"MJ return isolated during transfer %d",j);
   predicted_alt=d6 | (expect_ctl & predicted_alt & (top | ~f | phase_d));
   predicted=d6 | (expect_ctl & ~(predicted & (top | ~f | phase_d)));
   h9pin=0; #3;
   if(src!=={2{~held_x}} || alt_src!=={2{~held_alt}} || x!=={2{held_x}} || alt_x!=={2{held_alt}})
    $fatal(1,"MJ connected hold %d step %d",j,step);
   if(cut_s!=={2{~cut_sn}} || cut_upper!=={2{~d6 & (~expect_ctl | cut_sn)}})
    $fatal(1,"MJ cut slave return %d step %d",j,step);
   if(cut_upper!=upper) hold_changes=hold_changes+1;
   h9pin=1; #3;
   if(alt_x!=={2{predicted_alt}}) $fatal(1,"MJ direct after edge %d step %d",j,step);
   if(x!=={2{predicted}}) $fatal(1,"MJ feedback after edge %d step %d",j,step);
  end
  // Forced controls should make a static reset output phase-independent
  // if MH_src is meant to be such an output. MJX alone cannot test this.
  if(d6 || !expect_ctl) begin
   if(d6) forced_clear=forced_clear+1;
   else forced_set=forced_set+1;
   if({src,alt_src}!=={d6,~d6,~d6,d6} || {x,alt_x}!=={4{d6}}) $fatal(1,"MJ forced high %d",j);
   h9pin=0; #3;
   if({src,alt_src}!=={4{~d6}} || {x,alt_x}!=={4{d6}}) $fatal(1,"MJ forced low %d",j);
   h9pin=1; #3;
   if({src,alt_src}!=={d6,~d6,~d6,d6} || {x,alt_x}!=={4{d6}}) $fatal(1,"MJ forced return %d",j);
  end
 end
 // MH3 holds the intermediate sample. H9 has the previous one.
 // Disturb the live data and all five latch inputs after capture.
 for(j=0;j<256;j=j+1) begin
  h_field=j[4:0]; freeze=0; data3=j[7]; clk3=0; clk6=0; ctl6=0; #3;
  ctl6=1; #3; clk3=1; #3; clk3=0; clk6=1; #3;
  freeze=1; data3=j[6]; #3; clk3=1; #3; data3=j[5]; #3;
  if({south_q[1],q[2],data3}!==j[7:5] || disable_h!==~(j[7]|j[5]) ||
     nonzero_h!==((j[7]|j[5]) & (h_field!=0)) || zero_h!==((j[7]|j[5]) & (h_field==0)))
    $fatal(1,"H9 return %d %b %b %b",j,disable_h,nonzero_h,zero_h);
  if((nonzero_h|zero_h)!=(q[2]|south_q[1])) changed_tap=changed_tap+1;
  // Three open inputs on the RAM edge. Drive all combinations
  // against the clocked five-bit detector and live H9 path.
  for(integer z=0;z<8;z=z+1) begin
   hz_side=z[2:0]; #3;
   if(hz_n!==~hz_out || hz_out!==((z[1]&z[0])|(z[2]&(j[7]|j[5])&(j[4:0]==0))))
    $fatal(1,"HZ return history %d sides %b result %b",j,hz_side,hz_out);
   hz_high=hz_high+hz_out;
   if(hz_out && !(z[1]&z[0])) hz_pass=hz_pass+1;
  end
  // Capture either MBR bit in both feedback orders, then invert D
  // with the register held. Use the actual five-latch return above.
  for(integer bit_mb=0;bit_mb<2;bit_mb=bit_mb+1) begin
   hr_clk=0; hr_d=bit_mb[0]; #3; hr_clk=1; #3; hr_d=~hr_d; #3;
   if(hr_y!=={2{~bit_mb[0]}} || hr_mid!==~hr_n7 ||
      hr_n7!=={2{~bit_mb[0] | ((j[7]|j[5]) & (j[4:0]!=0))}})
    $fatal(1,"HR approach history %d MB %d sense %b N7 %b",j,bit_mb,hr_y,hr_n7);
   hr_high=hr_high+hr_n7[0]; hr_count=hr_count+1;
  end
 end
 if(hz_high!=530 || hz_pass!=18) $fatal(1,"HZ counts %d %d",hz_high,hz_pass);
 $display("PASS HZ RAM edge, 2048 histories and side inputs, 530 highs including 18 from H9 zero alone");
 if(hr_high!=442 || hr_count!=512) $fatal(1,"HR count %d/%d",hr_high,hr_count);
 $display("PASS HR to N7, 512 captures per MB order, 442 high, 70 low with live H9 decoder");
 if(changed_tap!=64) $fatal(1,"MH3 D vs Q %d",changed_tap);
 $display("PASS H9 and live MH3 input, 256 sample histories and held fields, 64 differences using MH3 Q instead");
 h4sample=0; h4src=1; h4g=0;
 // All four-sample histories in both S4 positions and all held fields.
 for(j=0;j<1024;j=j+1) begin
  h_field=j[4:0]; h9sel=j[5]; freeze=0; ctl6=0; h9pin=1; h9ctl=0; last8=0; #3;
  if({h89,hchain[2]}!==0) $fatal(1,"stage clear");
  ctl6=1; h9ctl=1; #3; freeze=1; #3;
  for(step=0;step<4;step=step+1) begin
   new8=j[6+step]; h9qual=new8|step[0];
   h9e=h9sel ? (new8|~h9qual) : ~new8;
   h9f=h9sel ? ~new8 : (new8|~h9qual); #3;
   if(hd8!==new8) $fatal(1,"H8 select %d",j);
   h9pin=0; #3; check_stage(last8);
   h9qual=1; h9e=~new8; h9f=~new8; #3; check_stage(last8);
   for(integer level=0;level<2;level=level+1) begin
    hr_clk=0; hr_d=level[0]; #3; hr_clk=1; #3; hr_d=~hr_d; #3;
    if(hf_out!=={2{level[0] & (h_field!=0) & (last8|new8) & h9sel}} || hf_n!==~hf_out || hf_bus!==~hf_out || hf_return!==hf_out)
     $fatal(1,"HF falling %d %d %d",j,step,level);
    // BY is restored by two inverters and qualified by MBR.
    if(hf_out!==({2{hlines[2]}} & hr_x)) $fatal(1,"BY falling comparison");
    hf_low_phase=hf_low_phase+hf_out[0];
   end
   h9pin=1; #3; check_stage(new8);
   if((hbusy|hidle)!=hany) trailing=trailing+1;
   // Same side wire at both receivers. Change the MBR input during hold.
   for(integer trial=0;trial<4;trial=trial+1) begin
    hb_side=trial[1]; hr_clk=0; hr_d=trial[0]; #3; hr_clk=1; #3; hr_d=~hr_d; #3;
    if(hr_x!=={2{trial[0]}} || hb_west!=={2{trial[0] & (h9sel & new8 & (h_field!=0))}} ||
       hb_raw!==~hb_west || hb_up!==(hb_west|{2{trial[1]}}) || hb_n!==~hb_up ||
       hb_a!==(trial[1] | (new8 & ~h9sel & (h_field==0))))
     $fatal(1,"HB coupled returns %d step %d trial %d X=%b west=%b B=%b A=%b",j,step,trial,hr_x,hb_west,hb_up,hb_a);
    // Keep MBR held and predict the two phases directly from the serial history.
    if(hf_out!=={2{trial[0] & (h_field!=0) & new8 & h9sel}} || hf_n!==~hf_out || hf_bus!==~hf_out || hf_return!==hf_out)
     $fatal(1,"HF rising %d %d %d",j,step,trial);
    // Check the routed BY term and count disagreements with the local AY drain.
    if(hf_out!==({2{hlines[2]}} & hr_x))
     $fatal(1,"BY rising comparison %d %d %d",j,step,trial);
    if(hf_out[0] != (hlines[0] & hr_x[0])) ay_diff=ay_diff+1;
    hf_high_phase=hf_high_phase+hf_out[0];
    if(h9sel && hf_out[0]) hf_extra=hf_extra+1;
    hb_count=hb_count+1;
    if(!hb_a && !hb_up[0]) hb_joint=hb_joint+1;
    if(hb_side && !hb_west[0]) hb_mask=hb_mask+1;
   end
   last8=new8;
  end
 end
 if(hb_count!=16384 || hb_joint!=7136 || hb_mask!=7200) $fatal(1,"HB totals %d %d %d",hb_count,hb_joint,hb_mask);
 $display("PASS HB coupled A/B returns, 16384 cases per MBR order, 7136 simultaneous lows and 7200 masked west lows");
 if(hf_low_phase!=1364 || hf_high_phase!=1984 || hf_extra!=1984)
  $fatal(1,"HF counts %d %d %d",hf_low_phase,hf_high_phase,hf_extra);
 $display("PASS HF, inverted ROM bus and east return, 1364/8192 falling, 1984/16384 rising per MB order, all on the B branch");
 if(ay_diff!=3968) $fatal(1,"AY difference count %d",ay_diff);
 $display("PASS gated AY vs HF, 3968/16384 rising differences per MBR order");
 if(trailing!=768) $fatal(1,"H return extension %d",trailing);
 $display("PASS H8 to MH3 to H9 from pin 9, 1024 histories, 4096 cycles, 768 half-cycle extensions");
 // Preload H8, then offer a write with the previous S4 and field.
 // After that edge remove the request and let MH2 sample on its own phase.
 for(j=0;j<256;j=j+1) begin
  h_field=j[4:0]; h9sel=j[5]; h4g=j[6]; h4src=j[7];
  h9qual=1; h9e=1; h9f=1; h9pin=1; h9ctl=0; ctl6=0; freeze=0; #3;
  h9ctl=1; ctl6=1; #3; freeze=1; h9pin=0; #3; h9pin=1; #3;
  if(hchain[3]!==0 || hchain[2]!==1 || h89[0]!==1) $fatal(1,"H4 preload %d",j);
  h9e=0; h9f=0; #3;
  h4want=h4g & (h_field==0);
  if(h4hold!==~h4g || h4next!==h4want) $fatal(1,"H4 request %d",j);
  h9pin=0; #3; h4g=0; h9pin=1; #3;
  if(hchain[3]!==h4want || h4next!==h4want || hlines!==0) $fatal(1,"H4 hold %d",j);
  sets4=sets4+h4want;
  h4sample=1; #3; h4sample=0; #3;
  if(hchain[1]!==(h4want & ~h4src) || h4next!==(h4want & h4src)) $fatal(1,"H4 stop %d",j);
  h9pin=0; #3;
  if(hchain[3]!==(h4want & h4src)) $fatal(1,"H4 retire %d",j);
 end
 if(sets4!=4) $fatal(1,"H4 set count");
 $display("PASS H4 from field and hold, 256 trials, four sets, MH2 clears two");
 for(j=0;j<256;j=j+1) begin
  hc12=0; hc46=0; hc57=0; phu_src57=1; hclear=0; hs=0; #3;
  prev57=0; prior_copy57=0; hclear=1; #3;
  for(step=0;step<4;step=step+1) begin
   hs=j[step]; #3; hc57=1; #3;
   if({mclk57,pj57,copy57,hq[6],hq[4],alt57[4]}!=={3'b110,prev57,hs,prior_copy57})
    $fatal(1,"PL clock capture %d %d",j,step);
   hc57=0; #3; hs=j[step+4]; #3; phu_src57=0; #3;
   if({mclk57,pj57,copy57,hq[6],hq[4],alt57[6],alt57[4]}!=={3'b001,prev57,j[step],prior_copy57,hs} ||
      rise57_n!==~(j[step] & ~prev57) || alt_rise57!==~(hs & ~prior_copy57))
    $fatal(1,"PHU clock comparison %d %d",j,step);
   if({hq[6],hq[4]}!={alt57[6],alt57[4]}) pair_diff57=pair_diff57+1;
   if(rise57_n!=alt_rise57) edge_diff57=edge_diff57+1;
   prev57=j[step]; prior_copy57=hs; phu_src57=1; #3;
  end
 end
 if(pair_diff57!=704 || edge_diff57!=416) $fatal(1,"MH57 totals %d %d",pair_diff57,edge_diff57);
 $display("PASS MH5 and MH7 on PL vs PHU copy, 1024 paired samples, 704 state differences and 416 rise differences");
 // Establish MH4 high and fill each pair once before scoring
 // changes. Shared sampling here is a stimulus, not a clock alias.
 for(j=0;j<256;j=j+1) begin
  hc12=0; hc57=0; hc46=0; hclear=0; hs=j[0]; #3;
  if({rise57_n,rise21_n}!==3) $fatal(1,"edge clear");
  hclear=1; #3; hc46=1; #3;
  for(step=0;step<8;step=step+1) begin
   hs=j[step]; #3; hc12=1; hc57=1; #3;
   if(step>0) begin
    if({hq[6],hq[4],hq[0],hq[1]}!=={j[step-1],hs,~j[step-1],~hs} ||
       rise57_n!==~(hs & ~j[step-1]) || rise21_n!==~(~hs & j[step-1]))
     $fatal(1,"MH edge %d %d",j,step);
    if(he_first!=={~hs,~hs & j[step-1],hs & ~j[step-1]} || he_second!==~he_first)
     $fatal(1,"MH landing pairs %d %d",j,step);
    if(!rise57_n) hup=hup+1;
    if(!rise21_n) hdown=hdown+1;
   end
   hc12=0; hc57=0; #3;
  end
 end
 if(hup!=448 || hdown!=448) $fatal(1,"MH edge totals %d %d",hup,hdown);
 $display("PASS MH paired samples and both buffer stages with MH4 high, 1792 transitions, 448 rises and 448 falls under common sampling");
 if(opposite_or!=64 || opposite_sample!=128) $fatal(1,"MH3 polarity split");
 $display("PASS MH3 complementary drain changes 128 of 128 H9 captures and 64 OR outputs");
 if(live_diff!=64) $fatal(1,"MH3 direct vs sampled %d",live_diff);
 $display("PASS ML southern pair and MH3, 128 separate clock trials, 64 live vs sampled OR differences");
 if(toggles!=156) $fatal(1,"MJ toggle count %d",toggles);
 if(hold_pair_delta!=72) $fatal(1,"MJ hold terminal split %d",hold_pair_delta);
 $display("PASS MJ master hold terminal, 72 distinct predictions in 128 transparent states");
 if(direct_delta!=32) $fatal(1,"direct MJ wait changes");
 $display("PASS MJ direct transfer to MLB6 and Q1, 32 wait differences in 120 enabled trials");
 if(inverter_changes!=28) $fatal(1,"MJ inverter differences %d",inverter_changes);
 $display("PASS MJ inverter input cut changed 28 of 128 direct captures");
 if(master_changes!=56) $fatal(1,"MJ master hold changes %d",master_changes);
 $display("PASS MJ lower gate to master hold, 128 captures, opposite return changes 56 upper outputs in order 1");
 if(hold_changes!=168) $fatal(1,"MJ slave hold changes %d",hold_changes);
 $display("PASS MJ slave return, 384 holds per order and polarity, cutting feedback changes upper control in 168 per order");
 if(forced_clear!=64 || forced_set!=8) $fatal(1,"MJ forced counts");
 $display("PASS MJ forced controls, 64 clears and 8 sets, MH_src phase invariant for complementary order 0 and direct order 1");
 if(polarity_delta!=56) $fatal(1,"MJ transfer differences %d",polarity_delta);
 $display("PASS MJ direct transfer alternative, 56 of 128 MJX differences per order, 384 feedback captures per order");
 $display("PASS MJ proposed NAND feedback from pin 9, both orders, 384 captures with 156 enabled toggles");
 if(wait_delta!=32) $fatal(1,"MJX wait differences %d",wait_delta);
 $display("PASS MJX to Q1 and qualified pad term, 32 wait differences in 120 enabled trials per order");
 if(changed!=32 || disagree!=4) $fatal(1,"MJ alternatives %d %d",changed,disagree);
 $display("PASS ML MH6 through both MJ controls and feedback orders to MLB6, 256 trials, 32 split differences, 4 order differences in 128 pairs");
 $finish;
end
endmodule


module tbIndexBranches;
reg clk,ctl,e_in,f_in,g,q6,s0,q2,flag2,flag3;
wire mj_ctl_index;
reg [1:0] index;
wire [1:0] q,qn,d;
wire e,l0,f,l3,n4,m0,m1,sum,j2;
wire j3,dec,c,r,w,j1,u;
integer k;
ml_j_inputs conditions(1'b0,1'b1,1'b0,e,f,g,j3,dec,c,r,w,j1,u);
// Isolate the preload, then let MLSW choose write or feedback.
wire hx_wr;
reg take;
ml_write hx_write(j1,hx_wr);
ml_index bits(clk,ctl,take & j1,~take | hx_wr,index,q,qn,d);
// Use the proposed common edge for the count and index. Strobe
// the separate MC clock only after the new index has settled.
wire [1:0] copied,select_s5;
wire [4:0] low_s5,nlow_s5;
wire [3:0] zero_s5;
wire [2:0] x_s5;
wire d_s5,z_s5,nz_s5,b_s5,x2_s5,high_s5;
wire [5:0] count_s5={high_s5,low_s5[3:2],low_s5[0],low_s5[4],low_s5[1]};
wire [3:0] load_word=k[3:0];
mc_pair capture_mc(take,ctl,{q[0],q[1]},copied,);
ml_control route_s5(4'b0,q[1],z_s5,x2_s5,select_s5,d_s5);
ml_feedback feedback_s5(nlow_s5,zero_s5,nz_s5,x_s5,b_s5,x2_s5);
ml_bank load_s5(clk,ctl,d_s5,b_s5,1'b1,~load_word[2:0],x_s5,select_s5,low_s5,nlow_s5,,zero_s5,z_s5,nz_s5);
ml_six top_s5(clk,ctl,~load_word[3],select_s5,low_s5,z_s5,high_s5,,,,);
ml_pair pair_ef(clk,ctl,e_in,f_in,q[0],~g,e,l0,f,l3,n4);
ml_mj_control mj_index(~q6,qn[0],e,l3,,mj_ctl_index);
ml_j_south products({l3,q[0],qn[0],l0},{~q2,s0},{q2,flag3,flag2},m0,m1,sum,j2);
// Both index polarities and both products come from the physical gate models.
// The upper input at the rail and MH3.Q are independent stimuli here.
wire hx_feed,hx_a,hx_b,hx_any,hx_d;
wire [1:0] hx_q;
wire hx_qual=k[1],hx_q3=k[0];
ml_hphase steering(m0,m1,hx_qual,q[0],qn[0],hx_any,hx_feed,hx_a,hx_b);
ml_south h_pair(clk,ctl,hx_q3,hx_feed,hx_q,,hx_d,,hx_any);
// Capture the complement of the low field, then disturb the data
// during hold. The decoder sees the two physical detector outputs.
wire [4:0] hx_field=k[6:2];
wire [4:0] hx_held;
wire hx_zero,hx_nonzero;
wire [3:0] hx_lines;
ml_west_latches hx_bank(take,ctl,take ? hx_field : ~hx_field,,hx_held,,,hx_nonzero,hx_zero);
ml_hdecode hx_decoder(hx_a,hx_b,hx_zero,hx_nonzero,hx_lines);
// Run both possible levels of the MLHBZ input for the HAR truth table in parallel.
wire [1:0] har_mid,har_out;
integer har_low=0,har_checks=0;
for(genvar side=0;side<2;side=side+1) begin: har_pair
 ml_har receiver(hx_lines[1],side[0],har_mid[side],har_out[side]);
end
task check_hdecode(input live,sel);
 reg [3:0] expected;
 begin
  expected=live ? (4'b1 << {sel,hx_field==0}) : 4'h0;
  if(har_mid!==~har_out || har_out!=={1'b1,(live & ~sel & (hx_field==0))})
   $fatal(1,"HAR %d live %b sel %b field %h result %b",k,live,sel,hx_field,har_out);
  har_checks=har_checks+2;
  if(!har_out[0]) har_low=har_low+1;
  if(hx_held!==~hx_field || hx_lines!==expected)
   $fatal(1,"H decode %d sel=%b live=%b field=%h held=%h lines=%b expected=%b",k,sel,live,hx_field,hx_held,hx_lines,expected);
 end
endtask
reg expected_sum,hx_next,hx_live,hx_sel;
integer hx_changes=0;
initial begin
 for(k=0;k<1024;k=k+1) begin
  take=0;
  {index,e_in,f_in,g,q6,s0,q2,flag2,flag3}=k[9:0];
  clk=0; ctl=0; #3;
  if({q,n4,m1,hx_q,hx_d}!==0) $fatal(1,"S4 clear %d",k);
  ctl=1; #3; clk=1; #3;
  if(qn!==~index || m0!==(e_in & index[0]) || (m0 & m1)!==0 ||
     mj_ctl_index!==~(q6 & index[0] & ~e_in & f_in)) $fatal(1,"S4 inverse branch %d",k);
  hx_sel=index[0] ^ (g & ~e_in & ~f_in);
  if(hx_sel!=index[0]) hx_changes=hx_changes+1;
  hx_next=hx_qual & (index[0] ? e_in : f_in);
  if(hx_q!=={hx_q3,1'b0} || hx_d!==hx_next || hx_any!==hx_q3 ||
    {hx_a,hx_b}!=={~(hx_q3 & ~index[0]),~(hx_q3 & index[0])})
    $fatal(1,"H steering first capture %d",k);
  check_hdecode(hx_q3,index[0]);
  expected_sum=q2 ? (e_in & index[0] & s0) : (f_in & ~index[0] & flag2);
  if(q!==index || e!==e_in || f!==f_in || n4!==(e_in & ~f_in & g & ~index[0]) ||
     m1!==(f_in & ~index[0]) || sum!==expected_sum || j2!==~(expected_sum & flag3) ||
     (n4 & m1)!==0) $fatal(1,"S4 branch %d",k);
  take=1; #3;
  if(copied!=={index[0],index[1]} || count_s5!=={load_word,2'b11})
    $fatal(1,"S5 fanout trial %d MC=%b count=%b",k,copied,count_s5);
  index=~index; f_in=~f_in; e_in=~e_in; #3;
  if(q!==~index || qn!==index || m0!==(e & q[0]) || sum!==expected_sum || n4!==(e & ~f & g & ~q[0]) || m1!==(f & ~q[0]))
    $fatal(1,"S4 high hold %d",k);
  // S5 can change at this edge. The load must use the previous
  // S5 and the MC copy must hold until its own clock runs again.
  clk=0; #3; clk=1; #3;
  hx_live=hx_next | hx_q3;
  check_hdecode(hx_live,hx_sel);
  if(q[0]!=k[8] && (hx_q[0]!==1'b0 || hx_any!==hx_q3))
    $fatal(1,"S4 changed with H8 active %d",k);
  if(q[0]!==hx_sel || hx_q!=={hx_q3,hx_next} || hx_any!==hx_live ||
     {hx_a,hx_b}!=={~(hx_live & ~hx_sel),~(hx_live & hx_sel)} ||
     hx_d!==(hx_qual & (hx_sel ? e_in : f_in)))
    $fatal(1,"H steering previous phase, new selector %d",k);
  if(count_s5!==(!index[1] ? 6'd63 : {load_word,2'b11}) || copied!==~{index[0],index[1]})
    $fatal(1,"S5 shared edge or separate MC hold %d",k);
 end
 if(hx_changes!=128) $fatal(1,"S4 transitions %d",hx_changes);
 if(har_checks!=4096 || har_low!=2032) $fatal(1,"HAR checks %d low %d",har_checks,har_low);
 $display("PASS HAR A-zero at RAM edge, 4096 transparent and held cases, 2032 lows with side low, all masked by high side input");
 $display("PASS H decoder, 1024 transparent and 1024 held five-bit readings with S4 and both H branches");
 $display("PASS H8 previous E/F selection, H9 direct sample, OR steering, 128 S4 changes and 896 holds");
 $display("PASS S5 to MC1, S4 to MC2, separate MC hold, previous S5 selects 512 word loads and 512 loads of 63");
 $display("PASS ML complementary S4 through MLB4, MLJL and MLJM to J2 and MJ control, 1024 captures and holds");
 $finish;
end
endmodule

module tbEF;
reg clk,ctl,u,d,west,s4,g,c,stimulus;
wire e,f,l0,l3,n4,n2,n5,a,b,de,df;
// Feed the live counter back to the phase pair. Hold the western
// inhibit request high and isolate the single initial load strobe.
reg closed=0,load_count;
reg [3:0] word;
reg s5;
wire [4:0] low,nlow;
wire [3:0] raw,data,zero;
wire [2:0] xw;
wire [1:0] sel;
wire hi,xb,x2,zin,z1,nz1,d2,fo,chosen;
wire [5:0] count={hi,low[3:2],low[0],low[4],low[1]};
wire z=closed ? chosen : stimulus;
ml_phase_gate gate_count(l0,~s4,l3,fo);
ml_count_gate enable_count(fo,b,zin);
ml_control load_mode({3'b000,~load_count},s5,z1,x2,sel,d2);
ml_feedback feedback(nlow,zero,nz1,xw,xb,x2);
ml_bank counters(clk,ctl,d2,xb,zin,~word[2:0],xw,sel,low,nlow,,zero,z1,nz1);
ml_six msb(clk,ctl,~word[3],sel,low,z1,hi,,,,);
ml_decode compare_count(count,nlow[1],raw);
ml_data drive_count(raw,data);
ml_selectors choose_count(data,{s4,~s4},{s5,~s5},,,chosen);
integer waits;
reg [5:0] start_count;

ml_neighbors inhibit(d,u,west,n2,n4,n2,n5,a,b);
wire split_de;
ml_b0 write_e(a,e,b,l3,e,z,de);
ml_b0 rival_e(a,e,b,l3,c,z,split_de);
ml_b3 write_f(e,b,a,f,df);
ml_pair bits(clk,ctl,de,df,s4,~g,e,l0,f,l3,n4);
reg [1:0] state,expected;
integer i,k,diverge,stalls;
task capture;
 begin
  clk=0; #3;
  if({e,f}!==state || {l0,l3}!==~state) $fatal(1,"EF hold");
  if(b!==(west | (~u & ~d) | (state[1] & ~state[0] & ~s4 & g)) || a!==~b) $fatal(1,"EF inhibit");
  expected=state;
  if(b) case(state)
   2'b00: expected=2'b10;
   2'b10: expected=2'b11;
   2'b11: expected=2'b01;
   2'b01: expected=2'b00;
  endcase
  if(split_de!==(expected[1] | (c & z))) $fatal(1,"EF split");
  if(state==2'b11 && z && b) stalls=stalls+1;
  if(state[1] && z) expected[1]=1;
  if(de!==split_de) diverge=diverge+1;
  if({de,df}!==expected) $fatal(1,"EF data");
  clk=1; #3;
  if({e,f}!==expected) $fatal(1,"EF capture");
  state=expected;
 end
endtask
initial begin
 diverge=0; stalls=0;
 for(k=0;k<512;k=k+1) begin
  clk=0; ctl=0; {west,u,d,s4,g,c,stimulus}=0; #3;
  state=0; ctl=1;
  // Reach all four states through the feedback path, with no forcing.
  for(i=0;i<k[8:7];i=i+1) capture;
  {west,u,d,s4,g,c,stimulus}=k[6:0];
  capture;
  {west,u,d,s4,g,c,stimulus}=~k[6:0]; #3;
  if({e,f}!==state) $fatal(1,"EF high hold");
  capture;
 end
 if(stalls!=86 || diverge!=131) $fatal(1,"EF hold or split count");
 $display("PASS ML E/F cycle, 1024 transitions plus setup captures, %0d waits at 11, %0d split differences",stalls,diverge);
 closed=1;
 for(k=0;k<64;k=k+1) begin
  clk=0; ctl=0; load_count=1; west=1; u=1; d=1; c=0; g=0;
  s5=k[5]; s4=~k[4]; word=k[3:0]; #3;
  state=0; ctl=1; capture;
  start_count=s5 ? 6'd63 : {word,2'b11};
  if(count!==start_count || state!==2'b10) $fatal(1,"initial count %h %d",k,count);
  load_count=0; capture;
  if(count!==start_count-s4 || state!==2'b11) $fatal(1,"entry to 11 %h",k);
  // Both residue modes start at 2 or 3. Full modes start at 62 or 63.
  waits=0;
  while(state==2'b11 && waits<64) begin
   if(z===1'b1) waits=waits+1;
   else if(count!=={5'b0,k[4]}+(s5 ? 6'b0 : {word,2'b0})) $fatal(1,"exit count %h %d",k,count);
   capture;
  end
  if(waits!==(s5 ? 62 : 2) || state!==2'b01) $fatal(1,"phase release %h %d",k,waits);
  capture;
  if(state!==0 || count!==((s5 ? 6'd0 : {word,2'b0})+k[4]-6'd2)) $fatal(1,"after release %h %d",k,count);
 end
 $display("PASS ML live count to E/F, all 64 mode and load combinations, 2 or 62 repeats with continuous inhibit");
 $finish;
end
endmodule

// Connect both phase bits and all three Gray bits. T, top, G, the
// selector data and the two western source levels are stimuli.
module tbPhases;
reg [7:0] edge_cases;
wire edge_north,edge_west;
ml_hd ram_nors(edge_cases[7],edge_cases[5],edge_cases[6],edge_north,edge_west);
wire edge_t,edge_v,edge_as_n,edge_az_n,edge_inv,edge_or,edge_z;
ml_tv ram_pair(edge_or,edge_cases[2],edge_z,edge_cases[4],edge_inv,edge_cases[5],edge_cases[6],edge_t,edge_v);
ml_hs ram_edge(edge_cases[0],edge_cases[1],edge_cases[2],edge_as_n,edge_az_n,edge_inv);
ml_har ram_or(edge_cases[1],edge_cases[0],,edge_or);
ml_hz ram_select(edge_cases[2],edge_cases[3],edge_inv,edge_cases[4],,edge_z);
initial begin
 for(integer i=0;i<256;i=i+1) begin
  edge_cases=i; #2;
  if ({edge_west,edge_north} !== (i[7] ? 2'b00 : ~i[6:5])) $fatal(1,"RAM NOR pair %d",i);
  if (!i[2] && i[4] && !i[7] && {edge_t,edge_v} !== ~{edge_north,edge_west}) $fatal(1,"RAM opposite outputs %d",i);
  if (i[2]) begin
   if ({edge_v,edge_t} !== {2{(i[0]|i[1]) & i[3]}}) $fatal(1,"RAM shared branch %d",i);
  end else if ({edge_v,edge_t} !== (i[4] ? i[6:5] : 2'b00)) $fatal(1,"RAM separate branches %d",i);
  if (edge_z !== (i[2] ? i[3] : i[4])) $fatal(1,"RAM selector %d",i);
  if ({edge_as_n,edge_az_n} !== (i[2] ? ~{i[0],i[1]} : 2'b11)) $fatal(1,"RAM controls %d",i);
  if ((~edge_as_n | ~edge_az_n) !== (edge_or & i[2])) $fatal(1,"AS/AZ combined %d",i);
 end
 $display("PASS RAM edge selector, NANDs, AOI33 paths and NOR returns, 256 combinations");
end
reg [4:0] bank_inputs;
wire bank_d6,bank_l,bank_r,bank_mx;
ml_d6 upstream_bank(bank_inputs[0],bank_inputs[1],,bank_d6);
ml_bank_control rom_bank(bank_d6,bank_inputs[2],bank_l,bank_r);
ml_hb shared_bank(bank_inputs[3],bank_inputs[4],bank_inputs[2],,,,bank_mx);
initial begin
 for(integer word=0;word<32;word=word+1) begin
  bank_inputs=word; #2;
  if ({bank_l,bank_r} !== (word%8==7 ? 2'b01 : 2'b10)) $fatal(1,"boot controls %d",word);
  if (bank_mx !== (word[2] | (&word[4:3]))) $fatal(1,"MX control %d",word);
 end
 $display("PASS boot bank and MX controls through D6, 32 combinations");
end
reg clk,ctl,t,split_top,g,src,joined;
reg [3:0] data;
wire q1,q2,q4,l1,l2,l4,h,d,r,ju,bot,p,upper,n6,w5;
wire e,l0,f,l3,n4,u,n2,hold_en,inhibit,de,df,z;
ml_b1 first(clk,ctl,upper,bot,1'b0,1'b0,inhibit,r,q1,l1,,,);
ml_b2 second(clk,ctl,q1,l1,g,l4,r,q4,inhibit,q2,l2,upper,,,,);
ml_b4 third(clk,ctl,p,q2,ju,1'b1,n6,r,q4,l4,h,,,w5);
ml_lower transfer(q2,l1,q4,inhibit,bot,,p);
ml_mj_tap west(src,1'b0,1'b0,n6);
wire no_phase;
ml_j_inputs conditions(q1,l1,h,e,f,g,,d,no_phase,r,,,ju);
// Under the Q4 projection the opposite clock samples E and Q4.
// Observe all eight latch enables during the next state transition.
wire sampled_t,negative_t,strobe;
wire [7:0] latch_en,latch_bar,seen;
reg [7:0] payload,held;
integer opens=0,after10=0,after11=0,repeat11=0;
ml_bottom sampler(~clk,ctl,e,q4,,,sampled_t,negative_t);
ml_t_decode strobes(negative_t,q4,1'b0,1'b0,,,strobe,latch_bar,latch_en);
ml_latches bytes(ctl,latch_en,latch_bar,payload,seen,);
// Keep the free-input reference above. With the proposed F return,
// the decoder sees the new phase while the sampler holds old E & Q4.
wire f_strobe;
wire [7:0] f_en,f_bar,f_seen;
reg [7:0] f_held;
integer f_opens=0,late_f=0,blocked_s=0,passed_s=0;
reg test_s;
wire s_low,s_enable;
ml_bottom independent_s(~clk,ctl,e,test_s,,,,s_low);
ml_t_decode independent_dec(s_low,test_s,l3,1'b0,,,s_enable,,);
ml_t_decode f_gate(negative_t,q4,l3,1'b0,,,f_strobe,f_bar,f_en);
ml_latches f_bytes(ctl,f_en,f_bar,payload,f_seen,);
integer k;
wire k0,fo,mask_n;
ml_mask mask_control(k[1],k[2],1'b0,k0,);
ml_phase_gate western_gate(k[1],k[2],l3,fo);
// Close the western branch into all six counter cells. In the
// independent walk, pin the load decoder off and exercise every
// switch input at every possible starting value. Then reconnect
// the sequencer and its proposed Q4 flag for the phase sweeps.
reg isolated,forced_b,forced_f;
wire fd_fo,zin,first_z,inv_z,x2,xb,d2,high_bit,high_bit_n;
wire [4:0] cq,cqn;
wire [3:0] zeros;
wire [2:0] xw;
wire [1:0] count_sel;
wire [5:0] count={high_bit,cq[3:2],cq[0],cq[4],cq[1]};
wire [3:0] flags=isolated ? 4'b0001 : {q2,l1,l4,r};
ml_phase_gate fd_source(k[1],k[2],isolated ? !forced_f : l3,fd_fo);
ml_count_gate fd_gate(fd_fo,isolated ? forced_b : inhibit,zin);
ml_control count_control(flags,1'b0,first_z,x2,count_sel,d2);
ml_feedback count_feedback(cqn,zeros,inv_z,xw,xb,x2);
ml_bank low_bits(clk,ctl,d2,xb,zin,3'b000,xw,count_sel,cq,cqn,,zeros,first_z,inv_z);
ml_six top_bit(clk,ctl,1'b1,count_sel,cq,first_z,high_bit,high_bit_n,,,);
reg [5:0] expected;
integer val,jj,decrements,holds;

// Compare the previous independent O inputs against the traced
// returns. Only the latter should exclude simultaneous load and count.
wire ret_k,ret_mask,ret_fo,ret_z,ret_first,ret_inv,ret_x2,ret_xb,ret_d2,ret_high,ret_pad;
wire [4:0] ret_q,ret_qn;
wire [3:0] ret_zero;
wire [2:0] ret_x;
wire [1:0] ret_select;
wire [5:0] ret_count={ret_high,ret_q[3:2],ret_q[0],ret_q[4],ret_q[1]};
reg [5:0] ret_expected;
integer ret_loads=0,ret_steps=0,ret_decs=0,split_collisions=0;
ml_mask returned(l0,~t,1'b0,ret_k,);
ml_shift_link ret_branch(1'b1,{l4,l3,ret_k},,ret_mask);
ml_phase_gate ret_source(l0,~t,l3,ret_fo);
ml_count_gate ret_gate(ret_fo,inhibit,ret_z);
ml_control ret_control(flags,1'b0,ret_first,ret_x2,ret_select,ret_d2);
ml_feedback ret_feedback(ret_qn,ret_zero,ret_inv,ret_x,ret_xb,ret_x2);
ml_bank ret_low(clk,ctl,ret_d2,ret_xb,ret_z,3'b000,ret_x,ret_select,ret_q,ret_qn,,ret_zero,ret_first,ret_inv);
ml_six ret_top(clk,ctl,1'b1,ret_select,ret_q,ret_first,ret_high,,,,);
ml_g_return ret_response(~clk,ctl,g,r,1'b0,~t,q4,no_phase,1'b1,1'b0,1'b1,,,,ret_pad,,,,);

ml_shift_link branch(1'b1,{l4,l3,k0},,mask_n);
wire pad_d;
ml_g_return return_gate(~clk,ctl,g,r,1'b0,1'b1,q4,no_phase,1'b1,1'b0,1'b1,,,,pad_d,,,,);
wire top = joined ? e : split_top;
wire dec,mj_ctl;
ml_terminal product_gate(t,top,f,u);
ml_j_upper decode_phase(top,l3,d,,dec);
// Direct transfer, inverter before lower control. Keep MH6 low during
// reset, then high. Use the actual E and S4 signals for this branch
// even when the neighboring comparison drives a split top input.
wire mj_live_x,mj_live_src,mj_live_aux,mj_live_s,mj_live_up,mj_live_mx,mj_live_lo,mj_live_inv;
wire live_ctl,live_data,live_dec;
reg phase_x;
integer x_clears=0,x_terminal=0,x_held=0;
ml_mj_control live_enable(~ctl,~t,e,l3,,live_ctl);
ml_j_upper live_decode(e,l3,d,,live_dec);
ml_mj_data live_feedback(mj_live_x,live_dec,live_data);
mj_partial live_mj(~clk,live_data,mj_live_lo,mj_live_lo,mj_live_up,live_ctl,mj_live_aux,
                   mj_live_s,mj_live_up,,,mj_live_mx,mj_live_inv,mj_live_mx,mj_live_lo,mj_live_inv);
mj_gates live_gates(ctl,ctl,mj_live_s,mj_live_up,mj_live_aux,mj_live_src,mj_live_x);
ml_mj_control mj_enable(k[2],joined ? ~t : k[1],top,l3,,mj_ctl);
// Use the measured Q1 and Q2 connections with independent southern
// inputs in all four combinations, then compare the trial Q4 pair.
wire free_j2;
wire [1:0] free_cf;
ml_j_south free_south({l3,t,~t,l0},{l2,k[1]},{q2,l1,k[2]},,,,free_j2);
ml_control free_count({q2,l1,k[2],r},1'b0,1'b1,1'b0,free_cf,);
wire trial_j2;
wire [1:0] trial_cf;
wire m0_trial,m1_trial;
ml_j_south trial_south({l3,t,~t,l0},{l2,q4},{q2,l1,l4},m0_trial,m1_trial,,trial_j2);
// Four rival sources near MLJU. Compare the sampled H8 bit with the
// OLD controller state because both banks appear to use MK_d.
wire [3:0] qual_candidates={q1,h,ju,l4};
wire [3:0] captured8,middle8,delayed8,n7_obs,rom_obs,rom_inv,rom_restored;
reg [3:0] last_sample,older_sample;
reg [2:0] sample_code;
reg sample_valid,seen111,first_selected_pair,selected111;
wire [3:0] n7_empty,n7_masked;
integer rom_pairs=0,n7_pairs=0;
reg [3:0] prior_n7;
reg [2:0] previous_code;
reg selected_sample,previous_selected;
reg mb_probe_clk,probe_hold;
wire probe_x,probe_y,probe_full,probe_empty;
// Controlled side conditions for observing H8 without touching its Q.
// Hold a nonempty field and MBR high for the duration of a sweep.
mb_trial probe_mb(mb_probe_clk,1'b1,1'b1,1'b1,1'b1,,,,probe_x,probe_y,,,,);
ml_west_latches probe_field(probe_hold,ctl,probe_hold ? 5'b00001 : 5'b11110,,,,,probe_full,probe_empty);
integer paired8=0;
reg first8;
for(genvar alt=0;alt<4;alt=alt+1) begin: h8_sources
 wire feed8,any8,a8,b8,busy8,west8;
 wire [1:0] bits8;
 wire [6:0] history;
 wire [3:0] decoded;
 ml_hphase steer(m0_trial,m1_trial,qual_candidates[alt],t,~t,any8,feed8,a8,b8);
 ml_south bank(clk,ctl,history[2],feed8,bits8,,,,any8);
 mh_bank opposite(1'b0,~clk,1'b0,1'b0,ctl,1'b0,bits8[0],1'b0,1'b0,1'b0,history,,,,);
 ml_hreturn return9(bits8[0],bits8[1],probe_empty,probe_full,,busy8,);
 ml_hdecode select3(a8,b8,probe_empty,probe_full,decoded);
 ml_hb branch_b(decoded[2],probe_x,1'b0,,west8,,);
 ml_hr branch_r(probe_y,busy8,,n7_obs[alt]);
 // Keep the history intact, then separately remove each prerequisite.
 wire blocked8;
 ml_hreturn empty_return(bits8[0],bits8[1],1'b1,1'b0,,blocked8,);
 ml_hr empty_r(probe_y,blocked8,,n7_empty[alt]);
 ml_hr masked_r(1'b1,busy8,,n7_masked[alt]);
 ml_hf rom_path(n7_obs[alt],west8,,rom_obs[alt],rom_inv[alt],rom_restored[alt]);
 assign captured8[alt]=bits8[0];
 assign middle8[alt]=history[2];
 assign delayed8[alt]=bits8[1];
end
ml_control trial_count({q2,l1,l4,r},1'b0,1'b1,1'b0,trial_cf,);
ml_neighbors inhibit_path(d,u,w5,n2,n4,n2,,hold_en,inhibit);
ml_selectors tree(data,{~t,t},2'b10,,,z);
ml_b0 write_e(hold_en,e,inhibit,l3,e,z,de);
ml_b3 write_f(e,inhibit,hold_en,f,df);
ml_pair bits(clk,ctl,de,df,t,~g,e,l0,f,l3,n4);
// Competing origins of the two southern tracks. Each lane uses one
// real sequencer output. S and flag2 need not come from the same lane.
wire [5:0] probes={l1,l2,l4,q1,q2,q4};
wire [5:0] sample_lo,byte_open,load_request,mask_high,pad_term;
for(genvar lane=0;lane<6;lane=lane+1) begin: south_probe
 ml_bottom sample(~clk,ctl,e,probes[lane],,,,sample_lo[lane]);
 ml_t_decode capture(sample_lo[lane],probes[lane],l3,1'b0,,,byte_open[lane],,);
 ml_g_return response(~clk,ctl,g,r,1'b0,~t,probes[lane],no_phase,1'b1,1'b0,1'b1,,,,pad_term[lane],,,,);
 wire [1:0] sel;
 ml_control load({q2,l1,probes[lane],r},1'b0,1'b1,1'b0,sel,);
 assign load_request[lane]=sel[0];
 ml_shift_link shift(1'b1,{probes[lane],l3,ret_k},,mask_high[lane]);
end
reg [7:0] byte_states[0:5],load_states[0:5],mask_states[0:5],pad_states[0:5];
integer lane_i,lane_j;
wire [35:0] request_n;
for(genvar si=0;si<6;si=si+1) begin: south_s
 for(genvar fi=0;fi<6;fi=fi+1) begin: south_flag
  ml_j_south request({l3,t,~t,l0},{l2,probes[si]},{q2,l1,probes[fi]},,,,request_n[6*si+fi]);
 end
end
task step(input [1:0] phase,input [2:0] code);
 reg prev;
 reg [1:0] prior_phase;
 reg [2:0] prior_code;
 reg [5:0] old_taps,new_taps;
 reg selected8,decode8;
 begin
  prior_phase={e,f}; prior_code={q1,q2,q4};
  selected8=t ? e : f;
  decode8=prior_code[0] & ~prior_code[1];
  prev=e & q4;
  test_s=1; #3;
  clk=0; #3;
  test_s=0; #3;
  // After MH3 catches up but before H9 advances, the ROM branch
  // passes the current H8 sample when S4 is high.
  if(sample_valid) begin
   if({probe_x,probe_y,probe_full,probe_empty}!==4'b1010 ||
      middle8!==last_sample || delayed8!==older_sample ||
      n7_obs!==(last_sample|older_sample) || n7_empty!==0 || n7_masked!==4'hf ||
      rom_obs!==(last_sample & {4{t}}) ||
      rom_inv!==~rom_obs || rom_restored!==rom_obs)
    $fatal(1,"H8 observation code %b got %b %b %b %b field %b%b",sample_code,middle8,delayed8,n7_obs,rom_obs,probe_full,probe_empty);
   // After 011, Q1 has fallen but H9 still holds it. After 001
   // H is high and the Q1 history has cleared. U stays high on
   // both, while the Q4 complement is low throughout.
   if(sample_code==3'b001 && previous_code==3'b011 && selected111 && previous_selected && selected_sample) begin
    if({prior_n7,n7_obs}!==8'b1010_0110) $fatal(1,"N7 pair %b %b",prior_n7,n7_obs);
    n7_pairs=n7_pairs+1;
   end
   selected111=previous_selected && previous_code==3'b111;
   previous_code=sample_code; previous_selected=selected_sample; prior_n7=n7_obs;
   if(t && prior_phase==2'b11 && sample_code==3'b111 && first_selected_pair) begin
    if({n7_obs,rom_restored}!==8'b1110_1010) $fatal(1,"H8 ROM 111 signature");
    seen111=1;
   end else begin
    if(seen111 && t && sample_code==3'b011) begin
     if({n7_obs,rom_restored}!==8'b1010_0010) $fatal(1,"H8 ROM 011 signature");
     rom_pairs=rom_pairs+1;
    end
    seen111=0;
   end
  end
  if(phase_x && prior_phase==2'b01 && (t || prior_code==3'b001)) begin
   phase_x=0;
   x_clears=x_clears+1;
   if(!t) x_terminal=x_terminal+1;
  end else if(!phase_x) x_held=x_held+1;
  if(mj_live_x!==phase_x || mj_live_src!==~phase_x)
    $fatal(1,"MJ direct state %h EF %b state %b T %b expected %b got %b %b",k,prior_phase,prior_code,t,phase_x,mj_live_x,mj_live_src);
  if(s_low!==!prior_phase[1] || s_enable!==(&prior_phase)) $fatal(1,"independent S fall at %b",prior_phase);
  if(prior_phase==2'b10) blocked_s=blocked_s+1;
  if(prior_phase==2'b11) passed_s=passed_s+1;
  if(sampled_t!==prev || strobe!==0) $fatal(1,"opposite clock sample");
  if(zin!==!(inhibit && (prior_phase[0] || !(|k[2:1]))) || first_z!==zin)
   $fatal(1,"FD sequencer connection");
  ret_steps=ret_steps+1;
  if(ret_k!==(prior_phase[1] && t) || ret_fo!==(prior_phase[0] || ret_k)
      || (joined && ret_fo!==!u) || ret_mask!==!(prior_phase==2'b10 && t && !prior_code[0]))
    $fatal(1,"E and S4 return decode");
  ret_expected=ret_count;
  if(prior_phase==0 && prior_code==3'b101) begin
   if(ret_select!==2'b01 || ret_z!==1) $fatal(1,"returned mask load conflict");
   ret_loads=ret_loads+1;
   if(!zin) split_collisions=split_collisions+1;
   ret_expected=31;
  end else if(inhibit && (prior_phase[0] || (prior_phase[1] && t))) begin
   ret_expected=ret_count-1;
   ret_decs=ret_decs+1;
  end
  expected=count;
  if((prior_phase==0)&&(prior_code==3'b101)) begin
   // The complemented load inputs are 1000. Under simultaneous
   // feedback and load, mask only the upper four count bits.
   if(count_sel!=={!zin,1'b1}) $fatal(1,"FD load collision");
   expected=zin ? 6'b011111 : ((count-6'd1)&6'b011111);
  end else if(!zin) expected=count-1;
  payload=payload+8'h35;
  clk=1; #3;
  if(count!==expected || ^count===1'bx) $fatal(1,"FD phase step %b %b",count,expected);
  if(ret_count!==ret_expected || ^ret_count===1'bx) $fatal(1,"return count mismatch");
 // Reference uses the expected sequence, independently of the probe wiring.
  old_taps={~prior_code,prior_code};
  new_taps={~code,code};
  if(byte_open!==(old_taps & ~new_taps & {6{prior_phase[1] && phase[0]}}) ||
     pad_term!==({6{t}} | (new_taps & {6{phase==0}})) ||
     load_request!==(~new_taps & {6{phase==0 && code[2:1]==2'b10}}) ||
     mask_high!==~(new_taps & {6{phase==2'b10 && t}}))
   $fatal(1,"southern response at %b to %b",prior_code,code);
  for(lane_i=0;lane_i<6;lane_i=lane_i+1)
   for(lane_j=0;lane_j<6;lane_j=lane_j+1)
    if(request_n[6*lane_i+lane_j]!==~(!code[2] && (code[1] ?
       phase[1] && t && new_taps[lane_i] : phase[0] && !t && new_taps[lane_j])))
     $fatal(1,"southern request %d %d at %b",lane_i,lane_j,code);
  for(lane_i=0;lane_i<6;lane_i=lane_i+1) begin
   if(^{byte_open[lane_i],load_request[lane_i],mask_high[lane_i],pad_term[lane_i]}===1'bx)
    $fatal(1,"unsettled southern tap");
   if(byte_open[lane_i]) byte_states[lane_i][prior_code]=1;
   if(load_request[lane_i]) load_states[lane_i][code]=1;
   if(!mask_high[lane_i]) mask_states[lane_i][code]=1;
   if(pad_term[lane_i] && !t) pad_states[lane_i][code]=1;
  end
  if({byte_open[0],pad_term[0],load_request[3],mask_high[3]}!=={f_strobe,ret_pad,trial_cf[0],ret_mask})
   $fatal(1,"Q4 tap replay");
  if(ret_pad!==(t || ((phase==0)&&code[0])) || (f_strobe && (ret_pad!==t || !ret_mask)))
    $fatal(1,"S4 response D or capture override");
  if(pad_d!==((phase==0)&&code[0])) $fatal(1,"C to pad term");
  if(prev && !code[0]) begin
   if(prior_code!=3'b001 || code!=3'b000) $fatal(1,"unexpected capture transition");
   held=payload; opens=opens+1;
   if(prior_phase==2'b10) after10=after10+1;
   else if(phase==2'b11) repeat11=repeat11+1;
   else after11=after11+1;
  end
  if(prev && !code[0] && phase[0]) begin
   if(!prior_phase[0]) late_f=late_f+1;
   f_held=payload; f_opens=f_opens+1;
  end
  if(f_strobe!==(prev && !code[0] && phase[0]) || f_en!=={8{f_strobe}} || f_seen!==f_held)
   $fatal(1,"F-qualified strobe or byte mismatch");
  if(fo!==(phase[0] || !(k[1]||k[2])) || mask_n!==(phase[0] || code[0] || k[1] || k[2]))
   $fatal(1,"F fanout to western gate or mask");
  if(strobe!==(prev && !code[0]) || latch_en!=={8{strobe}} || seen!==held)
    $fatal(1,"conditional byte capture at phase %b code %b",phase,code);
  if(joined) begin
   if(free_j2!==~(!code[2] && (code[1] ? phase[1] && t && k[1] : phase[0] && !t && k[2])))
     $fatal(1,"Q1 southern veto with independent inputs");
   if(free_cf[0]!==((code[2:1]==2'b10)&&!k[2]&&(phase==0))) $fatal(1,"Q1 counter decode");
   if(trial_j2!==~(((code==3'b011)&&phase[1]&&t)||((code==3'b000)&&phase[0]&&!t)))
     $fatal(1,"conditional J2 decode");
   if(trial_cf[0]!==((code==3'b101)&&(phase==0))) $fatal(1,"conditional count decode");
   if(mj_ctl!==(k[2]||!t||(phase!=2'b01))) $fatal(1,"MJ phase control");
   if(dec!==((phase!=2'b01)||(code!=3'b001))) $fatal(1,"phase decode");
   if(n2!==((code==3'b001)&&(phase[0]||(phase[1]&&t)))) $fatal(1,"terminal branch");
  end
  if(captured8!==({4{selected8}} & {prior_code[2],decode8,~(decode8 & prior_code[2]),~prior_code[0]}))
   $fatal(1,"H8 candidate capture %b %b %b",prior_phase,prior_code,captured8);
  if(first8 && prior_code==3'b111 && selected8) begin
   if(captured8!==4'b1010) $fatal(1,"H8 111 signature");
   paired8=paired8+1;
  end
  older_sample=last_sample;
  last_sample={4{selected8}} & {prior_code[2],decode8,~(decode8 & prior_code[2]),~prior_code[0]};
  sample_code=prior_code; selected_sample=selected8;
  sample_valid=1;
  first_selected_pair=first8 && selected8;
  first8=selected8 && prior_code==3'b101 && captured8==4'b1100;
  if({e,f,q1,q2,q4}!=={phase,code}) $fatal(1,"phase %b expected %b", {e,f,q1,q2,q4},{phase,code});
 end
endtask
task sweep(input [1:0] phase);
 begin
  step(phase,3'b010); step(phase,3'b110); step(phase,3'b100); step(phase,3'b101);
  step(phase,3'b111); step(phase,3'b011); step(phase,3'b001);
 end
endtask
// Conditional boot-column wiring. Sweep all five latch inputs while
// the six-bit counter runs. Capture the page, then disturb its input.
// Pulse the shift stages independently so every page can be observed
// at a fixed counter value. Drive the latch from the physical lo taps.
reg page_serial,page_clock,page_hold;
wire [3:0] page_shift,page_shift_n;
ml_parallel page_source(page_clock,ctl,{page_shift[2:0],page_serial},page_shift,page_shift_n);
wire [3:0] extension_n;
ml_extension page_extension(page_clock,ctl,page_shift[3],1'b1,1'b0,4'b0,,extension_n,);
task shift_page(input [4:0] value);
 integer serial_bit;
 begin
  for(serial_bit=4;serial_bit>=0;serial_bit=serial_bit-1) begin
   page_serial=value[serial_bit]; #3; page_clock=1; #3; page_clock=0; #3;
  end
 end
endtask
wire [4:0] page_q;
wire [6:0] boot_ri;
ml_west_latches page_bank(page_hold,ctl,{extension_n[0],page_shift_n},,page_q,,,,);
ml_ri column_drivers({cqn[1],cqn[4],cqn[0],cqn[2],cqn[3],page_q[0],page_q[1]},boot_ri);
// File convention only. The seventh pair is a candidate side select.
wire [6:0] boot_upper,boot_lower;
ml_boot_pairs boot_stages(boot_ri,boot_upper,boot_lower);
wire [6:0] physical_column={boot_upper[0],boot_upper[1],boot_upper[2],boot_upper[3],boot_upper[4],boot_upper[5],boot_lower[6]};
// The last reflected driver's two outputs feed opposite gate rows.
// Give every ROM pair its own distinguishable column stimulus.
reg [63:0] west_data,east_data;
wire [63:0] selected_rom,opposite_rom;
boot_side selector(boot_upper[6],boot_lower[6],west_data,east_data,selected_rom);
boot_side #(.ACTIVE_HIGH(0)) inverse_selector(boot_upper[6],boot_lower[6],west_data,east_data,opposite_rom);
// Compare uniform active-high rows with a separate polarity change
// on the two page drivers. Neither trial uses a calculated column index.
wire [63:0] uniform_enable,page_enable;
wire uniform_bit,page_bit;
boot_decoder uniform_rows(boot_upper[5:0],boot_lower[5:0],selected_rom,uniform_enable,uniform_bit);
boot_decoder page_swap({boot_upper[5:2],boot_lower[1:0]},{boot_lower[5:2],boot_upper[1:0]},selected_rom,page_enable,page_bit);
reg [63:0] uniform_seen;
integer swapped_lane;
integer rom_lane;
reg [63:0] west_seen,east_seen;
integer page_index;
reg [127:0] first_half,second_half;
wire [127:0] row_active;
boot_rows row_trial(page_q[4:2],high_bit_n,row_active);
reg [2047:0] addresses_seen=0;
task check_boot_columns;
 begin
  for(page_index=0;page_index<32;page_index=page_index+1) begin
   rom_lane=16*(page_index%4)+expected[4:1];
   swapped_lane=16*(3-page_index%4)+expected[4:1];
   west_data=64'b1 << rom_lane;
   east_data=~west_data;
   if(expected[5]) begin west_data=~west_data; east_data=~east_data; end
   page_hold=0; shift_page(page_index[4:0]);
   page_hold=1; #3; shift_page(~page_index[4:0]);
   if(page_q!==~page_index[4:0] || page_shift!==~page_index[3:0])
    $fatal(1,"boot latch isolation");
   if((boot_upper ^ boot_lower)!==7'h7f || boot_upper!=={~expected[0],expected[1],expected[2],expected[3],expected[4],page_index[0],page_index[1]})
    $fatal(1,"boot pair order or polarity");
   if(physical_column!=={page_index[1:0],expected[4:0]})
    $fatal(1,"boot approach at page %d count %d",page_index,expected);
   if(selected_rom!==(expected[0] ? east_data : west_data) || opposite_rom!==~selected_rom)
    $fatal(1,"boot pass network page %d count %d",page_index,expected);
   if(selected_rom[physical_column[6:1]]!==~(expected[0]^expected[5]))
    $fatal(1,"boot common terminal %d",rom_lane);
   if(uniform_enable!==(64'b1 << rom_lane) || page_enable!==(64'b1 << swapped_lane))
    $fatal(1,"boot decoder page %d count %d",page_index,expected);
   if(uniform_bit!==~(expected[0]^expected[5]) || page_bit!==~uniform_bit)
    $fatal(1,"boot decoder polarity at %d",swapped_lane);
   if(row_trial.approach!==~{page_index[4:2],expected[5]}) $fatal(1,"boot entry levels");
   if(row_trial.rails!=={~expected[5],expected[5],~page_index[2],page_index[2],~page_index[3],page_index[3],~page_index[4],page_index[4]})
    $fatal(1,"boot driver rail levels %b",row_trial.rails);
   if(row_active!=={8{16'h8000 >> {page_index[4:2],expected[5]}}})
    $fatal(1,"boot row trial page %d count %d",page_index,expected);
   addresses_seen[{~page_q,high_bit,physical_column[4:0]}]=1;
   uniform_seen=uniform_seen|uniform_enable;
   if(expected[0]) east_seen[rom_lane]=1; else west_seen[rom_lane]=1;
   if(expected[5]) second_half[physical_column]=1;
   else first_half[physical_column]=1;
  end
 end
endtask
// Drop one pulse at one rail return. ML5R is in the five-cell
// module but physically shares its clock with ML6R. Isolate only
// the first clock inverter there, leaving data and feedback live.
integer missed,seed,pulse,changed;
reg [5:0] prior,after_step,mask;
task check_counter_returns;
 begin
  forced_b=1; forced_f=1;
  for(missed=0;missed<2;missed=missed+1) begin
   mask=missed ? 6'b100010 : 6'b011101;
   changed=0;
   for(seed=0;seed<64;seed=seed+1) begin
    ctl=0; #3; ctl=1; #3;
    for(pulse=0;pulse<seed;pulse=pulse+1) begin
     clk=1; #3; clk=0; #3;
    end
    prior=-seed; after_step=prior-1;
    if(count!==prior) $fatal(1,"ML rail seed %d",seed);
    if(missed) begin
     force low_bits.w_ML5R_cn=1'b1;
     force top_bit.w_ML6R_cn=1'b1;
    end else begin
     force low_bits.w_ML1R_cn=1'b1;
     force low_bits.w_ML2R_cn=1'b1;
     force low_bits.w_ML3R_cn=1'b1;
     force low_bits.w_ML4R_cn=1'b1;
    end
    clk=1; #3;
    if(count!==((prior & mask)|(after_step & ~mask))) $fatal(1,"ML rail %b start %d got %d",mask,prior,count);
    if(count!==after_step) changed=changed+1;
    clk=0; #3;
    release low_bits.w_ML1R_cn; release low_bits.w_ML2R_cn;
    release low_bits.w_ML3R_cn; release low_bits.w_ML4R_cn;
    release low_bits.w_ML5R_cn; release top_bit.w_ML6R_cn;
   end
   if(changed!==(missed ? 32 : 64)) $fatal(1,"ML rail sensitivity");
  end
  forced_b=0; forced_f=0; ctl=0;
  $display("PASS ML clock returns, 64 seeds each, east loss changes 64 decrements, west loss changes 32");
 end
endtask
initial begin
 mb_probe_clk=0; probe_hold=0;
 isolated=1; forced_b=0; forced_f=0; clk=0; ctl=0; k=0;
 t=0; g=0; src=1; joined=1; data=0; split_top=0; test_s=0;
 page_clock=0; page_serial=0; page_hold=0; first_half=0; second_half=0; west_seen=0; east_seen=0; uniform_seen=0;
 check_counter_returns;
 decrements=0; holds=0; #3; ctl=1; #3;
 for(val=0;val<64;val=val+1) begin
  expected=-val;
  if(count!==expected) $fatal(1,"FD starting count %d",val);
  check_boot_columns;
  for(jj=0;jj<16;jj=jj+1) begin
   {forced_b,forced_f,k[2:1]}=jj[3:0]; #3;
   if(zin!==!(forced_b && (forced_f || !(|k[2:1]))) || first_z!==zin || inv_z===zin)
    $fatal(1,"FD gate at setting %d",jj);
   if(!zin) begin
    decrements=decrements+1;
    expected=expected-1;
   end else holds=holds+1;
   // Check the next state without moving the clock.
   if({top_bit.d,low_bits.d[3:2],low_bits.d[0],low_bits.d[4],d2}!==expected)
    $fatal(1,"FD next count %d setting %d",val,jj);
   expected=-val;
  end
  forced_b=1; forced_f=1; #3; clk=1; #3; clk=0; #3;
 end
 if(count!==0 || holds!=704 || decrements!=320) $fatal(1,"FD wrap or coverage");
 if(!(&first_half && &second_half)) $fatal(1,"boot column coverage");
 if({west_seen,east_seen}!=={128{1'b1}}) $fatal(1,"boot side coverage");
 if(uniform_seen!==64'hffffffffffffffff) $fatal(1,"boot decoder missed columns");
 if(!(&addresses_seen)) $fatal(1,"boot address coverage");
 $display("PASS conditional boot rows through four paired drivers from MLY5/4/3 hi and ML6 lo, 8 planes x 16 lines, all 2048 addresses from five stored bits and six counter stages");
 $display("PASS boot decoder, 64 one-hot choices from serial data, 2048 page-polarity differences through the side switches");
 $display("PASS 64 boot switch pairs, 2048 counter and latch settings, opposite active levels distinguished");
 $display("PASS conditional boot selection, 14 complementary lines, 32 latch settings x 64 counts, all 128 columns in each half");
 $display("PASS MLFD through six counter cells, 1024 settings, 704 holds and 320 decrements, wrap");
 isolated=0;
 for(lane_i=0;lane_i<6;lane_i=lane_i+1) begin
  byte_states[lane_i]=0; pad_states[lane_i]=0; load_states[lane_i]=0; mask_states[lane_i]=0;
 end
 for(k=0;k<16;k=k+1) begin
  payload=k; held=0; f_held=0; test_s=0;
  first8=0; phase_x=1; sample_valid=0; seen111=0; first_selected_pair=0;
  previous_selected=0; previous_code=0; prior_n7=0; selected111=0;
  last_sample=0; older_sample=0; probe_hold=0; mb_probe_clk=0;
  clk=0; ctl=0; src=1; t=k[0]; split_top=k[1]; joined=k[3]; data=0; g=0; #3;
  ctl=1; #3; probe_hold=1; mb_probe_clk=1; #3; step(0,0);
  src=0; step(2'b10,0); src=1;
  if(t) begin
   sweep(2'b10);
   if(!top) begin step(2'b10,3'b001); split_top=1; end
  end else if(joined && k[1]) begin
   // Keep G low so the other inhibit term cannot take over.
   sweep(2'b10); step(2'b10,3'b001); t=1;
  end else g=1;
  step(2'b11,0); g=0;
  // A selected one can repeat the entire sweep while F is high.
  if(k[2]) begin data=15; sweep(2'b11); step(2'b11,0); end
  data=0; sweep(2'b11); step(2'b01,0);
  sweep(2'b01); step(0,0); step(0,0);
  // Four b edges, plus the optional repeat of EF=11. Only
  // the last two are enabled unless both O inputs are low.
  if(count!==(k[2] ? 6'd61 : (k[1] ? 6'd62 : 6'd60)))
   $fatal(1,"FD wrong phase total at %h count %d",k,count);
  if(ret_count!==(6'd62-k[2]-t)) $fatal(1,"returned phase total");
  // Re-enter EF=00 with a nonzero counter. Raise b on half
  // the trials right as the proposed Q4 load decoder fires.
  joined=1; t=1; g=1; src=1;
  step(0,3'b010); step(0,3'b110); step(0,3'b100); step(0,3'b101);
  src=!k[0]; #3;
  if(inhibit!==k[0]) $fatal(1,"FD inhibit input");
  step(k[0] ? 2'b10 : 2'b00,k[0] ? 3'b000 : 3'b111);
  if(count!==((k[0] && !k[2] && !k[1]) ? 6'd27 : 6'd31)) $fatal(1,"FD collision value");
 end
 if(x_clears!=16 || x_terminal!=6 || x_held!=166) $fatal(1,"MJ phase history counts");
 $display("PASS MJ direct state, %0d clears, %0d from terminal alone, %0d later low samples",x_clears,x_terminal,x_held);
 if(n7_pairs!=38) $fatal(1,"N7 observation coverage %d",n7_pairs);
 for(lane_i=0;lane_i<6;lane_i=lane_i+1) begin
  // Signature bytes below run from lo1 to Q4, indexed by state.
  if(byte_states[lane_i] !== (8'hff & (48'h042110804802 >> (8*lane_i))) ||
     load_states[lane_i] !== (8'hff & (48'h300020003010 >> (8*lane_i))) ||
     mask_states[lane_i] !== (8'hff & (48'h0f3355f0ccaa >> (8*lane_i))) ||
     pad_states[lane_i] !== (lane_i>=3 ? 8'h01 : 8'h00))
   $fatal(1,"southern tap signature %d",lane_i);
  for(lane_j=0;lane_j<lane_i;lane_j=lane_j+1)
   if(byte_states[lane_i]==byte_states[lane_j] || mask_states[lane_i]==mask_states[lane_j])
    $fatal(1,"indistinguishable byte or shift mask signatures");
 end
 $display("PASS southern tracks, 36 source pairs, only Q4 and lo4 give byte capture solely from 001 and load solely at 101");
 if(rom_pairs!=15) $fatal(1,"H8 ROM coverage");
 $display("PASS H8 N7 alone, %0d selected 011 and 001 pairs distinguish all four sources",n7_pairs);
 $display("PASS H8 downstream signatures, %0d pairs after 111 and 011 through N7 and both ROM inverters",rom_pairs);
 if(paired8!=38) $fatal(1,"no qualifying H8 pair");
 $display("PASS H8 source comparison, %0d controller captures, %0d selected 101 to 111 pairs distinguish Q1 H U lo4",ret_steps,paired8);
 if(opens!=34 || after10!=10 || after11!=16 || repeat11!=8) $fatal(1,"capture phase counts");
 if(f_opens!=opens || late_f!=10) $fatal(1,"qualified count");
 if(!blocked_s || !passed_s) $fatal(1,"missing S trials");
 if(ret_loads!=16 || split_collisions!=2) $fatal(1,"return load coverage");
 $display("PASS E and S4 returns, %0d edges, %0d decrements, all 16 loads of 31, D=S4 at 34 captures",ret_steps,ret_decs);
 $display("PASS MLFD independent mask control, 14 loads of 31 and two simultaneous masked decrements to 27");
 $display("PASS MLFD independent mask phase totals, two or four decrements per four restarts, one more on repeat");
 $display("PASS free S fall blocked at EF10, passed at EF11, 10 trial Q4 captures depend on new F");
 $display("PASS proposed F return, %0d captures retained with new F, western gate and override agree",f_opens);
 $display("PASS E and trial Q4 on opposite edges, %0d eight-latch captures, C to pad term",opens);
 $display("PASS ML phase, MJ and terminal decode, eight joined runs with inverted Q1, free and trial Q4 inputs, eight split controls");
 $finish;
end
endmodule

module tbRamIO;
 reg grant, s4, any_cmd, h9_idle, sn1, addr, core_phase;
 reg [7:0] mlv, cell_a, cell_b;
 reg [3:0] core_d;
 wire [7:0] a,b,companion,si_q;
 wire [3:0] core_q, lines;
 wire hx_a,hx_b,arm,as_n,az_n,grant_n,hz,t,v,common,hd_t,hd_v;
 wire write_t,write_v,access_t,access_v,rom_l,rom_r;
 assign a=cell_a;
 assign b=cell_b;
 ml_hphase phase_gen(1'b0,1'b0,1'b0,s4,~s4,any_cmd,,hx_a,hx_b);
 ml_hdecode decode(hx_a,hx_b,1'b1,1'b0,lines);
 ml_har either_cmd(lines[1],lines[3],,arm);
 ml_hs si_controls(lines[3],lines[1],grant,as_n,az_n,grant_n);
 ml_hz access_phase(grant,h9_idle,grant_n,core_phase,,hz);
 ram_core_controls core_controls(sn1,addr,grant_n,common,t,v,write_t,write_v);
 ml_hd core_read(common,t,v,hd_t,hd_v);
 ml_tv access_pair(arm,grant,hz,core_phase,grant_n,t,v,access_t,access_v);
 ml_bank_control bank(1'b1,lines[3],rom_l,rom_r);
 ram_io dut(.*);

 // A disabled bank precharges both collectors. Only a selected read
 // has an external differential source. Writes must drive unloaded wires.
 task automatic idle;
  begin
   any_cmd=0; core_phase=0; cell_a='z; cell_b='z; #2;
   if ({a,b,companion,core_q}!=={16'hffff,12'hzzz})
    $fatal(1,"RAM idle A=%h B=%h companion=%h core=%h",a,b,companion,core_q);
  end
 endtask
 integer i,side;
 reg [7:0] physical,mask;
 initial begin
  grant=1; s4=0; sn1=0; h9_idle=1; addr=0; mlv=0; core_d=0;
  for (i=0;i<256;i=i+1) begin
   idle();
   // RS4..7 run in reverse SI bit order. Oppose the inactive data.
   mlv=i; physical={mlv[4],mlv[5],mlv[6],mlv[7],mlv[3:0]};
   core_d=~i; sn1=i[0]; addr=i[1]; s4=0; any_cmd=1; #2;
   if ({lines[1],lines[3],a,b,companion,core_q}!=={2'b10,physical,~physical,12'hzzz})
    $fatal(1,"SI write %h A=%h B=%h companion=%h core=%h",mlv,a,b,companion,core_q);
   idle();
   mlv=~i; s4=1; any_cmd=1; cell_a=physical; cell_b=~physical; #2;
   if ({lines[1],lines[3],a,b,companion,si_q,core_q}!=={2'b01,physical,~physical,~i[7:0],i[7:0],4'hz})
    $fatal(1,"SI read %h A=%h B=%h companion=%h SI=%h core=%h",i,a,b,companion,si_q,core_q);
  end
  idle();
  grant=0;
  for (side=0;side<2;side=side+1)
   for (i=0;i<16;i=i+1) begin
    addr=side; mask=addr ? 8'h0f : 8'hf0;
    core_d=i; physical={core_d,core_d[0],core_d[1],core_d[2],core_d[3]};
    mlv=~{physical[4],physical[5],physical[6],physical[7],physical[3:0]};
    sn1=0; core_phase=1; #2;
    if ({a,b,companion,core_q}!=={physical|~mask,~physical|~mask,12'hzzz})
     $fatal(1,"core write %b %h A=%h B=%h core=%h",addr,i,a,b,core_q);
    idle();
    core_d=~i; sn1=1; core_phase=1;
    cell_a=addr ? {4'hz,physical[3:0]} : {physical[7:4],4'hz};
    cell_b=addr ? {4'hz,~physical[3:0]} : {~physical[7:4],4'hz}; #2;
    if ({a,b,companion,core_q}!=={physical|~mask,~physical|~mask,8'hzz,i[3:0]})
     $fatal(1,"core read %b %h A=%h B=%h core=%h",addr,i,a,b,core_q);
    idle();
   end
  $display("PASS RAM IO, 256 SI byte writes and reads through BPL, 16 SM5 writes and reads per nibble");
  $finish;
 end
endmodule

module tbComparatorStorage;
 reg data,clk,clear;
 wire q;
 comparator_storage dut(.*);
 integer i;
 initial begin
  clear=1; clk=0; data=1; #2;
  if (q!==0) $fatal(1,"S4E5374 clear at low clock");
  clear=0;
  for (i=0;i<4;i=i+1) begin
   data=~i[0]; clk=0; #2;
   if (dut.w_S4E5374_first!==data || q!==i[0]) $fatal(1,"S4E5374 master or slave hold %d",i);
   clk=1; #2;
   if (q!==data) $fatal(1,"S4E5374 transfer %d",i);
   data=~data; #2;
   if (q!==~data) $fatal(1,"S4E5374 data leaked through %d",i);
  end
  data=1; clk=0; #2; clk=1; #2;
  if (q!==1) $fatal(1,"S4E5374 pre-clear");
  clear=1; #2;
  if ({dut.w_S4E5374_first,q}!==2'b00) $fatal(1,"S4E5374 asynchronous clear");
  clear=0; #2;
  if (q!==0) $fatal(1,"S4E5374 clear release");
  $display("PASS S4E5374 comparator cascade, transfer, hold and inferred asynchronous clear");
  $finish;
 end
endmodule
