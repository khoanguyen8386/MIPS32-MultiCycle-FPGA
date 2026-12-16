// tb_lab_demos: quick simulation of the FPGA exercises before downloading them
module tb_lab_demos;
  reg        clk = 0, rst = 1, step = 0;
  reg  [9:0] sw = 0;
  wire [9:0]  l0, l1, l2, l3, l4, l5, l9;
  wire [15:0] h0, h1, h2, h3, h4, h5, h9;
  integer errors = 0;
  lab_demos #(0) d0 (clk, rst, step, sw, l0, h0);
  lab_demos #(1) d1 (clk, rst, step, sw, l1, h1);
  lab_demos #(2) d2 (clk, rst, step, sw, l2, h2);
  lab_demos #(3) d3 (clk, rst, step, sw, l3, h3);
  lab_demos #(4) d4 (clk, rst, step, sw, l4, h4);
  lab_demos #(5) d5 (clk, rst, step, sw, l5, h5);
  lab_demos #(9) d9 (clk, rst, step, sw, l9, h9);
  always #5 clk = ~clk;
  task chk(input [15:0] got, input [15:0] exp, input [8*20-1:0] what);
    if (got !== exp) begin $display("ERROR %s: %h expected %h", what, got, exp); errors = errors + 1; end
    else $display("ok  %-20s %h", what, got);
  endtask
  task press; begin #20 step = 1; #20 step = 0; end endtask
  initial begin
    #20 rst = 0;
    sw = 10'h2A5; #1 chk(h0, 16'h02A5, "lab0 hex = sw");
    sw = 10'b10_11_10_01_00; #1 chk(h1, 16'h0002, "lab1 mux4 s=10 -> d2");
    sw = 10'b0_1_0101_0110; press; chk(h2, 16'h0056, "lab2 en=1 load 56");
    sw = 10'b0_0_1111_1111; press; chk(h2, 16'h0056, "lab2 en=0 hold");
    sw = 10'b00_0011_0101; #1 chk(h3, 16'h0008, "lab3 5 + 3");
    sw = 10'b01_0101_0011; #1 chk(h3, 16'hfffe, "lab3 3 - 5 = -2");
    sw = 10'b11_0001_1110; #1 chk(h3, 16'h0001, "lab3 slt -2 < 1");
    sw = {5'd21, 5'd3}; press; #1 chk(h4, 16'd21, "lab4 R[3] = 21");
    sw = {5'd9, 5'd0};  press; #1 chk(h4, 16'd0,  "lab4 R[0] stays 0");
    sw = 10'd2; #1 chk(h5, 16'hfff7, "lab5 Mem[2] low");
    sw = 10'h202; #1 chk(h5, 16'h2067, "lab5 Mem[2] high");
    rst = 1; #10 rst = 0; sw = 10'b100011;              // lw
    #1 chk(h9[15:12], 16'h0, "lab9 state S0");
    press; press; #1 chk(h9[15:12], 16'h2, "lab9 lw -> S2");
    press; #1 chk(h9[15:12], 16'h3, "lab9 lw -> S3");
    $display("lab demos: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
