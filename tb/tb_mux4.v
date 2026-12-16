// tb_mux4: AUTOMATIC exhaustive testbench - all 2^18 input combinations
module tb_mux4;
  reg  [3:0] d0, d1, d2, d3, expected;
  reg  [1:0] s;
  wire [3:0] y;
  reg  [3:0] d [0:3];
  integer i, errors = 0;
  mux4 #(4) dut (d0, d1, d2, d3, s, y);
  initial begin
    for (i = 0; i < 262144; i = i + 1) begin
      {s, d3, d2, d1, d0} = i; #1;
      d[0] = d0; d[1] = d1; d[2] = d2; d[3] = d3;
      expected = d[s];                                 // reference model: array index
      if (y !== expected) begin
        $display("ERROR s=%b y=%h exp %h", s, y, expected); errors = errors + 1;
      end
    end
    $display("mux4: %0d tests, %0d errors -> %s", i, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
