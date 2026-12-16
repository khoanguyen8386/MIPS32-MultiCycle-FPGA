// top_de2_115_exp12: DE2-115 FPGA wrapper for Lab Exercise 12 (Multi-Cycle MIPS + bne + ori)
module top_de2_115_exp12 #(parameter DIV = 23, parameter DB = 19,
                           parameter MEMFILE = "exp12_prog.dat")
  (input         CLOCK_50,
   input  [1:0]  KEY,
   input  [17:0] SW,
   output [17:0] LEDR,
   output [6:0]  HEX0, HEX1, HEX2, HEX3,
   output [6:0]  HEX4, HEX5, HEX6, HEX7);

  wire        reset, step, cpu_clk, memwrite;
  wire        dbg_bne, dbg_zeroext;
  reg  [DIV:0] div = 0;
  wire [31:0] adr, writedata, readdata, pc, instr, aluout, regval, memval;
  wire [3:0]  state;
  reg  [31:0] cycles;
  reg         done;

  debounce #(DB) dbr (CLOCK_50, ~KEY[0], reset);
  debounce #(DB) dbs (CLOCK_50, ~KEY[1], step);
  always @(posedge CLOCK_50) div <= div + 1'b1;
  assign cpu_clk = SW[9] ? div[DIV] : step;

  mips_dbg_exp12 cpu (cpu_clk, reset, adr, writedata, memwrite, readdata,
                      SW[4:0], pc, instr, aluout, regval, state, dbg_bne, dbg_zeroext);
  mem_dbg #(MEMFILE) memory (cpu_clk, memwrite, adr, writedata, readdata, {1'b0, SW[4:0]}, memval);

  always @(posedge cpu_clk or posedge reset)
    if (reset) begin cycles <= 0; done <= 0; end
    else begin
      cycles <= cycles + 1;
      if (memwrite && adr == 32'd84 && writedata == 32'd7) done <= 1;
    end

  reg [31:0] v;
  always @(*)
    case (SW[7:5])
      3'd0: v = pc;       3'd1: v = instr;   3'd2: v = aluout;   3'd3: v = regval;
      3'd4: v = memval;   3'd5: v = cycles;  3'd6: v = adr;      default: v = writedata;
    endcase

  hex7seg h0 (v[3:0],   HEX0);
  hex7seg h1 (v[7:4],   HEX1);
  hex7seg h2 (v[11:8],  HEX2);
  hex7seg h3 (v[15:12], HEX3);
  hex7seg h4 (v[19:16], HEX4);
  hex7seg h5 (v[23:20], HEX5);
  hex7seg h6 (v[27:24], HEX6);
  hex7seg h7 (v[31:28], HEX7);

  assign LEDR = {6'b0, dbg_zeroext, dbg_bne, done, memwrite, cpu_clk, 3'b0, state};
endmodule
