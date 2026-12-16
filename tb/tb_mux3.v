// tb_mux3: AUTOMATIC exhaustive testbench - all 2^14 input combinations
module tb_mux3;
  reg  [3:0] d0, d1, d2, expected;
  reg  [1:0] s;
  wire [3:0] y;
  integer i, errors = 0;
  mux3 #(4) dut (d0, d1, d2, s, y);
  initial begin
    for (i = 0; i < 16384; i = i + 1) begin
      {s, d2, d1, d0} = i; #1;                         // 2 + 4 + 4 + 4 bits
      expected = (s == 0) ? d0 : (s == 1) ? d1 : d2;   // reference model
      if (y !== expected) begin
        $display("ERROR s=%b d0=%h d1=%h d2=%h y=%h exp %h", s, d0, d1, d2, y, expected);
        errors = errors + 1;
      end
    end
    $display("mux3: %0d tests, %0d errors -> %s", i, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
