// tb_dp_full: LAB 8b - the COMPLETE datapath (datapath.v) with the testbench as the
//   controller: all six instruction types, PCEn = PCWrite | (Branch & Zero)
//   runs the Lecture 9 test program (prog/main) and compares with the golden model
module tb_dp_full;
  `include "ctrl_words.vh"
  reg         clk = 0, reset = 1;
  reg  [14:0] cw = IDLE;
  reg  [8*4-1:0] sname = "----";
  wire [5:0]  op, funct;
  wire        zero, pcen;
  wire [31:0] adr, writedata, readdata;
  wire [2:0]  alucontrol;
  reg  [31:0] expected [0:31];
  integer     cyc = 0, k, n = 0, errors = 0;
  aludec ad (funct, cw[1:0], alucontrol);
  assign pcen = cw[14] | (cw[9] & zero);             // PCWrite | (Branch & Zero)
  //               pcen  irwrite regwrite alusrca iord  memtoreg regdst alusrcb  pcsrc
  datapath dut (clk, reset, pcen, cw[12], cw[11], cw[10], cw[8], cw[7], cw[6], cw[5:4], cw[3:2],
                alucontrol, op, funct, zero, adr, writedata, readdata);
  mem #("../prog/main/memfile.dat") memory (clk, cw[13], adr, writedata, readdata);
  always #5 clk = ~clk;
  task step(input [14:0] w, input [8*4-1:0] name);
    begin
      cw = w; sname = name; #3;
      $display("%3d %-4s %h %h | %h %h %h z%b | pcen%b pcnext %h | rw%b $%-2d %h | mw%b",
               cyc, sname, dut.pc, dut.instr, dut.srca, dut.srcb, dut.aluresult, zero,
               pcen, dut.pcnext, cw[11], dut.writereg, dut.wd3, cw[13]);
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
        OP_BEQ:   step(S8_BRANCH, "S8");
        OP_J:     step(S11_JUMP, "S11");
        default:  begin $display("ERROR: illegal opcode %b", op); errors = errors + 1; end
      endcase
      n = n + 1;
    end
  endtask
  initial begin
    $readmemh("../prog/main/cpu_regs.tv", expected);
    $dumpfile("dp_full.vcd"); $dumpvars(0, tb_dp_full);
    @(posedge clk); #1 reset = 0;
    $display("cyc st   pc       instr    | srca     srcb     aluresult   | PC update          | reg write      | mw");
    while (dut.pc < 32'h48 && n < 50) run_instruction;   // the program ends at 0x44
    for (k = 1; k < 8; k = k + 1)
      if (dut.rf.rf[k] !== expected[k] && !(expected[k] === 0 && dut.rf.rf[k] === 32'bx)) begin
        $display("ERROR $%0d = %h, expected %h", k, dut.rf.rf[k], expected[k]); errors = errors + 1;
      end
    if (memory.RAM[21] !== 7) begin $display("ERROR mem[84] = %h", memory.RAM[21]); errors = errors + 1; end
    $display("%0d instructions, %0d cycles; mem[84] = %0d", n, cyc, memory.RAM[21]);
    $display("dp_full: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
