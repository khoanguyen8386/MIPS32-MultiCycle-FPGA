// top_basys3_lab: Labs 0-5 and 9 on the Basys 3 - set LAB below
//   sw[9:0] = inputs, led[9:0] = outputs, 4 digits = hex, btnC = reset, btnU = step
module top_basys3_lab #(parameter LAB = 0)
                      (input         clk,
                       input         btnC, btnU,
                       input  [15:0] sw,
                       output [15:0] led,
                       output [6:0]  seg,
                       output        dp,
                       output reg [3:0] an);
  wire        rst, step;
  wire [9:0]  l;
  wire [15:0] hex;
  debounce #(20) d1 (clk, btnC, rst);
  debounce #(20) d2 (clk, btnU, step);
  lab_demos #(LAB) demo (clk, rst, step, sw[9:0], l, hex);
  reg  [17:0] refresh = 0;
  reg  [3:0]  digit;
  always @(posedge clk) refresh <= refresh + 1'b1;
  always @(*)
    case (refresh[17:16])
      2'd0: begin an = 4'b1110; digit = hex[3:0];   end
      2'd1: begin an = 4'b1101; digit = hex[7:4];   end
      2'd2: begin an = 4'b1011; digit = hex[11:8];  end
      default: begin an = 4'b0111; digit = hex[15:12]; end
    endcase
  hex7seg h (digit, seg);
  assign dp = 1'b1;
  assign led = {6'b0, l};
  wire unused = |sw[15:10];
endmodule
