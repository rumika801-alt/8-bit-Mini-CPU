// Program counter 
module pc (
  input            clk, rst, load,
  input      [7:0] load_val,
  output reg [7:0] pc_out
);
  always @(posedge clk) begin
    if (rst)       pc_out <= 8'd0;
    else if (load) pc_out <= load_val;   // jump
    else           pc_out <= pc_out + 8'd1;
  end
endmodule
