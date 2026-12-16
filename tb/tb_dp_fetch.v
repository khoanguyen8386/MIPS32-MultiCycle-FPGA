// tb_dp_fetch: LAB 6 - test of the fetch path (the testbench drives PCEn, IRWrite)
//   pattern: one FETCH cycle (PCEn = IRWrite = 1) then one HOLD cycle (both 0)
module tb_dp_fetch;
  reg         clk = 0, reset = 1, pcen = 0, irwrite = 0;
  wire [31:0] adr, readdata, pc, instr;
  reg  [31:0] prog [0:63];                       // reference copy of the program
  integer     cyc = 0, k, errors = 0;
  dp_fetch dut (clk, reset, pcen, irwrite, adr, readdata, pc, instr);
  mem #("../prog/main/memfile.dat") memory (clk, 1'b0, adr, 32'b0, readdata);
  always #5 clk = ~clk;                          // rising edges at 5, 15, 25 ... ns
  task step(input p, input ir);                  // apply controls for ONE clock cycle
    begin
      pcen = p; irwrite = ir; #3;                // mid-cycle: print what the hardware does
      $display("%3d  %b    %b     %h  %h  %h  %h", cyc, pcen, irwrite, pc, adr, readdata, instr);
      @(posedge clk); #1; cyc = cyc + 1;
    end
  endtask
  initial begin
    $readmemh("../prog/main/memfile.dat", prog);
    $dumpfile("dp_fetch.vcd"); $dumpvars(0, tb_dp_fetch);
    @(posedge clk); #1 reset = 0;
    $display("cyc pcen irwrite pc        adr       readdata  instr(IR)");
    for (k = 0; k < 4; k = k + 1) begin
      step(1, 1);                                // FETCH: IR <- Mem[PC], PC <- PC + 4
      if (instr !== prog[k] || pc !== 4 * (k + 1)) begin
        $display("ERROR after fetch %0d: IR=%h (exp %h) PC=%h (exp %h)", k, instr, prog[k], pc, 4 * (k + 1));
        errors = errors + 1;
      end
      step(0, 0);                                // HOLD: nothing may change
      if (instr !== prog[k] || pc !== 4 * (k + 1)) begin
        $display("ERROR in hold %0d: IR or PC changed", k); errors = errors + 1;
      end
    end
    $display("dp_fetch: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
