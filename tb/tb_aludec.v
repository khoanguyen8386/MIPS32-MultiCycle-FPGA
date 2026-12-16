// tb_aludec: automatic check of the ALU decoder truth table
module tb_aludec;
  reg  [5:0] funct;
  reg  [1:0] aluop;
  wire [2:0] alucontrol;
  integer errors = 0;
  aludec dut (funct, aluop, alucontrol);
  task t(input [1:0] op, input [5:0] f, input [2:0] e);   // one table row
    begin
      aluop = op; funct = f; #1;
      if (alucontrol !== e) begin
        $display("ERROR aluop=%b funct=%b -> %b (exp %b)", op, f, alucontrol, e);
        errors = errors + 1;
      end else
        $display("ok  aluop=%b funct=%b -> alucontrol=%b", op, f, alucontrol);
    end
  endtask
  initial begin
    t(2'b00, 6'bxxxxxx, 3'b010);   // lw, sw, addi -> add
    t(2'b01, 6'bxxxxxx, 3'b110);   // beq          -> sub
    t(2'b10, 6'b100000, 3'b010);   // add
    t(2'b10, 6'b100010, 3'b110);   // sub
    t(2'b10, 6'b100100, 3'b000);   // and
    t(2'b10, 6'b100101, 3'b001);   // or
    t(2'b10, 6'b101010, 3'b111);   // slt
    $display("aludec: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
