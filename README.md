**Institution:** The College of New Jersey, Electrical and Computer Engineering Department
**Course:** 1264-ELC363-L1: COMPUTER ENGINEERING LABORATORY I
**Semester:** Spring 2026

# SIMPLE PROCESSOR
*Note:* this project was made for **Xilinx Vivado 2025.2**

These files comprise a simple, CPI Von Neumann 16-bit accumulator based processor @ 1MHz (relatively slow), and accompanying testbench and sample instruction set for it. 

*Instruction anatomy:* 
1. [15:13] = op code
2. [12] = AM
3. [11:0] = address

AM toggles between direct and indirect addressing modes.

The processor contains 5 mandatory internal registers: 
1. Instruction (IR)
2. Memory Data (MD)
3. Accumulator (AC)
4. Program Counter (PC)
5. Memory Address (MA)

This processor has a very reduced instruction set, consisting of the following: 
1. NOT, inverts AC
2. ADC, ADd with Carry
3. JPA, Jump if AC [> 0]
4. INCA, adds 1 to AC
5. STA, stores the content of AC to memory, sets AC to 0
6. LDA, loads a value from memory into AC

The processor is meant to have the following architecture: 
![processor architecture](docs/arch.png)

The processor also uses an FSM(Finite State Machine) to transition between tasks: 
![numbered fsm](docs/fsm.png)