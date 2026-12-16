// mem: ONE memory for instructions AND data, 64 words
//   MEMFILE = hex file with the program (one 32-bit word per line)
//   read is combinational, write on the rising clock edge
module mem #(parameter MEMFILE = "memfile.dat")
           (input         clk, we,
            /* verilator lint_off UNUSEDSIGNAL */
            input  [31:0] a,          // only a[7:2] is used (64 words)
            /* verilator lint_on UNUSEDSIGNAL */
            input  [31:0] wd,
            output [31:0] rd);
  reg [31:0] RAM [0:63];
  initial $readmemh(MEMFILE, RAM);
  assign rd = RAM[a[7:2]];                // word aligned, 64 words
  always @(posedge clk)
    if (we) RAM[a[7:2]] <= wd;
endmodule
