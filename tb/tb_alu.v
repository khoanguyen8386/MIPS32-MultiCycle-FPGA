// tb_alu: AUTOMATIC testbench driven by a test-vector file (alu.tv)
module tb_alu;
  reg  [31:0]  a, b, exp_result;
  reg  [2:0]   alucontrol;
  reg          exp_zero;
  wire [31:0]  result;
  wire         zero;
  reg  [103:0] vectors [0:99];              // 26 hex digits per line
  integer n, errors = 0;
  alu dut (a, b, alucontrol, result, zero);
  initial begin
    for (n = 0; n < 100; n = n + 1) vectors[n] = 104'bx;   // mark "empty"
    $readmemh("alu.tv", vectors);
    for (n = 0; vectors[n][0] !== 1'bx; n = n + 1) begin
      alucontrol = vectors[n][102:100];     // split one vector into fields
      a          = vectors[n][99:68];
      b          = vectors[n][67:36];
      exp_result = vectors[n][35:4];
      exp_zero   = vectors[n][0];
      #1;                                   // let the ALU settle
      if (result !== exp_result || zero !== exp_zero) begin
        $display("ERROR #%0d: ctl=%b a=%h b=%h -> %h z=%b (exp %h z=%b)",
                 n, alucontrol, a, b, result, zero, exp_result, exp_zero);
        errors = errors + 1;
      end else
        $display("ok #%0d: ctl=%b a=%h b=%h -> %h z=%b", n, alucontrol, a, b, result, zero);
    end
    $display("alu: %0d vectors, %0d errors -> %s", n, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
