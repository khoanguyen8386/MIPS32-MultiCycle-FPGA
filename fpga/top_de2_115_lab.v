// top_de2_115_lab: Labs 0-5 and 9 on the Terasic DE2-115 - set LAB below
//   SW[9:0] = inputs, LEDR[9:0] = outputs, HEX3..HEX0 = hex, KEY[0] = reset, KEY[1] = step
module top_de2_115_lab #(parameter LAB = 0)
                       (input        CLOCK_50,
                        input  [1:0] KEY,
                        input  [9:0] SW,
                        output [9:0] LEDR,
                        output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire        rst, step;
  wire [15:0] hex;
  debounce #(19) d1 (CLOCK_50, ~KEY[0], rst);          // keys are active low
  debounce #(19) d2 (CLOCK_50, ~KEY[1], step);
  lab_demos #(LAB) demo (CLOCK_50, rst, step, SW, LEDR, hex);
  hex7seg h0 (hex[3:0],   HEX0);
  hex7seg h1 (hex[7:4],   HEX1);
  hex7seg h2 (hex[11:8],  HEX2);
  hex7seg h3 (hex[15:12], HEX3);
  assign HEX4 = 7'b1111111;                            // off (active low)
  assign HEX5 = 7'b1111111;
  assign HEX6 = 7'b1111111;
  assign HEX7 = 7'b1111111;
endmodule
