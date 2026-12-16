// ctrl_words.vh - the 15-bit control word of every FSM state (state-output table)
//   {PCWrite, MemWrite, IRWrite, RegWrite, ALUSrcA, Branch, IorD, MemtoReg, RegDst,
//    ALUSrcB[1:0], PCSrc[1:0], ALUOp[1:0]}
// In Labs 6-8 the TESTBENCH plays the controller and applies these words.
localparam [14:0] S0_FETCH   = 15'b101000000_01_00_00,
                  S1_DECODE  = 15'b000000000_11_00_00,
                  S2_MEMADR  = 15'b000010000_10_00_00,
                  S3_MEMRD   = 15'b000000100_00_00_00,
                  S4_MEMWB   = 15'b000100010_00_00_00,
                  S5_MEMWR   = 15'b010000100_00_00_00,
                  S6_EXECUTE = 15'b000010000_00_00_10,
                  S7_ALUWB   = 15'b000100001_00_00_00,
                  S8_BRANCH  = 15'b000011000_00_01_01,
                  S9_ADDIEX  = 15'b000010000_10_00_00,
                  S10_ADDIWB = 15'b000100000_00_00_00,
                  S11_JUMP   = 15'b100000000_00_10_00,
                  IDLE       = 15'b000000000_00_00_00;   // nothing is written
localparam [5:0]  OP_RTYPE = 6'b000000, OP_LW = 6'b100011, OP_SW = 6'b101011,
                  OP_BEQ = 6'b000100, OP_ADDI = 6'b001000, OP_J = 6'b000010;
