// flopenr: WIDTH-bit register with asynchronous reset and ENABLE
//   reset = 1        -> q = 0 (immediately)
//   en = 1 at clk ^  -> q = d
//   en = 0           -> q holds its value   (used for PC and IR)
module flopenr #(parameter WIDTH = 32)
               (input                  clk, reset, en,
                input      [WIDTH-1:0] d,
                output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset)   q <= 0;
    else if (en) q <= d;
endmodule
