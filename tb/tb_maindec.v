// tb_maindec: AUTOMATIC testbench for the controller FSM
//   for every opcode: run from FETCH back to FETCH, check the state
//   sequence AND the control outputs in every state
module tb_maindec;
  reg        clk = 0, reset = 1;
  reg  [5:0] op;
  wire       pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord, memtoreg, regdst;
  wire [1:0] alusrcb, pcsrc, aluop;
  wire [3:0] state;
  integer errors = 0, k;
  maindec dut (clk, reset, op, pcwrite, memwrite, irwrite, regwrite, alusrca, branch,
               iord, memtoreg, regdst, alusrcb, pcsrc, aluop, state);
  always #5 clk = ~clk;
  // reference: the state-output table, written signal by signal
  task expect_outputs(input [3:0] s);
    reg [14:0] e, got;
    begin
      e = 0;                                           // all signals 0 by default
      case (s)
        0:  begin e[14] = 1; e[12] = 1; e[5:4] = 2'b01; end   // PCWrite IRWrite, SrcB=4
        1:  e[5:4] = 2'b11;                                    // SrcB = SignImm<<2
        2:  begin e[10] = 1; e[5:4] = 2'b10; end               // SrcA=A, SrcB=SignImm
        3:  e[8] = 1;                                          // IorD
        4:  begin e[11] = 1; e[7] = 1; end                     // RegWrite, MemtoReg
        5:  begin e[13] = 1; e[8] = 1; end                     // MemWrite, IorD
        6:  begin e[10] = 1; e[1:0] = 2'b10; end               // SrcA=A, ALUOp=10
        7:  begin e[11] = 1; e[6] = 1; end                     // RegWrite, RegDst
        8:  begin e[10] = 1; e[9] = 1; e[3:2] = 2'b01; e[1:0] = 2'b01; end
        9:  begin e[10] = 1; e[5:4] = 2'b10; end
        10: e[11] = 1;
        11: begin e[14] = 1; e[3:2] = 2'b10; end
      endcase
      got = {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord,
             memtoreg, regdst, alusrcb, pcsrc, aluop};
      if (got !== e) begin
        $display("ERROR op=%b S%0d: controls %b expected %b", op, s, got, e);
        errors = errors + 1;
      end
    end
  endtask
  // run one instruction; seq = expected states, 4 bits each, first state in the top bits
  task run(input [5:0] o, input [23:0] seq, input integer n, input [8*4-1:0] name);
    begin
      op = o;
      for (k = 0; k < n; k = k + 1) begin
        @(negedge clk);
        if (state !== seq[23 - 4*k -: 4]) begin
          $display("ERROR %s: cycle %0d state S%0d expected S%0d", name, k, state, seq[23 - 4*k -: 4]);
          errors = errors + 1;
        end
        expect_outputs(state);
      end
      $display("%-4s: %0d cycles checked", name, n);
    end
  endtask
  initial begin
    #16 reset = 0;             // after the edge at 15 ns
    run(6'b100011, 24'h012340, 5, "lw");     // S0 S1 S2 S3 S4
    run(6'b101011, 24'h012500, 4, "sw");     // S0 S1 S2 S5
    run(6'b000000, 24'h016700, 4, "R");      // S0 S1 S6 S7
    run(6'b000100, 24'h018000, 3, "beq");    // S0 S1 S8
    run(6'b001000, 24'h019A00, 4, "addi");   // S0 S1 S9 S10
    run(6'b000010, 24'h01B000, 3, "j");      // S0 S1 S11
    @(negedge clk); if (state !== 0) begin $display("ERROR: not back in FETCH"); errors = errors + 1; end
    $display("maindec FSM: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
