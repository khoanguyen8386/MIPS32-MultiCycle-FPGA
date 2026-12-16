// aludec_exp12: Extended ALU decoder for Multi-Cycle MIPS (adds aluop = 2'b11 -> OR for ori)
module aludec_exp12 (input      [5:0] funct,
                     input      [1:0] aluop,
                     output reg [2:0] alucontrol);
  always @(*)
    case (aluop)
      2'b00: alucontrol = 3'b010;            // add (FETCH, DECODE, MEMADR, ADDIEX)
      2'b01: alucontrol = 3'b110;            // sub (BEQEX, BNEEX)
      2'b11: alucontrol = 3'b001;            // or  (ORIEX - NEW)
      default: case (funct)                  // 2'b10: R-type
        6'b100000: alucontrol = 3'b010;      // add
        6'b100010: alucontrol = 3'b110;      // sub
        6'b100100: alucontrol = 3'b000;      // and
        6'b100101: alucontrol = 3'b001;      // or
        6'b101010: alucontrol = 3'b111;      // slt
        default:   alucontrol = 3'b010;
      endcase
    endcase
endmodule
