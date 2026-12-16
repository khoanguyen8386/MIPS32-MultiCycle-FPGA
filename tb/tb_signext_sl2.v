// tb_signext_sl2: LAB 1 - automatic test of the sign extension and the shift left 2
module tb_signext_sl2;
  reg  [15:0] a;
  wire [31:0] y, ysh;
  integer i, errors = 0;
  signext se (a, y);
  sl2     sh (y, ysh);
  initial begin
    for (i = 0; i < 65536; i = i + 1) begin            // every 16-bit immediate
      a = i; #1;
      if ($signed(y) !== $signed(a) || ysh !== y * 4) begin
        $display("ERROR a=%h y=%h ysh=%h", a, y, ysh); errors = errors + 1;
      end
    end
    a = 16'h0005; #1 $display("a=%h  SignImm=%h  SignImm<<2=%h", a, y, ysh);
    a = 16'hfff7; #1 $display("a=%h  SignImm=%h  SignImm<<2=%h", a, y, ysh);
    a = 16'h8000; #1 $display("a=%h  SignImm=%h  SignImm<<2=%h", a, y, ysh);
    $display("signext + sl2: %0d tests, %0d errors -> %s", i, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
