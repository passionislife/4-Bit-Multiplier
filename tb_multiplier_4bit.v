`timescale 1ns/1ps
//==============================================================================
// tb_multiplier_4bit.v
// Self-checking testbench for both 4-bit multipliers.
//
//   Phase 1 : 10 directed vectors (printed as a table, easy to read in GTKWave)
//   Phase 2 : exhaustive sweep of all 16 x 16 = 256 input combinations
//
// Every vector is held for 10 ns. The reference result is simply a * b.
// A VCD file is written to build/multiplier_4bit.vcd for GTKWave.
//==============================================================================
module tb_multiplier_4bit;

    // ---- stimulus and DUT outputs ------------------------------------------
    reg  [3:0] a, b;
    wire [7:0] p_array;     // output of the structural array multiplier
    wire [7:0] p_shift;     // output of the shift-and-add multiplier

    // ---- reference model and check flags (visible in the waveform) ---------
    wire [7:0] expected = a * b;
    wire       array_ok = (p_array === expected);
    wire       shift_ok = (p_shift === expected);

    // ---- devices under test --------------------------------------------------
    array_multiplier_4bit     uut_array (.a(a), .b(b), .product(p_array));
    shift_add_multiplier_4bit uut_shift (.multiplicand(a), .multiplier(b),
                                         .product(p_shift));

    // ---- bookkeeping ----------------------------------------------------------
    integer i, j;
    integer total, err_array, err_shift;

    // Apply one vector, wait 10 ns, then check both multipliers.
    task apply_vector;
        input [3:0] x;
        input [3:0] y;
        input       show;   // 1 = print a table row for this vector
        begin
            a = x;
            b = y;
            #10;
            total = total + 1;

            if (!array_ok) begin
                err_array = err_array + 1;
                $display("  [FAIL][array] %0d x %0d : got %0d, expected %0d",
                         x, y, p_array, expected);
            end
            if (!shift_ok) begin
                err_shift = err_shift + 1;
                $display("  [FAIL][shift] %0d x %0d : got %0d, expected %0d",
                         x, y, p_shift, expected);
            end

            if (show)
                $display("  %8d | %2d x %2d |   %3d    |  %3d  |    %3d    | %s",
                         $time, x, y, expected, p_array, p_shift,
                         (array_ok && shift_ok) ? "PASS" : "FAIL");
        end
    endtask

    // ---- main test sequence ---------------------------------------------------
    initial begin
        a = 4'd0;
        b = 4'd0;
        total     = 0;
        err_array = 0;
        err_shift = 0;

        $dumpfile("build/multiplier_4bit.vcd");
        $dumpvars(0, tb_multiplier_4bit);

        $display("======================================================================");
        $display("  4-Bit Multiplier Testbench : array multiplier vs shift-and-add");
        $display("======================================================================");
        $display("  Phase 1 : directed vectors");
        $display("  Time(ns) |   A x  B | Expected | Array | Shift-Add | Result");
        $display("  ---------+----------+----------+-------+-----------+-------");

        apply_vector(4'd0,  4'd0,  1'b1);
        apply_vector(4'd1,  4'd1,  1'b1);
        apply_vector(4'd2,  4'd3,  1'b1);
        apply_vector(4'd3,  4'd5,  1'b1);
        apply_vector(4'd5,  4'd5,  1'b1);
        apply_vector(4'd7,  4'd9,  1'b1);
        apply_vector(4'd10, 4'd12, 1'b1);
        apply_vector(4'd13, 4'd11, 1'b1);
        apply_vector(4'd15, 4'd1,  1'b1);
        apply_vector(4'd15, 4'd15, 1'b1);

        $display("");
        $display("  Phase 2 : exhaustive sweep, all 16 x 16 = 256 combinations");
        $display("  (only mismatches are printed)");

        for (i = 0; i < 16; i = i + 1)
            for (j = 0; j < 16; j = j + 1)
                apply_vector(i[3:0], j[3:0], 1'b0);

        $display("");
        $display("======================================================================");
        $display("  Summary");
        $display("======================================================================");
        $display("  Vectors applied          : %0d", total);
        $display("  Array multiplier errors  : %0d", err_array);
        $display("  Shift-add multiplier err : %0d", err_shift);
        if (err_array == 0 && err_shift == 0)
            $display("  RESULT : PASS - both multipliers match a * b for every vector");
        else
            $display("  RESULT : FAIL");
        $display("======================================================================");

        $finish;
    end

endmodule
