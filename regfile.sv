// REGISTER FILE 
module regfile (
  input        clk, we,
  input  [1:0] waddr, raddr1, raddr2,
  input  [7:0] wdata,
  output [7:0] rdata1, rdata2
);
  reg [7:0] r [0:3];
  integer i;

  // start all registers at 0
  initial for (i = 0; i < 4; i = i + 1) r[i] = 8'd0;

  // write on clock edge
  always @(posedge clk)
    if (we) r[waddr] <= wdata;

  // read anytime
  assign rdata1 = r[raddr1];
  assign rdata2 = r[raddr2];
endmodule