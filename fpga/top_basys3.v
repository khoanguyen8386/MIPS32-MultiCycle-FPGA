// top_basys3: LAB 11 top level for the Digilent Basys 3 (Artix-7, 100 MHz)
//   btnC = reset, btnU = step, sw[15] = run, sw[7:5] = sel, sw[4:0] = addr,
//   sw[8] = show upper (1) / lower (0) 16 bits on the 4 digits
//   led[3:0] = FSM state, led[4] = MemWrite, led[14] = CPU clock, led[15] = done
module top_basys3 (input         clk,
                   input         btnC, btnU,
                   /* verilator lint_off UNUSEDSIGNAL */
                   input  [15:0] sw,             // sw[14:9] not used
                   /* verilator lint_on UNUSEDSIGNAL */
                   output [15:0] led,
                   output [6:0]  seg,
                   output        dp,
                   output reg [3:0] an);
  wire [31:0] value;
  wire [3:0]  state;
  wire        mw, done, cclk;
  cpu_board #(.DIV(24), .DB(20)) board (clk, btnC, btnU, sw[15], sw[7:5], sw[4:0],
                                        value, state, mw, done, cclk);
  wire [15:0] half = sw[8] ? value[31:16] : value[15:0];
  // 4-digit multiplexing: one digit every 2^16 clocks (about 1.5 kHz refresh)
  reg  [17:0] refresh = 0;
  reg  [3:0]  digit;
  always @(posedge clk) refresh <= refresh + 1'b1;
  always @(*)
    case (refresh[17:16])
      2'd0: begin an = 4'b1110; digit = half[3:0];   end
      2'd1: begin an = 4'b1101; digit = half[7:4];   end
      2'd2: begin an = 4'b1011; digit = half[11:8];  end
      default: begin an = 4'b0111; digit = half[15:12]; end
    endcase
  hex7seg h (digit, seg);
  assign dp  = 1'b1;                                  // decimal point off
  assign led = {done, cclk, 9'b0, mw, state};
endmodule
