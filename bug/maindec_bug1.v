// maindec: main controller of the multicycle MIPS = a Moore FSM
//   state register + next-state logic (op) + output logic (state only)
module maindec (input            clk, reset,
                input      [5:0] op,
                output           pcwrite, memwrite, irwrite, regwrite,
                output           alusrca, branch, iord, memtoreg, regdst,
                output     [1:0] alusrcb, pcsrc,
                output     [1:0] aluop,
                output reg [3:0] state);
  // state encoding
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
  // opcodes
  parameter LW = 6'b100011, SW = 6'b101011, RTYPE = 6'b000000;
  parameter BEQ = 6'b000100, ADDI = 6'b001000, J = 6'b000010;

  reg [3:0]  nextstate;
  reg [14:0] controls;

  // 1) state register
  always @(posedge clk or posedge reset)
    if (reset) state <= FETCH;
    else       state <= nextstate;

  // 2) next-state logic
  always @(*)
    case (state)
      FETCH:   nextstate = DECODE;
      DECODE:  case (op)
                 LW:      nextstate = MEMADR;
                 SW:      nextstate = MEMADR;
                 RTYPE:   nextstate = RTYPEEX;
                 BEQ:     nextstate = BEQEX;
                 ADDI:    nextstate = ADDIEX;
                 J:       nextstate = JEX;
                 default: nextstate = 4'bx;     // illegal opcode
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
      default: nextstate = 4'bx;
    endcase

  // 3) output logic (Moore: depends on the state only)
  assign {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord,
          memtoreg, regdst, alusrcb, pcsrc, aluop} = controls;
  always @(*)
    case (state)                 // pmirabimr  bb pp aa
      FETCH:   controls = 15'b101000000_01_00_00;
      DECODE:  controls = 15'b000000000_11_00_00;
      MEMADR:  controls = 15'b000010000_10_00_00;
      MEMRD:   controls = 15'b000000100_00_00_00;
      MEMWB:   controls = 15'b000100010_00_00_00;
      MEMWR:   controls = 15'b010000100_00_00_00;
      RTYPEEX: controls = 15'b000010000_00_00_10;
      RTYPEWB: controls = 15'b000100001_00_00_00;
      BEQEX:   controls = 15'b000011000_00_00_01;  // BUG: PCSrc = 00
      ADDIEX:  controls = 15'b000010000_10_00_00;
      ADDIWB:  controls = 15'b000100000_00_00_00;
      JEX:     controls = 15'b100000000_00_10_00;
      default: controls = 15'bx;
    endcase
endmodule
