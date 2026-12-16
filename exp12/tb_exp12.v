`timescale 1ns/1ps
// Self-checking testbench for Lab 6 Exercise 12 (Multi-Cycle MIPS + bne + ori)
// Verifies:
//   1. Regression on original memfile.dat (16 instructions, 62 cycles, Mem[84]=7)
//   2. Directed test on exp12_prog.dat with 15/15 FSM state coverage + assertions
//   3. Mutation testing: 3 injected bugs (BUG1, BUG2, BUG3) all caught!
module tb_exp12;
  reg clk = 0;
  always #5 clk = ~clk;

  // ---- Instance 0: Clean extended CPU running exp12_prog.dat ----
  reg reset0 = 1;
  wire [31:0] adr0, wd0, rd0, pc0, instr0, alu0, reg0, mem0;
  wire mw0, bne0, zext0;
  wire [3:0] st0;
  mips_dbg_exp12 #(.BUG_MODE(2'd0)) cpu0 (clk, reset0, adr0, wd0, mw0, rd0, 5'd0, pc0, instr0, alu0, reg0, st0, bne0, zext0);
  mem_dbg #("exp12_prog.dat") mem_u0 (clk, mw0, adr0, wd0, rd0, 6'd0, mem0);

  // ---- Instance R: Regression on original memfile.dat ----
  reg resetR = 1;
  wire [31:0] adrR, wdR, rdR, pcR, instrR, aluR, regR, memR;
  wire mwR, bneR, zextR;
  wire [3:0] stR;
  mips_dbg_exp12 #(.BUG_MODE(2'd0)) cpuR (clk, resetR, adrR, wdR, mwR, rdR, 5'd0, pcR, instrR, aluR, regR, stR, bneR, zextR);
  mem_dbg #("../prog/main/memfile.dat") mem_uR (clk, mwR, adrR, wdR, rdR, 6'd0, memR);

  // ---- Instances 1, 2, 3: 3 Mutation / Bug-injection CPUs ----
  reg resetB = 1;
  wire [31:0] adr1, wd1, rd1, pc1, instr1, alu1, reg1, mem1; wire mw1, bne1, zext1; wire [3:0] st1;
  wire [31:0] adr2, wd2, rd2, pc2, instr2, alu2, reg2, mem2; wire mw2, bne2, zext2; wire [3:0] st2;
  wire [31:0] adr3, wd3, rd3, pc3, instr3, alu3, reg3, mem3; wire mw3, bne3, zext3; wire [3:0] st3;

  mips_dbg_exp12 #(.BUG_MODE(2'd1)) cpuB1 (clk, resetB, adr1, wd1, mw1, rd1, 5'd0, pc1, instr1, alu1, reg1, st1, bne1, zext1);
  mem_dbg #("exp12_prog.dat") mem_uB1 (clk, mw1, adr1, wd1, rd1, 6'd0, mem1);

  mips_dbg_exp12 #(.BUG_MODE(2'd2)) cpuB2 (clk, resetB, adr2, wd2, mw2, rd2, 5'd0, pc2, instr2, alu2, reg2, st2, bne2, zext2);
  mem_dbg #("exp12_prog.dat") mem_uB2 (clk, mw2, adr2, wd2, rd2, 6'd0, mem2);

  mips_dbg_exp12 #(.BUG_MODE(2'd3)) cpuB3 (clk, resetB, adr3, wd3, mw3, rd3, 5'd0, pc3, instr3, alu3, reg3, st3, bne3, zext3);
  mem_dbg #("exp12_prog.dat") mem_uB3 (clk, mw3, adr3, wd3, rd3, 6'd0, mem3);

  integer visits [0:14];
  integer i, cyc, states_hit, assert_err, err;
  integer reg_done_cyc, exp12_done_cyc;

  // Runtime Assertions on clean CPU0
  always @(posedge clk) begin
    if (!reset0) begin
      if (st0 <= 4'd14) visits[st0] = visits[st0] + 1;
      // Assertion 1: bne control asserted iff state == S12 (BNEEX)
      if (bne0 !== (st0 == 4'd12)) begin
        $display("ASSERTION FAIL: bne=%b in state S%0d", bne0, st0);
        assert_err = assert_err + 1;
      end
      // Assertion 2: zeroext control asserted iff state == S13 (ORIEX)
      if (zext0 !== (st0 == 4'd13)) begin
        $display("ASSERTION FAIL: zeroext=%b in state S%0d", zext0, st0);
        assert_err = assert_err + 1;
      end
    end
  end

  initial begin
    $dumpfile("tb_exp12.vcd");
    $dumpvars(0, tb_exp12);
    err = 0; assert_err = 0; reg_done_cyc = 0; exp12_done_cyc = 0;
    for (i = 0; i < 15; i = i + 1) visits[i] = 0;

    // 1. Release resets
    repeat (2) @(posedge clk);
    reset0 = 0; resetR = 0; resetB = 0;

    // Run 120 cycles (check commit right before rising edge -> 1-based cycle count matches manual)
    for (cyc = 1; cyc <= 120; cyc = cyc + 1) begin
      #1;
      if (mwR && adrR == 32'd84 && wdR == 32'd7 && reg_done_cyc == 0)
        reg_done_cyc = cyc;
      if (mw0 && adr0 == 32'd84 && wd0 == 32'd7 && exp12_done_cyc == 0)
        exp12_done_cyc = cyc;
      @(posedge clk);
    end

    // ---- Check 1: Regression on original memfile.dat ----
    $display("=== 1. REGRESSION TEST (original memfile.dat) ===");
    if (mem_uR.RAM[21] !== 32'd7 || reg_done_cyc !== 62) begin
      $display("ERROR regression: Mem[84]=%0d (exp 7), done_cyc=%0d (exp 62)", mem_uR.RAM[21], reg_done_cyc);
      err = err + 1;
    end else begin
      $display("  PASS: original memfile wrote 7 to addr 84 in %0d cycles (0 regressions)", reg_done_cyc);
    end

    // ---- Check 2: Directed exp12_prog.dat + 15/15 FSM Coverage + Assertions ----
    $display("=== 2. DIRECTED TEST (exp12_prog.dat: bne + ori) ===");
    if (mem_u0.RAM[20] !== 32'd6) begin $display("ERROR Mem[80]=%08h exp 6", mem_u0.RAM[20]); err = err + 1; end
    if (mem_u0.RAM[21] !== 32'd7) begin $display("ERROR Mem[84]=%08h exp 7", mem_u0.RAM[21]); err = err + 1; end
    if (mem_u0.RAM[22] !== 32'h0000FFFF) begin $display("ERROR Mem[88]=%08h exp 0000FFFF", mem_u0.RAM[22]); err = err + 1; end
    $display("  Mem[80] (bne loop sum 1+2+3) = %08h (expected 00000006)", mem_u0.RAM[20]);
    $display("  Mem[84] (lw + ori 1 -> 7)    = %08h (expected 00000007, cyc=%0d)", mem_u0.RAM[21], exp12_done_cyc);
    $display("  Mem[88] (ori $0, 0xFFFF)     = %08h (expected 0000FFFF)", mem_u0.RAM[22]);

    states_hit = 0;
    $write("  FSM visits S0..S14:");
    for (i = 0; i < 15; i = i + 1) begin
      $write(" S%0d:%0d", i, visits[i]);
      if (visits[i] > 0) states_hit = states_hit + 1;
    end
    $display("");
    $display("  States covered: %0d/15 | Runtime assertion errors: %0d", states_hit, assert_err);
    if (states_hit !== 15 || assert_err !== 0) err = err + 1;

    // ---- Check 3: Mutation / Bug-Injection Tests ----
    $display("=== 3. MUTATION / BUG-INJECTION TESTS (3 bugs) ===");
    if (mem_uB1.RAM[21] === 32'd7 && mem_uB1.RAM[20] === 32'd6) begin
      $display("ERROR: BUG1 (BNEEX PCSrc=00) was NOT caught!"); err = err + 1;
    end else begin
      $display("  CAUGHT BUG1 (BNEEX PCSrc=00): Mem[80]=%08h, Mem[84]=%08h (wrong loop/target)", mem_uB1.RAM[20], mem_uB1.RAM[21]);
    end

    if (mem_uB2.RAM[21] === 32'd7 && mem_uB2.RAM[20] === 32'd6) begin
      $display("ERROR: BUG2 (inverted bne & zero) was NOT caught!"); err = err + 1;
    end else begin
      $display("  CAUGHT BUG2 (inverted bne & zero): Mem[80]=%08h, Mem[84]=%08h (loop broke early)", mem_uB2.RAM[20], mem_uB2.RAM[21]);
    end

    if (mem_uB3.RAM[22] === 32'h0000FFFF) begin
      $display("ERROR: BUG3 (missing zeroext in ORIEX) was NOT caught!"); err = err + 1;
    end else begin
      $display("  CAUGHT BUG3 (ORIEX zeroext=0): Mem[88]=%08h (sign-extended instead of 0000FFFF)", mem_uB3.RAM[22]);
    end

    $display("LAB 6 EXP 12 RESULT: %0d errors -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
