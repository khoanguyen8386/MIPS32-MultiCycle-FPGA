// mips_monitor: protocol checker (assertions) + FSM coverage for the multicycle MIPS
//   connected to internal signals of the DUT; it never drives anything
module mips_monitor (input        clk, reset,
                     input [3:0]  state,
                     input [31:0] pc, instr,
                     input        pcen, irwrite, regwrite, memwrite);
  integer errors = 0, i, j;
  integer visits [0:15];                     // how often each state was visited
  integer trans  [0:255];                    // how often each transition was taken (1D for iverilog 0.9.7)
  reg [3:0]  prev_state;
  reg [31:0] prev_pc, prev_instr;
  reg        prev_pcen, prev_irwrite, started = 0;
  initial for (i = 0; i < 16; i = i + 1) begin
    visits[i] = 0; for (j = 0; j < 16; j = j + 1) trans[i*16 + j] = 0;
  end
  task fail(input [8*40-1:0] msg);
    begin $display("ASSERTION FAILED at %0t: %0s (state S%0d)", $time, msg, state); errors = errors + 1; end
  endtask
  always @(negedge clk) if (!reset) begin
    // A1..A4: control signals only in the right states
    if (^state === 1'bx)                                   fail("state is x");
    if (memwrite && state != 5)                            fail("MemWrite outside S5");
    if (regwrite && state != 4 && state != 7 && state != 10) fail("RegWrite outside S4/S7/S10");
    if (irwrite && state != 0)                             fail("IRWrite outside S0");
    // A5, A6: registers with enable must HOLD when the enable was 0
    if (started && !prev_irwrite && instr !== prev_instr)  fail("IR changed without IRWrite");
    if (started && !prev_pcen && pc !== prev_pc)           fail("PC changed without PCEn");
    // coverage
    visits[state] = visits[state] + 1;
    if (started) trans[{prev_state, state}] = trans[{prev_state, state}] + 1;
    prev_state = state; prev_pc = pc; prev_instr = instr;
    prev_pcen = pcen; prev_irwrite = irwrite; started = 1;
  end
  task report;                                             // FSM coverage report
    integer ns, nt;
    begin
      ns = 0; nt = 0;
      $display("FSM coverage: state visits S0..S11:");
      for (i = 0; i < 12; i = i + 1) begin
        $write(" S%0d:%0d", i, visits[i]); if (visits[i] > 0) ns = ns + 1;
      end
      $display("");
      for (i = 0; i < 12; i = i + 1) for (j = 0; j < 12; j = j + 1) if (trans[i*16 + j] > 0) nt = nt + 1;
      $display("states covered %0d/12, transitions covered %0d/17", ns, nt);
    end
  endtask
endmodule
