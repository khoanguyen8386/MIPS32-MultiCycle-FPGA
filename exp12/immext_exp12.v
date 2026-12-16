// immext_exp12: Sign-extension (zeroext=0) or Zero-extension (zeroext=1, for ori)
module immext_exp12 (input  [15:0] a,
                     input         zeroext,
                     output [31:0] y);
  assign y = zeroext ? {16'b0, a} : {{16{a[15]}}, a};
endmodule
