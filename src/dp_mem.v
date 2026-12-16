// dp_mem: LAB 8a - datapath stage 3: + lw and sw
//   adds: IorD mux (PC or ALUOut -> Adr), Data register, MemtoReg mux,
//         WriteData = B to the memory
module dp_mem (input         clk, reset,
               input         pcen, irwrite, regwrite,
               input         alusrca, iord, memtoreg, regdst,
               input  [1:0]  alusrcb,
               input  [2:0]  alucontrol,
               output [5:0]  op, funct,
               output        zero,
               output [31:0] adr, writedata,
               input  [31:0] readdata);
  wire [4:0]  writereg;
  wire [31:0] pc, instr, data, a, srca, srcb, aluresult, aluout;
  wire [31:0] signimm, signimmsh, wd3, rd1, rd2;
  assign op = instr[31:26];  assign funct = instr[5:0];
  flopenr #(32) pcreg    (clk, reset, pcen, aluresult, pc);   // PC' = ALUResult
  mux2    #(32) adrmux   (pc, aluout, iord, adr);              // NEW
  flopenr #(32) instrreg (clk, reset, irwrite, readdata, instr);
  flopr   #(32) datareg  (clk, reset, readdata, data);         // NEW
  mux2    #(5)  regdstmux(instr[20:16], instr[15:11], regdst, writereg);
  mux2    #(32) wdmux    (aluout, data, memtoreg, wd3);        // NEW
  regfile       rf       (clk, regwrite, instr[25:21], instr[20:16],
                          writereg, wd3, rd1, rd2);
  signext       se       (instr[15:0], signimm);
  sl2           immsh    (signimm, signimmsh);
  flopr   #(32) areg     (clk, reset, rd1, a);
  flopr   #(32) breg     (clk, reset, rd2, writedata);         // B -> memory WD
  mux2    #(32) srcamux  (pc, a, alusrca, srca);
  mux4    #(32) srcbmux  (writedata, 32'd4, signimm, signimmsh, alusrcb, srcb);
  alu           alu      (srca, srcb, alucontrol, aluresult, zero);
  flopr   #(32) alureg   (clk, reset, aluresult, aluout);
endmodule
