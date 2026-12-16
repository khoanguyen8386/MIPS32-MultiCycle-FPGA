// maindec_exp12: Extended 15-state Moore FSM for Multi-Cycle MIPS (Lab Exercise 12)
//   Adds: bne (op = 6'b000101 -> S12 BNEEX, 3 cycles)
//         ori (op = 6'b001101 -> S13 ORIEX -> S14 ORIWB, 4 cycles)
module maindec_exp12 #(parameter [1:0] BUG_MODE = 2'd0)
  (input            clk, reset,
   input      [5:0] op,
   output           pcwrite, memwrite, irwrite, regwrite,
   output           alusrca, branch, bne, zeroext, iord, memtoreg, regdst,
   output     [1:0] alusrcb, pcsrc,
   output     [1:0] aluop,
   output reg [3:0] state);

  // State encoding (15 states: S0..S14)
  parameter FETCH   = 4'd0;   // S0  IR <- Mem[PC], PC <- PC + 4
  parameter DECODE  = 4'd1;   // S1  A, B <- R[rs], R[rt]; ALUOut <- BTA
  parameter MEMADR  = 4'd2;   // S2  ALUOut <- A + SignImm
  parameter MEMRD   = 4'd3;   // S3  Data <- Mem[ALUOut]
  parameter MEMWB   = 4'd4;   // S4  R[rt] <- Data
  parameter MEMWR   = 4'd5;   // S5  Mem[ALUOut] <- B
  parameter RTYPEEX = 4'd6;   // S6  ALUOut <- A op B
  parameter RTYPEWB = 4'd7;   // S7  R[rd] <- ALUOut
  parameter BEQEX   = 4'd8;   // S8  if (A == B) PC <- ALUOut
  parameter ADDIEX  = 4'd9;   // S9  ALUOut <- A + SignImm
  parameter ADDIWB  = 4'd10;  // S10 R[rt] <- ALUOut
  parameter JEX     = 4'd11;  // S11 PC <- {PC[31:28], addr, 00}
  parameter BNEEX   = 4'd12;  // S12 if (A != B) PC <- ALUOut       (NEW)
  parameter ORIEX   = 4'd13;  // S13 ALUOut <- A | ZeroImm          (NEW)
  parameter ORIWB   = 4'd14;  // S14 R[rt] <- ALUOut                (NEW)

  // Opcodes
  parameter LW    = 6'b100011, SW  = 6'b101011, RTYPE = 6'b000000;
  parameter BEQ   = 6'b000100, BNE = 6'b000101, ADDI  = 6'b001000;
  parameter ORI   = 6'b001101, J   = 6'b000010;

  reg [3:0]  nextstate;
  reg [16:0] controls;

  // 1) State register
  always @(posedge clk or posedge reset)
    if (reset) state <= FETCH;
    else       state <= nextstate;

  // 2) Next-state logic
  always @(*)
    case (state)
      FETCH:   nextstate = DECODE;
      DECODE:  case (op)
                 LW:      nextstate = MEMADR;
                 SW:      nextstate = MEMADR;
                 RTYPE:   nextstate = RTYPEEX;
                 BEQ:     nextstate = BEQEX;
                 BNE:     nextstate = BNEEX;
                 ADDI:    nextstate = ADDIEX;
                 ORI:     nextstate = ORIEX;
                 J:       nextstate = JEX;
                 default: nextstate = FETCH;
               endcase
      MEMADR:  nextstate = (op == LW) ? MEMRD : MEMWR;
      MEMRD:   nextstate = MEMWB;
      MEMWB:   nextstate = FETCH;
      MEMWR:   nextstate = FETCH;
      RTYPEEX: nextstate = RTYPEWB;
      RTYPEWB: nextstate = FETCH;
      BEQEX:   nextstate = FETCH;
      ADDIEX:  nextstate = ADDIWB;
      ADDIWB:  nextstate = FETCH;
      JEX:     nextstate = FETCH;
      BNEEX:   nextstate = FETCH;
      ORIEX:   nextstate = ORIWB;
      ORIWB:   nextstate = FETCH;
      default: nextstate = FETCH;
    endcase

  // 3) Moore output logic (17 bits)
  // {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, bne, zeroext, iord, memtoreg, regdst, alusrcb[1:0], pcsrc[1:0], aluop[1:0]}
  assign {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, bne, zeroext,
          iord, memtoreg, regdst, alusrcb, pcsrc, aluop} = controls;

  always @(*)
    case (state)                   // pmirabnzimr_bb_pp_aa
      FETCH:   controls = 17'b10100000000_01_00_00;
      DECODE:  controls = 17'b00000000000_11_00_00;
      MEMADR:  controls = 17'b00001000000_10_00_00;
      MEMRD:   controls = 17'b00000000100_00_00_00;
      MEMWB:   controls = 17'b00010000010_00_00_00;
      MEMWR:   controls = 17'b01000000100_00_00_00;
      RTYPEEX: controls = 17'b00001000000_00_00_10;
      RTYPEWB: controls = 17'b00010000001_00_00_00;
      BEQEX:   controls = 17'b00001100000_00_01_01;
      ADDIEX:  controls = 17'b00001000000_10_00_00;
      ADDIWB:  controls = 17'b00010000000_00_00_00;
      JEX:     controls = 17'b10000000000_00_10_00;
      // BUG_MODE == 1 injects PCSrc = 00 instead of 01 in BNEEX
      BNEEX:   controls = (BUG_MODE == 2'd1) ? 17'b00001010000_00_00_01
                                             : 17'b00001010000_00_01_01;
      // BUG_MODE == 3 injects zeroext = 0 instead of 1 in ORIEX
      ORIEX:   controls = (BUG_MODE == 2'd3) ? 17'b00001000000_10_00_11
                                             : 17'b00001001000_10_00_11;
      ORIWB:   controls = 17'b00010000000_00_00_00;
      default: controls = 17'b0;
    endcase
endmodule
