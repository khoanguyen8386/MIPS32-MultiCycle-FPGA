// datapath: multicycle MIPS datapath - ONE memory, ONE ALU,
//           non-architectural registers IR, Data, A, B, ALUOut
module datapath (input         clk, reset,
                 input         pcen, irwrite, regwrite,
                 input         alusrca, iord, memtoreg, regdst,
                 input  [1:0]  alusrcb, pcsrc,
                 input  [2:0]  alucontrol,
                 output [5:0]  op, funct,
                 output        zero,
                 output [31:0] adr, writedata,
                 input  [31:0] readdata);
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
  flopr   #(32) instrreg (clk, reset, readdata, instr);   // BUG: no enable
  flopr   #(32) datareg  (clk, reset, readdata, data);
  // register file logic
  mux2    #(5)  regdstmux(instr[20:16], instr[15:11], regdst, writereg);
  mux2    #(32) wdmux    (aluout, data, memtoreg, wd3);
  regfile       rf       (clk, regwrite, instr[25:21], instr[20:16],
                          writereg, wd3, rd1, rd2);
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
endmodule
