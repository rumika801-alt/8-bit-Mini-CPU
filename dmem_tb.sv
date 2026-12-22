//  Testbench
module tb;
  reg clk = 0;
  reg we = 0;
  reg [7:0] addr = 0, wdata = 0;
  wire [7:0] rdata;
  integer errors = 0;
  integer f;

  dmem uut (.clk(clk), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata));

  always #5 clk = ~clk;

  task check(input [7:0] got, input [7:0] expected);
    if (got !== expected) begin
      $display("FAIL: got %h expected %h", got, expected);
      errors = errors + 1;
    end else
      $display("pass: %h", got);
  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);

    // create data.hex (stands in for adding the file tab)
    f = $fopen("data.hex", "w");
    $fwrite(f, "11\n22\n33\n44\n");
    $fclose(f);

    // load the hex file into data memory
    $readmemh("data.hex", uut.mem);

    // 1. check the values loaded from the hex file
    addr = 0; #10; check(rdata, 8'h11);
    addr = 1; #10; check(rdata, 8'h22);
    addr = 2; #10; check(rdata, 8'h33);
    addr = 3; #10; check(rdata, 8'h44);
    addr = 4; #10; check(rdata, 8'h00);   // past the file, stays 0

    // 2. write 77 to address 10, then read it back
    @(negedge clk); we = 1; addr = 8'h10; wdata = 8'h77;
    @(negedge clk); we = 0;
    addr = 8'h10; #10; check(rdata, 8'h77);

    // 3. a different address is still 0
    addr = 8'h11; #10; check(rdata, 8'h00);

    // 4. write disabled: this must NOT change memory
    @(negedge clk); wdata = 8'hFF; addr = 8'h10;
    @(negedge clk); #1; check(rdata, 8'h77);

    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("%0d TEST(S) FAILED", errors);
    $finish;
  end
endmodule
