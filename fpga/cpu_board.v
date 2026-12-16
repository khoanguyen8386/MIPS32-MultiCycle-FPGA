// cpu_board: board-independent part of LAB 11 - the multicycle CPU on an FPGA kit
//   clocking : run = 0 -> one CPU clock per press of the STEP button
//              run = 1 -> slow automatic clock (board clock / 2^(DIV+1))
//   display  : sel chooses the 32-bit value shown on the seven-segment digits
//     000 PC   001 IR   010 ALUOut   011 R[addr]   100 Mem[addr*4]
//     101 cycle counter   110 Adr   111 WriteData
//   done     : set when the program writes 7 to address 84 (the Lecture 9 test)
module cpu_board #(parameter DIV = 24, parameter DB = 20, parameter MEMFILE = "memfile.dat")
                 (input         clk,              // board clock
                  input         btn_reset, btn_step,
                  input         run,
                  input  [2:0]  sel,
                  input  [4:0]  addr,
                  output [31:0] value,            // value to display
                  output [3:0]  state,
                  output        memwrite_led, done_led, cpu_clk_led);
  /* verilator lint_off SYNCASYNCNET */
  wire        reset, step, cpu_clk;            // reset: debounced, used as async reset of the CPU
  /* verilator lint_on SYNCASYNCNET */
  reg  [DIV:0] div = 0;
  wire [31:0] adr, writedata, readdata, pc, instr, aluout, regval, memval;
  wire        memwrite;
  reg  [31:0] cycles;
  reg         done;
  debounce #(DB) dbr (clk, btn_reset, reset);
  debounce #(DB) dbs (clk, btn_step,  step);
  always @(posedge clk) div <= div + 1'b1;
  assign cpu_clk = run ? div[DIV] : step;          // NOTE: a generated clock (see manual)
  mips_dbg cpu (cpu_clk, reset, adr, writedata, memwrite, readdata,
                addr, pc, instr, aluout, regval, state);
  mem_dbg #(MEMFILE) memory (cpu_clk, memwrite, adr, writedata, readdata, {1'b0, addr}, memval);
  always @(posedge cpu_clk or posedge reset)
    if (reset) begin cycles <= 0; done <= 0; end
    else begin
      cycles <= cycles + 1;
      if (memwrite && adr == 84 && writedata == 7) done <= 1;
    end
  reg [31:0] v;
  always @(*)
    case (sel)
      3'd0: v = pc;       3'd1: v = instr;   3'd2: v = aluout;   3'd3: v = regval;
      3'd4: v = memval;   3'd5: v = cycles;  3'd6: v = adr;      default: v = writedata;
    endcase
  assign value = v;
  assign memwrite_led = memwrite;  assign done_led = done;  assign cpu_clk_led = cpu_clk;
endmodule
