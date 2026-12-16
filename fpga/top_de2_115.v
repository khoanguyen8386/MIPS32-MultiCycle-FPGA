// top_de2_115: LAB 11 top level for the Terasic DE2-115 (Cyclone IV E, 50 MHz)
//   KEY[0] = reset, KEY[1] = step (active low), SW[9] = run,
//   SW[7:5] = sel, SW[4:0] = addr; HEX7..HEX0 show all 32 bits of the value
//   LEDR[3:0] = FSM state, LEDR[7] = CPU clock, LEDR[8] = MemWrite, LEDR[9] = done
module top_de2_115 (input         CLOCK_50,
                    input  [1:0]  KEY,            // push buttons, active low
                    /* verilator lint_off UNUSEDSIGNAL */
                    input  [17:0] SW,             // SW[17:10] and SW[8] not used
                    /* verilator lint_on UNUSEDSIGNAL */
                    output [17:0] LEDR,
                    output [6:0]  HEX0, HEX1, HEX2, HEX3,
                    output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [3:0]  state;
  wire        mw, done, cclk;
  // the keys are active low: invert them before the debouncers of cpu_board
  cpu_board #(.DIV(23), .DB(19)) board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9],
                                        SW[7:5], SW[4:0],
                                        value, state, mw, done, cclk);
  // eight digits, each driven directly (no multiplexing); HEX0 = lowest digit
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);
  assign LEDR = {8'b0, done, mw, cclk, 3'b0, state};
endmodule
