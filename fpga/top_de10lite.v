// top_de10lite: LAB 11 top level for the Terasic DE10-Lite (MAX 10, 50 MHz)
//   KEY[0] = reset, KEY[1] = step (keys are ACTIVE LOW), SW[9] = run,
//   SW[7:5] = sel, SW[4:0] = addr, SW[8] = upper / lower 16 bits
//   HEX3..HEX0 = value, HEX4 = FSM state, HEX5 = sel
//   LEDR[3:0] = state, LEDR[7] = CPU clock, LEDR[8] = MemWrite, LEDR[9] = done
module top_de10lite (input        MAX10_CLK1_50,
                     input  [1:0] KEY,
                     input  [9:0] SW,
                     output [9:0] LEDR,
                     output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
  wire [31:0] value;
  wire [3:0]  state;
  wire        mw, done, cclk;
  cpu_board #(.DIV(23), .DB(19)) board (MAX10_CLK1_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0],
                                        value, state, mw, done, cclk);
  wire [15:0] half = SW[8] ? value[31:16] : value[15:0];
  hex7seg h0 (half[3:0],   HEX0);
  hex7seg h1 (half[7:4],   HEX1);
  hex7seg h2 (half[11:8],  HEX2);
  hex7seg h3 (half[15:12], HEX3);
  hex7seg h4 (state,       HEX4);
  hex7seg h5 ({1'b0, SW[7:5]}, HEX5);
  assign LEDR = {done, mw, cclk, 3'b0, state};
endmodule
