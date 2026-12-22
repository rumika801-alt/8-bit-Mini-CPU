// Testbench
module tb;
  reg clk = 0;
  reg rst = 1, load = 0;
  reg [7:0] load_val = 0;
  wire [7:0] pc_out;
  integer errors = 0;

  pc uut (.clk(clk), .rst(rst), .load(load), .load_val(load_val), .pc_out(pc_out));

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

    // reset
    @(posedge clk); #1;
    check(pc_out, 8'h00);

    // count up 3 times
    rst = 0;
    repeat (3) @(posedge clk);
    #1; check(pc_out, 8'h03);

    // jump to 0x20
    load = 1; load_val = 8'h20;
    @(posedge clk); #1;
    check(pc_out, 8'h20);

    // keep counting after the jump
    load = 0;
    @(posedge clk); #1;
    check(pc_out, 8'h21);

    // reset again
    rst = 1;
    @(posedge clk); #1;
    check(pc_out, 8'h00);

    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("%0d TEST(S) FAILED", errors);
    $finish;
  end
endmodule