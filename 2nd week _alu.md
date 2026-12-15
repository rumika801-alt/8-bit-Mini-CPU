# 8-bit ALU (Verilog)

A combinational 8-bit Arithmetic Logic Unit with carry, zero and negative flags. 

## Operations

| `op` | Mnemonic | Result | Carry (`c`) |
|------|----------|--------|-------------|
| 000 | ADD | `a + b` | carry out |
| 001 | SUB | `a - b` | borrow |
| 010 | AND | `a & b` | 0 |
| 011 | OR  | `a \| b` | 0 |
| 100 | XOR | `a ^ b` | 0 |
| 101 | NOT | `~a` | 0 |
| 110 | SHL | `a << 1` | old `a[7]` |
| 111 | SHR | `a >> 1` (logical) | old `a[0]` |

`b` is ignored for NOT, SHL and SHR.

## Files

| File | Description |
|------|-------------|
| `alu.sv` | ALU RTL |
| `alu_tb.sv` | testbench  |


## Expected output

```
pass op=0 a=0a b=14 -> y=1e
pass op=0 a=ff b=01 -> y=00
pass op=0 a=7f b=01 -> y=80
pass op=1 a=14 b=14 -> y=00
pass op=1 a=05 b=0a -> y=fb
pass op=2 a=f0 b=3c -> y=30
pass op=3 a=f0 b=0f -> y=ff
pass op=4 a=aa b=aa -> y=00
pass op=5 a=0f b=00 -> y=f0
pass op=6 a=81 b=00 -> y=02
pass op=7 a=03 b=00 -> y=01
ALL TESTS PASSED
```

## Waveform

<img width="942" height="167" alt="alu_waveform" src="https://github.com/user-attachments/assets/5275d605-a2fd-4292-bcfb-7d77025ed112" />


