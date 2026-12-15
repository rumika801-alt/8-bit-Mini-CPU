// Code your design here
module alu (
  input  [7:0] a, b,
  input  [2:0] op,
  output reg [7:0] y,
  output reg z, c, n
);
  reg [8:0] t;
  always @* begin
    case (op)
      3'd0: t = {1'b0,a} + {1'b0,b};   // ADD
      3'd1: t = {1'b0,a} - {1'b0,b};   // SUB (c = borrow)
      3'd2: t = {1'b0, a & b};         // AND
      3'd3: t = {1'b0, a | b};         // OR
      3'd4: t = {1'b0, a ^ b};         // XOR
      3'd5: t = {1'b0, ~a};            // NOT
      3'd6: t = {a, 1'b0};             // SHL (c = old a[7])
      3'd7: t = {a[0], 1'b0, a[7:1]};  // SHR (c = old a[0])
    endcase
    y = t[7:0];
    c = t[8];
    z = (t[7:0] == 8'd0);
    n = t[7];
  end
endmodule