// tb_top: AUTOMATIC (self-checking) testbench for the multicycle processor
//   works for ANY program assembled by asm.py:
//     cpu_expected.tv  pc_kind_addr_data_cycles  (one line per instruction)
//     cpu_regs.tv      final register file       cpu_mem.tv  final data words
//   checked: PC at every FETCH, every register / memory write, the number of
//            cycles of every instruction, all 32 registers and the data at the end
module tb_top;
  reg         clk, reset;
  wire [31:0] writedata, adr;
  wire        memwrite;
  reg  [79:0] trace [0:1023];          // pc(32) kind(4) addr(8) data(32) cycles(4)
  reg  [31:0] regs  [0:31];            // golden final register file
  reg  [63:0] mdata [0:63];            // golden final memory: addr(32) data(32)
  reg  [31:0] e_pc, e_data;
  reg  [3:0]  e_kind, e_cyc;
  reg  [7:0]  e_addr;
  integer n = 0, errors = 0, k, ncyc = 0, nwr = 0, total = 0;
  top         dut (clk, reset, writedata, adr, memwrite);
  mips_monitor mon (clk, reset, dut.mips.c.md.state, dut.mips.dp.pc, dut.mips.dp.instr,
                    dut.mips.c.pcen, dut.mips.c.irwrite, dut.mips.regwrite, memwrite);
  initial begin
    for (k = 0; k < 1024; k = k + 1) trace[k] = 80'bx;
    for (k = 0; k < 64; k = k + 1)   mdata[k] = 64'bx;
    $readmemh("cpu_expected.tv", trace);
    $readmemh("cpu_regs.tv", regs);
    $readmemh("cpu_mem.tv", mdata);
    reset = 1; #22; reset = 0;
  end
  always begin clk = 1; #5; clk = 0; #5; end

  always @(negedge clk) if (!reset) begin
    if (dut.mips.c.md.state === 4'd0) begin              // FETCH: a new instruction
      if (n > 0) end_of_instruction;                     // check the previous one
      if (trace[n][0] === 1'bx) final_checks;            // end of the trace
      {e_pc, e_kind, e_addr, e_data, e_cyc} = trace[n];
      if (dut.mips.dp.pc !== e_pc) begin
        $display("ERROR instr %0d: pc=%h expected %h", n, dut.mips.dp.pc, e_pc); errors = errors + 1;
      end
      n = n + 1; ncyc = 0; nwr = 0;
    end
    ncyc = ncyc + 1; total = total + 1;
    if (total > 20000) begin $display("TIMEOUT"); final_checks; end
    if (dut.mips.regwrite) begin                          // a register write
      nwr = nwr + 1;
      if (e_kind !== 1 || dut.mips.dp.writereg !== e_addr[4:0] || dut.mips.dp.wd3 !== e_data) begin
        $display("ERROR pc %h: reg write $%0d=%h, expected kind %0d $%0d=%h",
                 e_pc, dut.mips.dp.writereg, dut.mips.dp.wd3, e_kind, e_addr, e_data);
        errors = errors + 1;
      end
    end
    if (memwrite) begin                                   // a memory write
      nwr = nwr + 1;
      if (e_kind !== 2 || adr !== e_addr || writedata !== e_data) begin
        $display("ERROR pc %h: mem write [%0d]=%h, expected kind %0d [%0d]=%h",
                 e_pc, adr, writedata, e_kind, e_addr, e_data);
        errors = errors + 1;
      end
    end
  end

  task end_of_instruction;                                // cycles and number of writes
    begin
      if (ncyc != e_cyc) begin
        $display("ERROR pc %h: %0d cycles, expected %0d", e_pc, ncyc, e_cyc); errors = errors + 1;
      end
      if (nwr != (e_kind != 0)) begin
        $display("ERROR pc %h: %0d writes, expected %0d", e_pc, nwr, e_kind != 0); errors = errors + 1;
      end
    end
  endtask
  task final_checks;                                      // the architectural state
    begin
      for (k = 1; k < 32; k = k + 1)
        if (dut.mips.dp.rf.rf[k] !== regs[k] && !(regs[k] === 0 && dut.mips.dp.rf.rf[k] === 32'bx)) begin
          $display("ERROR: $%0d = %h, expected %h", k, dut.mips.dp.rf.rf[k], regs[k]); errors = errors + 1;
        end
      for (k = 0; k < 64 && mdata[k][0] !== 1'bx; k = k + 1)
        if (dut.mem.RAM[mdata[k][63:34]] !== mdata[k][31:0]) begin
          $display("ERROR: mem[%0d] = %h, expected %h", mdata[k][63:32],
                   dut.mem.RAM[mdata[k][63:34]], mdata[k][31:0]); errors = errors + 1;
        end
      errors = errors + mon.errors;                       // protocol errors of the monitor
      $display("%0d instructions, %0d cycles, CPI = %0d.%03d", n, total, total / n, (total * 1000 / n) % 1000);
      if ($test$plusargs("cov")) mon.report;
      if (errors == 0) $display("0 errors -> PASS: all instructions work");
      else             $display("%0d errors -> FAIL", errors);
      $finish;
    end
  endtask
endmodule
