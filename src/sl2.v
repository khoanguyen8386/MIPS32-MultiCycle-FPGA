// sl2: shift left by 2 (multiply by 4) - word offset -> byte offset
module sl2 (/* verilator lint_off UNUSEDSIGNAL */
            input  [31:0] a,          // a[31:30] are shifted out
            /* verilator lint_on UNUSEDSIGNAL */
            output [31:0] y);
  assign y = {a[29:0], 2'b00};
endmodule
