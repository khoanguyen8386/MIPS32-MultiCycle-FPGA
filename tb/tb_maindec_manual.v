// tb_maindec_manual: MANUAL check of the controller FSM - one lw instruction
//   prints the state and the control word every cycle
module tb_maindec_manual;
  reg        clk = 0, reset = 1;
  reg  [5:0] op = 6'b100011;                           // lw
  wire       pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord, memtoreg, regdst;
  wire [1:0] alusrcb, pcsrc, aluop;
  wire [3:0] state;
  maindec dut (clk, reset, op, pcwrite, memwrite, irwrite, regwrite, alusrca, branch,
               iord, memtoreg, regdst, alusrcb, pcsrc, aluop, state);
  always #5 clk = ~clk;
  initial begin
    $dumpfile("maindec.vcd"); $dumpvars(0, tb_maindec_manual);
    $display("time state | pcw memw irw regw srca br iord m2r rdst srcb pcsrc aluop");
    #16 reset = 0;             // after the edge at 15 ns
    repeat (6) begin
      @(negedge clk);
      $display("%4t  S%-2d  |  %b    %b    %b    %b    %b    %b   %b    %b    %b    %b    %b    %b",
               $time, state, pcwrite, memwrite, irwrite, regwrite, alusrca, branch,
               iord, memtoreg, regdst, alusrcb, pcsrc, aluop);
    end
    $finish;
  end
endmodule
