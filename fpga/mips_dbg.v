// mips_dbg: the multicycle MIPS with debug outputs (LAB 11)
//   = maindec + aludec + PCEn logic (the controller) + datapath_dbg
module mips_dbg (input         clk, reset,
                 output [31:0] adr, writedata,
                 output        memwrite,
                 input  [31:0] readdata,
                 input  [4:0]  dbg_ra,
                 output [31:0] dbg_pc, dbg_instr, dbg_aluout, dbg_rd,
                 output [3:0]  dbg_state);
  wire       zero, pcen, pcwrite, branch, irwrite, regwrite;
  wire       alusrca, iord, memtoreg, regdst;
  wire [1:0] alusrcb, pcsrc, aluop;
  wire [2:0] alucontrol;
  wire [5:0] op, funct;
  maindec md (clk, reset, op, pcwrite, memwrite, irwrite, regwrite,
              alusrca, branch, iord, memtoreg, regdst,
              alusrcb, pcsrc, aluop, dbg_state);
  aludec  ad (funct, aluop, alucontrol);
  assign pcen = pcwrite | (branch & zero);
  datapath_dbg dp (clk, reset, pcen, irwrite, regwrite,
                   alusrca, iord, memtoreg, regdst, alusrcb, pcsrc, alucontrol,
                   op, funct, zero, adr, writedata, readdata,
                   dbg_ra, dbg_pc, dbg_instr, dbg_aluout, dbg_rd);
endmodule
