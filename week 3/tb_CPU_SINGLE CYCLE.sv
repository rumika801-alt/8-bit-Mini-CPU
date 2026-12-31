module tb;
  reg clk = 0, rst = 1;
  integer errors = 0;
  integer f, k;
  reg [7:0] CYCLE = 0;
  wire [7:0] pc_out;

  cpu uut (.clk(clk), .rst(rst), .pc_out(pc_out));

  // clean signals for the waveform
  wire [7:0]  PC    = pc_out;
  wire [15:0] INSTR = uut.instr;
  wire [7:0]  R0    = uut.u_rf.r[0];
  wire [7:0]  R1    = uut.u_rf.r[1];
  wire [7:0]  R2    = uut.u_rf.r[2];
  wire [7:0]  R3    = uut.u_rf.r[3];
  wire [7:0]  MEM10 = uut.u_dmem.mem[8'h10];

  // expected R0 (running sum) and R1 (counter) after each loop pass
  reg [7:0] exp0 [0:9];
  reg [7:0] exp1 [0:9];

  always #5 clk = ~clk;

  function [8*5:1] mnem(input [3:0] op);
    case (op)
      4'h1: mnem = "LDI  ";
      4'h2: mnem = "ADD  ";
      4'h3: mnem = "ADDI ";
      4'h4: mnem = "SUB  ";
      4'h7: mnem = "LD   ";
      4'h8: mnem = "ST   ";
      4'h9: mnem = "JMP  ";
      4'hA: mnem = "BNZ  ";
      4'hF: mnem = "HALT ";
      default: mnem = "NOP  ";
    endcase
  endfunction

  task check(input [7:0] got, input [7:0] expected, input [8*10:1] name);
    if (got !== expected) begin
      $display("FAIL %0s: got %h expected %h", name, got, expected);
      errors = errors + 1;
    end else
      $display("pass %0s = %h", name, got);
  endtask

  // cycle counter
  always @(posedge clk) if (!rst) CYCLE <= CYCLE + 1;

  // trace: one line per cycle
  always @(posedge clk)
    if (!rst)
      $display("cyc=%0d pc=%h %0s instr=%h  R0=%h R1=%h R2=%h",
               CYCLE, PC, mnem(INSTR[15:12]), INSTR, R0, R1, R2);

  // loop check: when the PC reaches BNZ (address 4), ADD and ADDI are done
  always @(posedge clk)
    if (!rst && pc_out == 8'h04 && k < 10) begin
      if (R0 !== exp0[k] || R1 !== exp1[k]) begin
        $display("FAIL loop %0d: R0=%h R1=%h (expected R0=%h R1=%h)",
                 k+1, R0, R1, exp0[k], exp1[k]);
        errors = errors + 1;
      end else
        $display("pass loop %0d: R0=%h R1=%h", k+1, R0, R1);
      k = k + 1;
    end

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);              // dump everything under tb

    k = 0;
    exp0[0] = 8'h0A; exp0[1] = 8'h13; exp0[2] = 8'h1B; exp0[3] = 8'h22; exp0[4] = 8'h28;
    exp0[5] = 8'h2D; exp0[6] = 8'h31; exp0[7] = 8'h34; exp0[8] = 8'h36; exp0[9] = 8'h37;
    exp1[0] = 8'h09; exp1[1] = 8'h08; exp1[2] = 8'h07; exp1[3] = 8'h06; exp1[4] = 8'h05;
    exp1[5] = 8'h04; exp1[6] = 8'h03; exp1[7] = 8'h02; exp1[8] = 8'h01; exp1[9] = 8'h00;

    // create program.hex and load it into instruction memory
    #1;
    f = $fopen("program.hex", "w");
    $fwrite(f, "1000\n140A\n2100\n34FF\nA402\n8010\n7810\nF000\n");
    $fclose(f);
    $readmemh("program.hex", uut.u_imem.mem);

    // reset for 2 clocks, then run
    repeat (2) @(posedge clk);
    #1 rst = 0;

    // run until the PC reaches HALT at address 7 (safety limit 100 cycles)
    while (pc_out !== 8'h07 && CYCLE < 100) begin
      @(posedge clk); #1;
    end

    // a few extra cycles so the waveform shows the PC staying at 7
    repeat (4) @(posedge clk);
    #1;

    check(R0,     8'h37, "R0 sum");
    check(R1,     8'h00, "R1 count");
    check(R2,     8'h37, "R2 loaded");
    check(MEM10,  8'h37, "mem[10]");
    check(pc_out, 8'h07, "PC halted");
    if (k !== 10) begin
      $display("FAIL: loop ran %0d times, expected 10", k);
      errors = errors + 1;
    end

    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("%0d TEST(S) FAILED", errors);
    $finish;
  end
endmodule