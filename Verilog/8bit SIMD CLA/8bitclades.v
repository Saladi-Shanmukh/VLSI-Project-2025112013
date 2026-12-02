`timescale 1ns/1ps

// 4-bit Carry Look-Ahead Adder (combinational, grouped look-ahead).
// p_i = a_i ^ b_i ; g_i = a_i & b_i ; c_{i+1} = g_i | p_i c_i ; s_i = p_i ^ c_i
module cla4
(
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,    // c0
    output wire [3:0] sum,
    output wire       cout    // c4
);
    // P/G block
    wire [3:0] p = a ^ b;
    wire [3:0] g = a & b;

    // Carry look-ahead block
    wire c0 = cin;
    wire c1 = g[0] | (p[0] & c0);
    wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c0);

    wire G32 = g[3] | (p[3] & g[2]);   // group generate (bits 3:2)
    wire P32 = p[3] & p[2];            // group propagate (bits 3:2)

    wire c3 = g[2] | (p[2] & c2);
    wire c4 = G32  | (P32 & c2);

    // Sum block
    assign sum[0] = p[0] ^ c0;
    assign sum[1] = p[1] ^ c1;
    assign sum[2] = p[2] ^ c2;
    assign sum[3] = p[3] ^ c3;
    assign cout   = c4;
endmodule

// Carry-gating cell for SIMD: c_out = c_in & ~simd_mode
//   simd_mode = 0 -> carry passes (8-bit mode)
//   simd_mode = 1 -> carry forced to 0 (dual 4-bit mode)
module carry_gate
(
    input  wire c_in,
    input  wire simd_mode,
    output wire c_out
);
    assign c_out = c_in & ~simd_mode;
endmodule

// SIMD-reconfigurable 8-bit adder (combinational), two cla4 instances.
//   simd_mode = 0 : one 8-bit add   {cout, sum} = a + b + cin
//   simd_mode = 1 : two 4-bit adds  {cout_lo, sum[3:0]} = a[3:0]+b[3:0]+cin
//                                   {cout,    sum[7:4]} = a[7:4]+b[7:4]+0
module simd_add8
(
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    input  wire       simd_mode,
    output wire [7:0] sum,
    output wire       cout_lo,   // carry out of CLA0 (ungated, visible in dual mode)
    output wire       cout       // carry out of CLA1
);
    wire c_mid;   // gated carry into CLA1

    cla4 u_cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),
                 .sum(sum[3:0]), .cout(cout_lo));

    carry_gate u_gate (.c_in(cout_lo), .simd_mode(simd_mode), .c_out(c_mid));

    cla4 u_cla1 (.a(a[7:4]), .b(b[7:4]), .cin(c_mid),
                 .sum(sum[7:4]), .cout(cout));
endmodule

// Baseline 8-bit CLA pair: CLA0 cout wired directly to CLA1 cin (no gating).
// Used for the Part II delay/power penalty comparison.
module baseline_add8
(
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    output wire [7:0] sum,
    output wire       cout
);
    wire c_mid;
    cla4 u_cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),   .sum(sum[3:0]), .cout(c_mid));
    cla4 u_cla1 (.a(a[7:4]), .b(b[7:4]), .cin(c_mid), .sum(sum[7:4]), .cout(cout));
endmodule
