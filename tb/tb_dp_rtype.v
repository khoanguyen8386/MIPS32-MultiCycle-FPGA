// tb_dp_rtype: LAB 7 - the testbench is the CONTROLLER: it applies the control word
//   of every FSM state (ctrl_words.vh) and runs prog/rtype (addi + R-type only)
module tb_dp_rtype;
  `include "ctrl_words.vh"
  reg         clk = 0, reset = 1;
  reg  [14:0] cw = IDLE;                       // current control word
  reg  [8*4-1:0] sname = "----";
  wire [5:0]  op, funct;
  wire        zero;
  wire [31:0] adr, readdata;
  wire [2:0]  alucontrol;
  reg  [31:0] expected [0:31];
  integer     cyc = 0, k, n, errors = 0;
  aludec   ad  (funct, cw[1:0], alucontrol);   // the ALU decoder of Lab 3
  dp_rtype dut (clk, reset, cw[14], cw[12], cw[11], cw[10], cw[6], cw[5:4],
                alucontrol, op, funct, zero, adr, readdata);
  mem #("../prog/rtype/memfile.dat") memory (clk, 1'b0, adr, 32'b0, readdata);
  always #5 clk = ~clk;
  task step(input [14:0] w, input [8*4-1:0] name);
    begin
      cw = w; sname = name; #3;
      $display("%3d %-4s %h %h | %h %h %h | %b  $%-2d %h", cyc, sname, dut.pc, dut.instr,
               dut.srca, dut.srcb, dut.aluresult, cw[11], dut.writereg, dut.aluout);
      @(posedge clk); #1; cyc = cyc + 1;
    end
  endtask
  task run_instruction;                        // the FSM, written as a task
    begin
      step(S0_FETCH, "S0"); step(S1_DECODE, "S1");
      case (op)
        OP_RTYPE: begin step(S6_EXECUTE, "S6"); step(S7_ALUWB,  "S7");  end
        OP_ADDI:  begin step(S9_ADDIEX,  "S9"); step(S10_ADDIWB, "S10"); end
        default:  begin $display("ERROR: opcode %b not supported in Lab 7", op); errors = errors + 1; end
      endcase
    end
  endtask
  initial begin
    $readmemh("../prog/rtype/cpu_regs.tv", expected);         // golden model result
    $dumpfile("dp_rtype.vcd"); $dumpvars(0, tb_dp_rtype);
    @(posedge clk); #1 reset = 0;
    $display("cyc st   pc       instr    | srca     srcb     aluresult| rw reg aluout");
    for (n = 0; n < 8; n = n + 1) run_instruction;         // 8 instructions
    for (k = 1; k < 8; k = k + 1)
      if (dut.rf.rf[k] !== expected[k] && !(expected[k] === 0 && dut.rf.rf[k] === 32'bx)) begin
        $display("ERROR $%0d = %h, expected %h", k, dut.rf.rf[k], expected[k]); errors = errors + 1;
      end
    $display("registers: $2=%0d $3=%0d $4=%0d $5=%0d $6=%0d $7=%0d", dut.rf.rf[2], dut.rf.rf[3],
             dut.rf.rf[4], dut.rf.rf[5], dut.rf.rf[6], $signed(dut.rf.rf[7]));
    $display("dp_rtype: %0d cycles, %0d errors -> %s", cyc, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
