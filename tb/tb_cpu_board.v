// tb_cpu_board: LAB 11 - simulate the FPGA wrapper before downloading it
//   small DIV / DB so that the simulation is short; checks STEP mode and RUN mode
module tb_cpu_board;
  reg        clk = 0, btn_reset = 1, btn_step = 0, run = 0;
  reg  [2:0] sel = 0;
  reg  [4:0] addr = 0;
  wire [31:0] value;
  wire [3:0]  state;
  wire        mw, done, cclk;
  integer     errors = 0, i;
  cpu_board #(.DIV(2), .DB(2), .MEMFILE("../prog/fpga/memfile.dat"))
            dut (clk, btn_reset, btn_step, run, sel, addr, value, state, mw, done, cclk);
  always #5 clk = ~clk;                               // board clock
  task press; begin btn_step = 1; #100; btn_step = 0; #100; end endtask
  task show(input [2:0] s, input [4:0] a, input [31:0] exp, input [8*12-1:0] what);
    begin
      sel = s; addr = a; #1;
      if (value !== exp) begin $display("ERROR %s = %h, expected %h", what, value, exp); errors = errors + 1; end
      else $display("ok  %-12s = %h", what, value);
    end
  endtask
  initial begin
    $dumpfile("cpu_board.vcd"); $dumpvars(0, tb_cpu_board);
    #200 btn_reset = 0; #200;
    // ---- STEP mode: 4 presses = the first addi (S0 S1 S9 S10)
    $display("STEP mode:");
    for (i = 0; i < 4; i = i + 1) begin
      press; sel = 0; #1 $display("  press %0d: state S%0d  PC=%h", i + 1, state, value);
    end
    show(3, 2, 32'd5, "R[2]");                          // addi $2, $0, 5 done
    show(1, 0, 32'h20020005, "IR");
    show(5, 0, 32'd4, "cycles");
    // ---- RUN mode: let the slow clock run until the program is done
    $display("RUN mode:");
    run = 1;
    wait (done); #50;
    show(3, 2, 32'd7, "R[2]");
    show(3, 7, 32'd7, "R[7]");
    show(4, 21, 32'd7, "Mem[84]");
    show(4, 20, 32'd7, "Mem[80]");
    show(5, 0, 32'd62, "cycles");
    $display("cpu_board: done LED = %b, %0d errors -> %s", done, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
