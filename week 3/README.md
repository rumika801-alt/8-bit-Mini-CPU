# Design and Verification of an 8-bit CPU

The objective of this week's task was to integrate the previously developed building blocks (ALU, register file, program counter, instruction memory and data memory) into a complete 8-bit processor, and to verify it by executing a program that computes the sum of the integers from 1 to 10.

The processor was implemented in two architectures:

1. A **single-cycle** CPU
2. A **multi-cycle** CPU

Both implementations execute the same program, produce the same result, and are verified by self-checking testbenches.

## 2. Repository Structure

```
Week 3 task/
├── README.md
├── Single Cycle/
│   ├── CPU_SINGLE CYCLE.sv
│   ├── tb_CPU_SINGLE CYCLE.sv
│   ├── WAVEFORM_SINGLE CYCLE.png
│   └── Sim log _single cycle
└── Multiple Cycle/
    ├── CPU_MULTIPLE CYCLE.sv
    ├── tb_CPU_MULTIPLE CYCLE.sv
    ├── WAVEFORM_ MULTIPLE CYCLE.png
    └── Sim log Multiple cycle
```

## 3. File Description

### 3.1 Single Cycle folder

| File | Type | Description |
|------|------|-------------|
| [`CPU_SINGLE CYCLE.sv`](Single%20Cycle/CPU_SINGLE%20CYCLE.sv) | SystemVerilog design | Complete single-cycle CPU. It contains the ALU, register file, program counter, instruction memory, data memory, combinational control unit and the `cpu` top module. |
| [`tb_CPU_SINGLE CYCLE.sv`](Single%20Cycle/tb_CPU_SINGLE%20CYCLE.sv) | SystemVerilog testbench | Self-checking testbench. It creates `program.hex`, loads the sum program into instruction memory, resets the CPU and runs it until the HALT instruction. It prints a trace line per cycle and checks R0, R1, R2, data memory and the final PC. |
| [`WAVEFORM_SINGLE CYCLE.png`](Single%20Cycle/WAVEFORM_SINGLE%20CYCLE.png) | Image | EPWave waveform of the run, showing the PC, instruction and registers R0 to R2 changing over time. |
| [`Sim log _single cycle`](Single%20Cycle/Sim%20log%20_single%20cycle.xls) | Simulation log | Console output of the run. It contains the per-cycle trace and the final `ALL TESTS PASSED` message. |

### 3.2 Multiple Cycle folder

| File | Type | Description |
|------|------|-------------|
| [`CPU_MULTIPLE CYCLE.sv`](Multiple%20Cycle/CPU_MULTIPLE%20CYCLE.sv) | SystemVerilog design | Complete multi-cycle CPU. It reuses the same ALU, register file, PC and memories, and adds an FSM-based control unit (FETCH, EXECUTE, WRITE-BACK), an instruction register (`ir`) and an ALU result register (`alu_out`). |
| [`tb_CPU_MULTIPLE CYCLE.sv`](Multiple%20Cycle/tb_CPU_MULTIPLE%20CYCLE.sv) | SystemVerilog testbench | Self-checking testbench. It loads the same program, runs until HALT, prints one trace line per instruction, checks R0 and R1 after each of the 10 loop passes, and checks the final register, memory and PC values. |
| [`WAVEFORM_ MULTIPLE CYCLE.png`](Multiple%20Cycle/WAVEFORM_%20MULTIPLE%20CYCLE.png) | Image | EPWave waveform of the run. In addition to the PC and registers, it shows the `STATE` signal cycling through the three FSM states. |
| [`Sim log Multiple cycle`](Multiple%20Cycle/Sim%20log%20Multiple%20cycle.xls) | Simulation log | Console output of the run, with one trace line per instruction, the loop check results and the final `ALL TESTS PASSED` message. |

Note: if the log files are saved with a different extension on your machine (for example `.csv` or `.txt`), update the extension in the links above.

## 4. System Architecture

| Module | Function |
|--------|----------|
| Program Counter (`pc`) | Holds the address of the current instruction. Supports reset, increment and load (jump). |
| Instruction Memory (`imem`) | 256 x 16-bit memory, loaded from a `.hex` file. |
| Control Unit (`control_unit`) | Decodes the opcode and generates the control signals. |
| Register File (`regfile`) | 4 x 8-bit registers with two read ports and one write port. |
| ALU (`alu`) | Performs arithmetic and logic operations and generates the zero, carry and negative flags. |
| Data Memory (`dmem`) | 256 x 8-bit memory used by load and store instructions. |
| CPU Top (`cpu`) | Top-level module that interconnects all units. |

## 5. Instruction Set Architecture

### 5.1 Instruction Format

All instructions are 16 bits wide.

| Bits | Field | Description |
|------|-------|-------------|
| [15:12] | opcode | Operation code |
| [11:10] | rd | Destination register (also first source operand) |
| [9:8] | rs | Second source register |
| [7:0] | imm | Immediate value or memory/instruction address |

### 5.2 Instruction Set

| Opcode | Mnemonic | Operation |
|--------|----------|-----------|
| 0x0 | NOP | No operation |
| 0x1 | LDI rd, imm | rd = imm |
| 0x2 | ADD rd, rs | rd = rd + rs |
| 0x3 | ADDI rd, imm | rd = rd + imm |
| 0x4 | SUB rd, rs | rd = rd - rs |
| 0x7 | LD rd, [addr] | rd = data_memory[addr] |
| 0x8 | ST rd, [addr] | data_memory[addr] = rd |
| 0x9 | JMP addr | PC = addr |
| 0xA | BNZ rd, addr | If rd != 0, then PC = addr |
| 0xF | HALT | Stop execution; PC is held |

## 6. Test Program: Sum of 1 to 10

Register R0 accumulates the sum, and register R1 is a down-counter initialised to 10. The loop adds the counter to the sum, decrements the counter, and repeats until the counter reaches zero. The result is then stored to data memory and read back into R2, which also verifies the load and store instructions.

| Address | Instruction | Machine Code | Description |
|---------|-------------|--------------|-------------|
| 0 | LDI R0, 0 | 1000 | sum = 0 |
| 1 | LDI R1, 10 | 140A | counter = 10 |
| 2 | ADD R0, R1 | 2100 | sum = sum + counter (loop start) |
| 3 | ADDI R1, -1 | 34FF | counter = counter - 1 |
| 4 | BNZ R1, 2 | A402 | if counter != 0, branch to address 2 |
| 5 | ST R0, [0x10] | 8010 | store sum to data memory |
| 6 | LD R2, [0x10] | 7810 | load sum into R2 |
| 7 | HALT | F000 | stop |

**Expected result:** 1 + 2 + ... + 10 = 55 (0x37). On completion, R0 = R2 = data_memory[0x10] = 0x37, R1 = 0x00, and the PC remains at address 7.

## 7. Implementation

### 7.1 Single-Cycle CPU

In the single-cycle implementation, each instruction completes within one clock cycle. Instruction fetch, decode, register read, ALU operation, memory access and write-back all occur between consecutive clock edges.

- The control unit is purely combinational and derives all control signals directly from the opcode.
- The PC increments on every clock edge, except when a jump, a taken branch or a halt occurs.
- The sum program completes in approximately 35 clock cycles.

<img width="2560" height="1220" alt="WAVEFORM_SINGLE CYCLE" src="https://github.com/user-attachments/assets/23c0a85b-ddbd-41c0-bef8-f6421090a7e4" />


### 7.2 Multi-Cycle CPU

In the multi-cycle implementation, each instruction is divided into three steps, with each step occupying one clock cycle. The control unit is implemented as a finite state machine (FSM).

| State | Operation |
|-------|-----------|
| FETCH | The instruction at the current PC is loaded into the instruction register (`ir`). |
| EXECUTE | The ALU result is stored in the result register (`alu_out`). |
| WRITE-BACK | The register file or data memory is written, and the PC is updated. |

- Two additional registers (`ir` and `alu_out`) hold values between steps.
- The PC is updated only in the write-back state and is held constant in the other two states.
- The existing ALU, register file, PC and memory modules were reused without modification.
- The sum program completes in approximately 102 clock cycles.

<img width="2560" height="1220" alt="WAVEFORM_ MULTIPLE CYCLE" src="https://github.com/user-attachments/assets/738152ce-7eb6-4aef-bd06-4b890d89be49" />

In the waveform, the `STATE` signal cycles through 0, 1 and 2. The `PC` changes once per instruction, and `R0` and `R1` are updated at the end of the write-back state.

### 7.3 Comparison

| Parameter | Single-Cycle | Multi-Cycle |
|-----------|--------------|-------------|
| Clock cycles per instruction | 1 | 3 |
| Control unit | Combinational logic | Finite state machine |
| Additional registers | None | Instruction register, ALU result register |
| PC update | Every clock cycle | Once every 3 clock cycles |
| Sum program duration | ~35 cycles | ~102 cycles |
| Design complexity | Lower | Higher |

## 8. Verification

Each testbench performs the following steps:

1. Creates `program.hex` and loads it into the instruction memory.
2. Applies reset and releases it.
3. Runs the CPU until the PC reaches the HALT instruction.
4. Prints a trace of the executed instructions (PC, mnemonic, instruction word and register values).
5. Checks the loop behaviour and the final state.

| Check | Expected Value |
|-------|----------------|
| R0 (sum) | 0x37 |
| R1 (counter) | 0x00 |
| R2 (loaded value) | 0x37 |
| data_memory[0x10] | 0x37 |
| PC at halt | 0x07 |
| Loop iterations | 10 |
| R0 after each loop pass | 0x0A, 0x13, 0x1B, 0x22, 0x28, 0x2D, 0x31, 0x34, 0x36, 0x37 |
| R1 after each loop pass | 0x09, 0x08, 0x07, 0x06, 0x05, 0x04, 0x03, 0x02, 0x01, 0x00 |

**Expected final output:**

```
pass R0 sum = 37
pass R1 count = 00
pass R2 loaded = 37
pass mem[10] = 37
pass PC halted = 07
ALL TESTS PASSED
```

