# The MU0 Processor

A SystemVerilog implementation of the **MU0 (Manchester University 0) processor**, including the processor datapath, control unit, ALU, registers, multiplexers, flag logic, memory/peripheral interface, testbenches, and example MU0 assembly programs.

This project implements a small accumulator-based 16-bit processor suitable for learning the fundamentals of processor design: instruction fetch/execute sequencing, register-transfer operations, ALU control, conditional branches, memory-mapped I/O, and FPGA peripheral interfacing.

The repository also contains a complete example application, `piano.s`, which turns the laboratory FPGA board's keypad and buzzer into a small electronic piano.

---

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Repository Structure](#repository-structure)
- [Processor Interface](#processor-interface)
- [MU0 Instruction Format](#mu0-instruction-format)
- [Instruction Set](#instruction-set)
- [Fetch/Execute Cycle](#fetchexecute-cycle)
- [Datapath](#datapath)
- [Control Unit](#control-unit)
- [ALU](#alu)
- [Registers](#registers)
- [Multiplexers](#multiplexers)
- [Flags](#flags)
- [Memory and Memory-Mapped I/O](#memory-and-memory-mapped-io)
- [FPGA Board Integration](#fpga-board-integration)
- [Assembly Language](#assembly-language)
- [Assembly Directives](#assembly-directives)
- [Writing a MU0 Assembly Program](#writing-a-mu0-assembly-program)
- [Example Program](#example-program)
- [Piano Application](#piano-application)
- [Simulation and Testing](#simulation-and-testing)
- [Module Hierarchy](#module-hierarchy)
- [Implementation Notes](#implementation-notes)

---

## Architecture Overview

MU0 is a deliberately small processor architecture. This implementation uses:

- a **16-bit data word**
- a **12-bit address space**
- a single **16-bit accumulator (ACC)**
- a **12-bit program counter (PC)**
- a **16-bit instruction register (IR)**
- two status flags: **N** and **Z**
- a small arithmetic logic unit
- memory-mapped input/output
- a two-phase **fetch / execute** control sequence

The top-level processor is divided into two main sections:

```text
                  +----------------------+
                  |      MU0 Control     |
                  |                      |
 opcode ----------> instruction decode   |
 N/Z  ------------> branch decisions     |
                  |                      |
                  | control signals      |
                  +----------+-----------+
                             |
                             v
                  +----------------------+
 Din ------------>|      Datapath        |------------> Dout
                  |                      |
                  | PC  IR  ACC          |
                  | MUXes + ALU + Flags  |
                  +----------+-----------+
                             |
                             v
                           Addr
                             |
                             v
                  +----------------------+
                  | Memory / Peripherals |
                  +----------------------+
```

The processor therefore separates **data movement and arithmetic** from **instruction sequencing and control**.

---

## Repository Structure

```text
TheMU0Processor/
|
|-- MU0/
|   |-- MU0.sv                  # Top-level processor
|   |-- MU0_Datapath.sv         # Processor datapath
|   |-- MU0_Control.sv          # Fetch/execute control and decoder
|   |-- MU0_Alu.sv              # Arithmetic logic unit
|   |-- MU0_Flags.sv            # N and Z flag generation
|   |-- MU0_Reg12.sv            # 12-bit register, used by the PC
|   |-- MU0_Reg16.sv            # 16-bit register, used by ACC and IR
|   |-- MU0_Mux12.sv            # 12-bit 2:1 multiplexer
|   |-- MU0_Mux16.sv            # 16-bit 2:1 multiplexer
|   |-- MU0_Memory.sv           # RAM and memory-mapped peripherals
|   |-- MU0_Board.sv            # FPGA laboratory-board integration
|   |-- MU0_Testbench.sv        # Complete processor testbench
|   |-- MU0_Alu_Testbench.sv    # ALU-specific verification
|   |-- MU0_*_Testbench.sv      # Component-level testbenches
|   |-- MU0_test.s              # Processor verification assembly program
|   `-- ...
|
`-- MU0_code/
    |-- piano.s                  # Electronic piano MU0 assembly source
    `-- piano.s.kmd              # Assembler listing / machine-code output
```

Some `.bak` and `Zone.Identifier` files may also be present. These are not required for the active processor design.

---

## Processor Interface

The top-level processor is implemented in `MU0.sv`.

Important external signals include:

| Signal | Width | Direction | Purpose |
|---|---:|---|---|
| `Clk` | 1 | Input | Processor clock |
| `Reset` | 1 | Input | Resets processor state |
| `Din` | 16 | Input | Data returned from memory |
| `Addr` | 12 | Output | CPU memory address |
| `Dout` | 16 | Output | Data written to memory |
| `Rd` | 1 | Output | Memory read control |
| `Wr` | 1 | Output | Memory write control |
| `Halted` | 1 | Output | Indicates processor halt |
| `fetch` | 1 | Output | Debug indication of fetch phase |

The processor instantiates the datapath and control unit and connects the control signals between them.

---

## MU0 Instruction Format

Every MU0 instruction occupies one 16-bit word.

```text
 15            12 11                              0
+----------------+---------------------------------+
|  4-bit opcode  |        12-bit address           |
+----------------+---------------------------------+
```

Thus:

```text
instruction = (opcode << 12) | address
```

The datapath exposes:

```systemverilog
assign F = IR[15:12];
```

to the control unit, while `IR[11:0]` provides the 12-bit address operand.

For example:

```asm
LDA value
```

where `value` is at address `0x124` assembles to:

```text
0124
```

Similarly:

```asm
STA LED
```

where `LED = 0xFFF` becomes:

```text
1FFF
```

---

## Instruction Set

The implementation supports the standard eight-instruction MU0 ISA.

| Opcode | Mnemonic | Operation | Description |
|---:|---|---|---|
| `0x0` | `LDA S` | `ACC <- M[S]` | Load accumulator |
| `0x1` | `STA S` | `M[S] <- ACC` | Store accumulator |
| `0x2` | `ADD S` | `ACC <- ACC + M[S]` | Add memory operand |
| `0x3` | `SUB S` | `ACC <- ACC - M[S]` | Subtract memory operand |
| `0x4` | `JMP S` | `PC <- S` | Unconditional jump |
| `0x5` | `JGE S` | `if N = 0: PC <- S` | Jump if non-negative |
| `0x6` | `JNE S` | `if Z = 0: PC <- S` | Jump if non-zero |
| `0x7` | `STP` | halt | Stop execution |

`S` represents a 12-bit memory address.

### LDA — Load Accumulator

```asm
LDA value
```

Equivalent operation:

```text
ACC <- Memory[value]
```

### STA — Store Accumulator

```asm
STA result
```

Equivalent operation:

```text
Memory[result] <- ACC
```

### ADD — Addition

```asm
ADD value
```

Equivalent operation:

```text
ACC <- ACC + Memory[value]
```

### SUB — Subtraction

```asm
SUB value
```

Equivalent operation:

```text
ACC <- ACC - Memory[value]
```

### JMP — Unconditional Jump

```asm
JMP loop
```

Equivalent operation:

```text
PC <- address(loop)
```

### JGE — Jump if Greater Than or Equal to Zero

The negative flag is:

```text
N = ACC[15]
```

Therefore:

```text
if N == 0:
    PC <- S
```

### JNE — Jump if Not Equal to Zero

The zero flag is asserted when ACC equals zero.

```text
if Z == 0:
    PC <- S
```

### STP — Stop

```asm
STP
```

Stops processor execution and asserts `Halted`.

---

## Fetch/Execute Cycle

The control unit alternates between two main phases:

```text
FETCH -> EXECUTE -> FETCH -> EXECUTE -> ...
```

### Fetch Phase

During fetch, the processor:

1. places the PC on the address bus
2. reads the instruction from memory
3. loads the instruction into IR
4. increments PC

Conceptually:

```text
Address <- PC
IR      <- Memory[PC]
PC      <- PC + 1
```

The ALU's increment operation is used to update PC.

### Execute Phase

The execute operation depends on `IR[15:12]`.

For `LDA`:

```text
Address <- IR[11:0]
ACC     <- Memory[Address]
```

For `ADD`:

```text
Address <- IR[11:0]
ACC     <- ACC + Memory[Address]
```

For `STA`:

```text
Address         <- IR[11:0]
Memory[Address] <- ACC
```

For `JMP`:

```text
PC <- IR[11:0]
```

After execution, the controller returns to the fetch phase.

---

## Datapath

`MU0_Datapath.sv` contains the data-processing section of the processor.

The major components are:

- Program Counter
- Accumulator
- Instruction Register
- Address multiplexer
- X-input multiplexer
- Y-input multiplexer
- ALU
- Flag generator

Important internal signals include:

```systemverilog
logic [15:0] X;
logic [15:0] Y;
logic [15:0] IR;
logic [15:0] ALU;
```

`X` and `Y` are the ALU input buses.

A simplified datapath is:

```text
                 +---------+
Din ------------>|   IR    |
                 +----+----+
                      |
                      +-----> opcode F
                      |
                      +-----> address field

+------+          +---------+
| ACC  |--------->|         |
+------+          |  X MUX  |---- X ----+
                  |         |            |
+------+          +---------+            |
| PC   |--------------------+            |
+------+                                \|/
                                      +-----+
                                      | ALU |
                                      +-----+
                                        |
                          +-------------+-------------+
                          |                           |
                         \|/                         \|/
                       +------+                    +------+
                       | ACC  |                    |  PC  |
                       +------+                    +------+

Din ----------------+
                    |
IR ---------------->| Y MUX |---- Y ----> ALU
                    +-------+
```

---

## Control Unit

`MU0_Control.sv` generates the control signals used by the datapath and memory system.

Inputs include:

```text
F[3:0]    instruction opcode
N         negative flag
Z         zero flag
Clk
Reset
```

Outputs include:

```text
PC_En
IR_En
Acc_En
X_sel
Y_sel
Addr_sel
M[1:0]
Rd
Wr
Halted
fetch
```

The opcode is decoded into individual instruction signals:

```text
lda
sta
add
sub
jmp
jge
jne
stp
```

These signals determine:

- which registers are enabled
- which mux inputs are selected
- which ALU operation is performed
- whether memory is read or written
- whether PC is updated
- whether the processor halts

### Conditional Branching

`JNE` is taken when Z is clear:

```text
JNE_taken = JNE AND NOT Z
```

`JGE` is taken when N is clear:

```text
JGE_taken = JGE AND NOT N
```

The PC is therefore updated during:

```text
instruction fetch
OR JMP
OR successful JNE
OR successful JGE
```

---

## ALU

`MU0_Alu.sv` implements four operations controlled by `M[1:0]`.

| `M` | Operation | Purpose |
|---|---|---|
| `00` | `Q = Y` | Pass-through |
| `01` | `Q = X + Y` | Addition |
| `10` | `Q = X + 1` | PC increment |
| `11` | `Q = X - Y` | Subtraction |

These four operations are sufficient to implement the entire MU0 instruction set.

---

## Registers

### Program Counter — PC

Implemented using `MU0_Reg12`.

```text
Width:       12 bits
Reset value: 0x000
```

PC contains the address of the next instruction.

A 12-bit PC provides:

```text
2^12 = 4096
```

addressable word locations.

### Accumulator — ACC

Implemented using `MU0_Reg16`.

```text
Width:       16 bits
Reset value: 0x0000
```

ACC is the main arithmetic and data register.

For example:

```asm
LDA x
ADD y
STA result
```

performs:

```text
ACC <- M[x]
ACC <- ACC + M[y]
M[result] <- ACC
```

### Instruction Register — IR

Also implemented using `MU0_Reg16`.

IR stores the currently executing instruction:

```text
IR[15:12] = opcode
IR[11:0]  = operand/address
```

---

## Multiplexers

### Address Mux

`MU0_Mux12` selects the source of the external address bus.

```text
Addr_sel = 0 -> PC
Addr_sel = 1 -> IR[11:0]
```

The PC is selected during fetch.

The instruction address is normally selected during execution.

### X Mux

`MU0_Mux16` selects the first ALU operand.

```text
X_sel = 0 -> ACC
X_sel = 1 -> zero-extended PC
```

### Y Mux

The second `MU0_Mux16` selects the second ALU operand.

```text
Y_sel = 0 -> Din
Y_sel = 1 -> IR
```

This permits the ALU to operate on memory data or instruction information depending on the current processor operation.

---

## Flags

`MU0_Flags.sv` generates the processor's two condition flags.

### Zero Flag — Z

```systemverilog
Z = ~|Acc;
```

Therefore:

```text
Z = 1 when ACC == 0
```

The flag is used by `JNE`.

### Negative Flag — N

```systemverilog
N = Acc[15];
```

For two's-complement values, bit 15 is the sign bit.

Therefore:

```text
N = 1 when ACC is negative
```

The flag is used by `JGE`.

---

## Memory and Memory-Mapped I/O

`MU0_Memory.sv` provides RAM and memory-mapped peripheral registers.

The CPU accesses peripherals using normal `LDA` and `STA` instructions.

For example:

```asm
LDA KEYPAD
STA BUZZER
```


```asm
KEYPAD  EQU &FF2
BUSY    EQU &FF3
BUZZER  EQU &FFD
LED     EQU &FFF
```

This makes hardware access much easier to read.

---

## FPGA Board Integration

`MU0_Board.sv` connects the CPU and memory system to the laboratory FPGA board.

It instantiates components including:

```text
BoardV3
MU0
MU0_Memory
Display_Decoder x6
```

A simplified hierarchy is:

```text
                         +----------------+
 keypad/buttons -------->|                |
 displays/LEDs <---------|    BoardV3     |
 buzzer <----------------|                |
                         +-------+--------+
                                 |
                         +-------v--------+
                         |   MU0_Memory   |
                         | RAM + I/O map  |
                         +-------+--------+
                                 ^
                           Addr / Data
                                 |
                         +-------+--------+
                         |      MU0       |
                         |    Processor   |
                         +----------------+
```

The board wrapper also connects the debugger/monitor interface, breakpoint system, display decoders, clocks, and reset signals.

---

## Assembly Language

MU0 assembly is deliberately compact.

A normal instruction has the form:

```asm
LABEL   OPCODE  OPERAND    ; comment
```

Example:

```asm
loop    LDA count
        SUB one
        STA count
        JNE loop
        STP
```

Labels represent addresses and may be used as operands.

---

## Assembly Directives

### ORG

`ORG` changes the assembler's location counter.

Example:

```asm
ORG &000
```

places the following instructions at address `0x000`.

Data can be moved to another area:

```asm
ORG &100
```

### EQU

`EQU` defines a symbolic constant.

```asm
KEYPAD EQU &FF2
BUZZER EQU &FFD
```

The symbols can then be used as operands:

```asm
LDA KEYPAD
STA BUZZER
```

### DEFW

`DEFW` defines a 16-bit word in memory.

Examples:

```asm
one     DEFW 1
zero    DEFW &0000
mask    DEFW 0b0000000000000001
```

The supplied programs demonstrate decimal, hexadecimal, and binary values.


### 7. Reset and run

Reset initializes the CPU state and PC.

Once reset is released, the CPU begins fetching instructions from address `0x000`.

---

## Piano Application

`MU0_code/piano.s` is a complete example showing how a useful interactive application can be implemented using the small MU0 instruction set.

It implements a **keypad-controlled electronic piano**.

The program defines:

```asm
KEYPAD  EQU &FF2
BUZZER  EQU &FFD
BUSY    EQU &FF3
LED     EQU &FFF
```

### Program Behaviour

The main loop:

1. reads the 16-key keypad
2. stores the current keypad state
3. detects whether a new key has been pressed
4. waits for the buzzer to become available
5. identifies the pressed key
6. loads the corresponding note value
7. writes the note to the buzzer
8. remembers the key state
9. repeats


## Simulation and Testing

The project includes component-level and processor-level testbenches.

Examples include:

```text
MU0_Alu_Testbench.sv
MU0_Mux12_Testbench.sv
MU0_Mux16_Testbench.sv
MU0_Reg12_Testbench.sv
MU0_Reg16_Testbench.sv
MU0_Testbench.sv
```

### Processor Testbench

`MU0_Testbench.sv` instantiates:

```text
MU0
MU0_Memory
```

The supplied clock toggles every 50 ns:

```systemverilog
#50
Clk = ~Clk;
```

giving a 100 ns clock period.

The testbench initially asserts reset, releases it, and allows the processor to execute.

The supplied version stops after a fixed simulation time, although it can also be adapted to terminate when:

```text
Halted == 1
```

### Verification Assembly Program

`MU0_test.s` exercises important processor behaviour including:

- accumulator store
- accumulator load
- 16-bit addition
- arithmetic overflow behaviour
- subtraction
- unconditional `JMP`
- `JNE` when Z is clear
- `JNE` when Z is set
- `STP`

The program writes expected pass/fail values to memory so processor operation can be checked in simulation.

---

## Module Hierarchy

The overall design can be viewed as:

```text
MU0_Board
|
|-- BoardV3
|
|-- MU0
|   |
|   |-- MU0_Datapath
|   |   |
|   |   |-- MU0_Reg12      (PC)
|   |   |-- MU0_Reg16      (ACC)
|   |   |-- MU0_Reg16      (IR)
|   |   |-- MU0_Mux12      (address mux)
|   |   |-- MU0_Mux16      (X mux)
|   |   |-- MU0_Mux16      (Y mux)
|   |   |-- MU0_Alu
|   |   `-- MU0_Flags
|   |
|   `-- MU0_Control
|
|-- MU0_Memory
|
`-- Display_Decoder x6
```

For an instruction such as:

```asm
ADD value
```

the data flow is approximately:

```text
IR[11:0]
   |
   v
Address MUX -------> Addr -------> Memory
                                    |
                                    v
                                   Din
                                    |
                                    v
ACC -----> X MUX -----> X       Y MUX <----- Din
                           \     /
                            \   /
                             ALU
                              |
                              v
                             ACC
```

The controller selects the mux inputs, ALU mode, memory controls, and accumulator write enable.

---

## Implementation Notes

### Structural and Behavioural SystemVerilog

The project intentionally uses a mixture of design styles.

The datapath is structural: it instantiates registers, muxes, the ALU, and flag generator.

Primitive components such as registers and multiplexers use behavioural constructs including:

```systemverilog
always_ff
always_comb
```

The control unit uses structural gate-level logic and FPGA primitives such as:

```text
AND2
AND4
OR2
OR3
OR4
INV
BUF
FDC
```

This makes the Boolean control logic visible in the hardware implementation.

### 16-Bit Arithmetic

The ALU operates on 16-bit values.

There is no separate carry or overflow flag, so arithmetic wraps naturally to 16 bits.

For example:

```text
0x8000 + 0x8000 = 0x0000
```

in a 16-bit result.

### Signed Branching

MU0 does not need a dedicated signed comparator.

Instead:

```text
N = ACC[15]
```

and `JGE` checks whether N is clear.

### Equality Comparison

MU0 has no dedicated compare instruction.

Instead, subtraction can be used:

```asm
LDA a
SUB b
JNE different
```

If:

```text
a == b
```

then subtraction produces zero, setting Z and preventing `JNE` from branching.

The piano application uses this technique extensively when decoding keypad input.

---

## Summary

This project demonstrates the complete path from a small instruction-set architecture to a working FPGA processor:

```text
Assembly program
      |
      v
16-bit machine instructions
      |
      v
Instruction Register
      |
      v
Control decoder <---- N/Z flags
      |
      v
Register enables / MUX control / ALU operation
      |
      v
Datapath
      |
      v
Memory and memory-mapped peripherals
      |
      v
FPGA board hardware
```

MU0 contains only eight instructions and a single accumulator, making individual processor operations relatively easy to trace.

At the same time, the memory-mapped peripherals and `piano.s` example demonstrate that even a very small instruction set can implement interactive applications using ordinary load, store, arithmetic, and branch instructions.

## Images
The boards provided by the University of Manchester (which inspired me to make a piano) look like this:
![Lab Board](board.jpeg)
