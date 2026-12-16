// datapath_dbg: datapath.v + DEBUG outputs for the FPGA display (LAB 11)
//   new ports: dbg_ra (register to show), dbg_pc, dbg_instr, dbg_aluout, dbg_rd
module datapath_dbg (input         clk, reset,
                 input         pcen, irwrite, regwrite,
                 input         alusrca, iord, memtoreg, regdst,
                 input  [1:0]  alusrcb, pcsrc,
                 input  [2:0]  alucontrol,
                 output [5:0]  op, funct,
                 output        zero,
                 output [31:0] adr, writedata,
                 input  [31:0] readdata,
                 input  [4:0]  dbg_ra,                 // NEW: debug ports
                 output [31:0] dbg_pc, dbg_instr, dbg_aluout, dbg_rd);
  wire [4:0]  writereg;
  wire [31:0] pcnext, pc, instr, data, srca, srcb;
  wire [31:0] a, aluresult, aluout;
  wire [31:0] signimm, signimmsh;
  wire [31:0] wd3, rd1, rd2;
  assign op    = instr[31:26];
  assign funct = instr[5:0];
  // PC, memory address and the instruction / data registers
  flopenr #(32) pcreg    (clk, reset, pcen, pcnext, pc);
  mux2    #(32) adrmux   (pc, aluout, iord, adr);
  flopenr #(32) instrreg (clk, reset, irwrite, readdata, instr);
  flopr   #(32) datareg  (clk, reset, readdata, data);
  // register file logic
  mux2    #(5)  regdstmux(instr[20:16], instr[15:11], regdst, writereg);
  mux2    #(32) wdmux    (aluout, data, memtoreg, wd3);
  regfile_dbg   rf       (clk, regwrite, instr[25:21], instr[20:16],
                          writereg, wd3, rd1, rd2, dbg_ra, dbg_rd);
  signext       se       (instr[15:0], signimm);
  sl2           immsh    (signimm, signimmsh);
  flopr   #(32) areg     (clk, reset, rd1, a);
  flopr   #(32) breg     (clk, reset, rd2, writedata);
  // ALU logic
  mux2    #(32) srcamux  (pc, a, alusrca, srca);
  mux4    #(32) srcbmux  (writedata, 32'd4, signimm, signimmsh, alusrcb, srcb);
  alu           alu      (srca, srcb, alucontrol, aluresult, zero);
  flopr   #(32) alureg   (clk, reset, aluresult, aluout);
  mux3    #(32) pcmux    (aluresult, aluout,
                          {pc[31:28], instr[25:0], 2'b00}, pcsrc, pcnext);
  assign dbg_pc = pc;  assign dbg_instr = instr;  assign dbg_aluout = aluout;
endmodule
