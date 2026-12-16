// dp_fetch: LAB 6 - datapath stage 1: the FETCH path only
//   PC (flopenr) -> memory address; memory -> IR (flopenr)
//   ALU computes PC + 4 (SrcA = PC, SrcB = 4 fixed) -> PC'
module dp_fetch (input         clk, reset,
                 input         pcen, irwrite,
                 output [31:0] adr,          // memory address (= PC)
                 input  [31:0] readdata,     // memory output
                 output [31:0] pc, instr);
  wire [31:0] aluresult;
  /* verilator lint_off UNUSEDSIGNAL */
  wire        zero;                          // not used yet
  /* verilator lint_on UNUSEDSIGNAL */
  flopenr #(32) pcreg    (clk, reset, pcen, aluresult, pc);
  assign adr = pc;                                       // no IorD mux yet
  flopenr #(32) instrreg (clk, reset, irwrite, readdata, instr);
  alu           alu      (pc, 32'd4, 3'b010, aluresult, zero);   // PC + 4
endmodule
