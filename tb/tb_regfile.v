// tb_regfile: automatic testbench for the register file
module tb_regfile;
  reg         clk = 0, we3 = 0;
  reg  [4:0]  ra1, ra2, wa3;
  reg  [31:0] wd3;
  wire [31:0] rd1, rd2;
  integer i, errors = 0;
  regfile dut (clk, we3, ra1, ra2, wa3, wd3, rd1, rd2);
  always #5 clk = ~clk;
  function [31:0] pat(input integer r);        // expected value of register r
    pat = (r == 0) ? 0 : r * 32'h01010101;     // $0 must always read 0
  endfunction
  initial begin
    we3 = 1;                                   // 1) write r[i] = i * 0x01010101
    for (i = 0; i < 32; i = i + 1) begin
      wa3 = i; wd3 = i * 32'h01010101; @(posedge clk); #1;
    end
    we3 = 0;                                   // 2) read back on both ports
    for (i = 0; i < 32; i = i + 1) begin
      ra1 = i; ra2 = 31 - i; #1;
      if (rd1 !== pat(i) || rd2 !== pat(31 - i)) begin
        $display("ERROR: r%0d=%h  r%0d=%h", i, rd1, 31 - i, rd2); errors = errors + 1;
      end
    end
    wa3 = 5; wd3 = 32'hDEADBEEF; @(posedge clk); #1;   // 3) we3 = 0: no write
    ra1 = 5; #1;
    if (rd1 !== pat(5)) begin $display("ERROR: wrote with we3=0"); errors = errors + 1; end
    ra1 = 0; ra2 = 31; #1 $display("$0 = %h   $31 = %h", rd1, rd2);
    $display("regfile: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
