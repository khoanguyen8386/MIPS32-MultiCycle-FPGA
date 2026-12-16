// mux2: 2-to-1 multiplexer, WIDTH bits
//   s = 0 -> y = d0,   s = 1 -> y = d1
module mux2 #(parameter WIDTH = 32)
            (input  [WIDTH-1:0] d0, d1,
             input              s,
             output [WIDTH-1:0] y);
  assign y = s ? d1 : d0;
endmodule
