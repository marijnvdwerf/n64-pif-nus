// Provisional logic. Ports are named after physical tracks, not chip pins.
module column02(
 input wire s4,s5,s6,s7,u963,u985,u1007,u1033,u1056,u1077,u1100,u1126,u1147,u1172,
 output wire g69,g08,g36,g11
);
 // G01-G11. Only g08 is seen crossing the lower rail.
 wire upper_a = (u963 & u1033 & u1077 & u1147) | (u1007 & u1056);
 wire upper_b = s7 | (u1007 & u1077);
 assign g08 = (u1126 & upper_a) | (u1172 & upper_b);
 assign g11 = ~g08;

 // G12-G36.
 wire middle_a = (u1126 | u985) & s7 & u1033 & u1077;
 wire middle_b = ((u1033 & u1077 & s6) | (u1056 & s7)) & u1100 & u963;
 wire middle_c = (u985 | (u1033 & u1172)) & u1056 & s6;
 wire middle_d = u1007 & (u985 | u1147);
 assign g36 = ~((u1172 & (middle_a | middle_b)) | (u1126 & (middle_c | middle_d)));

 // G37-G69. The lower branch feeds G55 from below via G68.
 wire left_a = ((u1007 | (u963 & s7)) & u1077) | (u985 & u1056 & s7);
 wire left_b = (u1007 & u963) | (u1033 & u1056 & s7);
 wire first = ((left_b & u1126) | (u1100 & left_a)) & s4 & u1172;
 wire right_a = (u985 | (u1126 & u1172)) & u1077 & s6;
 wire right_b = (u963 & u1056) | (u985 & s7);
 wire right_c = u1147 | (s6 & u1056);
 wire second = ((right_a | (u1147 & right_b)) & u1033) | (right_c & u1100);
 assign g69 = ~(first | (s5 & second));
endmodule
