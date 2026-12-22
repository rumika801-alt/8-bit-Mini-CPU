# 8-bit Program Counter 

A synchronous 8-bit program counter that holds the address of the current instruction. It is the block that steps the CPU through instruction memory.

## About

The program counter (PC) stores the address of the instruction the CPU is about to fetch. On every rising clock edge it does one of three things. If reset (`rst`) is 1, it goes back to address 0, the start of the program. If load (`load`) is 1, it jumps to the address on `load_val`, which is how jump and branch instructions work. Otherwise it adds 1, moving on to the next instruction. Reset has the highest priority, then load, then the normal count-up. Because it is 8 bits wide, it can address 256 instructions and wraps from `FF` back to `00`.

## Ports

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `clk` | in | 1 | Clock |
| `rst` | in | 1 | Synchronous reset, PC goes to 0 |
| `load` | in | 1 | Jump enable |
| `load_val` | in | 8 | Address to jump to |
| `pc_out` | out | 8 | Current instruction address |

## Behaviour

| Condition (on rising `clk`) | Result |
|-----------------------------|--------|
| `rst = 1` | `pc_out = 0` |
| `rst = 0`, `load = 1` | `pc_out = load_val` |
| `rst = 0`, `load = 0` | `pc_out = pc_out + 1` |

## Files

| File | Description |
|------|-------------|
| `pc.sv` | Program counter RTL |
| `pc_tb.sv` | Self-checking testbench |

## Expected output

```
pass: 00
pass: 03
pass: 20
pass: 21
pass: 00
ALL TESTS PASSED
```

## Waveform
<img width="1600" height="184" alt="PC" src="https://github.com/user-attachments/assets/33bcaa49-d0a4-4502-8488-99deab752844" />
