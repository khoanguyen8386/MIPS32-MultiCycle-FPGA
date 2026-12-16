// mips_dbg_exp12: Extended Multi-Cycle MIPS (base + bne + ori) with debug ports
module mips_dbg_exp12 #(parameter [1:0] BUG_MODE = 2'd0)
  (input         clk, reset,
   output [31:0] adr, writedata,
   output        memwrite,
   input  [31:0] readdata,
   input  [4:0]  dbg_ra,
   output [31:0] dbg_pc, dbg_instr, dbg_aluout, dbg_rd,
   output [3:0]  dbg_state,
   output        dbg_bne, dbg_zeroext);

  wire       zero, pcen, pcwrite, branch, bne, zeroext, irwrite, regwrite;
  wire       alusrca, iord, memtoreg, regdst;
  wire [1:0] alusrcb, pcsrc, aluop;
  wire [2:0] alucontrol;
  wire [5:0] op, funct;

  maindec_exp12 #(.BUG_MODE(BUG_MODE)) md (
    clk, reset, op, pcwrite, memwrite, irwrite, regwrite,
    alusrca, branch, bne, zeroext, iord, memtoreg, regdst,
    alusrcb, pcsrc, aluop, dbg_state
  );
  aludec_exp12 ad (funct, aluop, alucontrol);

  // BUG_MODE == 2 injects inverted BNE polarity (bne & zero instead of bne & ~zero)
  assign pcen = (BUG_MODE == 2'd2) ? (pcwrite | (branch & zero) | (bne & zero))
                                   : (pcwrite | (branch & zero) | (bne & ~zero));

  datapath_dbg_exp12 dp (
    clk, reset, pcen, irwrite, regwrite,
    alusrca, zeroext, iord, memtoreg, regdst, alusrcb, pcsrc, alucontrol,
    op, funct, zero, adr, writedata, readdata,
    dbg_ra, dbg_pc, dbg_instr, dbg_aluout, dbg_rd
  );

  assign dbg_bne     = bne;
  assign dbg_zeroext = zeroext;
endmodule
