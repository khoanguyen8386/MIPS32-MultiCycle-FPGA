// tb_top_manual: MANUAL-check testbench for the multicycle processor
//   prints one line per clock cycle: state, PC, ALU inputs/output and writes
module tb_top_manual;
  reg         clk, reset;
  wire [31:0] writedata, adr;
  wire        memwrite;
  integer     cycle = 0;
  top dut (clk, reset, writedata, adr, memwrite);
  initial begin reset = 1; #22; reset = 0; end
  always  begin clk = 1; #5; clk = 0; #5; end
  initial begin
    $dumpfile("top.vcd"); $dumpvars(0, tb_top_manual);
    $display("cyc st  pc       instr    | srca     srcb     aluresult | rw reg wd3      | mw adr wdata");
  end
  always @(negedge clk) if (!reset) begin          // mid-cycle: signals are stable
    $display("%3d S%-2d %h %h | %h %h %h  | %b  $%-2d %h | %b  %2h  %h",
      cycle, dut.mips.c.md.state, dut.mips.dp.pc, dut.mips.dp.instr,
      dut.mips.dp.srca, dut.mips.dp.srcb, dut.mips.dp.aluresult,
      dut.mips.regwrite, dut.mips.dp.writereg, dut.mips.dp.wd3,
      memwrite, adr[7:0], writedata);
    cycle = cycle + 1;
    if (memwrite && adr === 84) begin
      $display("Wrote %0d to address 84 after %0d cycles - expected value 7", writedata, cycle);
      $finish;
    end
    if (cycle > 100) begin $display("Timeout"); $finish; end
  end
endmodule
