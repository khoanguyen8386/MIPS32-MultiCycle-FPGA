// tb_mux2: AUTOMATIC (self-checking) testbench - tries ALL 2^9 input
//          combinations and compares y with the expected value
module tb_mux2;
  reg  [3:0] d0, d1;
  reg        s;
  wire [3:0] y;
  reg  [3:0] expected;
  integer i, errors = 0;
  mux2 #(4) dut (d0, d1, s, y);
  initial begin
    for (i = 0; i < 512; i = i + 1) begin
      {s, d1, d0} = i;                      // 1 + 4 + 4 = 9 bits
      #1;                                   // let the outputs settle
      expected = s ? d1 : d0;               // reference model
      if (y !== expected) begin
        $display("ERROR: s=%b d0=%h d1=%h  y=%h (expected %h)", s, d0, d1, y, expected);
        errors = errors + 1;
      end
    end
    $display("mux2: %0d tests, %0d errors -> %s", i, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
