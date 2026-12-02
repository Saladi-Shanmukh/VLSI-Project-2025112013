`timescale 1ns/1ps

// 4-bit Carry Look-Ahead Adder (combinational, grouped look-ahead).
// p_i = a_i ^ b_i ; g_i = a_i & b_i ; c_{i+1} = g_i | p_i c_i ; s_i = p_i ^ c_i


module cla4
(
    input  wire [3:0]   a,
    input  wire [3:0]   b,
    input  wire         cin,    
    output wire [3:0]   sum,
    output wire         cout   
);


    // P/G block (Propagate/Generate)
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
