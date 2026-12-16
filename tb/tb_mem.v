// tb_mem: unified memory - MANUAL check of the program words,
//         AUTOMATIC write / read-back of the data area
module tb_mem;
  reg         clk = 0, we = 0;
  reg  [31:0] a, wd;
  wire [31:0] rd;
  integer i, errors = 0;
  mem dut (clk, we, a, wd, rd);
  always #5 clk = ~clk;
  initial begin
    for (i = 0; i < 4; i = i + 1) begin                // 1) manual: program words
      a = 4 * i; #1 $display("Mem[%2h] = %h", a, rd);
    end
    we = 1;                                            // 2) write words 20..29
    for (i = 20; i < 30; i = i + 1) begin
      a = 4 * i; wd = 32'hA0000000 + i; @(posedge clk); #1;
    end
    we = 0;
    for (i = 20; i < 30; i = i + 1) begin              // 3) read back
      a = 4 * i; #1;
      if (rd !== 32'hA0000000 + i) begin
        $display("ERROR Mem[%0d] = %h", a, rd); errors = errors + 1;
      end
    end
    a = 0; #1 if (rd !== 32'h20020005) begin           // 4) program not overwritten
      $display("ERROR program word 0 changed"); errors = errors + 1; end
    $display("mem: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
