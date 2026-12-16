// signext: 16-bit immediate -> 32 bits, copies the sign bit a[15]
module signext (input  [15:0] a,
                output [31:0] y);
  assign y = {{16{a[15]}}, a};
endmodule
