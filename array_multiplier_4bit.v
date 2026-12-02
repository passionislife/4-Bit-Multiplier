`timescale 1ns/1ps
//==============================================================================
// array_multiplier_4bit.v
// Structural 4x4 unsigned array multiplier -> 8-bit product.
//
//   1) 16 AND gates form the partial products   pp_i[j] = a[j] & b[i]
//   2) Three 4-bit ripple carry adders add the shifted partial-product rows
//
//                          a3   a2   a1   a0
//                     x    b3   b2   b1   b0
//                     ------------------------
//   row 0 (pp0)             a3b0 a2b0 a1b0 a0b0
//   row 1 (pp1)        a3b1 a2b1 a1b1 a0b1
//   row 2 (pp2)   a3b2 a2b2 a1b2 a0b2
//   row 3 (pp3) a3b3 a2b3 a1b3 a0b3
//
// Each adder stage takes the previous stage's result shifted right by one
// (bit 0 of every stage is already a final product bit) and adds the next row.
//==============================================================================
module array_multiplier_4bit (
    input  [3:0] a,         // multiplicand
    input  [3:0] b,         // multiplier
    output [7:0] product    // 8-bit product
);
    // ---- partial products ---------------------------------------------------
    wire [3:0] pp0, pp1, pp2, pp3;

    and (pp0[0], a[0], b[0]);  and (pp0[1], a[1], b[0]);
    and (pp0[2], a[2], b[0]);  and (pp0[3], a[3], b[0]);

    and (pp1[0], a[0], b[1]);  and (pp1[1], a[1], b[1]);
    and (pp1[2], a[2], b[1]);  and (pp1[3], a[3], b[1]);

    and (pp2[0], a[0], b[2]);  and (pp2[1], a[1], b[2]);
    and (pp2[2], a[2], b[2]);  and (pp2[3], a[3], b[2]);

    and (pp3[0], a[0], b[3]);  and (pp3[1], a[1], b[3]);
    and (pp3[2], a[2], b[3]);  and (pp3[3], a[3], b[3]);

    // ---- adder stages -------------------------------------------------------
    wire [3:0] sum1, sum2, sum3;
    wire       c1,   c2,   c3;

    // Stage 1 : (pp0 >> 1) + pp1
    ripple_carry_adder_4bit rca1 (
        .a   ({1'b0, pp0[3], pp0[2], pp0[1]}),
        .b   (pp1),
        .cin (1'b0),
        .sum (sum1),
        .cout(c1)
    );

    // Stage 2 : (stage 1 result >> 1) + pp2
    ripple_carry_adder_4bit rca2 (
        .a   ({c1, sum1[3], sum1[2], sum1[1]}),
        .b   (pp2),
        .cin (1'b0),
        .sum (sum2),
        .cout(c2)
    );

    // Stage 3 : (stage 2 result >> 1) + pp3
    ripple_carry_adder_4bit rca3 (
        .a   ({c2, sum2[3], sum2[2], sum2[1]}),
        .b   (pp3),
        .cin (1'b0),
        .sum (sum3),
        .cout(c3)
    );

    // ---- product bits -------------------------------------------------------
    assign product[0] = pp0[0];
    assign product[1] = sum1[0];
    assign product[2] = sum2[0];
    assign product[3] = sum3[0];
    assign product[4] = sum3[1];
    assign product[5] = sum3[2];
    assign product[6] = sum3[3];
    assign product[7] = c3;
endmodule
