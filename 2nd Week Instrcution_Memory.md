# 16-bit Instruction Memory 

A 256 x 16-bit read-only instruction memory that loads its program from a `.hex` file at the start of simulation.

## About

The instruction memory stores the program the CPU runs. It holds 256 instructions, each 16 bits wide, and is addressed by the 8-bit program counter. Reading is combinational: the instruction at `addr` appears on `instr` straight away. At the start of simulation, every location is first cleared to 0, then `$readmemh` loads `program.hex` into memory, one instruction per line starting at address 0. To change the program you only edit the `.hex` file, with no changes to the Verilog. Later, a Python assembler will generate this file from assembly code.

## Ports

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `addr` | in | 8 | Instruction address (from the program counter) |
| `instr` | out | 16 | Instruction stored at that address |

## Loading from a .hex file

`program.hex` holds one 16-bit instruction per line, written as 4 hex digits. Line 1 goes to address 0, line 2 to address 1, and so on.

| Address | `program.hex` line |
|---------|--------------------|
| 0 | `1234` |
| 1 | `ABCD` |
| 2 | `00FF` |
| 3 | `5A5A` |

## Files

| File | Description |
|------|-------------|
| `imem.sv` | Instruction memory RTL |
| `imem_tb.sv` | Self-checking testbench |
| `program.hex` | Program loaded into memory |

## Expected output

```
pass: 1234
pass: abcd
pass: 00ff
pass: 5a5a
pass: 0000
ALL TESTS PASSED
```

## Waveform
<img width="1600" height="133" alt="mc" src="https://github.com/user-attachments/assets/50112e9f-c8c5-4c71-8e84-17c076ed0d8b" />

