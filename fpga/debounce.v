// debounce: synchronise a push button and accept a new level only when it has
//   been stable for 2^N board clocks (N = 20 -> about 10 ms at 100 MHz)
module debounce #(parameter N = 20)
                (input  clk, btn,
                 output reg q = 0);
  reg [1:0]   sync = 0;                  // 2-flip-flop synchroniser
  reg [N-1:0] cnt  = 0;
  always @(posedge clk) begin
    sync <= {sync[0], btn};
    if (sync[1] == q) cnt <= 0;          // input equals output: nothing to do
    else begin
      cnt <= cnt + 1'b1;
      if (&cnt) q <= sync[1];            // stable long enough: take it
    end
  end
endmodule
