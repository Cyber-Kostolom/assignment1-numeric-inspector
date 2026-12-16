# Numeric Data Inspector — Assignment 1

## A. Project Overview

This assignment is a small x86-64 NASM program (*src/numeric_inspector.asm*) that shows how numbers of different sizes sit in memory and get processed inside CPU registers. Instead of printing anything to the console, it loads *byte*, *word*, *dword*, and *qword* values into registers, saves copies into *.bss* memory, and runs basic math—addition, subtraction, multiplication, unsigned division, and signed addition—so I can inspect the values directly in SASM.

## B. Environment and Program Structure

- **Setup:** SASM IDE using the **NASM** assembler, **x86-64** architecture, and Intel syntax.
- **Sections in *src/numeric_inspector.asm*:**
  - *section .data*: variables with starting values (*byte_value*, *word_value*, *dword_value*, *qword_value*, *first_number*, *second_number*, *signed_number*) plus the constant *MULTIPLIER equ 3*.
  - *section .bss*: reserved 64-bit slots (*resq 1*) for copied values and math results (*copied_\**, *add_result*, *sub_result*, *imul_result*, *div_quotient*, *div_remainder*, *signed_add_res*).
  - *section .text*: the instructions the CPU actually runs.
- **Entry point:** *global main* and *main:* mark where execution begins.
- **Registers and memory:** Registers (*RAX*, *RBX*, *RCX*, *RDX*) sit inside the CPU and do the fast work, while RAM holds variables and result slots. You can't move straight from one memory spot to another with a single *MOV* in x86-64, so values pass through registers first.

## C. Data Representation

### Types, Sizes, and Constants
- *byte* (*db* — 1 byte / 8 bits): *byte_value = 0x2A* (*42* in decimal, *00101010* in binary).
- *word* (*dw* — 2 bytes / 16 bits): *word_value = 0x1234*.
- *dword* (*dd* — 4 bytes / 32 bits): *dword_value = 0x12345678*.
- *qword* (*dq* — 8 bytes / 64 bits): *qword_value = 0x1122334455667788*, *first_number = 125*, *second_number = 8*, *signed_number = -37*.
- **Variables vs. constants:** A variable sits in memory at a real address and holds data, while *MULTIPLIER equ 3* is just a build-time constant the assembler plugs in—no memory slot needed.

### Signed Numbers & Little-Endian
- **Two's complement:** Negative values like *-37* and *-29* are stored by inverting all bits of the positive number and adding *1*. That way the CPU uses the same *ADD* instruction for both positive and negative numbers.
- **Little-endian for *qword_value* (*0x1122334455667788*):** x86-64 puts the smallest byte at the lowest address. Going from lowest address to highest, the bytes in memory are *88 77 66 55 44 33 22 11*.

### Data Representation Analysis

#### 1. What is the difference between binary, decimal, and hexadecimal number systems?
Binary (base-2, *0* and *1*) is what the hardware actually runs on. Decimal (base-10, *0–9*) is what we use day to day. Hexadecimal (base-16, *0–9* and *A–F*) packs 4 bits into one digit, so bytes and addresses don't turn into huge walls of ones and zeros.

#### 2. Convert 42 from decimal to binary and hexadecimal.
Binary: *101010* (*00101010* as a full byte). Hex: *0x2A*.

#### 3. How many bits are contained in a byte, word, doubleword, and quadword?
*byte* = 8 bits, *word* = 16 bits, *doubleword* = 32 bits, *quadword* = 64 bits.

#### 4. What is the difference between signed and unsigned integers?
Unsigned integers only cover zero and positive numbers, using every bit for the magnitude. Signed integers cover negative numbers too, using the top bit as the sign bit in two's complement.

#### 5. How is a negative integer represented using two's complement?
Take the binary form of the positive number, flip every bit (*0* to *1* and *1* to *0*), and add *1*.

#### 6. Why does x86-64 use little-endian byte ordering?
Putting the least significant byte at the lowest address lets the CPU read 1-, 2-, 4-, or 8-byte values starting from the same address without shifting pointers around. For *qword_value* (*0x1122334455667788*), the bytes in memory from lowest to highest address are *88*, *77*, *66*, *55*, *44*, *33*, *22*, *11*.

#### 7. Explain the difference between a CPU register and a memory location.
Registers are tiny, fast slots inside the CPU used right during calculations. Memory (RAM) is much bigger and stores variables and buffers at addresses, though reaching it takes longer.

#### 8. What happens when a value is loaded into a 64-bit register using MOVZX?
*MOVZX* puts a smaller value (*byte* or *word*) into the lower part of a 64-bit register and fills the rest of the upper bits with *0*s so old leftover bits don't mess up the value.

#### 9. What is the difference between MOV and MOVZX?
*MOV* copies values without zero-extending smaller 8- or 16-bit writes (for example, writing to *al* or *bx* leaves the upper bits of *rax* or *rbx* alone), while *MOVZX* specifically takes a smaller 8- or 16-bit source and zero-extends it into a wider register.

#### 10. What is the role of the instruction pointer and general-purpose registers in program execution?
The instruction pointer (*RIP*) points to the memory address of the next instruction to run, while general-purpose registers (*RAX*, *RBX*, *RCX*, *RDX*, and so on) act as quick working slots for operands, addresses, and math results.

## D. Implementation and Results

- **Transfers (*MOV* and *MOVZX*):** *movzx rax, byte [byte_value]* and *movzx rbx, word [word_value]* zero-extend small values into 64-bit registers; *mov eax, dword [dword_value]* loads a 32-bit value (zeroing the top 32 bits of *RAX* in x86-64); 64-bit values move with *MOV* and get written into *.bss* through registers.
- **Math (*ADD*, *SUB*, *IMUL*, *DIV*):** Runs on *first_number* (*125*) and *second_number* (*8*), keeping *8* in *RBX* across the calculations, plus signed addition with *signed_number* (*-37*). Before *DIV*, I clear *RDX* with *xor rdx, rdx* so *RDX:RAX* is set up properly as the dividend, leaving the quotient in *RAX* and remainder in *RDX*.

| Operation | Instruction | Expected Result | Actual Result (SASM) |
| :--- | :--- | :--- | :--- |
| Addition (*125 + 8*) | *ADD* | *133* | *133* (*0x85*) |
| Subtraction (*125 - 8*) | *SUB* | *117* | *117* (*0x75*) |
| Multiplication (*125 * 8*) | *IMUL* | *1000* | *1000* (*0x3E8*) |
| Unsigned division (*125 / 8*) | *DIV* | Quotient: *15*, Remainder: *5* | Quotient: *15* (*RAX*), Remainder: *5* (*RDX*) |
| Signed addition (*-37 + 8*) | *ADD* | *-29* | *-29* (*0xFFFFFFFFFFFFFFE3*) |

### Screenshots

#### Registers (General-Purpose)

![Registers output](docs/screenshots/registers_1.png)

#### Registers (RIP & Flags)

![Flags and RIP output](docs/screenshots/registers_2.png)

#### Memory (.bss variables)

![Memory output](docs/screenshots/memory.png)

## E. Instructions to Assemble and Run

In SASM:

1. Open **SASM** and check that **NASM** and **x86-64** are selected.
2. Open *src/numeric_inspector.asm*.
3. Put a breakpoint on *xor rax, rax* before *ret* by clicking next to the line number.
4. Press **F5** (*Debug -> Start/Continue*) to build and stop at the breakpoint.
5. Open **Registers** (*Ctrl+R*) and **Memory** (*Ctrl+M*) to check register values and *.bss* variables.

## F. Reflection

Doing this assignment made it obvious how much happens under the hood on even basic math. In assembly, nothing happens by magic—you have to watch exact sizes (*byte*, *word*, *dword*, *qword*), pull values into registers before doing arithmetic, and zero out *RDX* before *DIV* so leftover garbage doesn't throw off the result.

Getting used to debugging without console output took a bit of trial and error, especially setting breakpoints in SASM and reading numbers straight from the Registers and Memory views (including *-29* showing up as *0xFFFFFFFFFFFFFFE3* in two's complement). Coming from higher-level code like Java where types and math are handled for you, having to manage registers and memory by hand makes the connection between instructions and data much more concrete.

But, honestly, sometimes I still didn’t understand fully how it worked.
## G. Ai use

- **Tool used:** AI assistant.
- **Purpose:** Breaking down the assignment requirements, explaining NASM instructions and x86-64 data sizes, figuring out SASM debugging steps, and organizing *README.md*.
- **Parts of code affected:** Helped shape *src/numeric_inspector.asm* and format *README.md*. I ran the code, checked the register and memory values in SASM, and took the screenshots myself.
