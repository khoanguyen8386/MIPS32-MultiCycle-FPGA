// tb_flopenr: register with enable - reset, load, HOLD (en = 0)
module tb_flopenr;
  reg         clk = 0, reset = 1, en = 0;
  reg  [31:0] d = 0;
  wire [31:0] q;
  integer errors = 0;
  flopenr #(32) dut (clk, reset, en, d, q);
  always #5 clk = ~clk;                        // rising edges at 5, 15, 25 ... ns
  task expect(input [31:0] e);
    if (q !== e) begin
      $display("%4t ERROR q=%h expected %h", $time, q, e); errors = errors + 1;
    end else $display("%4t en=%b d=%h q=%h ok", $time, en, d, q);
  endtask
  initial begin
    $dumpfile("flopenr.vcd"); $dumpvars(0, tb_flopenr);
    d = 32'h4;           #12 expect(32'h0);    // reset: q = 0
    reset = 0; en = 1;   #10 expect(32'h4);    // edge 15 ns, en = 1: load
    d = 32'h8;  en = 0;  #10 expect(32'h4);    // edge 25 ns, en = 0: HOLD
                         #10 expect(32'h4);    // edge 35 ns: still hold
    en = 1;              #10 expect(32'h8);    // edge 45 ns: load 8
    reset = 1;           #1  expect(32'h0);    // asynchronous reset
    $display("flopenr: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
