`timescale 1ns/1ps
//==============================================================================
// shift_add_multiplier_4bit.v
// Combinational 4x4 unsigned shift-and-add multiplier (no FSM, no clock).
//
// For every bit i of the multiplier: if multiplier[i] is 1, add the
// multiplicand shifted left by i positions into the running sum.
// The loop is fully unrolled by the synthesis/simulation tools into
// four conditional shift-and-add steps.
//==============================================================================
module shift_add_multiplier_4bit (
    input      [3:0] multiplicand,
    input      [3:0] multiplier,
    output reg [7:0] product
);
    integer   i;
    reg [7:0] acc;       // running sum
    reg [7:0] shifted;   // multiplicand << i

    always @(*) begin
        acc     = 8'd0;
        shifted = {4'b0000, multiplicand};
        for (i = 0; i < 4; i = i + 1) begin
            if (multiplier[i])
                acc = acc + shifted;
            shifted = shifted << 1;
        end
        product = acc;
    end
endmodule
