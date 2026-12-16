// tb_dp_mem: LAB 8a - testbench-controller for addi, R-type, lw and sw (prog/memtest)
module tb_dp_mem;
  `include "ctrl_words.vh"
  reg         clk = 0, reset = 1;
  reg  [14:0] cw = IDLE;
  reg  [8*4-1:0] sname = "----";
  wire [5:0]  op, funct;
  wire        zero;
  wire [31:0] adr, writedata, readdata;
  wire [2:0]  alucontrol;
  reg  [31:0] expected [0:31];
  integer     cyc = 0, k, n, errors = 0;
  aludec ad  (funct, cw[1:0], alucontrol);
  //            pcen    irwrite regwrite alusrca iord   memtoreg regdst alusrcb
  dp_mem dut (clk, reset, cw[14], cw[12], cw[11], cw[10], cw[8], cw[7], cw[6], cw[5:4],
              alucontrol, op, funct, zero, adr, writedata, readdata);
  mem #("../prog/memtest/memfile.dat") memory (clk, cw[13], adr, writedata, readdata);  // MemWrite
  always #5 clk = ~clk;
  task step(input [14:0] w, input [8*4-1:0] name);
    begin
      cw = w; sname = name; #3;
      $display("%3d %-4s %h | adr %h rd %h data %h | %h %h %h | rw%b $%-2d %h | mw%b %h",
               cyc, sname, dut.pc, adr, readdata, dut.data, dut.srca, dut.srcb, dut.aluresult,
               cw[11], dut.writereg, dut.wd3, cw[13], writedata);
      @(posedge clk); #1; cyc = cyc + 1;
    end
  endtask
  task run_instruction;
    begin
      step(S0_FETCH, "S0"); step(S1_DECODE, "S1");
      case (op)
        OP_RTYPE: begin step(S6_EXECUTE, "S6"); step(S7_ALUWB, "S7"); end
        OP_ADDI:  begin step(S9_ADDIEX, "S9"); step(S10_ADDIWB, "S10"); end
        OP_LW:    begin step(S2_MEMADR, "S2"); step(S3_MEMRD, "S3"); step(S4_MEMWB, "S4"); end
        OP_SW:    begin step(S2_MEMADR, "S2"); step(S5_MEMWR, "S5"); end
        default:  begin $display("ERROR: opcode %b not supported in Lab 8a", op); errors = errors + 1; end
      endcase
    end
  endtask
  initial begin
    $readmemh("../prog/memtest/cpu_regs.tv", expected);
    $dumpfile("dp_mem.vcd"); $dumpvars(0, tb_dp_mem);
    @(posedge clk); #1 reset = 0;
    $display("cyc st   pc       | memory: adr / readdata / Data reg  | srca     srcb     aluresult| reg write      | mem write");
    for (n = 0; n < 8; n = n + 1) run_instruction;
    for (k = 1; k < 8; k = k + 1)
      if (dut.rf.rf[k] !== expected[k] && !(expected[k] === 0 && dut.rf.rf[k] === 32'bx)) begin
        $display("ERROR $%0d = %h, expected %h", k, dut.rf.rf[k], expected[k]); errors = errors + 1;
      end
    if (memory.RAM[20] !== 12 || memory.RAM[21] !== 7 || memory.RAM[22] !== 5) begin
      $display("ERROR memory: [80]=%h [84]=%h [88]=%h", memory.RAM[20], memory.RAM[21], memory.RAM[22]);
      errors = errors + 1;
    end
    $display("memory: [80]=%0d [84]=%0d [88]=%0d   registers: $4=%0d $5=%0d $6=%0d",
             memory.RAM[20], memory.RAM[21], memory.RAM[22], dut.rf.rf[4], dut.rf.rf[5], dut.rf.rf[6]);
    $display("dp_mem: %0d cycles, %0d errors -> %s", cyc, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
