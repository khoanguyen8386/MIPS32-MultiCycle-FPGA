// regfile: 32 x 32-bit register file, 2 read ports, 1 write port
//   reads are combinational, the write happens on the rising clock edge
//   register $0 always reads 0
module regfile (input         clk,
                input         we3,
                input  [4:0]  ra1, ra2, wa3,
                input  [31:0] wd3,
                output [31:0] rd1, rd2);
  /* verilator lint_off VARHIDDEN */
  reg [31:0] rf [31:0];                      // same name as the instance in datapath: OK
  /* verilator lint_on VARHIDDEN */
  always @(posedge clk)
    if (we3) rf[wa3] <= wd3;
  assign rd1 = (ra1 != 0) ? rf[ra1] : 32'b0;
  assign rd2 = (ra2 != 0) ? rf[ra2] : 32'b0;
endmodule
