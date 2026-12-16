// tb_flopr: PC register - clock, asynchronous reset, automatic checks
module tb_flopr;
  reg         clk = 0, reset = 1;
  reg  [31:0] d = 0;
  wire [31:0] q;
  integer errors = 0;
  flopr #(32) dut (clk, reset, d, q);
  always #5 clk = ~clk;                         // 10 ns period, edges at 5, 15, 25 ns
  task expect(input [31:0] e);
    if (q !== e) begin
      $display("%4t ERROR q=%h expected %h", $time, q, e); errors = errors + 1;
    end else $display("%4t q=%h ok", $time, q);
  endtask
  initial begin
    $dumpfile("flopr.vcd"); $dumpvars(0, tb_flopr);
    d = 32'h4;  #12 expect(32'h0);              // reset active: q stays 0
    reset = 0;  #10 expect(32'h4);              // edge at 15 ns: q = d
    d = 32'h44; #3  expect(32'h4);              // d changed, no edge yet
                #7  expect(32'h44);             // edge at 25 ns
    reset = 1;  #1  expect(32'h0);              // asynchronous reset: at once
    $display("flopr: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
