`timescale 1ns/1ps
//==============================================================================
// full_adder.v
// 1-bit full adder built from gate primitives.
//   sum  = a ^ b ^ cin
//   cout = (a & b) | ((a ^ b) & cin)
//==============================================================================
module full_adder (
    input  a,
    input  b,
    input  cin,
    output sum,
    output cout
);
    wire axb;       // a XOR b
    wire ab;        // a AND b
    wire axb_cin;   // (a XOR b) AND cin

    xor (axb,     a,   b);
    xor (sum,     axb, cin);
    and (ab,      a,   b);
    and (axb_cin, axb, cin);
    or  (cout,    ab,  axb_cin);
endmodule
