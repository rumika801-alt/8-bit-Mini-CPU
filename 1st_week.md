# Design and Verilog Implementation of an 8-Bit Mini CPU

##  Overview

This project involves the design and implementation of a simple **8-bit accumulator-based Mini CPU** using Verilog. Each instruction is 8 bits long, consisting of a 4-bit opcode and a 4-bit memory address. This instruction format supports 16 memory locations and 12 defined instructions.

The CPU follows a basic fetch-and-execute cycle and consists of a Program Counter (PC), Instruction Memory, Instruction Register (IR), Decoder, Control Unit, Arithmetic Logic Unit (ALU), Accumulator, Data Memory and Zero Flag.

The Program Counter selects instructions from Instruction Memory, which are loaded into the Instruction Register. The Decoder separates the opcode and address fields, and the Control Unit generates the required control signals. The ALU performs operations using the accumulator and data retrieved from Data Memory. The result is written back to the accumulator, while the Zero Flag indicates whether the result is zero and supports conditional jump operations.

Each instruction is executed in two clock cycles: **Fetch** and **Execute**. The design was implemented in Verilog and successfully simulated using a program that adds the numbers 1 through 10 and stores the final result, 55, in memory.

## 1. Instruction Set Architecture (ISA)

The CPU supports the following 12 instructions:

| Opcode | Instruction | Description |
|:---:|:---:|---|
| `0000` | LOAD | Load data from memory into the accumulator. |
| `0001` | STORE | Store accumulator data into memory. |
| `0010` | ADD | Add memory data to the accumulator. |
| `0011` | SUB | Subtract memory data from the accumulator. |
| `0100` | AND | Perform bitwise AND operation. |
| `0101` | OR | Perform bitwise OR operation. |
| `0110` | XOR | Perform bitwise XOR operation. |
| `0111` | NOT | Perform bitwise NOT on the accumulator. |
| `1000` | JMP | Jump to a specified instruction address. |
| `1001` | JZ | Jump if the accumulator is zero. |
| `1010` | INC | Increment the accumulator by 1. |
| `1111` | HALT | Stop CPU execution. |

## 2. Datapath Diagram

The datapath illustrates the flow of instructions and data between the CPU components, including instruction fetching, decoding, execution and result writeback.

<img width="887" height="687" alt="datapath" src="https://github.com/user-attachments/assets/fc3fd73a-483c-4322-95f2-598d03d10336" />


## 3. Program: Addition of Numbers from 1 to 10

The following program adds ten numbers stored in consecutive data memory locations (addresses 0–9) and stores the final result at memory address 10.

```asm
LOAD  0     // Load 1 into the accumulator
ADD   1     // Add 2, accumulator = 3
ADD   2     // Add 3, accumulator = 6
ADD   3     // Add 4, accumulator = 10
ADD   4     // Add 5, accumulator = 15
ADD   5     // Add 6, accumulator = 21
ADD   6     // Add 7, accumulator = 28
ADD   7     // Add 8, accumulator = 36
ADD   8     // Add 9, accumulator = 45
ADD   9     // Add 10, accumulator = 55
STORE 10    // Store the result at memory address 10
HALT        // Stop CPU execution
```
 ## 4.  Memory Configuration

The following table shows the initial data stored in Data Memory and the final result after program execution.

| Memory Address (Binary) | Stored Data (Decimal) |
|:---:|:---:|
| `0000` | 1 |
| `0001` | 2 |
| `0010` | 3 |
| `0011` | 4 |
| `0100` | 5 |
| `0101` | 6 |
| `0110` | 7 |
| `0111` | 8 |
| `1000` | 9 |
| `1001` | 10 |
| `1010` | 55 (Final Result) |




