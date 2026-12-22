// REGISTER FILE _ TESTBENCH 
module tb;
  reg clk = 0;
  reg we = 0;
  reg [1:0] waddr = 0, raddr1 = 0, raddr2 = 0;
  reg [7:0] wdata = 0;
  wire [7:0] rdata1, rdata2;
  integer errors = 0;

  regfile uut (.clk(clk), .we(we), .waddr(waddr), .raddr1(raddr1),
               .raddr2(raddr2), .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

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

    // write R1 = 55, then R2 = A3
    @(negedge clk); we = 1; waddr = 1; wdata = 8'h55;
    @(negedge clk); waddr = 2; wdata = 8'hA3;

    // stop writing, try to write FF to R1 (must be ignored), read R1 and R2
    @(negedge clk); we = 0; waddr = 1; wdata = 8'hFF;
    raddr1 = 1; raddr2 = 2; #1;
    check(rdata1, 8'h55);     // R1 holds 55
    check(rdata2, 8'hA3);     // R2 holds A3

    @(negedge clk); #1;
    check(rdata1, 8'h55);     // still 55 because we = 0

    raddr1 = 0; #1;
    check(rdata1, 8'h00);     // R0 untouched

    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("%0d TEST(S) FAILED", errors);
    $finish;
  end
endmodule
