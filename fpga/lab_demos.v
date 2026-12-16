// lab_demos: board-independent FPGA exercises of Labs 0-5 and 9
//   common I/O of both kits: 10 switches, 10 LEDs, 4 hex digits (16 bits),
//   btn_reset, btn_step (already debounced by the board top)
//   choose the exercise with the parameter LAB
module lab_demos #(parameter LAB = 0)
                 (input         clk,                 // board clock (not used by every lab)
                  input         btn_reset, btn_step,
                  input  [9:0]  sw,
                  output [9:0]  led,
                  output [15:0] hex);
  generate
    if (LAB == 0) begin : lab0                        // tool flow: switches -> LEDs and digits
      assign led = sw;
      assign hex = {6'b0, sw};
    end
    else if (LAB == 1) begin : lab1                   // mux4, WIDTH = 2
      wire [1:0] y;
      mux4 #(2) m (sw[1:0], sw[3:2], sw[5:4], sw[7:6], sw[9:8], y);
      assign led = {8'b0, y};
      assign hex = {14'b0, y};
    end
    else if (LAB == 2) begin : lab2                   // flopenr, WIDTH = 8, clock = STEP button
      wire [7:0] q;
      flopenr #(8) r (btn_step, btn_reset, sw[8], sw[7:0], q);
      assign led = {sw[8], 1'b0, q};
      assign hex = {8'b0, q};
    end
    else if (LAB == 3) begin : lab3                   // ALU: 4-bit signed operands
      reg  [2:0]  ctl;
      wire [31:0] a = {{28{sw[3]}}, sw[3:0]};       // sign-extended operands
      wire [31:0] b = {{28{sw[7]}}, sw[7:4]};
      wire [31:0] y;
      wire        zero;
      always @(*)
        case (sw[9:8])
          2'b00: ctl = 3'b010;                        // add
          2'b01: ctl = 3'b110;                        // sub
          2'b10: ctl = 3'b001;                        // or   (and: in simulation)
          default: ctl = 3'b111;                      // slt
        endcase
      alu u (a, b, ctl, y, zero);
      assign led = {zero, 5'b0, y[3:0]};
      assign hex = y[15:0];
    end
    else if (LAB == 4) begin : lab4                   // register file: STEP writes sw[9:5] into R[sw[4:0]]
      wire [31:0] rd1, rd2;
      regfile rf (btn_step, 1'b1, sw[4:0], 5'd0, sw[4:0], {27'b0, sw[9:5]}, rd1, rd2);
      assign led = {5'b0, rd1[4:0]};
      assign hex = rd1[15:0];
      wire unused = |rd2;
    end
    else if (LAB == 5) begin : lab5                   // memory: show Mem[sw[5:0]], sw[9] = upper half
      wire [31:0] rd;
      mem m (clk, 1'b0, {24'b0, sw[5:0], 2'b00}, 32'b0, rd);
      assign led = {4'b0, sw[5:0]};
      assign hex = sw[9] ? rd[31:16] : rd[15:0];
    end
    else begin : lab9                                 // main FSM: op = sw[5:0], clock = STEP button
      wire       pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord, memtoreg, regdst;
      wire [1:0] alusrcb, pcsrc, aluop;
      wire [3:0] state;
      maindec md (btn_step, btn_reset, sw[5:0], pcwrite, memwrite, irwrite, regwrite,
                  alusrca, branch, iord, memtoreg, regdst, alusrcb, pcsrc, aluop, state);
      assign led = {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, state};
      assign hex = {state, 3'b000, iord, memtoreg, regdst, alusrcb, pcsrc, aluop};
    end
  endgenerate
endmodule
