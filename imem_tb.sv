// Testbench 
module tb;
  reg  [7:0]  addr = 0;
  wire [15:0] instr;
  integer errors = 0;
  integer f;

  imem uut (.addr(addr), .instr(instr));

  task check(input [15:0] got, input [15:0] expected);
    if (got !== expected) begin
      $display("FAIL: got %h expected %h", got, expected);
      errors = errors + 1;
    end else
      $display("pass: %h", got);
  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);

    // create program.hex (stands in for adding the file tab)
    f = $fopen("program.hex", "w");
    $fwrite(f, "1234\nABCD\n00FF\n5A5A\n");
    $fclose(f);

    // load the hex file into the instruction memory
    $readmemh("program.hex", uut.mem);

    addr = 0; #10; check(instr, 16'h1234);
    addr = 1; #10; check(instr, 16'hABCD);
    addr = 2; #10; check(instr, 16'h00FF);
    addr = 3; #10; check(instr, 16'h5A5A);
    addr = 4; #10; check(instr, 16'h0000);   // past the file, stays 0

    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("%0d TEST(S) FAILED", errors);
    $finish;
  end
endmodule