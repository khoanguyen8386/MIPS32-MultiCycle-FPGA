// mem_dbg: unified memory + a 2nd (debug) read port for the FPGA display
module mem_dbg #(parameter MEMFILE = "memfile.dat")
               (input         clk, we,
                /* verilator lint_off UNUSEDSIGNAL */
                input  [31:0] a,
                /* verilator lint_on UNUSEDSIGNAL */
                input  [31:0] wd,
                output [31:0] rd,
                input  [5:0]  dbg_word,     // debug word address (0..63)
                output [31:0] dbg_rd);
  reg [31:0] RAM [0:63];
  initial $readmemh(MEMFILE, RAM);
  assign rd     = RAM[a[7:2]];
  assign dbg_rd = RAM[dbg_word];
  always @(posedge clk)
    if (we) RAM[a[7:2]] <= wd;
endmodule
