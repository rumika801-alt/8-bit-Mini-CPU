Design and Verilog Implementation of an 8-Bit  Mini CPU

This project involves the design and implementation of a simple 8-bit accumulator-based mini CPU. Each instruction is 8 bits long, consisting of a 4-bit opcode and a 4-bit memory address. This format supports 16 memory locations and 12 instructions: LOAD, STORE, ADD, SUB, AND, OR, XOR, NOT, JMP, JZ, INC and HALT.

The CPU uses a Program Counter (PC) to select instructions from Instruction Memory. Each instruction is loaded into the Instruction Register (IR), where the Decoder separates the opcode and address fields. Based on the decoded instruction, the Control Unit generates the necessary control signals. The ALU performs the required operation using the accumulator and data retrieved from Data Memory. The result is then written back to the accumulator, while the Zero Flag indicates whether the result is zero and supports conditional jump operations.

Each instruction is executed in two clock cycles: the fetch cycle and the execute cycle. The design was implemented in Verilog and successfully simulated using a program that adds the numbers 1 through 10 and stores the final result, 55, in memory.
