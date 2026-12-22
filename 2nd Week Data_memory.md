# 8-bit Data Memory 
A 256 x 8-bit data memory with a synchronous write port and an instant read port. Its starting contents can be loaded from a `.hex` file.

## About
The data memory is the CPU's RAM. It holds 256 bytes, each 8 bits wide, addressed by an 8-bit address. Reading is combinational: the byte at `addr` appears on `rdata` straight away. Writing is synchronous: on the rising clock edge, if write enable (`we`) is 1, `wdata` is stored at `addr`. With `we = 0` the memory keeps its contents. At the start of simulation every location is cleared to 0, then `$readmemh` loads `data.hex` so the memory can start with chosen values. Load and store instructions will use this block to move data between the registers and memory.

## Ports

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `clk` | in | 1 | Clock |
| `we` | in | 1 | Write enable |
| `addr` | in | 8 | Address to read or write |
| `wdata` | in | 8 | Data to write |
| `rdata` | out | 8 | Data read from `addr` |

## Behaviour

| Condition | Result |
|-----------|--------|
| Rising `clk` edge and `we = 1` | `mem[addr]` is loaded with `wdata` |
| Rising `clk` edge and `we = 0` | No change |
| Any time | `rdata = mem[addr]` |

## Loading from a .hex file

`data.hex` holds one byte per line, written as 2 hex digits. Line 1 goes to address 0, line 2 to address 1, and so on.

| Address | `data.hex` line |
|---------|-----------------|
| 0 | `11` |
| 1 | `22` |
| 2 | `33` |
| 3 | `44` |

## Files

| File | Description |
|------|-------------|
| `dmem.sv` | Data memory RTL |
| `dmem_tb.sv` | Self-checking testbench |
| `data.hex` | Initial memory contents |

## Expected output

```
pass: 11
pass: 22
pass: 33
pass: 44
pass: 00
pass: 77
pass: 00
pass: 77
ALL TESTS PASSED
```

## Waveform
<img width="1600" height="220" alt="data  mem" src="https://github.com/user-attachments/assets/381a680c-80f8-4c4f-bde7-4d8a99f25681" />
