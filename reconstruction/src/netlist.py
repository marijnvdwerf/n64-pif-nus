import re
from chip import read_csv, read_json, root

_mem = read_json('memories.json')
_ports_rows = read_csv('ports.csv')
_devices = read_csv('devices.csv')
_inst_rows = read_csv('cell-instances.csv')
regs = {}
for _r in _ports_rows:
    if _r['cell'].startswith(('03R', '04R')) and _r['port'] in ('clock', 'control', 'd', 'hi', 'lo'):
        regs.setdefault(_r['cell'], {})[_r['port']] = _r['raw']
east_registers = set(_mem['cell_roles']['east_register_ids'])
def name(s):return 'w_'+s.replace('?','open_')
def render(module,col,ports,inputs,outputs,include_regs=False,blocks=False,closed=False,inouts=None):
 lines=['module '+module+'('+ports+');','supply1 w_vdd; supply0 w_vss;']
 allnodes=set()
 body=[]
 for r in _devices:
  c=r['cell']
  if r['channel'] in ('footprint','resistor','esd','contact'):continue  # Analog elements do not act as MOS gates.
  if c=='04U1':continue  # Legacy pair34 harness supplies u1 externally.
  if (c[:2] not in col and c not in col) or (c in regs and not include_regs):continue
  if not closed and (r['source'].startswith('partial C1 projection') or r['source']=='control AOI21 hypothesis')!=blocks:continue
  a,b,g=[r[k] for k in ('a','b','gate')]
  # Only the partial benches cut these two gates to try alternative
  # return orders. The closed bank uses the actual device nodes.
  if blocks and not closed:
   if r['device'].startswith(c+'_drive_'):g=c+'_drive'
   if r['device'].startswith(c+'_lower_inv_'):g=c+'_lower_in'
  allnodes.update((a,b,g))
  op='tranif'+str(int(r['channel'] in ('n','pass')))
  if (c in regs or c=='01C3' or blocks or c.startswith(('PR','PWR')) or (c.startswith(('PJ','PK','PWQ','MC','MH','ML')) and c in east_registers)) and not any(k in r['device'] for k in ('_hold_', '_load_')):op=r['channel']+'mos'
  # Two stacked sense devices must yield to the write drivers or
  # external differential source as the precharged pair separates.
  if c.startswith('RS') and '_cross' in r['device']:
   op='rnmos'
  if c=='S4E5374':
   # Orient both clocked inverters toward their storage nodes.
   op=r['channel']+'mos'
   if r['device'].endswith(('p2','n2','p3','n3')):a,b=b,a
   # Inertial delay across the phase change prevents a delta-cycle
   # high-Z gap from destroying storage. This is not measured timing.
   if r['device'].endswith(('p1','n1','clear_n')):op+=' #1'
  control=name(g)
  if blocks and not closed and '_buf_' in r['device']:
   other=c+('_s' if '_buf_hi_' in r['device'] else '_sn')
   control='(SWAP ? '+name(other)+' : '+control+')'
  body.append('%s sw_%s (%s,%s,%s);'%(op,r['device'],name(a),name(b),control))
 for c in regs if include_regs else []:
  assert regs[c]["clock"] in allnodes and regs[c]["control"] in allnodes, c
 lines.append('wire '+','.join(map(name,sorted(allnodes-{'vdd','vss'})))+';')
 for k,v in inputs.items():
  assert k in allnodes,k
  lines.append('assign '+name(k)+' = '+v+';')
 for k,v in outputs.items():
  assert k in allnodes,k
  lines.append('assign '+v+' = '+name(k)+';')
 for k,v in (inouts or {}).items():
  assert k in allnodes,k
  lines.append('tran ('+name(k)+','+v+');')
 return '\n'.join(lines+body+['endmodule\n'])
inp='s4 s5 s6 s7 u963 u985 u1007 u1033 u1056 u1077 u1100 u1126 u1147 u1172'.split()
out='g69 g08 g36 g11'.split()
sv=render('mos02',('02',),'input wire '+','.join(inp)+', output wire '+','.join(out),{i:i for i in inp},{i:i for i in out})
inputs=dict(T='t',H='h',I='i',S1='s1',S2='s2',u1='u1',lane930='lane930',clkIn='ci')
inputs.update({'?03':'g03_in','?04a':'g04a','?u2a':'a2','?u2b':'b2'})
outputs=dict(D1='d1',D2='d2',df2='df2',df3='df3',X='xyz[2]',Y='xyz[1]',Z='xyz[0]',E='e',J='j',K='k',fall4='fall4',fall6='fall6',U='uvw[2]',V='uvw[1]',W='uvw[0]',rot0='rot[2]',rot1='rot[1]',rot2='rot[0]',aux='aux',g04='g04',clkA='ca',clkB='cb')
ports='input wire t,h,i,s1,s2,u1,lane930,ci,g03_in,g04a,a2,b2, output wire d1,d2,df2,df3,e,j,k,fall4,fall6,aux,g04,ca,cb, output wire [2:0] xyz,uvw,rot'
state=dict(L1='~r[1]',L2='~r[2]',L3='~r[3]',L5='~r[5]',Q4='r[4]',Q6='r[6]',f1='f[1]',C='~f[2]',Q='f[3]',P='p')
sv+=render('mos34',('03','04'),ports+',input wire [6:1] r,input wire [3:1] f,input wire p',inputs|state,outputs)
sv+=render('sequential34',('03','04'),ports+',input wire data4,data6,ctlA,ctlB,ctlC,clkA_south, output wire [6:1] r,output wire [3:1] f',inputs|{s:s for s in 'data4 data6 ctlA ctlB ctlC clkA_south'.split()},outputs|dict(r1='r[1]',r2='r[2]',r3='r[3]',Q4='r[4]',r5='r[5]',Q6='r[6]',f1='f[1]',f2='f[2]',Q='f[3]'),True)
# Independent bit positions per slice except where the measured tracks join.
pin={(r['cell'],r['port']):r['raw'] for r in _ports_rows}
# Preserve bit order from the physical register connections.
sv+=render('compact_buffers',('PF',),
 'input wire [3:0] sense_in,output wire [3:0] direct,forwarded',
 {f'PF{j}_sense':f'sense_in[{j-3}]' for j in range(3,7)},
 {pin[f'PF{j}'+tag,'out']:f'{v}[{j-3}]' for j in range(3,7)
  for tag,v in [('Q','direct'),('Y','forwarded')]})
sv+=render('north_receivers',('PN',),
 'input wire [3:0] forwarded,arm,local_in,input wire e1,e2,output wire [3:0] n,b,y',
 {pin[f'PF{j}Y','out']:f'forwarded[{j-3}]' for j in range(3,7)} |
 {f'PN{j}_{v}':f'{port}[{j-3}]' for j in range(3,7) for v,port in [('arm','arm'),('local','local_in')]} |
 dict(PN_enable1='e1',PN_enable2='e2'),
 {pin[f'PN{j}'+tag,'out']:f'{v}[{j-3}]' for j in range(3,7) for tag,v in [('N','n'),('B','b'),('Y','y')]})
receivers='PU1 PU2 PU3 PU4 PU5 PU6 PU7 PU8 PV1 PV2 PV6 PV7 PV8'.split()
control_groups=['PU1','PU4','PU8','PV1','PV6']
sv+=render('mask_controls',tuple(k+t for k in control_groups for t in 'QIJKGV'),
 'input wire bus_a,bus_b,bus_d,input wire [4:0] z,output wire [4:0] enable,selector,active',
 dict(PV_bus_a='bus_a',PV_bus_b='bus_b',PV_bus_d='bus_d') | {k+'_z':f'z[{i}]' for i,k in enumerate(control_groups)},
 {k+suffix:f'{port}[{i}]' for i,k in enumerate(control_groups) for suffix,port in [('_enable1','enable'),('_local2','selector'),('_local3','active')]})
sv+=render('mask_local',tuple(k+'L' for k in receivers),
 'input wire [12:0] d,input wire [4:0] selector,active,output wire [12:0] local_n',
 {k+'_data':f'd[{i}]' for i,k in enumerate(receivers)} |
 {k+'_local'+t:f'{nm}[{i}]' for i,k in enumerate(control_groups) for t,nm in [('2','selector'),('3','active')]},
 {k+'_local':f'local_n[{i}]' for i,k in enumerate(receivers)})
sv+=render('mask_receivers',tuple(k+t for k in receivers for t in 'NABRY'),
 'input wire [3:0] arm,input wire [4:0] e1,e2,input wire [12:0] d,local_in,output wire [12:0] a,b,y',
 {f'PN{j}_arm':f'arm[{j-3}]' for j in range(3,7)} |
 {k+'_enable'+s:f'e{s}[{i}]' for i,k in enumerate(control_groups) for s in '12'} |
 {k+sig:f'{v}[{j}]' for j,k in enumerate(receivers) for sig,v in [('_data','d'),('_local','local_in')]},
 {pin[k+tag,'out']:f'{v}[{j}]' for j,k in enumerate(receivers) for tag,v in [('A','a'),('B','b'),('Y','y')]})
middle=['PV3','PV4','PV5']
sv+=render('middle_buffers',tuple('PHM'+k[-1]+t for k in middle for t in 'DIJ'),
 'input wire [2:0] sense,output wire [2:0] copy,direct',
 {'PHM'+k[-1]+'R_s':f'sense[{i}]' for i,k in enumerate(middle)},
 {k+'_data':f'copy[{i}]' for i,k in enumerate(middle)} |
 {'PHM'+k[-1]+'_buf':f'direct[{i}]' for i,k in enumerate(middle)})
sv+=render('middle_receivers',tuple(k+t for k in middle for t in 'NABRYL'),
 'input wire [2:0] d,arm,other,input wire e1,e2,sel,act,output wire [2:0] local_n,y',
 dict(PV3_enable1='e1',PV_enable2='e2',PV3_select='sel',PV3_active='act') |
 {k+sig:f'{v}[{i}]' for i,k in enumerate(middle) for sig,v in [('_data','d'),('_other','other')]} |
 {f'PN{i+4}_arm':f'arm[{i}]' for i in range(3)},
 {k+sig:f'{v}[{i}]' for i,k in enumerate(middle) for sig,v in [('_local','local_n'),('_out','y')]})
sv+=render('paired_nor',tuple('PY'+i+t for i in '47' for t in 'FNI'),
 'input wire [3:0] shared_in,input wire local4,local7,output wire to4,to7,to6',
 {key:f'shared_in[{i}]' for i,key in enumerate(('PY_a','PY_b','SB3_parallel','SB2_parallel'))} |
 dict(PY4_local='local4',PY7_local='local7'),
 {pin[f'PX{j}'+tag,p]:f'to{j}' for j,tag,p in [(4,'B','in1'),(7,'W','in2')]} |
 {pin['PY4N','out']:'to6'})
# Drive both facing NOR4 pairs with the observed common inputs.
# Keep the older test of PY4/PY7 with independently driven locals.
py_inputs='PY_a PY_b SB3_parallel SB2_parallel PYE_u PYE_v PYE_m PS_e PS_f PS_g PS5_in'.split()
sv+=render('py_channel',('PY7T','PY7F','PY7N','PY7I','PYEB','PYET','PYEF','PYEN','PYEI','PS5B','PS5N','PS5I'),
 'input wire [10:0] inputs,output wire upper,lower,e,inv_e,east,s5',
 {k:f'inputs[{i}]' for i,k in enumerate(py_inputs)},
 dict(PY7_local='upper',PYE_local='lower',PY7_n='e',PX7_south='inv_e',PYE_y='east',PZ6_s5='s5'))
# Two returns to column 02. Keep s4 and s5 distinct from PZ6_s4/s5.
bank='EE0 EE1 EE2 EE3 EM3 EM2 EM1 EM0 EW0 EW1'.split()
drivers=[k+'Y' for k in bank]+[k+'X' for k in bank[:-1]]
terms=['PS_h','PS_f','PS_g','PS3_sel','PS_i','SC2_parallel','SC1_parallel','SB4_parallel','SB3_parallel','SB2_parallel',
       'PYE_v','PYE_u','PYE_d','PYE_w','PYE_m','EM2_A_in1','EM1_A_in1','EM0_X','EW0_X']
returns=[k+t for k in ('PSR','PYN','PYM','PYX') for t in 'LKJV']+['PYNT','PYXT']
sv+=render('py_returns',drivers+returns+['02G'+str(i) for i in range(53,57)],
 'input wire [18:0] stage_in,input wire first,qualify,second,output wire y_any,x_any,left,result',
 {pin[c,'in1']:f'stage_in[{i}]' for i,c in enumerate(drivers)} |
 {n:name(pin[c,'out']) for c,n in zip(drivers,terms) if n!=pin[c,'out']} |
 dict(g52='first',u1172='qualify',g68='second'),dict(s4='y_any',s5='x_any',g54='left',g56='result'))
# Mixed X/Y chain. Resolve the same PS decoder taps as the port ledger.
mixed_sources='EE3Y EE2Y EE1Y EE0X EM3Y EM2Y EM1X EM0X EW0X EW1X'.split()
mixed_taps='PS3_sel PS_g PS_f PYE_v PS_i PS4_sel EM1_A_in1 EM0_X EW0_X EW1_X'.split()
sv+=render('mixed_decode',mixed_sources+['PYH'+t for t in 'ABGTVNDEI'],
 'input wire [9:0] stage_in,output wire middle,product,inverted,result',
 {pin[c,'in1']:f'stage_in[{i}]' for i,c in enumerate(mixed_sources)} |
 {n:name(pin[c,'out']) for c,n in zip(mixed_sources,mixed_taps) if n!=pin[c,'out']},
 dict(PYH_t='middle',PYH_n='product',PYH_v='inverted',PYH_i='result'))
# Follow the two PSQ taps and four X lines through the western gates
# to the receiving transistors. PH4M and PHDA face opposite ways.
west_sources=[c+'Y' for c in bank]+'EM1X EM0X EW0X EW1X'.split()
west_taps='PS_h PS_f PS_g PS3_sel PS_i PS4_sel PSQ_u PSQ_v SB3_parallel SB2_parallel PS_d PS_a EW0_X EW1_X'.split()
west_cells=['PSR'+t for t in 'LKJV']+['PSQ'+t for t in 'IAJBTL']+['PYW'+t for t in 'UVITJKLZBCD']
west_loads='PSTN PHHD PH4M PHDA'.split()
sv+=render('pyw_decode',west_sources+west_cells+west_loads,
 'input wire [13:0] stage_in,input wire [6:0] side_in,output wire [7:0] observed',
 {pin[c,'in1']:f'stage_in[{i}]' for i,c in enumerate(west_sources)} |
 {n:name(pin[c,'out']) for c,n in zip(west_sources,west_taps,strict=True) if n!=pin[c,'out']} |
 {n:f'side_in[{i}]' for i,n in enumerate('PST_a PSW_c PSW_b PH4_m1 PH4_m2 PHD_a1 PH4_end'.split())} |
 dict(PHH_c=name('PST_b')),
 {n:f'observed[{i}]' for i,n in enumerate('PST_b PYW_v PH4_m3 PHD_a3 PST_n PHH_dn PH4_mn PHD_an'.split())})
# Two decoders on adjacent pairs of channel tracks. Input order is
# EE0-3Y, EM3-2Y, EM0Y, EW0-1Y, EM2-0X, EW0-1X.
channel_sources='EE0Y EE1Y EE2Y EE3Y EM3Y EM2Y EM0Y EW0Y EW1Y EM2X EM1X EM0X EW0X EW1X'.split()
channel_taps='PS_h PS_f PS_g PS3_sel PS_i PS4_sel PY_b SB3_parallel SB2_parallel PS_e PS_d PS_a EW0_X EW1_X'.split()
sv+=render('paired_channel',channel_sources+['PYD'+t for t in 'IQOZ']+['PYW'+t for t in 'ITJKLZBCD']+['PHDA','PH4M'],
 'input wire [13:0] x,input wire shared_c,last,output wire [5:0] y',
 {pin[c,'in1']:f'x[{i}]' for i,c in enumerate(channel_sources)} |
 {n:name(pin[c,'out']) for c,n in zip(channel_sources,channel_taps,strict=True) if n!=pin[c,'out']} |
 dict(PH4_m1='shared_c',PH4_end='last'),
 {n:f'y[{i}]' for i,n in enumerate('PH4_m2 PHD_a1 PH4_m3 PHD_a3 PH4_mn PHD_an'.split())})
# Cut after the six receiver gates to test the proposed PH1X fanout.
loads='PHFB PHHN PHJA PHJO PSYB PSVA'.split()
sides='PHF_first PHF_e PHH_pair PHH_triple PHJ_b PH5_b PHJ_sum PHJ_x PHJ_y PSY_e PSY_out PSV_a PSV_b PSV_d'.split()
sv+=render('ph1_fanout',['PH1X']+loads,'input wire [14:0] x,output wire [5:0] y',
 {key:f'x[{j}]' for j,key in enumerate(['PH1R_upper_control']+sides)} |
 dict(PHF_d='w_PH4_en',PSY_d='w_PH4_en'),
 {pin[c,'out']:f'y[{j}]' for j,c in enumerate(loads)})
# Follow the five loads of the tentative PH2X branch through PSTN.
# Include PSTA and both true outputs to check two complementary paths.
loads='PH4T PSTN PHBN PHGN PHHA'.split()
sides='PH4_ab PH4_step PSW_c PST_b PH4_x PHB_any PHG_di PHG_product PHC_gate PSY_g PHH_sum PST_c'.split()
sv+=render('ph2_fanout',['PH2X','PH2Y']+loads+['PSTI','PSTA','PSTJ','PHBI'],
 'input wire [12:0] x,output wire [6:0] y',
 {key:f'x[{j}]' for j,key in enumerate(['PH2R_upper_control']+sides)} |
 dict(PH2R_s='~x[0]',PH4_t3='w_PH2_x',PST_a='w_PH2_x',PSX_c='w_SA2_parallel'),
 {pin[c,'out']:f'y[{j}]' for j,c in enumerate(loads+['PSTJ','PHBI'])})
# Follow both data paths to PHCJ. State phases come from the actual
# output inverters. PSQ and the untraced controls stay at the boundary.
state='PH1Y PH2X PH2Y PH3X PH3Y PSTX PSTY PH5Y PHUD PHUX PHVD PHVX'.split()
control='PHTN PHTI PYWU PSTN PSTI PSTA PSTJ PSXA PSXI PSXN PSXJ PHDU PHDI PHV1N PHV1I PHVF PHVB'.split()
control+=['PHC'+t for t in 'NIOJBAKT']
sv+=render('phc_select',state+control,'input wire [14:0] x,output wire [6:0] y',
 {key:f'~x[{j}]' for j,key in enumerate('PH1R_s PH2R_s PH3R_s PST_sense PH5R_s PHUR_s PHVR_s'.split())} |
 {key:f'x[{j}]' for j,key in enumerate('SW8_in3 PH4_end PSQ_first PSQ_second PSX_b PHD_east PSY_c PSV_a'.split(),7)} |
 dict(PH2R_upper_control='x[1]',PH3R_upper_control='x[2]',PST_loop='x[3]',PHUR_upper_control='x[5]',
      PHVR_upper_control='x[6]',PHC_d='~x[7]',PHV_b='w_PHU_alt',PSX_a='w_PH2_x',PST_a='w_PH2_x',
      PSX_c='w_SA2_parallel',PHC_enable='w_SA1_parallel',PHC_t2='w_PHV1_y'),
 {key:f'y[{j}]' for j,key in enumerate('PST_c PHV_or PST_result PHC_pair PHC_product PHC_bypass PHC_result'.split())})
# Follow column 04 through the paired western outputs. The independent
# lane and west benches below still exercise the cuts at SW6 and SW8.
west_inputs='PWC_a PWC_b PWC_c PWC_d ?04a u1 SW8_in3 SA3_parallel SW1_in3 SW6_in2 SW8_in2 SW4_in4'.split()
sv+=render('pwc_decode',['04G04','SW']+['JB20771_18429']+['PWC'+k for k in 'YXLINA'],
 'input wire [11:0] x,output wire [8:0] y',
 {key:f'x[{j}]' for j,key in enumerate(west_inputs)} |
 dict(PWC_enable='w_g04',SW8_in1='w_PH4_end',SW1_in1='~x[6]'),
 {key:f'y[{j}]' for j,key in enumerate('g04 PWC_zero PWC_both PWC_n SW6_in1 PH4_end SW5_y SW7_y SW3_y'.split())})
# PWQ0 has discrete gates. The other three have a candidate paired
# product network. Exercise the fourth array separately in audit.py.
pwq=['PWQ'+str(j)+'R' for j in range(4)]+['PWQ'+str(j)+k for j in range(1,4) for k in 'MI']
sv+=render('pwq_state',pwq+['PWQ0'+t for t in 'NIAB']+['04G04']+['JB20771_18429']+['PWC'+k for k in 'YXLINA'],
 'input wire clk,ctl,input wire [3:0] s,input wire [3:1] ext,input wire tip,t,input wire [1:0] block,output wire [3:0] q,d,output wire x,y',
 dict(PWQ_clock='clk',PWQ_ctl='ctl',PWQ4_tip='tip',PWC_a='t',PWC_enable='w_g04',u1='block[0]') |
 {'?04a':'block[1]'} | {f'PWQ_s{j}':f's[{j}]' for j in range(4)} |
 {f'PWQ{j}_in2':f'ext[{j}]' for j in range(1,4)},
 {n:f'q[{j}]' for j,n in enumerate(['PWC_d','PWC_c','PWC_b','PWQ3_q'])} |
 {f'PWQ{j}_d':f'd[{j}]' for j in range(4)} | dict(SW6_in1='x',PH4_end='y'))
# Keep the boundary-cut test above. Close both complementary routes
# across the fourth/fifth boundary here and expose physical Q polarity.
sv+=render('pwq_five',pwq+['PWQ0'+t for t in 'NIAB']+['PWQ4R','PWQ4M','PWQ4I'],
 'input wire clk,ctl,input wire [3:0] s,input wire [3:1] ext,input wire y,a,b,output wire [4:0] q,d',
 dict(PWQ_clock='clk',PWQ_ctl='ctl',PWS_y='y',PWQ4_in1='a',PWQ4_in4='b') |
 {f'PWQ_s{j}':f's[{j}]' for j in range(4)} | {f'PWQ{j}_in2':f'ext[{j}]' for j in range(1,4)},
 {n:f'q[{j}]' for j,n in enumerate(['PWC_d','PWC_c','PWC_b','PWQ3_q','PWQ4_in6'])} |
 {f'PWQ{j}_d':f'd[{j}]' for j in range(5)})
# The fourth wire enters the NOR driving Y rather than a data pair.
load_pins='PWL_a PWL_c PWL_e'.split()
for j in range(1,5):load_pins.extend([f'PWL{j}_b',f'PWL{j}_d',f'PR{7-j}_q'])
# Exercise the conditional terminal NANDs in context. Keep the two
# internal return signals independent of the phases they may sample.
# The two receiver inputs on each pad remain independent. Y1, Y3
# and Y4 may drive the serial input, read mode and shift clock.
receiving=[f'EIO{i}{t}' for t in 'XY' for i in range(1,6)]
sv+=render('pad_receivers',receiving+['SB1N','SB1D','SD1N','SD1D'],
 'input wire [9:0] gate_in,output wire [9:0] result,output wire [3:0] read_copy',
 {pin[c,'in1']:f'gate_in[{i}]' for i,c in enumerate(receiving)},
 {pin[c,'out']:f'result[{i}]' for i,c in enumerate(receiving)} |
 {n:f'read_copy[{i}]' for i,n in enumerate(['read_AB_n','read_AB_pre','read_CD_n','read_CD_pre'])})
# Restore the pad input stages ahead of the same ten inverter gates.
# Each pair shares one sense contact. WT_side is also observed at WTJ.
front=[f'EIO{i}{t}' for t in 'AB' for i in range(1,6)]
sv+=render('pad_inputs',front+['WTJ'],
 'input wire [4:0] sense,ctl,input wire side,output wire [9:0] gates,output wire side_n',
 {f'EIO{i+1}_sense':f'sense[{i}]' for i in range(5)} |
 {f'EIO{i+1}_ctl':f'ctl[{i}]' for i in range(5)} | {'WT_side':'side'},
 {pin[c,'out']:f'gates[{i}]' for i,c in enumerate(front)} | {'WT_shared':'side_n'})
sv+=render('pad_source',['WIA'],'input wire pre,output wire a',dict(WI_in='pre'),dict(WA_a='a'))
sv+=render('address_receiver',['WIS','WID'],'input wire sense,output wire middle,north',
 dict(WIS_sense='sense'),dict(WID_in='middle',MLA1_north='north'))
sv+=render('right_input',['WIR','WIC'],
 'input wire sense,output wire middle,decoder_a',
 dict(WIR_sense='sense'),dict(WIC_in='middle',WJ_a='decoder_a'))
sv+=render('south_inputs',['WIP','WIQ','WIA','WIB'],
 'input wire sense_a,sense_b,output wire middle_a,middle_b,shared_a,decoder_b',
 dict(WIP_sense='sense_a',WIQ_sense='sense_b'),
 dict(WI_in='middle_a',WIB_in='middle_b',WA_a='shared_a',WJ_b='decoder_b'))
sv+=render('wa_control',['WA'],
 'input wire a,b,output wire nand_node,ctl,inv,buffered',
 dict(WA_a='a',WA_b='b'),dict(WA_n='nand_node',WA_out='ctl',WA_inv='inv',WA_buf='buffered'))
# Leave the inner gate stripes open so competing ties can be tested.
sv+=render('west_clock_inputs',['WZL','WZR'],
 'input wire mg,pl,left_inner,right_inner,output wire l,r',
 dict(MG_phase='mg',PL_clock='pl',WZ_l_inner='left_inner',WZ_r_inner='right_inner'),
 dict(WZ_l='l',WZ_r='r'))
sv+=render('west_qualifier',['WV','WUA','WUE','WUN','WUG','WUH','WZA','WZB','WZC','WZD','WZE','PWTI','PWTJ','PWTK','PWTL'],
 'input wire [5:0] src,output wire en,mid,local_phase,wz,clk,qclk,kclk',
 {n:f'src[{i}]' for i,n in enumerate(['WV_top','WV_bottom','WV_side','WU_left','WU_return1','WU_return2'])},
 dict(WV_bus='en',WU_mid='mid',WU_h='local_phase',WZ_in='wz',north_clock='clk',PWQ_clock='qclk',PK_clock='kclk'))
# Keep individual banks testable with free inputs. In this cross-region
# probe, take one physical register per bank and all four buffer chains.
sv+=render('common_control',['01C3','PJ4R','PK4R','SA1Y','SA1Z','SB1F','SB1I','SC1Y','SC1Z','SD1F','SD1I'],
 'input wire ctl,clk,jclk,kclk,input wire [2:0] d,output wire [2:0] q,output wire [3:0] buffered',
 dict(ctl='ctl',PJ_ctl='ctl',allow_feed='ctl',clk='clk',PJ_clock='jclk',PK_clock='kclk',
      d3='d[0]',PJ4_d='d[1]',PK4_d='d[2]'),
 dict(c3_hi='q[0]',PJ4_q='q[1]',PK4_q='q[2]',allow_AB='buffered[0]',qual_AB='buffered[1]',
      allow_CD='buffered[2]',qual_CD='buffered[3]'))
sv+=render('west_inputs',('WU',),
 'input wire [4:0] src,output wire a,b,c,d,e,f,g,h,j,n',
 {n:f'src[{i}]' for i,n in enumerate(['WU_left','WU_side','WU_mid','WU_return1','WU_return2'])},
 {'WU_'+i:i for i in 'abcdefghjn'})
# Each tied output remains a separate transistor pair on north_clock.
sv+=render('west_clock',['WZ'+tag for tag in 'ABCDEFG'],
 'input wire source,side,output wire a,b,clk,stub,side_n',
 dict(WZ_in='source',WZ_side='side'),
 dict(WZ_a='a',WZ_b='b',north_clock='clk',WZ_stub='stub',WZ_f='side_n'))
sv+=render('pw_timing',['PWT'+j for j in 'IJKLNAB'],
 'input wire clk,u1126,u1172,output wire qclk,kclk,ctl',
 dict(north_clock='clk',PX_u1126='u1126',PX_u1172='u1172'),
 dict(PWQ_clock='qclk',PK_clock='kclk',PWQ_ctl='ctl'))
sv+=render('pwq_loads',['PWL'+str(i)+t for i in range(1,5) for t in 'MIJK']+['PWSD'],
 'input wire [14:0] x,input wire t,output wire [4:1] data,copy,output wire y',
 {key:f'x[{j}]' for j,key in enumerate(load_pins)} | dict(PWC_a='t'),
 {f'PWQ{j}_in2':f'data[{j}]' for j in (1,2,3)} | dict(PWS_z='data[4]',PWS_y='y') |
 {f'PWL{j}_copy':f'copy[{j}]' for j in range(1,5)})
# Column 01 also drives the PWQ control bank. Exercise the independent
# selector cut above as well, including modes the proposed decode excludes.
sv+=render('pws_modes','01D3 01F5 01I3 01W7 01W8 PWSI PWSN PWSA PWSB PWSC PWSD'.split(),
 'input wire [9:0] x,output wire [3:0] s,output wire y,p,n',
 {k:f'x[{j}]' for j,k in enumerate('PWC_a PWS_h PWS_i PWS_z c1_hi u1147 u1172 u985 u1077 u1126'.split())} |
 dict(c1_lo='~x[4]',PWS_p='w_out_p',PWS_n='w_out_n'),
 {f'PWQ_s{j}':f's[{j}]' for j in range(4)} | dict(PWS_y='y',out_p='p',out_n='n'))
# Use the same device pair that drives the parallel input to SB2.
sv+=render('pwq_east',['EW1Y'],'input wire sense,output wire parallel_data',
 dict(EW1R_s='sense'),dict(SB2_parallel='parallel_data'))
# PH4_end shares a control with lane 5 and SW8. The third input
# of PH4U and the last of SW8 use complementary C1 phases.
branch_inputs='PH4_end SW8_in3 SW8_in2 PX_clk PX5_i PX_u1126 PZ6_s4 PX_u1100 PX_u1172 PH4_r PH4_b1 PHV_en PHV_b'.split()
sv+=render('lane5_state','PX5J PZ6A SW8 SW7 PH4U PHTN PHTI PHVF PHVB'.split(),
 'input wire [12:0] x,output wire [5:0] y',
 {key:f'x[{j}]' for j,key in enumerate(branch_inputs)} |
 dict(PX5_south='w_PH4_end',SW8_in1='w_PH4_end',PH4_z='~w_SW8_in3'),
 {key:f'y[{j}]' for j,key in enumerate('PB5_a PZ6_and_n SW7_y PH4_zero PST_c PHV_or'.split())})
# Drive both PH3 phases from the same settled bit. The last PHFB
# input now includes the PHV3 product via PH4_step.
sv+=render('phase_paths',['PHR'+t for t in 'NIOJQV']+['PHB'+t for t in 'INJZ']+['PHV3N','PHV3I','PH3X','PH3Y','PH2Y','PSTY','PHFA','PHFI','PHFB','PHFJ'],
 'input wire [12:0] x,output wire b,c,first,bypass,final_a',
 dict(PH2R_s='~x[0]',PH3R_s='~x[1]',PH3R_upper_control='x[1]',PST_sense='~x[2]',
      PH4_b1='x[3]',PHK_east='x[4]',SW8_in3='x[5]',PSY_c='x[6]',PSV_a='x[7]',
      PHF_d='x[8]',PH4_t3='x[9]',PH4_s2='x[10]',PHV_en='x[11]',PHV3_a='x[12]',
      PH4_step='w_PHV3_y',PH4_r='w_PHC_gate',PH4_x='w_PSX_d',PHF_a='w_SA2_parallel'),
 dict(PHF_b='b',PHF_c='c',PHF_first='first',PHF_e='bypass',PHE_a='final_a'))
# Keep PS5_in internal. Drive the two independent PS3/4 reductions
# explicitly and take the two column 02 taps from py_returns.
five_sources=[k+'X' for k in bank]+['EW1Y']
five_gates=['PY5'+t for t in 'FVQJKLACUD']+['PS5B','PS5N','PS5I']
five_gates+=['PS3'+t for t in 'VOBFI']+['PS4'+t for t in 'VFGHBI']
sv+=render('ps5_decode',five_sources+five_gates+['PHRN','PHRI','PHKQ','PHKK'],
 'input wire [12:0] stage_in,input wire first,second,input wire [3:0] side,output wire third,fourth,fifth,inv5,inv_y,inv_x,r_i,k_right',
 {pin[c,'in1']:f'stage_in[{i}]' for i,c in enumerate(five_sources)} |
 {'PYE_'+t:name(pin[c,'out']) for c,t in zip(five_sources,'vudwm')} |
 {'PS_'+t:name(pin[c+'X','out']) for c,t in zip(('EM0','EW0','EW1','EM1','EM2'),'abcde')} |
 dict(PHK_east='w_PS3_n',PH4_b1='side[0]',SW8_in3='side[1]',PSW_b='side[2]',PH4_en='side[3]',
      PS3_in='stage_in[11]',PS4_in='stage_in[12]',s4='first',s5='second'),
 dict(PZ6_s3='third',PHR_i='r_i',PHK_right='k_right',PZ6_s4='fourth',PZ6_s5='fifth',PY5_c='inv5',PY5_u='inv_y',PY5_d='inv_x'))
# Use the proposed X drivers here. The other benches still expose
# the decoder inputs directly to isolate channel faults.
x_drivers=['EE0X','EE1X','EE2X','EE3X','EM3X']
x_gates=[k+t for k in ('PYM','PY4') for t in 'LKJV']+['PY4F','PY4N','PY4I','PY7T','PY7F','PY7N','PY7I']
x_inputs=py_inputs[:4]+[pin[c,'in1'] for c in x_drivers]+['PS_e','EW1_N','EW2_A']
sv+=render('py_x_decode',x_drivers+x_gates+['EW1I','EW2N','EW2I'],
 'input wire [11:0] u, output wire local4,mid,to4,to7,ew2',
 {k:f'u[{i}]' for i,k in enumerate(x_inputs)} |
 {'PYE_'+t:name(pin[c,'out']) for c,t in zip(x_drivers,'vudwm')} |
 dict(EW2_N_in1=name('EW1_I_out')),
 dict(PY4_local='local4',PYM_y='mid',PX4_south='to4',PX7_south='to7',EW2_I_out='ew2'))
# The gate strip below PHCT. Order the shared inputs once for all
# three outputs. Use each PSX, PHC and PH4 input on both of its arms.
phd_inputs='PSX_d PH4_end PSX_c PSY_c PHC_d PSV_a PSX_a PHC_gate PHC_enable PHC_c PHD_east PHD_a1 PHD_a3 PHD_o1 PHD_o2'.split()
sv+=render('phd_control',tuple('PHD'+tag for tag in 'IUABTJNKLOMH'),
 'input wire [14:0] u, output wire t1,b,d',
 {k:f'u[{j}]' for j,k in enumerate(phd_inputs)},dict(PHC_t1='t1',PSV_b='b',PSV_d='d'))
# Collect the PK drive wires before capture and the four PJ complements.
sv+=render('phw_control',tuple('PHW'+tag for tag in 'QNETKXIJ'),
 'input wire [3:0] dk,qn,output wire x,y',
 {f'PK{j}_d':f'dk[{j-4}]' for j in range(4,8)} |
 {f'PJ{j}_qn':f'qn[{j-4}]' for j in range(4,8)},dict(PHW_x='x',PHW_y='y'))
# PH1X and PH1Y select the upper and lower products in PH1U.
# The shared y and psy_b tracks have no assigned drivers yet.
sv+=render('ph1_io',tuple('PH1'+tag for tag in 'XYIAJQBU'),
 'input wire hi,lo,y,psy_b,m,d_shared,x2,x4,q3,q5,output wire q,nq,d',
 dict(PH1R_s='hi',PH1R_upper_control='lo',PH1_u1='y',PH1_u2='psy_b',PH1_u3='w_PH4_en',
      PH1_m='m',PHC_d='d_shared',PSX_a='x2',PSW_c='x4',PHC_c='q3',PSW_b='q5'),
 dict(SA1_parallel='q',PH4_en='nq',PH1R_d='d'))
# Keep the PH2 data gates, both buffers and all seven external inputs explicit.
sv+=render('ph2_io',('PH2X','PH2Y','PH2T','PH2B','PH2N','PH2I','PH2Q','PH2J'),
 'input wire hi,lo,input wire [6:0] u,output wire q,nq,d',
 dict(PH2R_s='hi',PH2R_upper_control='lo',PH2_a='u[0]',PH2_b='u[1]',PH2_third='u[2]',
      PH2_q1='u[3]',PH2_q2='u[4]',PH2_q3='u[5]',PH2_q4='u[6]'),
 dict(SA2_parallel='q',PH2_x='nq',PH2R_d='d'))
# Both output inverters are outside the 30-site PH3 core.
sv+=render('ph3_outputs',('PH3X','PH3Y'),
 'input wire hi,lo,output wire q,nq',
 dict(PH3R_s='hi',PH3R_upper_control='lo'),dict(PHC_c='q',PHC_gate='nq'))
sv+=render('ph3_first',('PHFA','PHFI','PHFB','PHFJ'),
 'input wire [4:0] u,output wire a',
 {'PHF_'+k:f'u[{i}]' for i,k in enumerate('abcde')},dict(PHE_a='a'))
# The final NOR and its selector can also be exercised in isolation.
# The last two products use separate PH3 and PH4 controls.
sv+=render('phh_data',tuple('PHH'+c for c in 'TIDJNKAB'),
 'input wire q5,nq5,nq3,t3,d,y,input wire [2:0] u,output wire result',
 dict(PSW_b='q5',PSW_g='nq5',PHC_gate='nq3',PH4_t3='t3',PSY_d='d',PSY_g='y',
      PHH_a='u[0]',PHH_b='u[1]',PHH_c='u[2]'),dict(PHH_out='result'))
sv+=render('phj_bottom',tuple('PHJ'+c for c in 'IAJOKNVT'),
 'input wire d,b5,input wire [5:0] u,output wire result',
 dict(PSY_d='d',PH5_b='b5',**{'PHJ_'+k:f'u[{i}]' for i,k in enumerate('bxyrst')}),
 dict(PHH_l4='result'))
sv+=render('phh_return',tuple('PHH'+c for c in 'LVMY'),
 'input wire value,input wire [3:0] u,output wire result',
 dict(PHH_out='value',PHH_l2='u[0]',PHH_l3='u[1]',PHH_l4='u[2]',PHH_en='u[3]'),
 dict(PHE_c='result'))
# PHG is the input cone immediately before PHEB. Keep both PH4
# phases explicit for testing, then drive them from PSTX/Y in tbPHCycle.
sv+=render('phg_select',tuple('PHG'+c for c in 'DINABTJ'),
 'input wire q4,nq4,a,e,b,c,other,t3,output wire pre',
 dict(PH4_x='q4',PSW_c='nq4',PSV_a='a',PSY_e='e',PSY_b='b',PSY_c='c',
      PHG_east='other',PH4_t3='t3'),dict(PHE_pre='pre'))
sv+=render('phe_data',('PHEN','PHEI','PHET','PHEB'),
 'input wire a,c,pre,gate_in,en,output wire d',
 dict(PHE_a='a',PHE_c='c',PHE_pre='pre',PHC_gate='gate_in',PHC_enable='en'),dict(PHE_d='d'))
# The output north of PHCJ stops at the lower edge of the crossing.
phc_inputs='PST_loop PST_a PST_b PST_c PSX_c PH5R_s PHC_c PHC_d PHC_enable PST_sense PSX_a PSX_b PSQ_second PHC_gate PHC_t1 PHC_t2'.split()
sv+=render('phc_branch',('PSTX','PSTN','PSTI','PSTA','PSTJ','PH5Y','PHCN','PHCI','PHCO','PHCJ',
                        'PSTY','PSXA','PSXI','PSXN','PSXJ','PHCA','PHCB','PHCT','PHCK'),
 'input wire [15:0] u, output wire result',
 {k:f'u[{j}]' for j,k in enumerate(phc_inputs)},dict(PHC_result='result'))
# Use the actual SX gates at the PH4 boundary, including the SA4 return.
ph4_inputs='en s2 s3 outer x y z step t3 r b1 end v m1 m2 m3'.split()
sv+=render('ph4_data',tuple('PH4'+letter for letter in 'SNIABTJOKUVLEFMH')+('SX',),
 'input wire [16:0] u,input wire sa4,output wire d',
 {'PH4_'+key:f'u[{j}]' for j,key in enumerate(ph4_inputs)} |
 dict(SX2_in1='u[16]',SA4_parallel='sa4'),dict(PH4R_d='d'))
sv+=render('phk_previous',tuple('PHK'+c for c in 'NITJQKRLAB'),
 'input wire q1,nq1,nq3,q5,nq5,d,u,second,sw8,e,output wire result',
 dict(SA1_parallel='q1',PH4_en='nq1',PHC_gate='nq3',PSW_b='q5',PSW_g='nq5',
      PHC_d='d',PSW_u='u',PSQ_second='second',SW8_in3='sw8',PHK_east='e'),
 dict(PH5_a='result'))
sv+=render('phl_west',tuple('PHL'+c for c in 'TIJABNKQ'),
 'input wire q1,nq1,q2,q3,nq5,d,sum,sw1,b,output wire result',
 dict(SA1_parallel='q1',PH4_en='nq1',SA2_parallel='q2',SA3_parallel='q3',PSW_g='nq5',
      PHC_d='d',PSW_sum='sum',SW1_in3='sw1',PH2_q3='b'),dict(PH5_west='result'))
sv+=render('ph5_data',('PH5N','PH5I','PH5T','PH5J'),
 'input wire v,c,a,b,west,output wire d',
 dict(PSV_g='v',PSW_c='c',PH5_a='a',PH5_b='b',PH5_west='west'),dict(PH5R_d='d'))
# Keep the raw 04U2 input name on the isolated 03/04 model. Exercise
# its proposed return through an explicit wire in the linked bench.
sv+=render('phv_feed',tuple('PHV'+tag for tag in 'DIJFBX'),
 'input wire src,upper,last,b,c1,output wire en,buffered,any_high,alt',
 dict(PHVR_s='src',PHVR_upper_control='upper',PH4_end='last',PHV_b='b',SW8_in3='c1'),
 dict(PHV_en='en',PHV_copy='buffered',PHV_or='any_high',PHV_alt='alt'))
sv+=render('phu_feed',tuple('PHU'+tag for tag in 'DIJX'),
 'input wire src,upper,output wire second,buffered,alt',
 dict(PHUR_s='src',PHUR_upper_control='upper'),
 dict(PHV3_a='second',PHU_copy='buffered',PHU_alt='alt'))
# Drive both sides of the dark section explicitly in the bench.
z_inputs='PHZ_a SW8_in3 PSW_e PHC_d PSW_f PHC_c PSX_c PSX_d PSY_b PSV_a PHC_gate PHV_or'.split()
sv+=render('phz_return',tuple('PHZ'+k for k in 'IMJNKTBFLQYA'),
 'input wire [11:0] u, output wire choice,upper,lower,result',
 {key:f'u[{i}]' for i,key in enumerate(z_inputs)},
 dict(PHZ_choice='choice',PHZ_top='upper',PHZ_bottom='lower',PHZ_out='result'))
sv+=render('ph1_return',('PH1A','PH1I'),
 'input wire q1,m,product,output wire d',
 dict(SA1_parallel='q1',PH1_m='m',PH1_product='product'),dict(PH1R_d='d'))
sv+=render('phv_products',tuple('PHV'+k+t for k in '123' for t in 'NI'),
 'input wire v,vx,u,ux,output wire y1,y2,y3',
 dict(PHV_en='v',PHV_alt='vx',PHV3_a='u',PHV2_a='ux'),
 dict(PHV1_y='y1',PH2_q3='y2',PHV3_y='y3'))
# Isolate each PSY_b input by disabling the other product and
# enabling its series transistors. The five loads should all invert.
sv+=render('phv1_loads',('PH1U','PHCT','PHGA','PSYA','PSWU'),
 'input wire product,output wire [4:0] y',
 dict(PH1_u2='product',PHC_t2='product',PSY_b='product') |
 {s:"1'b1" for s in ('PH1_u1','PH1_u3','PHC_t1','PSY_c','PSW_h')} |
 {s:"1'b0" for s in ('SA1_parallel','PSW_b','PHC_c','PHG_east','PSQ_second')},
 dict(PH1_bn='y[0]',PHC_tn='y[1]',PHG_an='y[2]',PSY_n='y[3]',PSW_un='y[4]'))
sv+=render('phv3_split',('PHV3N','PHV3I'),
 'input wire en,independent,output wire step',
 dict(PHV_en='en',PHV3_a='independent'),dict(PHV3_y='step'))
sv+=render('phv_aux',('04U2','04G18'),
 'input wire q,t,en,h,other,output wire aux',
 {'Q':'q','P':'~q','T':'t','H':'h','?u2a':'en','?u2b':'other'},dict(aux='aux'))
# Proposed PHV2 product reaches PH2Q, PHLQ and the lane 6 return.
sv+=render('lane6_sources',('PS','PH5X','PH5Y','PHV2N','PHV2I','PHV3N','PHV3I'),
 'input wire [10:0] x,input wire [3:0] shared,input wire sb2,sb3,input wire [1:0] arms,input wire [20:0] south,output wire s1,s3,s4,s5',
 {k:f'x[{j}]' for j,k in enumerate('PS_a PS_b PS_c PS_d PS_e PHV2_a PS3_sel PS4_sel PS5_in PHV3_a PHV_en'.split())} |
 {f'PS_{k}':f'shared[{j}]' for j,k in enumerate('fghi')} |
 dict(SB2_parallel='sb2',SB3_parallel='sb3',PSQ_u='arms[0]',PSQ_v='arms[1]') |
 {k:f'south[{j}]' for j,k in enumerate('PH5R_s PST_loop PSW_d PSX_a PSX_b PSX_c PSY_b PSY_c '
                                     'PSW_e PSW_f PH5R_upper_control PST_sense PSY_d PSY_e PSV_a PSV_b PSV_d PSW_h '
                                     'PST_a PST_b PST_c'.split())},
 dict(PH2_q3='s1') | {pin[f'PS{j}I','out']:f's{j}' for j in (3,4,5)})
# The two ends of the weak PX5H to PX5I join are independent terminals.
controls='u963 u985 u1007 u1056 u1077 u1100 u1126 u1147 u1172'.split()
sv+=render('lane6_products',('PZ',),
 'input wire c1,c1n,c3,u963,u985,u1007,u1033,u1056,u1077,u1100,u1172,s5,input wire [4:0] ext6,output wire back,inv6',
 dict(PX_c1_hi='c1',PX_c1_lo='c1n',PX_c3_hi='c3',PX5_south='s5') |
 {'PX_'+n:n for n in 'u963 u985 u1007 u1033 u1056 u1077 u1100 u1172'.split()} |
 {f'PZ6_s{i+1}':f'ext6[{i}]' for i in range(5)},
 dict(PZ6_back='back',PX6_in='inv6'))
sv+=render('eastern_decode',('PX',),
 'input wire clk,c1,c1n,c3,input wire [8:0] u,input wire s4,s5,m5,b5,n6,s7,output wire other,output wire [3:0] source',
 dict(PX_clk='clk',PX_c1_hi='c1',PX_c1_lo='c1n',PX_c3_hi='c3',
      PX4_south='s4',PX5_south='s5',PX5_mid='m5',PX5_open='b5',PX6_in='n6',PX7_south='s7') |
 {'PX_'+n:f'u[{i}]' for i,n in enumerate(controls)},
 {'PX5_other':'other'}|{pin[c,'out']:f'source[{j}]' for j,c in enumerate(('PX4D','PX5J','PX6I','PX7D'))})
# Both sets of feedback wires and the four PJ to PK returns are internal.
# Bind incoming mask bits by source so a lane permutation changes the test.
# Include the column 01 inverter. Its input has no established phase
# relationship to either southern clock.
sv+=render('south_feedback',('PJ','PK','PB','01I2'),
 'input wire clk,ctl,clk_k,input wire [3:0] mask,request,source,input wire clk01,output wire [3:0] q,qn,d,qk,qkn,dk,set_bit,pulse',
 dict(PJ_clock='clk',PJ_ctl='ctl',PK_clock='clk_k',clk='clk01',PB6_b=name('clk_n')) |
 {pin[f'PU{j}Y','out']:f'mask[{j-4}]' for j in range(4,8)} |
 {pin[f'PJ{j}T','in1']:f'request[{j-4}]' for j in range(4,8)} |
 {pin[f'PB{j}A','in1']:f'source[{j-4}]' for j in range(4,8)},
 {pin[f'P{bank}{j}'+tag,port]:f'{v}[{j-4}]' for j in range(4,8)
  for bank,tag,port,v in [('J','R','hi','q'),('J','R','lo','qn'),('J','I','out','d'),('J','S','out','set_bit'),
                          ('K','R','hi','qk'),('K','R','lo','qkn'),('K','I','out','dk'),('K','G','in2','pulse')]})
# The open master feedback is an independent input. Preserve the observed
# route permutation by binding each load to its actual PN output.
returned={pin[f'PN{j}Y','out']:f'd[{j-3}]' for j in range(3,7)}
assert set(returned)=={pin[f'PL{j}R','d'] for j in range(3,7)}
sv+=render('return_inputs',('PL',),
 'input wire clk,input wire [3:0] d,mf,output wire [3:0] mx,cp,cn',
 returned|{'PL_clock':'clk'}|{pin[f'PL{j}R','mf']:f'mf[{j-3}]' for j in range(3,7)},
 {f'PL{j}R_{node}':f'{node}[{j-3}]' for j in range(3,7) for node in ('mx','cp','cn')},blocks=True)
sv+=render('compact_sources',('PD',),
 'input wire [3:0] a,c,input wire b,d,output wire [3:0] y',
 {f'PD{j}_{v}':f'{v}[{j-3}]' for j in range(3,7) for v in 'ac'}|{'PD_b':'b','PD_d':'d'},
 {pin[f'PR{j}','d']:f'y[{j-3}]' for j in range(3,7)})
# PQI drives three cells. The first of those drives four more through
# the observed cross-row connection, with no external clock on that net.
sv+=render('compact_bank',('PR','PQ'),
 'input wire ck0,ck12,north_clk,input wire [9:0] d,output wire [9:0] q,qn',
 dict(PR0_ck='ck0',PR12_ck='ck12',north_clock='north_clk') |
 {pin[f'PR{i}','d']:f'd[{i}]' for i in range(10)},
 {pin[f'PR{i}',port]:f'{name}[{i}]' for i in range(10) for port,name in [('hi','q'),('lo','qn')]})
# Two upright banks use the same four data tracks as PR3..6.
sv+=render('pwq_banks',[f'PWR{i}{tag}' for i in range(3,7) for tag in 'BD'],
 'input wire pr9,pr8,input wire [3:0] d,output wire [3:0] b,c,bn,cn',
 dict(PR9_q='pr9',PR8_q='pr8')|{pin[f'PR{i}','d']:f'd[{i-3}]' for i in range(3,7)},
 {pin[f'PWR{i}{tag}',port]:f'{v}[{i-3}]' for i in range(3,7)
  for tag,port,v in [('B','hi','b'),('D','hi','c'),('B','lo','bn'),('D','lo','cn')]})
ei={};eo={}
# Keep independent test pins here. tbPHCycle joins SA1, SA3 and SA4.
wi='SW1_in1 SA3_parallel SW1_in3 SW6_in1 SW6_in2 SW4_in4 SX2_in1 SA4_parallel SX3_in1 SW8_in1 SW8_in2 SW8_in3'.split()
wo='SW1_n SW2_y SW3_y SW4_n SW5_y SX1_y SX2_n SX3_y SW6_n SW7_y SW8_n'.split()
sv+=render('matrix_inputs',('PI',),'input wire [7:0] d, output wire [7:0] n',
 {f'PI{i}_in':f'd[{i}]' for i in range(8)},{f'PI{i}_n':f'n[{i}]' for i in range(8)})
pg_in=['PG0_in1','PG0_in2','PG0_in3','PG1_in1','PG1_in2','PG2_in1','PG2_in2']
pg_out=['PG0_raw','PG1_n','PG1_y','PG2_n','PG2_y']
sv+=render('processor_controls',('PG',),'input wire [6:0] d, output wire [4:0] y',
 {n:f'd[{i}]' for i,n in enumerate(pg_in)},{n:f'y[{i}]' for i,n in enumerate(pg_out)})
sv+=render('west_logic',('SW','SX'),'input wire [11:0] d, output wire [10:0] y',
           {n:f'd[{i}]' for i,n in enumerate(wi)},{n:f'y[{i}]' for i,n in enumerate(wo)})
sv+=render('west_products',('WJ',),'input wire [3:0] d,output wire [3:0] y,n',
           {'WJ_'+k:f'd[{i}]' for i,k in enumerate('abcd')},
           {k:f'y[{i}]' for i,k in enumerate(('EP_f','EP_a','EP_b','WJ4_out'))} |
           {f'WJ{i+1}_n':f'n[{i}]' for i in range(4)})
# Keep the independent product test and exercise the two physical
# complement paths in a second model with only two external inputs.
sv+=render('west_decode',('WK','WJ'),'input wire a,b,output wire c,d,output wire [3:0] y',
           dict(WJ_a='a',WJ_b='b'),dict(WJ_c='c',WJ_d='d',EP_f='y[0]',EP_a='y[1]',EP_b='y[2]',WJ4_out='y[3]'))
sv+=render('west_vz5_data',('WYV5','WYZ5'),'input wire v,z,output wire yv,yz',
 dict(WYV5_in='v',WYZ5_in='z'),dict(WYV5_data='yv',WYZ5_data='yz'))
sv+=render('west_uvz_data',('WYU7','WYV7','WYZ7'),'input wire u,v,z,output wire yu,yv,yz',
 dict(WYU7_in='u',WYV7_in='v',WYZ7_in='z'),dict(WYU7_data='yu',WYV7_data='yv',WYZ7_data='yz'))
sv+=render('west_et_data',('WY5','WY7'),'input wire d5,d7,output wire y5,y7',
 dict(WY5_in='d5',WY7_in='d7'),dict(WY5_data='y5',WY7_data='y7'))
sv+=render('west_side_control',('WYN','WYI','WYH','WYV','WYB'),
 'input wire a,b,first,second,third,output wire neither,either,side_n,side,back',
 dict(WJ_a='a',WJ_b='b',EP_a='first',EP_b='second',WY_third='third'),
 dict(WY_n='neither',WY_any='either',WY_h='side_n',WT_side='side',WY_back='back'))
sv+=render('pad_logic',('EP',),'input wire [5:0] d, input wire [2:0] t, output wire [4:0] y',
           {'EP_'+k:f'd[{i}]' for i,k in enumerate('abcdef')} |
           {'EP_t'+k:f't[{i}]' for i,k in enumerate('245')},
           {f'EP{i+1}_raw':f'y[{i}]' for i in range(5)})
for k in ('EQ','ER'):
 names=['EP_a','EP_b','EP_f',k+'_c',k+'_d','SA1_tap' if k=='EQ' else k+'_e']+(['ER_g'] if k=='ER' else [])
 sv+=render('pad_'+k,(k,),'input wire [6:0] d, input wire [2:0] t, output wire [4:0] y',
            {n:f'd[{i}]' for i,n in enumerate(names)} |
            {k+'_t'+j:f't[{i}]' for i,j in enumerate('245')},
            {k+str(i+1)+'_raw':f'y[{i}]' for i in range(5)})
sv+=render('four_way_controls',('ET',),'input wire a,b,alternate_a,output wire [3:0] n,output wire an,bn',
           {'ET_a':'a','ET_b':'b','SN1_in0':'alternate_a'},
           {'ET_an':'an','ET_bn':'bn'}|{f'ET{i+1}_raw':f'n[{i}]' for i in range(4)})
mirrors=('EU','EV','EZ')
sv+=render('mirror_controls',mirrors,'input wire [2:0] a,input wire b,alternate_a,output wire [11:0] y',
           {k+'_a':f'a[{i}]' for i,k in enumerate(mirrors)}|{'ET_b':'b','SN1_in0':'alternate_a'},
           {k+str(j+1)+'_raw':f'y[{4*i+j}]' for i,k in enumerate(mirrors) for j in range(4)})
west_inputs=dict(SN1_select='sel',SN2_select='other',WH_b='b',WH_c='c',WH_d='d',WH_e='e',
                 WM5_t='t[0]',WH_t4='t[1]',WH_t6='t[2]',WH_t7='t[3]')
west_outputs={f'WH{i}_raw':f'h[{i}]' for i in range(3,8)}
for i,high in enumerate(('WM2_high','SA3_parallel','SA4_parallel','WM5_high'),2):
 west_inputs[high]=f'hi[{i}]'
 west_inputs[f'WM{i}_low']=f'lo[{i}]'
 west_outputs[f'WM{i}_raw']=f'y[{i}]'
 west_outputs[f'WM{i}_n']=f'n[{i}]'
sv+=render('west_choices',('WM','WH','WX'),
 'input wire sel,other,b,c,d,e,input wire [3:0] t,input wire [5:2] hi,lo,output wire [5:2] y,n,output wire [7:3] h,output wire wx_nor,wx_y,wx_out',
 west_inputs,west_outputs|{'WXI_input':'wx_y','WXN_raw':'wx_nor','WXI_raw':'wx_out'})
# The eight new MX exits share a prefix with the mode receiver only.
mx_rows=sorted((r for r in _inst_rows
                if re.fullmatch(r'MX[AG][1-6]',r['cell_id'])),key=lambda r:int(r['y']))
mx_order=[r['cell_id'] for r in mx_rows]
assert len(mx_order)==8
sv+=render('mx_parallel',set(mx_order),'input wire [7:0] north,output wire [7:0] data',
 {pin[c,'in1']:f'north[{7-j}]' for j,c in enumerate(mx_order)},
 {pin['ML'+k+'A','in4']:f'data[{j}]' for j,k in enumerate(('A1','A3','A4','A6','G1','G2','G3','G4'))})
mx_bank={c+s for c in mx_order for s in ('','I','N')}
sv+=render('mx_west',mx_bank,'input wire [7:0] west,input wire enable,output wire [7:0] data',
 {pin[c+'I','in1']:f'west[{7-j}]' for j,c in enumerate(mx_order)}|{'MLHBU_out':'enable'},
 {pin['ML'+k+'A','in4']:f'data[{j}]' for j,k in enumerate(('A1','A3','A4','A6','G1','G2','G3','G4'))})
# Candidate bit-plane association only. Use existing terminal names to
# resolve the order rather than assuming physical row = vector index.
plane_paths=_mem['boot_plane_paths']
west_inputs=[pin[c+'I','in1'] for c in reversed(mx_order)]
assert sorted(west_inputs)==sorted(r['candidate'] for r in plane_paths)
sv+='module boot_plane_trial(input wire [7:0] bits, output wire [7:0] west);\n'
for r in plane_paths:
 sv+=f"assign west[{west_inputs.index(r['candidate'])}]=~bits[{r['plane']}];\n"
sv+='endmodule\n'
sv+=render('upper_mode_receiver',{c for c,p in pin if c.startswith('MX') and c not in mx_bank},
 'input wire z,a,b,d,en,data,arm,output wire y,enable,active',
 dict(MD5_input='z',MX_a='a',MX_b='b',MX_d='d',MX_enable2='en',MX_data='data',MX_arm='arm'),
 dict(MX_out='y',MX_enable1='enable',MX_local3='active'))
sv+=render('west_repeaters',('WD','WR'),'input wire src,d2,d4,output wire shared,wd0,wn,row_line,w2,w3,w4',
           dict(WD2_in='src',WR2_in='d2',WR4_in='d4'),
           dict(SN1_in0='shared',WD0_out='wd0',WR_n='wn',WR_row='row_line',WR2_out='w2',WR3_out='w3',WR4_out='w4'))
wi='WT_in WT_side WT_left WT_other WT_c0 WT_c1'.split()
wo='WT_inv WT_shared WT_a WT_b WT_c'.split()
sv+=render('west_tap',('WT',),'input wire [5:0] d, output wire [4:0] y',
           {n:f'd[{i}]' for i,n in enumerate(wi)},{n:f'y[{i}]' for i,n in enumerate(wo)})
si='SN1_select SN1_in0 SA1_parallel SN2_select SN2_data SN2_in1'.split()
so='SN1_inverse SN1_out SN2_inverse SN2_out SN2_in0'.split()
sv+=render('north_selectors',('SN',),'input wire [5:0] d, output wire [4:0] y',
           {n:f'd[{i}]' for i,n in enumerate(si)},{n:f'y[{i}]' for i,n in enumerate(so)})
keys=sorted({c[:-1] for c,p in pin if re.fullmatch(r'(?:E[WME][0-9]A|S[A-D][1-4]U)',c)})
for j,k in enumerate(keys):
 north=k.startswith('E')
 if north:
  for tag,positions in dict(A=[0,1,2,3],N=[4],B=[5,6]).items():
   for i,bit in enumerate(positions):
    wire=pin[k+tag,'in'+str(i+1)]
    if wire!='EE5_L':ei.setdefault(wire,f'd[{7*j+bit}]')
 else:
  ei[pin[k+'U','in2']]=f'tap[{j-10}]'
  ei[pin[k+'V','in3']]=f'parallel_word[{j-10}]'
 for tag in ('ANIB' if north else 'GJUKVH'):
  eo[pin[k+tag,'out']]=f'o[{len(eo)}]'
# Six AOI inputs now share a stage data line. The testbench requests
# post-inversion values, so drive only the inverter gate with the opposite bit.
assert len(ei)==74 and len(eo)==136
for cell,port in pin:
 if port=='out' and re.fullmatch(r'E[WME][0-9][XY]',cell):
  if cell=='EE0Y':
   # Spare stimulus bit for the open output, observed directly in tbNorth.
   assert 'd[6]' not in ei.values() and pin[cell,'out']=='EE0_Y'
   continue
  ei[pin[cell,'in1']]='~'+ei.pop(pin[cell,'out'])
assert len(ei)==74
ei[pin["EE0Y","in1"]]="~d[6]"
ei.update(clock_feed='root_clk',select_feed='select_in',allow_feed='allow_in',read_feed='read_in')
eo.update(clock_AB_n='stages[0]',clock_AB='stages[1]',clock_CD_n='stages[2]',clock_CD='stages[3]')
for j,bank in enumerate(('AB','CD')):
 for i,tag in enumerate('YZLMTNDEFI'):
  gate='S'+bank[int(i>=4)]+'1'+tag
  eo[pin[gate,'out']]=f'controls[{10*j+i}]'
assert pin['EE5B','in1']==pin['EM4X','out'] and ei[pin['EM4X','in1']]=='~d[21]'
ei.update(EE5_common='tail_in[0]',EE5_other='tail_in[1]')
for bit,tag in enumerate('LHIB'):
 eo[pin['EE5'+tag,'out']]=f'tail_out[{bit}]'
sv+=render('east_slices',{k[:2] for k in keys},'input wire [69:0] d, input wire [15:0] tap,parallel_word, output wire [135:0] o, input wire root_clk,select_in,allow_in,read_in, output wire [3:0] stages, output wire [19:0] controls, input wire [1:0] tail_in, output wire [3:0] tail_out',ei,eo)
# Exercise each extended register in isolation, including the PL slave
# devices whose evidence labels differ from the original C1 projections.
# Join local raw aliases by their port net. Enable both control stacks.
extended=[r['cell_id'] for r in _inst_rows if r['cell_type']=='DFF_EXT']
bank=[]
for j,c in enumerate(extended):
 ports=[r for r in _ports_rows if r['cell']==c]
 sources={r['net']:r['raw'] for r in ports if r['direction']=='out'}
 ni={pin[c,'clock']:'clk',pin[c,'d']:'d'}
 for r in ports:
  if r['direction']!='in':continue
  raw=r['raw']
  if r['port'] in ('ctl_a','ctl_b','aux'):
   if raw!='vdd':ni[raw]="1'b1"
  elif r['net'] in sources and raw!=sources[r['net']]:
   ni[raw]=name(sources[r['net']])
 sv+=render('closed_'+c,{c},'input wire clk,d,output wire mx,q',ni,
            {pin[c,'mx']:'mx',pin[c,'hi']:'q'},blocks=True,closed=True)
 bank.append(f'closed_{c} r{j}(clk,d,mx[{j}],q[{j}]);')
sv+=f'module extended_bank(input wire clk,d,output wire [{len(bank)-1}:0] mx,q);\n'+'\n'.join(bank)+'\nendmodule\n'
# Exercise the extracted switches with the unresolved storage nodes open
# to the testbench. Keep all fifteen inferred interstage links intact.
bi={'clock_AB':'ca','clock_CD':'cb','SD4_entry':'serial_in'}
bo={}
for j,k in enumerate(sorted(k for k in keys if k.startswith('S'))):
 c=k+'R'
 for node in ('mn','mf','sn','lower_in','drive'):
  bi[c+'_'+node]=f'{node}[{j}]'
 bi[pin[c,'ctl_a']]=f'h[{j}]'
 bi[pin[c,'aux']]=f'aux[{j}]'
 for node in ('mx','sx','s','lo','aux_n','cp','cn','lower_out','upper_control','lower_control'):
  bo[c+'_'+node]=f'{node}[{j}]'
 bo[pin[c,'hi']]=f'hi[{j}]'
sv+=render('east_partial #(parameter SWAP=0)',('SA','SB','SC','SD'),
 'input wire ca,cb,serial_in,input wire [15:0] mn,mf,sn,aux,lower_in,h,drive,output wire [15:0] mx,sx,s,lo,aux_n,cp,cn,hi,lower_out,upper_control,lower_control',bi,bo,blocks=True)
# One measured clock spine feeds two local inverters per block.
# Keep the master feedback and the transfer data independent until traced.
def storage(module,prefixes,clock,keys):
 ni={clock:'clk'};no={}
 for j,k in enumerate(keys):
  c=k+'R'
  assert pin[c,'clock']==clock
  for node in ('d','mf'):
   ni[pin[c,node]]=f'{node}[{j}]'
  for node in ('cp','cn','mx'):
   no[c+'_'+node]=f'{node}[{j}]'
  for node in ('mn','sn','ctl_a','aux'):
   ni[pin[c,node]]=f'{node}[{j}]'
  if k in ('PHV','PHU','MB') or k.startswith('PHM'):ni[pin[c,'ctl_b']]='ctl_b'
  elif k=='EM4':ni[pin[c,'ctl_b']]='em4_lower'
  else:assert pin[c,'ctl_b']==pin[c,'ctl_a']
  for node in ('drive','lower_in'):
   ni[c+'_'+node]=f'{node}[{j}]'
  for node in ('lower_control','lower_out'):
   no[c+'_'+node]=f'{node}[{j}]'
  for node in ('hi','lo'):
   no[pin[c,node]]=f'{node}[{j}]'
 width=f'[{len(keys)-1}:0]'
 extra='input wire em4_lower,' if 'EM4' in keys else 'input wire ctl_b,' if keys[0] in ('PHV','PHU','MB') or keys[0].startswith('PHM') else ''
 return render(module,prefixes,
  f'input wire clk,input wire {width} d,mf,mn,sn,ctl_a,aux,output wire {width} hi,lo,cp,cn,mx,{extra}input wire {width} drive,lower_in,output wire {width} lower_control,lower_out',ni,no,blocks=True)
sv+=render('clock12_buffer',['ZCI','ZCO'],'input wire src,output wire mid,phase',
 dict(ZC_in='src'),dict(ZC_n='mid',MG_phase='phase'))
sv+=render('south_phase',('03G17','MG'),'input wire ci,output wire cb,output wire [7:4] local_n',
 dict(clkIn='ci',MG_phase='ci'),dict(clkB='cb') | {f'MG{i}_n':f'local_n[{i}]' for i in range(4,8)})
sv+=render('md8_buffer',('MF',),'input wire feed,output wire inverted,data',
 dict(MF_feed='feed'),dict(MF_n='inverted',MF_low='data'))
sv+=render('md_controls',('MD',),'input wire common,input wire [9:0] row_in,output wire [9:0] sel',
 dict(MD_common='common') | {f'MD{i}_input':f'row_in[{i}]' for i in range(10)},
 {f'MD{i}_sel':f'sel[{i}]' for i in range(10)})
sv+=render('mh_bank',('MH',),
 'input wire clk12,clk3,clk46,clk57,ctl,src,d3,d6,west,east,output wire [6:0] q,qn,output wire d2,d4,product_n',
 dict(MG_phase='clk12',MH3_clk='clk3',MH46_clk='clk46',MH57_clk='clk57',MH_ctl='ctl',
      MH_src='src',MH3_d='d3',MH6_d='d6',MH_w='west',MH_e='east'),
 {f'MH{i+1}_{s}':f'{s}[{i}]' for i in range(7) for s in ('q','qn')}|
 dict(MH2_d='d2',MH4_d='d4',MH_and_n='product_n'))
sv+=render('mc_pair',('MC',),'input wire clk,ctl,input wire [1:0] d,output wire [1:0] q,qn',
 dict(MB_clock='clk',WA_buf='ctl',MC1_d='d[0]',MC2_d='d[1]'),
 dict(MC1_q='q[0]',MC2_q='q[1]',MC1_qn='qn[0]',MC2_qn='qn[1]'))
# Pin 9 candidate only. No electrical alias to the bank or main clock.
sv+=render('mk_clock',('MK',),
 'input wire pad,output wire mid,receiver,pre,bar,output wire shared_clk,spare_e,spare_g,j_exit',
 dict(MK_sense='pad'),dict(MK_mid='mid',MK_pin='receiver',MK_pre='pre',MK_bar='bar')|
 dict(MK_d='shared_clk',MK_e='spare_e',MK_g='spare_g',MK_j='j_exit'))
# Leave the feedback boundary exposed so independent stimuli and
# the recovered switches can exercise the same register model.
ml_ids={r['cell_id'] for r in _inst_rows if r['source']=='east-cells' and r['cell_id'].startswith('ML')}
ml_ids-={'MLD6N','MLD6I','MLD6R','MLD6C'}
sv+=render('ml_d6_clock',{'MLD6C'},'input wire src,output wire clk',
 dict(MB_feed='src'),dict(MLD6_clk='clk'))
sv+=render('ml_d6_store',{'MLD6R'},'input wire clk,d,output wire q,qn',
 dict(MLD6_clk='clk',MLD6_1='d'),dict(MLD6_2='q',MLD6_qn='qn'))
sv+=render('ml_d6',{'MLD6N','MLD6I'},'input wire a,b,output wire n,d',
 dict(MLD6_1='a',MLD6_2='b'),dict(MLD6_n='n',MLD6_out='d'))
ml_load=[f'MLA{i}R' for i in (1,3,4,6)]
ml_ids-=set(ml_load)
ml_source={f'MLA{i}{suffix}' for i in (3,4,6) for suffix in 'AY'}
ml_ids-=ml_source
sv+=render('ml_source',ml_source,
 'input wire [1:0] enable,input wire [2:0] first,last,output wire [2:0] d',
 dict(MLA_left='enable[0]',MLA_right='enable[1]')|
 {pin[f'MLA{i}A',p]:f'{v}[{j}]' for j,i in enumerate((3,4,6)) for p,v in [('in1','first'),('in4','last')]},
 {f'MLA{i}_d':f'd[{j}]' for j,i in enumerate((3,4,6))})
# The fourth stage has a distinct first enable. Expose both polarities
# so the shared right input can also be exercised independently.
ml_tail={'MLA1A','MLA1Y','MLA1I','MLA1B'}
ml_ids-=ml_tail
sv+=render('ml_first',ml_tail,
 'input wire north,last,s,output wire d,right,first',
 dict(MLA1_north='north',MLA1_last='last',MLA_s='s'),
 dict(MLA1_d='d',MLA_right='right',MLA1_first='first'))
ml_u={'MLUR','MLUA','MLUN','MLUK','MLUB','MLUP','MLUD'}
ml_ids-=ml_u
sv+=render('ml_g_return',ml_u,
 'input wire clk,ctl,g,flag,w,o,s,t,r,e,last,output wire n,b,k,d,q,lo,drive,pad',
 dict(MK_bar='clk',MLA_ctl='ctl',MLJ_g='g',ML_flag1='flag',MLU_w='w',MLA4_o2='o',
      MLU_s='s',MLU_t='t',MLU_r='r',MLU_e='e',MLU_last='last'),
 dict(MLU_n='n',MLU_b='b',MLU_k='k',MLU_d='d',MLU_q='q',MLU_lo='lo',MLU_drive='drive',MLU_pad='pad'))
ml_decode={'MLTF','MLTI','MLTG'}|{f'MLV{i}{suffix}' for i in range(1,9) for suffix in 'AB'}
ml_ids-=ml_decode
sv+=render('ml_t_decode',ml_decode,
 'input wire lo,s,third,w,output wire f,inv,g,output wire [7:0] bar,y',
 dict(MLT_lo='lo',MLU_s='s',MLT_third='third',MLU_w='w'),
 dict(MLT_f='f',MLT_i='inv',MLT_g='g') |
 {f'MLV{i}_{v}':f'{v}[{i-1}]' for i in range(1,9) for v in ('bar','y')})
# The top latch takes the last shift stage. Expose vectors in the
# byte register's order, with the most recent stage at bit zero.
ml_latches={f'MLV{i}L' for i in range(1,9)}
ml_ids-=ml_latches
sv+=render('ml_latches',ml_latches,
 'input wire ctl,input wire [7:0] y,bar,d,output wire [7:0] q,qn',
 dict(ML_ctl='ctl') | {pin[f'MLV{i}L',p]:f'{v}[{i-1}]' for i in range(1,9)
                       for p,v in [('enable','y'),('enable_n','bar')]} |
 {pin[f'MLV{i}L','d']:f'd[{8-i}]' for i in range(1,9)},
 {pin[f'MLV{i}L',p]:f'{v}[{8-i}]' for i in range(1,9) for p,v in [('hi','q'),('lo','qn')]})
# Two local metal collectors per group. Model only a conditional pass path,
# without tying either collector to the lower latch or ROM interface.
sv+='module ram_column_pass(input wire [3:0] sel, inout wire [63:0] feeds, inout wire [15:0] local_pair);\n'
for r in _mem['ram_mux']:
 g=int(r['group'])
 side='AB'.index(r['bus'])
 for c,net in zip(r['columns'].split(),r['selects'].split()):
  feed=8*g+2*int(c)+side
  sv+=f" tranif1 (local_pair[{2*g+side}], feeds[{feed}], sel[{int(net[-1])}]);\n"
sv+='endmodule\n'
# Observation only. Project the latch outputs onto proposed physical group
# positions without creating drivers at the unresolved RAM switches.
sv+='module ml_ram_arms(input wire [7:0] q, output wire [7:0] arms);\n'
latch_bits={pin[f'MLV{i}L','hi']:8-i for i in range(1,9)}
for r in _mem['ram_groups']:
 lane='RS'+r['group']
 controls=('writeEnable','writeEnableN','siWriteEnableN','siWriteEnable',
           'readEnable','readEnableN','access','siReadEnableN','siReadEnable')
 for i,field in enumerate(controls,3):
  assert r[field]==pin[lane,f'in{i}'], (lane,field)
 bit=latch_bits[pin[r['latch'],'hi']]
 sv+=f" assign arms[{r['group']}] = q[{bit}];\n"
sv+='endmodule\n'
ml_sample={'MLWR','MLWN','MLWI'}
ml_ids-=ml_sample
sv+=render('ml_sample',ml_sample,
 'input wire clk,ctl,d,flag,output wire q,lo,n,inv',
 dict(MK_bar='clk',MLW_ctl='ctl',MLW_d='d',ML_flag1='flag'),
 dict(MLW_q='q',MLW_lo='lo',MLW_n='n',MLW_inv='inv'))
# The western bank takes the first five returns. Use the same bit
# numbering as ml_latches even though physical row order is reversed.
ml_west={'MLWY','MLYK','MLYN','MLYF','MLYI','MLYJ','MLYP','MLYQ'}|{f'MLY{i}{v}' for i in range(1,6) for v in 'ABL'}
ml_ids-=ml_west
sv+=render('ml_west_latches',ml_west,
 'input wire inv,ctl,input wire [4:0] d,output wire strobe,output wire [4:0] q,qn,output wire all_high,hold_west,inhibit_west',
 dict(MLW_inv='inv',ML_ctl='ctl') |
 {pin[f'MLY{i}L','d']:f'd[{i-1}]' for i in range(1,6)},
 dict(MLW_y='strobe',MLY_all='all_high',MLB6_west='hold_west',MLBI_w='inhibit_west') | {pin[f'MLY{i}L',p]:f'{v}[{i-1}]' for i in range(1,6)
                         for p,v in [('hi','q'),('lo','qn')]})
ml_bottom={'MLTR','MLTY','MLTN'}
ml_ids-=ml_bottom
sv+=render('ml_bottom',ml_bottom,
 'input wire clk,ctl,e,s,output wire n,d,q,lo',
 dict(MK_bar='clk',ML_ctl='ctl',MLT_e='e',MLU_s='s'),
 dict(MLT_n='n',MLT_d='d',MLT_q='q',MLT_lo='lo'))
ml_extension={f'MLG{i}{suffix}' for i in range(1,5) for suffix in 'RAY'}
ml_ids-=ml_extension
sv+=render('ml_extension',ml_extension,
 'input wire clk,ctl,first,l,r,input wire [3:0] parallel,output wire [3:0] q,qn,d',
 dict(MLA_clock='clk',MLA_ctl='ctl',MLA6_q='first',MLA_left='l',MLA_right='r')|
 {pin[f'MLG{i}A','in4']:f'parallel[{i-1}]' for i in range(1,5)},
 {pin[f'MLG{i}R',p]:f'{v}[{i-1}]' for i in range(1,5) for p,v in [('hi','q'),('lo','qn'),('d','d')]})
ml_b4={'MLB4R','MLBH','MLBI','MLBJ','MLBK'}
ml_ids-=ml_b4
sv+=render('ml_b4',ml_b4,
 'input wire clk,ctl,p,side,u,west,n6,r,output wire aux,lo,h,i_n,j_n,w5',
 dict(MLB_clock='clk',MLB_ctl='ctl',MLB1_p='p',MLB1_side='side',MLJ_u='u',MLBI_w='west',MLB6_n='n6',MLJ_r='r'),
 dict(MLB1_aux='aux',MLB4_lo='lo',MLJ_h='h',MLBI_n='i_n',MLBJ_n='j_n',MLB5_west='w5'))
ml_b2={'MLB2R'}|{'MLB2'+key for key in 'UVWXYZ'}
ml_ids-=ml_b2
sv+=render('ml_b2',ml_b2,
 'input wire clk,ctl,a,b,g,lo4,r,aux,shared_b,output wire side,lo,top,u,v,x,y,d',
 dict(MLB_clock='clk',MLB_ctl='ctl',MLJ_a='a',MLJ_b='b',MLJ_g='g',MLB4_lo='lo4',MLJ_r='r',MLB1_aux='aux',MLB0_b='shared_b'),
 dict(MLB1_side='side',MLB2_lo='lo',MLB1_top='top',MLB2_u3='u',MLB2_v3='v',MLB2_x='x',MLB2_y='y',MLB2_d='d'))
ml_lower={'MLB1L','MLB1P','MLB1S'}
ml_ids-=ml_lower
sv+=render('ml_lower',ml_lower,
 'input wire side,b,aux,shared_b,output wire bottom,s,p',
 dict(MLB1_side='side',MLJ_b='b',MLB1_aux='aux',MLB0_b='shared_b'),
 dict(MLB1_bottom='bottom',MLB1_s='s',MLB1_p='p'))
ml_b1={'MLB1R','MLB1N','MLB1T','MLB1F'}
ml_ids-=ml_b1
sv+=render('ml_b1',ml_b1,
 'input wire clk,ctl,top,bottom,west,fourth,shared_b,r,output wire a,b,n4,n3,d',
 dict(MLB_clock='clk',MLB_ctl='ctl',MLB1_top='top',MLB1_bottom='bottom',MLB6_west='west',
      MLB1_fourth='fourth',MLB0_b='shared_b',MLJ_r='r'),
 dict(MLJ_a='a',MLJ_b='b',MLB1_n4='n4',MLB1_n3='n3',MLB1_d='d'))
ml_ids-={'MLNC','MLNY'}
sv+=render('ml_mj_control',{'MLNC','MLNY'},
 'input wire q6n,l1,top,l3,output wire ctl_n,ctl',
 dict(MH6_qn='q6n',MLJ_l1='l1',MLJ_top='top',MLJ_l3='l3'),dict(MLNC_n='ctl_n',MJ_ctl='ctl'))
ml_ids.remove('MLB6')
sv+=render('ml_mj_tap',{'MLB6'},
 'input wire src,mid,west,output wire n',
 dict(MH_src='src',MLB6_mid='mid',MLB6_west='west'),dict(MLB6_n='n'))
ml_selectors={f'MLS{i}{suffix}' for i in range(1,4) for suffix in 'AY'}
ml_ids-=ml_selectors
sv+=render('ml_selectors',ml_selectors,
 'input wire [3:0] data,input wire [1:0] common,final_sel,output wire first,second,result',
 dict(MLS1_left='data[0]',MLS1_odd='data[1]',MLS2_left='data[2]',MLS2_odd='data[3]',
      MLS_right='common[0]',MLS_even='common[1]',MLS3_right='final_sel[0]',MLS3_even='final_sel[1]'),
 dict(MLS1_q='first',MLS2_q='second',MLS3_q='result'))
ml_he={'MLHE'+k+s for k in 'RFT' for s in 'IY'}
ml_ids-=ml_he
sv+=render('ml_he',ml_he,'input wire r,f,t,output wire [2:0] first,second',
 dict(MLH57_out='r',MLH21_out='f',IO27_RX='t'),
 {'MLHE'+k+s:port+'['+str(i)+']' for i,k in enumerate('RFT') for s,port in [('_n','first'),('_out','second')]})
ml_hedges={'MLH57','MLH21'}|{'MLH'+k+s for k in ('57','21') for s in 'IY'}
ml_ids-=ml_hedges
sv+=render('ml_hedges',ml_hedges,'input wire q5,n7,q2,n1,output wire rise57_n,rise21_n',
 dict(MH5_q='q5',MH7_qn='n7',MH2_q='q2',MH1_qn='n1'),
 dict(MLH57_out='rise57_n',MLH21_out='rise21_n'))
ml_hreturn={'MLH9G','MLH9T','MLH9L'}|{'MLH9'+k+s for k in 'TL' for s in 'IY'}
ml_ids-=ml_hreturn
sv+=render('ml_hreturn',ml_hreturn,'input wire d3,q9,zero,nzero,output wire off,nonempty,empty',
 dict(MH3_d='d3',MLH9_q='q9',MLBI_w='zero',MLB6_west='nzero'),
 dict(MLH9_off='off',MLH9_busy='nonempty',MLH9_idle='empty'))
ml_ri={f'MLRI{i}' for i in range(1,8)}
ml_ids-=ml_ri
boot_pairs={f'MLRO{i}{stage}' for i in range(1,8) for stage in 'AB'}
ml_ids-=boot_pairs
sv+=render('ml_boot_pairs',boot_pairs,
 'input wire [6:0] feed,output wire [6:0] upper,lower',
 {f'MLRI{i}_out':f'feed[{i-1}]' for i in range(1,8)},
 {f'MLRO{i}_{arm}':f'{arm}[{i-1}]' for i in range(1,7) for arm in ('upper','lower')}|
 dict(MLHF_armA='upper[6]',MLHF_armB='lower[6]'))
# Memory edge switches are a separate pass network, outside the
# complementary CMOS gate inventory. Keep both active-level trials.
sv+='module boot_side #(parameter ACTIVE_HIGH=1)(input wire arm_a,arm_b,input wire [63:0] west,east,output wire [63:0] common);\n'
sv+='wire a=ACTIVE_HIGH ? arm_a : ~arm_a, b=ACTIVE_HIGH ? arm_b : ~arm_b;\n'
for i,r in enumerate(_mem['boot_switches']):
 assert int(r['pair'])==i and (r['upper'],r['lower'])==('MLHF_armA','MLHF_armB')
 for leg,control in [('west','a'),('east','b')]:
  sv+=f"tranif1 {r['cell']}_{leg}(common[{i}],{leg}[{i}],{control});\n"
sv+='endmodule\n'
# Trial page polarity and half select. Keep one decoder per plane,
# even when the independently measured layouts happen to coincide.
row_choices=_mem['boot_rows']
row_sources={f'MLY{i}_hi':f'latch_hi[{i-3}]' for i in range(3,6)}
row_sources['ML6_qn']='count_lo'
entry_order=[row_sources[r['net']] for r in _mem['boot_entries']]
assert sorted(entry_order)==sorted(row_sources.values())
sv+='module boot_rows(input wire [2:0] latch_hi,input wire count_lo,output wire [127:0] active);\n'
sv+='wire [3:0] approach={'+','.join(entry_order)+'};\n'
# Functional trial only. The six channel contacts per body do not
# establish a device-level layout. Keep these out of the physical ledger.
bodies=_mem['boot_row_bodies']
assert len(bodies)==5 and not bodies[0]['source']
sv+='supply1 vp; supply0 vn; wire [7:0] rails;\n'
for i,r in enumerate(bodies[1:]):
 assert row_sources[r['source']]==entry_order[i]
 west,east=(int(r['westRail']),int(r['eastRail'])) if i<3 else (7,6)
 for arm,target,feed in [('east',east,f'approach[{3-i}]'),('west',west,f'rails[{east}]')]:
  sv+=f'pmos trial{i}_{arm}_p(rails[{target}],vp,{feed}); nmos trial{i}_{arm}_n(rails[{target}],vn,{feed});\n'
for i in range(64):
 group=row_choices[i*3:i*3+3]
 assert [(int(r['plane']),int(r['strip']),int(r['pair'])) for r in group]==[(i//8,i%8,j) for j in range(3)]
 terms=[f"rails[{r['rail']}]" for r in group]
 sv+=f"wire strip{i}="+' & '.join(terms)+';\n'
 sv+=f"assign active[{2*i}]=strip{i} & rails[6]; assign active[{2*i+1}]=strip{i} & rails[7];\n"
sv+='endmodule\n'
# Trial positive-level decoder. Derive each input from the photographed
# contact choices, independently of the testbench's address arithmetic.
turns={int(t['rail']):t for t in _mem['boot_turns']}
drivers={r['net']:r for r in _mem['boot_drivers']}
def boot_pin(rail):
 r=turns[rail]
 name=f"MLRO{r['body']}_{r['arm']}"
 assert all(drivers[name]['exit'+k]==r['contact'+k] for k in ('X','Y'))
 return f"{r['arm']}[{int(r['body'])-1}]"
contacts=_mem['rom_groups']
inner=[r for r in _mem['rom_select'] if r['array']=='BOOT']
sv+='module boot_decoder(input wire [5:0] upper,lower,input wire [63:0] common,output wire [63:0] enable,output wire selected);\n'
for g in range(8):
 group=[r for r in contacts if r['group']==f'BOOT{g}']
 outer=[]
 for j in (0,2,4):
  candidates=group[j:j+2]
  best=max(candidates,key=lambda r:float(r['ncc']))
  assert best==max(candidates,key=lambda r:float(r['ncc20']))
  outer.append(int(best['rail']))
 for r in inner[g*8:g*8+8]:
  # The northern stripe in each pair has the smaller image y.
  levels=[]
  for bit in (3,2,1):
   assert int(r[f'y{bit}1'])<int(r[f'y{bit}0'])
   levels.append(13-2*bit+int(float(r[f'score{bit}0'])>float(r[f'score{bit}1'])))
  sv+=f"assign enable[{r['pair']}] = "+" & ".join(boot_pin(k) for k in outer+levels)+";\n"
sv+='assign selected=|(enable & common);\nendmodule\n'
sv+=render('ml_ri',ml_ri,'input wire [6:0] feed,output wire [6:0] inverted',
 {pin[f'MLRI{i}','in1']:f'feed[{i-1}]' for i in range(1,8)},
 {f'MLRI{i}_out':f'inverted[{i-1}]' for i in range(1,8)})
rib={f'RIB{i}' for i in range(1,6)}
sv+=render('sm_c_driver',{'RCKCN','RCKCA'},'input wire [2:0] d,output wire middle,y',
           {f'RCK_c{i+1}':f'd[{i}]' for i in range(3)},dict(RCK_cn='middle',RCK_gate3='y'))
sv+=render('sm_clock_gate',{'RCKA'},'input wire a,b,c,output wire y',
           dict(RCK_gate1='a',RCK_gate2='b',RCK_gate3='c'),dict(RCK_input='y'))
sv+=render('northern_clock',{'RCKI','RCKY'},'input wire src,output wire middle,buffered',
           dict(RCK_input='src'),dict(RCK_mid='middle',PL_clock='buffered'))
sv+=render('ri_drivers',{f'RBI{i}' for i in range(1,5)},'input wire [3:0] d,output wire [3:0] q',
 {f'RBI{i}_in':f'd[{i-1}]' for i in range(1,5)},
 {f'RIB{i}_dataB':f'q[{i-1}]' for i in range(1,5)})
sv+=render('ri_bank',rib,'input wire top,base,input wire [4:0] b,c,output wire [4:0] result',
 {'RIB_top':'top','RIB_base':'base'}|{pin[f'RIB{i}',port]:f'{arg}[{i-1}]' for i in range(1,6) for port,arg in [('in2','b'),('in3','c')]},
 {f'RIB{i}_n':f'result[{i-1}]' for i in range(1,6)})
ml_rc={'MLRCN','MLRCY'}
ml_ids-=ml_rc
sv+=render('ml_bank_control',ml_rc,'input wire d6,side,output wire bank_l,bank_r',
 dict(MH6_d='d6',MLHB_lower='side'),dict(WY_ROM_L='bank_l',WY_ROM_R='bank_r'))
ml_hf={'MLHFN','MLHFY','MLHFI','MLHRI'}
ml_ids-=ml_hf
sv+=render('ml_hf',ml_hf,'input wire n7,west,output wire nand_n,result,rom_bus,restored',
 dict(WY_N7='n7',MLHBR_and='west'),dict(MLHF_n='nand_n',MLHF_out='result',MLHF_bus='rom_bus',MLHF_return='restored'))
ml_hb={'MLHBRN','MLHBRY','MLHBUN','MLHBUY'}
ml_ids-=ml_hb
sv+=render('ml_hb',ml_hb,'input wire by_sel,x,side,output wire nand_n,west,nor_n,result',
 dict(MLB6_track='by_sel',MB_x='x',MLHB_lower='side'),
 dict(MLHBR_n='nand_n',MLHBR_and='west',MLHBU_n='nor_n',MLHBU_out='result'))
ml_har={'MLHARN','MLHARY'}
ml_ids-=ml_har
sv+=render('ml_har',ml_har,'input wire az_sel,side,output wire mid,result',
 dict(MLHA_lower='az_sel',MLHB_lower='side'),dict(MLHAR_n='mid',MLHAR_out='result'))
ml_hd={'MLHDT','MLHDV'}
ml_ids-=ml_hd
sv+=render('ml_hd',ml_hd,'input wire common,t,v,output wire north,west',
 dict(MLHD_common='common',MLHT_data='t',MLHV_data='v'),dict(MLHD_t='north',MLHD_v='west'))
ml_tv={'MLHTA','MLHTY','MLHVA','MLHVY'}
ml_ids-=ml_tv
sv+=render('ml_tv',ml_tv,'input wire arm,sel,hz,far_w,inv,t,v,output wire yt,yv',
 dict(MLHAR_out='arm',MLHZ_e='sel',MLHZ_out='hz',MLHZ_f='far_w',MLHZ_w='inv',MLHT_data='t',MLHV_data='v'),
 dict(MLHT_out='yt',MLHV_out='yv'))
ml_hs={'MLHSA','MLHSB','MLHSI'}
ml_ids-=ml_hs
sv+=render('ml_hs',ml_hs,'input wire side,az,sel,output wire as_n,az_n,inv',
 dict(MLHB_lower='side',MLHA_lower='az',MLHZ_e='sel'),
 dict(MLHS_as_n='as_n',MLHS_az_n='az_n',MLHZ_w='inv'))
ml_hz={'MLHZA','MLHZY'}
ml_ids-=ml_hz
sv+=render('ml_hz',ml_hz,'input wire east,empty,west,far_w,output wire mid,result',
 dict(MLHZ_e='east',MLH9_idle='empty',MLHZ_w='west',MLHZ_f='far_w'),
 dict(MLHZ_n='mid',MLHZ_out='result'))
ml_hr={'MLHRN','MLHRY'}
ml_ids-=ml_hr
sv+=render('ml_hr',ml_hr,'input wire mb_y,nonempty,output wire nor_n,approach',
 dict(MB_y='mb_y',MLH9_busy='nonempty'),dict(MLHR_n='nor_n',WY_N7='approach'))
ml_hdecode={'MLH'+bank+gate for bank in 'AB' for gate in ('T','L','TI','LI','Y','Z')}
ml_ids-=ml_hdecode
sv+=render('ml_hdecode',ml_hdecode,'input wire a,b,zero,nzero,output wire [3:0] lines',
 dict(MLHX_a='a',MLHX_b='b',MLBI_w='zero',MLB6_west='nzero'),
 dict(MLHA_upper='lines[0]',MLHA_lower='lines[1]',MLB6_track='lines[2]',MLHB_lower='lines[3]'))
ml_ids.remove('MLH4O')
sv+=render('ml_h4_feedback',{'MLH4O'},'input wire nzero,hold,q4n,output wire west',
 dict(MLB6_west='nzero',MLJ_1='hold',MH4_qn='q4n'),dict(MH_w='west'))
ml_hphase={'MLH8O','MLHXA','MLHXB'}
ml_ids-=ml_hphase
sv+=render('ml_hphase',ml_hphase,'input wire m0,m1,qual,s4,ns4,either,output wire feed,a,b',
 dict(MLJ_m0='m0',MLJ_m1='m1',MLH8_qual='qual',MLB_t='s4',MLJ_l1='ns4',MLH9_any='either'),
 dict(MLH8_in='feed',MLHX_a='a',MLHX_b='b'))
# Keep the complementary phase generators and all four return buffers
# inside the test boundary. RS4..7 are reflected relative to SI byte order.
sv+=render('ram_core_controls',{'S4S19133','S4S19177','S4S19595','S4S19639',
 'S4SB20090','S4SB20369','S4S20005','S4S20284'},
 'input wire sn1,addr,grant_n,output wire common,t,v,write_t,write_v',
 dict(SN1_in0='sn1',S4S19595_in1='addr',MLHZ_w='grant_n'),
 dict(MLHD_common='common',MLHT_data='t',MLHV_data='v',S4S20005_out='write_t',S4S20284_out='write_v'))
ram_cells={'RRTL0','RRTL1','RRTR0','RRTR1'}|{f'{prefix}{i}' for prefix in ('RS','BPL') for i in range(8)}
sv+=render('ram_io',ram_cells,
 'input wire write_t,write_v,hd_t,hd_v,as_n,az_n,access_t,access_v,rom_l,rom_r,'
 'input wire [7:0] mlv,input wire [3:0] core_d,inout wire [7:0] a,b,'
 'output wire [7:0] companion,si_q,output wire [3:0] core_q',
 dict(S4S20005_out='write_t',S4S20284_out='write_v',MLHD_t='hd_t',MLHD_v='hd_v',
      MLHS_as_n='as_n',MLHS_az_n='az_n',MLHT_out='access_t',MLHV_out='access_v',
      WY_ROM_L='rom_l',WY_ROM_R='rom_r',WY_N7="1'b1") |
 {f'MLV{8-i}_hi':f'mlv[{i}]' for i in range(8)} |
 {f'RAM_e{8+2*i}':f'core_d[{i}]' for i in range(4)},
 {pin[f'BPL{i}',k]:f'{v}[{i}]' for i in range(8) for k,v in [('d','companion'),('out','si_q')]} |
 {f'RAM_e{9+2*i}':f'core_q[{i}]' for i in range(4)},
 inouts={f'RAM{i}_{side}':f'{side.lower()}[{i}]' for i in range(8) for side in 'AB'})
sv+=render('comparator_storage',{'S4E5283','S4E5330','S4E5374'},
 'input wire data,clk,clear,output wire q',
 dict(S4F5532_out='data',S4E5283_in1='clk',S4E5374_control='clear'),dict(S4E5374_out='q'))
ml_south={'MLH8R','MLH9R','MLH8I','MLH9N','MLH9Y'}
ml_ids-=ml_south
sv+=render('ml_south',ml_south,'input wire clk,ctl,q3,feed,output wire [1:0] q,qn,output wire d8,n,either',
 dict(MH46_clk='clk',MH_ctl='ctl',MH3_q='q3',MLH8_in='feed'),
 {f'MLH{i+8}_{s}':f'{s}[{i}]' for i in range(2) for s in ('q','qn')}|
 dict(MLH8_d='d8',MLH9_n='n',MLH9_any='either'))
ml_data=['MLSD'+tag for tag in ('1L','1O','2L','2O')]
ml_decode={'MLSE'+key for key in ('2L','2O','1L','1O','IL','IO','Z')}
ml_ids-=ml_decode
sv+=render('ml_decode',ml_decode,'input wire [5:0] count,input wire side,output wire [3:0] src',
 {f'ML{k}_q':f'count[{i}]' for i,k in enumerate((2,5,1,3,4,6))}|dict(ML2_side='side'),
 {pin[c,'in1']:f'src[{i}]' for i,c in enumerate(ml_data)})
ml_ids-=set(ml_data)
sv+=render('ml_data',set(ml_data),'input wire [3:0] src,output wire [3:0] data',
 {pin[c,'in1']:f'src[{i}]' for i,c in enumerate(ml_data)},
 {pin[c,'out']:f'data[{i}]' for i,c in enumerate(ml_data)})
ml_index={f'MLS{i}{suffix}' for i in (4,5) for suffix in 'AYR'}
ml_ids-=ml_index
sv+=render('ml_index',ml_index,
 'input wire clk,ctl,j1,wr,input wire [1:0] src,output wire [1:0] q,qn,d',
 dict(MLB_clock='clk',MLB_ctl='ctl',MLJ_1='j1',MLS_write='wr',MLS4_input='src[0]',MLS5_input='src[1]'),
 dict(MLS_even='q[0]',MLS_right='qn[0]',MLS3_even='q[1]',MLS3_right='qn[1]',MLS4_d='d[0]',MLS5_d='d[1]'))
ml_ids.remove('MLSW')
sv+=render('ml_write',{'MLSW'},'input wire hold,output wire wr',dict(MLJ_1='hold'),dict(MLS_write='wr'))
ml_terminal={'MLBU'}
ml_ids-=ml_terminal
sv+=render('ml_terminal',ml_terminal,'input wire t,top,f,output wire u',
 dict(MLB_t='t',MLJ_top='top',MLJ_f='f'),dict(MLB2_u='u'))
ml_neighbors={'MLB2','MLB5','MLB5P','MLB5Q','MLB5I'}
ml_ids-=ml_neighbors
sv+=render('ml_neighbors',ml_neighbors,
 'input wire d,u,a,b,n4,output wire n2,n5,hold_e,inhibit',
 dict(MLJ_d='d',MLB2_u='u',MLB5_west='a',MLB5_mid='b',MLB_n4='n4'),
 dict(MLB2_n='n2',MLB5_n='n5',MLB0_a='hold_e',MLB0_b='inhibit'))
ml_b0={'MLB0A','MLB0I'}
ml_ids-=ml_b0
sv+=render('ml_b0',ml_b0,
 'input wire a,e,b,l3,c,z,output wire d',
 dict(MLB0_a='a',MLJ_e='e',MLB0_b='b',MLJ_l3='l3',MLB0_c='c',MLB0_z='z'),
 dict(MLB0_d='d'))
ml_b3={'MLB3A','MLB3I'}
ml_ids-=ml_b3
sv+=render('ml_b3',ml_b3,
 'input wire e,b,a,f,output wire d',
 dict(MLJ_e='e',MLB0_b='b',MLB0_a='a',MLJ_f='f'),dict(MLB3_d='d'))
ml_pair={'MLB0R','MLB3R','MLB4'}
ml_ids-=ml_pair
sv+=render('ml_pair',ml_pair,
 'input wire clk,ctl,d0,d3,t,w,output wire e,l0,f,l3,n4',
 dict(MLB_clock='clk',MLB_ctl='ctl',MLB0_d='d0',MLB3_d='d3',MLB_t='t',MLB4_w='w'),
 dict(MLJ_e='e',MLJ_l0='l0',MLJ_f='f',MLJ_l3='l3',MLB_n4='n4'))
ml_ids.remove('MLHJN')
sv+=render('ml_mj_data',{'MLHJN'},
 'input wire x,dec,output wire d',dict(MJ_x='x',MLJ_dec='dec'),dict(MJ_d='d'))
ml_j_upper={'MLJH','MLJA'}
ml_ids-=ml_j_upper
sv+=render('ml_j_upper',ml_j_upper,
 'input wire top,l3,d,output wire dec_n,dec',
 dict(MLJ_top='top',MLJ_l3='l3',MLJ_d='d'),
 dict(MLJ_dec_n='dec_n',MLJ_dec='dec'))
ml_j_south={'MLJ'+k for k in 'BKOLM'}
ml_ids-=ml_j_south
sv+=render('ml_j_south',ml_j_south,
 'input wire [3:0] l,input wire [1:0] s,input wire [3:1] flag,output wire m0,m1,sum,j2',
 {f'MLJ_l{i}':f'l[{i}]' for i in range(4)}|
 {f'MLJ_s{i}':f's[{i}]' for i in range(2)}|
 {f'ML_flag{i+1}':f'flag[{i}]' for i in range(1,4)},
 dict(MLJ_m0='m0',MLJ_m1='m1',MLJ_sum='sum',MLJ_2='j2'))
ml_j_inputs={'MLJ'+k for k in 'TVUDNPQRWFG'}
ml_ids-=ml_j_inputs
sv+=render('ml_j_inputs',ml_j_inputs,
 'input wire a,b,h,e,f,g,output wire j3,d,c,r,w,j1,u',
 {f'MLJ_{k}':k for k in 'abhefg'},
 dict(MLJ_3='j3',MLJ_d='d',MLJ_c='c',MLJ_r='r',MLJ_w='w',MLJ_1='j1',MLJ_u='u'))
ml_j={'MLJX','MLJY','MLJZ','MLJI'}
ml_ids-=ml_j
sv+=render('ml_j_driver',ml_j,
 'input wire [2:0] gate_in,output wire j,jn',
 {f'MLJ_{i+1}':f'gate_in[{i}]' for i in range(3)},
 dict(MLA4_j='j',MLJ_inv='jn'))
ml_ids.remove('MLFD')
sv+=render('ml_count_gate',{'MLFD'},
 'input wire phase_gate,inhibit,output wire zin',
 dict(MLFO_n='phase_gate',MLB0_b='inhibit'),dict(ML_zin='zin'))
ml_ids.remove('MLFO')
sv+=render('ml_phase_gate',{'MLFO'},
 'input wire o1,o2,fn,output wire y',
 dict(MLA4_o1='o1',MLA4_o2='o2',MLJ_l3='fn'),dict(MLFO_n='y'))
ml_mask={'MLA4O','MLA4J'}
ml_ids-=ml_mask
sv+=render('ml_mask',ml_mask,
 'input wire o1,o2,j,output wire k0,s',
 dict(MLA4_o1='o1',MLA4_o2='o2',MLA4_j='j'),
 dict(MLA4_k0='k0',MLA_s='s'))
ml_link={'MLA4K','MLA4F'}
ml_ids-=ml_link
sv+=render('ml_shift_link',ml_link,
 'input wire q3n,input wire [2:0] k,output wire first,mask_n',
 dict(ML3N_1='q3n')|{f'MLA4_k{i}':f'k[{i}]' for i in range(3)},
 dict(MLA4_first='first',MLA4_mask_n='mask_n'))
sv+=render('ml_parallel',ml_load,
 'input wire clk,ctl,input wire [3:0] data,output wire [3:0] q,qn',
 dict(MLA_clock='clk',MLA_ctl='ctl')|{pin[c,'d']:f'data[{i}]' for i,c in enumerate(ml_load)},
 {pin[c,p]:f'{v}[{i}]' for i,c in enumerate(ml_load) for p,v in [('hi','q'),('lo','qn')]})
ml_x={f'MLX{i}' for i in range(1,6)}
sv+=render('ml_feedback',ml_x,
 'input wire [4:0] qn,input wire [3:0] zero,input wire z1n,output wire [2:0] w,output wire b,x2',
 {f'ML{i+1}_qn':f'qn[{i}]' for i in range(5)}|dict(ML_z1n='z1n')|
 {f'ML_zero{k}':f'zero[{i}]' for i,k in enumerate(('2','3','4',''))},
 {f'ML{k}N_4':f'w[{i}]' for i,k in enumerate(('1','3',''))}|dict(MLB_w='b',ML2_return='x2'))
ml_control={c for c in ml_ids if c.startswith('MLC') or c=='ML2N'}
sv+=render('ml_control',ml_control,
 'input wire [3:0] flags,input wire south,z1,x2,output wire [1:0] select,output wire d2',
 {f'ML_flag{i+1}':f'flags[{i}]' for i in range(4)}|dict(MC1_south='south',ML_z1='z1',ML2_return='x2'),
 dict(MLN_2='select[0]',MLN_3='select[1]',ML2_d='d2'))
ml_six={c for c in ml_ids if c.startswith('ML6') or c=='MLX6'}
sv+=render('ml_six',ml_six,
 'input wire clk,ctl,a,input wire [1:0] select,input wire [4:0] lower,input wire z1,output wire q,qn,d,zero,w',
 dict(MK_d='clk',ML_ctl='ctl',ML6N_1='a',MLN_2='select[0]',MLN_3='select[1]',ML_z1='z1')|
 {f'ML{i+1}_q':f'lower[{i}]' for i in range(5)},
 dict(ML6_q='q',ML6_qn='qn',ML6_d='d',ML_zero6='zero',ML_west='w'))
sv+=render('ml_bank',ml_ids-ml_x-ml_control-ml_six,
 'input wire clk,ctl,d2,b,zin,input wire [2:0] a,w,input wire [1:0] select,output wire [4:0] q,qn,d,output wire [3:0] zero,output wire z1,z1n',
 dict(MK_d='clk',ML_ctl='ctl',ML2_d='d2',MLB_w='b',ML_zin='zin',MLN_2='select[0]',MLN_3='select[1]')|
 {f'ML{k}N_{pin}':f'{bus}[{i}]' for i,k in enumerate(('1','3','')) for pin,bus in [(1,'a'),(4,'w')]},
 {f'ML{i+1}_{s}':f'{s}[{i}]' for i in range(5) for s in ('q','qn','d')}|
 dict(ML_z1='z1',ML_z1n='z1n')|{f'ML_zero{k}':f'zero[{i}]' for i,k in enumerate(('2','3','4',''))})
sv+=storage('mj_partial',('MJR',),'MJ_clock',('MJ',))
sv+=render('mj_gates',('MJ',),
 'input wire ctl,q6,s,upper,output wire aux,src,x',
 dict(MH_ctl='ctl',MH6_q='q6',MJR_s='s',MJR_upper_control='upper'),
 dict(MJ_aux='aux',MH_src='src',MJ_x='x'))
sv+=storage('mb_partial',('MBR',),'MB_clock',('MB',))
sv+=render('mb_buffers',('MB',),
 'input wire feed,s,upper,output wire clk,y,x,copied',
 dict(MB_feed='feed',MBR_s='s',MBR_upper_control='upper'),
 dict(MB_clock='clk',MB_y='y',MB_x='x',MB_copy='copied'))
sv+=storage('north_partial',('EE','EM','EW'),'north_clock',
            ('EE1','EE2','EE3','EM1','EM2','EM3','EM4','EE0','EM0','EW0','EW1'))
ph_keys=('PH4','PH5','PH3','PH2','PH1')
sv+=storage('ph_partial',tuple(k+'R' for k in ph_keys),'PH_clock',ph_keys)
sv+=render('phm_clocks',('PHMI','PHMJ','PHMCI','PHMCJ'),
 'input wire common_in,output wire middle_clk,pj_clk',dict(PL_clock='common_in'),
 dict(PHM_clock='middle_clk',PJ_clock='pj_clk'))
phm=('PHM3','PHM4','PHM5')
sv+=render('phm_alts',tuple(k+'X' for k in phm),
 'input wire [2:0] upper,output wire [2:0] alt',
 {k+'R_upper_control':f'upper[{j}]' for j,k in enumerate(phm)},
 {k+'_alt':f'alt[{j}]' for j,k in enumerate(phm)})
for k in phm:
 sv+=storage(k.lower()+'_partial',(k+'R',),'PHM_clock',(k,))
for k in ('PHV','PHU'):
 sv+=storage(k.lower()+'_partial',(k+'R',),'PJ_clock',(k,))
(root/'reconstruction/switches.sv').write_text('// Generated from devices.csv. U1 remains external. Positive local edges assumed.\n'+sv)
