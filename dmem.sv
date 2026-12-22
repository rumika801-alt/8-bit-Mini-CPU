// Data Memory 
module dmem (
  input        clk, we,
  input  [7:0] addr, wdata,
  output [7:0] rdata
);
  reg [7:0] mem [0:255];
  integer i;

  initial begin
    // clear everything to 0 first
    for (i = 0; i < 256; i = i + 1) mem[i] = 8'h00;
    // then load starting values from the hex file
    $readmemh("data.hex", mem);
  end

  
  always @(posedge clk)
    if (we) mem[addr] <= wdata;

  // read anytime
  assign rdata = mem[addr];
endmodule