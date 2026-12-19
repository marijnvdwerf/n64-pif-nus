from chip import root
# Preserve the previous interpretation in reconstruction/hdl/switches.v. Substitute only F4 pin 2.
source=(root/'reconstruction/hdl/switches.v').read_text()
assert source.count('u1007, u1056,')==1
source=source.replace('module pif_switches(', 'module split_mos01(').replace('u1007, u1056,','u1007, u1033, u1056,')
delta=[]
for line in source.splitlines():
 if 'm_F4_p2 ' in line or 'm_F4_n2 ' in line:
  assert 'u1126' in line
  delta.append(line)
for line in delta:source=source.replace(line,line.replace('u1126','u1033'))
assert len(delta)==2
source+='''// The six channel wires reach column 01 before the two copy
// inverters. Bit zero of each PHM vector is PHM3.
module phm_select(input wire common_in,aux,input wire [2:0] mn,sn,ctl_a,
 output wire s612,s635,s658,s681,s705,s728,output wire [2:0] pv);
 wire clk;
 wire [2:0] hi,lo;
 phm_clocks clocks(common_in,clk,);
 phm3_partial r3(.clk(clk),.mn(mn[0]),.sn(sn[0]),.aux(aux),.ctl_a(ctl_a[0]),
   .hi(hi[0]),.lo(lo[0]),.d(1'b0),.mf(1'b0),.drive(1'b0),.ctl_b(1'b0),.lower_in(1'b0));
 phm4_partial r4(.clk(clk),.mn(mn[1]),.sn(sn[1]),.aux(aux),.ctl_a(ctl_a[1]),
   .hi(hi[1]),.lo(lo[1]),.d(1'b0),.mf(1'b0),.drive(1'b0),.ctl_b(1'b0),.lower_in(1'b0));
 phm5_partial r5(.clk(clk),.mn(mn[2]),.sn(sn[2]),.aux(aux),.ctl_a(ctl_a[2]),
   .hi(hi[2]),.lo(lo[2]),.d(1'b0),.mf(1'b0),.drive(1'b0),.ctl_b(1'b0),.lower_in(1'b0));
 middle_buffers buf_d(hi,pv,{s612,s658,s705});
 phm_alts buf_x(lo,{s635,s681,s728});
endmodule
// Ten shared inputs and the two proposed C1 returns across the channel.
module pair12 #(parameter JOIN_C1=1)(input wire clk,ctl,d2,input wire [5:0] ext,
 input wire s612,s635,s658,s681,s705,s728,s4,s5,s6,s7,
 input wire u963,u985,u1007,u1033,u1056,u1077,u1100,u1126,u1147,u1172,
 output wire [5:0] tap,output wire [2:0] q,output wire out_p,out_n,g08,g36,g69,g11);
 wire c1_return;
 wire [2:0] state01;
 assign q=state01;
 split_mos01 a(.clk(clk),.ctl(ctl),.d2(d2),
 .ext1(ext[0]),.ext2(ext[1]),.ext3(ext[2]),.ext4(ext[3]),.ext5(ext[4]),.ext6(ext[5]),
 .s612(s612),.s635(s635),.s658(s658),.s681(s681),.s705(s705),.s728(s728),
 .u963(u963),.u985(u985),.u1007(u1007),.u1033(u1033),.u1056(u1056),
 .u1077(u1077),.u1100(u1100),.u1126(u1126),.u1147(u1147),.u1172(u1172),
 .c1_hi(state01[0]),.c1_lo(c1_return),.c2_hi(state01[1]),.c3_hi(state01[2]),.out_p(out_p),.out_n(out_n),
 .tap1(tap[0]),.tap2(tap[1]),.tap3(tap[2]),.tap4(tap[3]),.tap5(tap[4]),.tap6(tap[5]));
 mos02 b(.s6(JOIN_C1 ? c1_return : s6),.s7(JOIN_C1 ? q[0] : s7),.*);
endmodule
'''
(root/'reconstruction/pair12.sv').write_text(source)
