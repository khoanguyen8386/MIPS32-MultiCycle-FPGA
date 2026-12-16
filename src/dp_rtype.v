// dp_rtype: LAB 7 - datapath stage 2: fetch + R-type + addi
//   adds: register file, A, B, sign extend, <<2, ALUSrcA mux, ALUSrcB mux4,
//         ALUOut register, RegDst mux.   WD3 = ALUOut (no MemtoReg mux yet)
module dp_rtype (input         clk, reset,
                 input         pcen, irwrite, regwrite,
                 input         alusrca, regdst,
                 input  [1:0]  alusrcb,
                 input  [2:0]  alucontrol,
                 output [5:0]  op, funct,
                 output        zero,
                 output [31:0] adr,
                 input  [31:0] readdata);
  wire [4:0]  writereg;
  wire [31:0] pc, instr, a, b, srca, srcb, aluresult, aluout;
  wire [31:0] signimm, signimmsh, rd1, rd2;
  assign op = instr[31:26];  assign funct = instr[5:0];
  flopenr #(32) pcreg    (clk, reset, pcen, aluresult, pc);   // PC' = ALUResult
  assign adr = pc;
  flopenr #(32) instrreg (clk, reset, irwrite, readdata, instr);
  mux2    #(5)  regdstmux(instr[20:16], instr[15:11], regdst, writereg);
  regfile       rf       (clk, regwrite, instr[25:21], instr[20:16],
                          writereg, aluout, rd1, rd2);        // WD3 = ALUOut
  signext       se       (instr[15:0], signimm);
  sl2           immsh    (signimm, signimmsh);
  flopr   #(32) areg     (clk, reset, rd1, a);
  flopr   #(32) breg     (clk, reset, rd2, b);
  mux2    #(32) srcamux  (pc, a, alusrca, srca);
  mux4    #(32) srcbmux  (b, 32'd4, signimm, signimmsh, alusrcb, srcb);
  alu           alu      (srca, srcb, alucontrol, aluresult, zero);
  flopr   #(32) alureg   (clk, reset, aluresult, aluout);
endmodule
