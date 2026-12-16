// flopr: WIDTH-bit register with asynchronous reset (A, B, Data, ALUOut)
module flopr #(parameter WIDTH = 32)
             (input                  clk, reset,
              input      [WIDTH-1:0] d,
              output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset) q <= 0;
    else       q <= d;
endmodule
