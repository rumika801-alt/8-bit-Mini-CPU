// Code your testbench here
// or browse Examples
module tb;
  reg  [7:0] a, b;
  reg  [2:0] op;
  wire [7:0] y;
  wire z, c, n;
  integer errors = 0;

  alu uut (.a(a), .b(b), .op(op), .y(y), .z(z), .c(c), .n(n));

  task test(input [2:0] o, input [7:0] x, input [7:0] w,
            input [7:0] ey, input ec, input ez, input en);
    begin
      op = o; a = x; b = w; #1;
      if (y !== ey || c !== ec || z !== ez || n !== en) begin
        $display("FAIL op=%0d a=%h b=%h : y=%h c=%b z=%b n=%b (expected y=%h c=%b z=%b n=%b)",
                 o, x, w, y, c, z, n, ey, ec, ez, en);
        errors = errors + 1;
      end else
        $display("pass op=%0d a=%h b=%h -> y=%h", o, x, w, y);
      #9;
    end
  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);

    //   op   a     b     y     c  z  n
    test(0, 8'd10, 8'd20, 8'd30, 0, 0, 0);   // ADD
    test(0, 8'hFF, 8'h01, 8'h00, 1, 1, 0);   // ADD carry + zero
    test(0, 8'h7F, 8'h01, 8'h80, 0, 0, 1);   // ADD negative flag
    test(1, 8'd20, 8'd20, 8'h00, 0, 1, 0);   // SUB zero
    test(1, 8'd5,  8'd10, 8'hFB, 1, 0, 1);   // SUB borrow
    test(2, 8'hF0, 8'h3C, 8'h30, 0, 0, 0);   // AND
    test(3, 8'hF0, 8'h0F, 8'hFF, 0, 0, 1);   // OR
    test(4, 8'hAA, 8'hAA, 8'h00, 0, 1, 0);   // XOR
    test(5, 8'h0F, 8'h00, 8'hF0, 0, 0, 1);   // NOT
    test(6, 8'h81, 8'h00, 8'h02, 1, 0, 0);   // SHL
    test(7, 8'h03, 8'h00, 8'h01, 1, 0, 0);   // SHR

    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("%0d TEST(S) FAILED", errors);
    $finish;
  end
endmodule