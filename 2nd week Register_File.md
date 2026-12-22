# 8-bit Register File 

A 4 x 8-bit register file with two read ports and one write port. It is the storage block of an 8-bit mini CPU: it holds the values the ALU works on and the results it produces.

## About

The register file contains four 8-bit registers (R0 to R3), all cleared to 0 at start-up. Reading is combinational, so `rdata1` and `rdata2` show the selected registers straight away and can be read at the same time. Writing is synchronous: the value on `wdata` is stored in register `waddr` on the rising clock edge, but only when write enable (`we`) is 1. With `we = 0` the registers hold their values. Two read ports let the CPU fetch both ALU operands in one cycle, and a single write port saves the result back.

## Ports

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `clk` | in | 1 | Clock |
| `we` | in | 1 | Write enable |
| `waddr` | in | 2 | Register number to write |
| `wdata` | in | 8 | Data to write |
| `raddr1` | in | 2 | Register number for read port 1 |
| `raddr2` | in | 2 | Register number for read port 2 |
| `rdata1` | out | 8 | Read data, port 1 |
| `rdata2` | out | 8 | Read data, port 2 |

## Behaviour

| Condition | Result |
|-----------|--------|
| Rising `clk` edge and `we = 1` | `r[waddr]` is loaded with `wdata` |
| Rising `clk` edge and `we = 0` | No change |
| Any time | `rdata1 = r[raddr1]`, `rdata2 = r[raddr2]` |

## Files

| File | Description |
|------|-------------|
| `regfile.sv` | Register file RTL |
| `regfile_tb.sv` | Self-checking testbench |

## Expected output

```
pass: 55
pass: a3
pass: 55
pass: 00
ALL TESTS PASSED
```

## Waveform
<img width="941" height="181" alt="Register_File" src="https://github.com/user-attachments/assets/896783b7-a078-4ae4-b368-cf6d8b17bbce" />
