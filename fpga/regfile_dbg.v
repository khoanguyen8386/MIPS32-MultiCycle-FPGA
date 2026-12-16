// regfile_dbg: register file + a 3rd (debug) read port for the FPGA display
module regfile_dbg (input         clk,
                    input         we3,
                    input  [4:0]  ra1, ra2, wa3,
                    input  [31:0] wd3,
                    output [31:0] rd1, rd2,
                    input  [4:0]  ra4,          // debug read address (switches)
                    output [31:0] rd4);         // debug read data (display)
  /* verilator lint_off VARHIDDEN */
  reg [31:0] rf [31:0];
  /* verilator lint_on VARHIDDEN */
  always @(posedge clk)
    if (we3) rf[wa3] <= wd3;
  assign rd1 = (ra1 != 0) ? rf[ra1] : 32'b0;
  assign rd2 = (ra2 != 0) ? rf[ra2] : 32'b0;
  assign rd4 = (ra4 != 0) ? rf[ra4] : 32'b0;
endmodule
