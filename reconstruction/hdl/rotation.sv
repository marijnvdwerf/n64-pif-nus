// Optical hypothesis, state supplied externally. Bit i is register Ri.
// No assumptions here about simultaneous edges or asynchronous clear timing.
module columns34(
 input wire [6:1] r, input wire [3:1] f,
 input wire t,h,i, data4,data6, s1,s2, p, g03_in,g04a,g04b,u2_raw,
 output wire [6:1] d, output wire [3:1] df,
 output wire [2:0] xyz, rot, uvw, output wire j,k,e,fall4,fall6,
 output wire g04_out,g18_out
);
 // 03G15/16, AOI pair G11/12 and G07.
 assign d[3]=r[4];
 assign d[4]=data4;
 assign d[5]=r[6];
 assign d[6]=data6;
 assign fall4=~(~r[3]|r[4]);
 assign fall6=~(~r[5]|r[6]);
 wire g11=~((t&i)|(h&fall4));
 assign j=~((i&h)|(t&fall6));
 assign k=~j;
 // 03G01 to G06
 wire xn=~(~r[1]&~r[2]);
 assign xyz={~xn,r[1],r[2]};
 assign d[1]=~((~r[1]&j)|(xn&k));
 assign d[2]=~((~r[2]&j)|(~r[1]&k));
 // 03G08/09/10/18
 wire n=~(j|g11);
 wire u=~(n|g11), w=~(j|n), v=~(w|u);
 assign uvw={u,v,w};
 // 04G01 to G04. Unresolved gate inputs exposed.
 assign df[1]=data4;
 wire g03=~(g03_in|f[1]);
 assign e=(i&t)|(h&g03);
 assign g04_out=~(g04a|g04b);
 // 04M1 and reflected 04M2 followed by G05 and G06.
 wire q=f[3], c=~f[2];
 assign df[2]=(u&p)|(s1&v)|(w&q);
 assign df[3]=(u&s2)|(q&v)|(w&c);
 // 04G07/08 and three chains M -> INV -> NAND -> INV
 wire a=~(p|c), b=~(q|c);
 wire [2:0] raw;
 assign raw[2]=~((a&xyz[1])|(xyz[0]&b)|(c&xyz[2]));
 assign raw[1]=~((a&xyz[0])|(xyz[2]&b)|(c&xyz[1]));
 assign raw[0]=~((a&xyz[2])|(xyz[1]&b)|(c&xyz[0]));
 assign rot=~(~((~raw)&{3{e}}));
 assign g18_out=~u2_raw;
endmodule
