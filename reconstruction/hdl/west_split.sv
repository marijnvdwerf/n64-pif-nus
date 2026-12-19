// Column 01 alternative after the column 02 west-track survey.
// PIF-NUS column hypothesis. Track numbers are local X positions.
// Vector index 0 is B1, bit 5 is B6. Select pairs may be driven independently.
module west_split_logic(
    input wire [5:0] ext,
    input wire s612, s635, s658, s681, s705, s728,
    input wire u963, u985, u1007, u1056,
    input wire u1077, u1100, u1147, u1172, u1126, u1033,
    input wire [2:0] q,
    output wire [5:0] tap,
    output wire d1, d3, out_p, out_n
);
    wire [5:0] selected =
        {3{s612, s635}} &
        {s681, s681, s658, s658, s681, s681} &
        {{2{s705}}, {4{s728}}};
    assign tap = selected & {6{q[1]}};
    assign d1 = |(selected & ~ext);

    wire set3 = u963 & u1126 & u1033 & u1056;
    wire keep3 = ((u1007 | u1100) & u1077) | (u1100 & u985)
               | (u1033 & u1056 & u985);
    assign d3 = u1147 & (set3 | (q[2] & keep3));
    assign out_p = (q[0] ? u1172 : u1147) & ~u1126 & ~u985 & ~u1077;
    assign out_n = ~out_p;
endmodule

// Each set bit reverses one register's preferred edge, indexed C3:C2:C1.
// The mask is a static model choice. It does not add a gate to the clock tree.
module west_split #(
    parameter [2:0] REVERSE_EDGE = 3'b000
) (
    input wire clk, ctl, d2,
    input wire [5:0] ext,
    input wire s612, s635, s658, s681, s705, s728,
    input wire u963, u985, u1007, u1056,
    input wire u1077, u1100, u1147, u1172, u1126, u1033,
    output wire [5:0] tap,
    output wire out_p, out_n,
    output wire [2:0] q
);
    wire d1, d3;
    wire [2:0] data_in = {d3, d2, d1};
    localparam [2:0] RISING = 3'b100 ^ REVERSE_EDGE;
    west_split_logic logic_cone(.*);
    // I2 inverts the clock for C1 and C2. Low ctl clears all three.
    genvar i;
    generate for (i = 0; i < 3; i = i + 1) begin : stage
        reg state;
        assign q[i] = state;
        if (RISING[i]) begin : rising_edge
            always @(posedge clk or negedge ctl)
                if (!ctl) state <= 1'b0;
                else state <= data_in[i];
        end else begin : falling_edge
            always @(negedge clk or negedge ctl)
                if (!ctl) state <= 1'b0;
                else state <= data_in[i];
        end
    end endgenerate
endmodule
