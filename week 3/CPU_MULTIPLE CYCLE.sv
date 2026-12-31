// CPU_MULTIPLE CYCLE 

// ---------- ALU ----------
module alu (
  input  [7:0] a, b,
  input  [2:0] op,
  output reg [7:0] y,
  output reg z, c, n
);
  reg [8:0] t;
  always @* begin
    t = 9'd0;
    case (op)
      3'd0: t = {1'b0,a} + {1'b0,b};     // ADD
      3'd1: t = {1'b0,a} - {1'b0,b};     // SUB (c = borrow)
      3'd2: t = {1'b0, a & b};           // AND
      3'd3: t = {1'b0, a | b};           // OR
      3'd4: t = {1'b0, a ^ b};           // XOR
      3'd5: t = {1'b0, ~a};              // NOT (unary, c = 0)
      3'd6: t = {a, 1'b0};               // SHL (unary, c = old a[7])
      3'd7: t = {a[0], 1'b0, a[7:1]};    // SHR (unary, c = old a[0])
      default: t = 9'd0;
    endcase
    y = t[7:0];
    c = t[8];
    z = (t[7:0] == 8'd0);
    n = t[7];
  end
endmodule

// ---------- Register file ----------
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

// ---------- Program counter ----------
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

// ---------- Instruction memory ----------
module imem (
  input  [7:0]  addr,
  output [15:0] instr
);
  reg [15:0] mem [0:255];
  integer i;

  initial begin
    for (i = 0; i < 256; i = i + 1) mem[i] = 16'h0000;
    $readmemh("program.hex", mem);
  end

  assign instr = mem[addr];
endmodule

// ---------- Data memory ----------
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

// ---------- Control unit (FSM: FETCH -> EXECUTE -> WRITE-BACK) ----------
module control_unit (
  input            clk, rst,
  input      [3:0] opcode,
  output           ir_load, alu_load, pc_step, reg_we, mem_we,
  output reg       alu_src_imm, jump, branch, halt,
  output reg [2:0] alu_op,
  output reg [1:0] wb_sel,         // 0 = ALU result, 1 = immediate, 2 = data memory
  output reg [1:0] state
);
  localparam FETCH = 2'd0, EXEC = 2'd1, WB = 2'd2;

  reg dec_reg_we, dec_mem_we;

  // state register
  always @(posedge clk) begin
    if (rst) state <= FETCH;
    else case (state)
      FETCH:   state <= EXEC;
      EXEC:    state <= WB;
      WB:      state <= FETCH;
      default: state <= FETCH;
    endcase
  end

  // instruction decoder (depends only on the opcode)
  always @* begin
    dec_reg_we = 0; dec_mem_we = 0; alu_src_imm = 0;
    jump = 0; branch = 0; halt = 0;
    alu_op = 3'd0; wb_sel = 2'd0;

    case (opcode)
      4'h1: begin dec_reg_we = 1; wb_sel = 2'd1; end                         // LDI
      4'h2: begin dec_reg_we = 1; alu_op = 3'd0; end                         // ADD
      4'h3: begin dec_reg_we = 1; alu_op = 3'd0; alu_src_imm = 1; end        // ADDI
      4'h4: begin dec_reg_we = 1; alu_op = 3'd1; end                         // SUB
      4'h7: begin dec_reg_we = 1; wb_sel = 2'd2; end                         // LD
      4'h8: dec_mem_we = 1;                                                  // ST
      4'h9: jump = 1;                                                        // JMP
      4'hA: branch = 1;                                                      // BNZ
      4'hF: halt = 1;                                                        // HALT
      default: ;                                                             // NOP
    endcase
  end

  // what happens in each state
  assign ir_load  = (state == FETCH);
  assign alu_load = (state == EXEC);
  assign pc_step  = (state == WB);
  assign reg_we   = dec_reg_we & (state == WB);
  assign mem_we   = dec_mem_we & (state == WB);
endmodule

// ---------- CPU top (multi-cycle) ----------
module cpu (
  input        clk, rst,
  output [7:0] pc_out
);
  wire [15:0] instr;              // straight from instruction memory
  reg  [15:0] ir;                 // instruction register: holds the instruction for all 3 cycles
  reg  [7:0]  alu_out;            // ALU result register

  wire [3:0]  opcode = ir[15:12];
  wire [1:0]  rd     = ir[11:10];
  wire [1:0]  rs     = ir[9:8];
  wire [7:0]  imm    = ir[7:0];

  wire ir_load, alu_load, pc_step, reg_we, mem_we, alu_src_imm, jump, branch, halt;
  wire [2:0] alu_op;
  wire [1:0] wb_sel, state;
  wire [7:0] rdata1, rdata2, alu_b, alu_y, dmem_rdata, wb_data, load_val;
  wire alu_z, alu_c, alu_n;

  // registers that make it multi-cycle (reset to 0 so no x in the waveform)
  always @(posedge clk) begin
    if (rst) begin
      ir      <= 16'h0000;
      alu_out <= 8'h00;
    end else begin
      if (ir_load)  ir      <= instr;    // FETCH
      if (alu_load) alu_out <= alu_y;    // EXECUTE
    end
  end

  // PC control: hold the PC in every state except WRITE-BACK
  wire nz      = (rdata1 != 8'd0);
  wire take    = jump | (branch & nz);
  wire pc_hold = ~pc_step;
  wire pc_load = pc_hold | take | halt;
  assign load_val = (pc_hold | halt) ? pc_out : imm;

  assign alu_b   = alu_src_imm ? imm : rdata2;
  assign wb_data = (wb_sel == 2'd1) ? imm :
                   (wb_sel == 2'd2) ? dmem_rdata : alu_out;

  control_unit u_ctrl (.clk(clk), .rst(rst), .opcode(opcode),
                       .ir_load(ir_load), .alu_load(alu_load), .pc_step(pc_step),
                       .reg_we(reg_we), .mem_we(mem_we),
                       .alu_src_imm(alu_src_imm), .jump(jump), .branch(branch),
                       .halt(halt), .alu_op(alu_op), .wb_sel(wb_sel), .state(state));

  pc      u_pc   (.clk(clk), .rst(rst), .load(pc_load), .load_val(load_val), .pc_out(pc_out));
  imem    u_imem (.addr(pc_out), .instr(instr));
  regfile u_rf   (.clk(clk), .we(reg_we & ~rst), .waddr(rd), .raddr1(rd), .raddr2(rs),
                  .wdata(wb_data), .rdata1(rdata1), .rdata2(rdata2));
  alu     u_alu  (.a(rdata1), .b(alu_b), .op(alu_op), .y(alu_y),
                  .z(alu_z), .c(alu_c), .n(alu_n));
  dmem    u_dmem (.clk(clk), .we(mem_we & ~rst), .addr(imm), .wdata(rdata1),
                  .rdata(dmem_rdata));
endmodule