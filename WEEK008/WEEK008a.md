# Week 8a: Every Line and Every Step in GDB

This is the second notebook of [Week 8](WEEK008.md), *Registers and the Clock: How a Loop of Gates Remembers a Bit*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `latch.asm`: the source code

```nasm
;
; FILE: latch.asm
;
; DESCRIPTION:
; One bit of memory, built from NAND gates.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

STEPS                         equ 4                             ; number of steps

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Inputs:
  db        1, 1                                                ; data 1, write on
  db        0, 0                                                ; data 0, write off
  db        0, 1                                                ; data 0, write on
  db        1, 0                                                ; data 1, write off
Text:
  db        "data %d  write %d  kept %d", 10, 0                 ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Works like a NAND gate.
;
; @details The result is 0 only if both inputs are 1.
;
; @param   eax  first bit
; @param   ecx  second bit
; @retval  eax  result
;
Nand:
.Nand_Start:
  and       eax, ecx                                            ; 1 only if both are 1
  xor       eax, 1                                              ; turn it around
  ret                                                           ; return to caller

;
; @brief   Writes to a bit and reads it back.
;
; @details r13d is the kept bit, r14d is its opposite. Each of them holds the other one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  lea       rbx, [Inputs]                                       ; load address of the inputs
  mov       r12d, STEPS                                         ; load the number of steps
  xor       r13d, r13d                                          ; the kept bit is 0
  mov       r14d, 1                                             ; its opposite is 1
.main_Set:
  movzx     eax, byte [rbx]                                     ; load data
  movzx     ecx, byte [rbx+1]                                   ; load write
  call      Nand                                                ; 0 only if a 1 must be written
  mov       r15d, eax                                           ; keep it
  movzx     eax, byte [rbx]                                     ; load data
  xor       eax, 1                                              ; turn it around
  call      Nand                                                ; 0 only if a 0 must be written
  mov       edx, eax                                            ; keep it
.main_Loop:
  mov       eax, r15d                                           ; load the signal for 1
  mov       ecx, r14d                                           ; load the opposite bit
  call      Nand                                                ; first gate of the loop
  mov       r13d, eax                                           ; it is the kept bit
  mov       ecx, edx                                            ; load the signal for 0
  call      Nand                                                ; second gate of the loop
  mov       r14d, eax                                           ; it is the opposite bit
  mov       eax, r15d                                           ; load the signal for 1
  mov       ecx, r14d                                           ; load the new opposite bit
  call      Nand                                                ; the first gate sees the change
  mov       r13d, eax                                           ; now the bit is calm
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  movzx     esi, byte [rbx]                                     ; load data
  movzx     edx, byte [rbx+1]                                   ; load write
  mov       ecx, r13d                                           ; load the kept bit
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show them
  add       rbx, 2                                              ; go to the next step
  dec       r12d                                                ; count down
  jnz       .main_Set                                           ; repeat for all steps
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
```

Every line in words:

| **Line** | **Code**                                                  | **What it does**                                             |
| -------- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `STEPS equ 4`                                             | It gives a number a name: `STEPS` means `4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Inputs:`                                                 | A name for the memory that follows. In the code, `Inputs` is the address of its first byte, and `[Inputs]` is what lies there. |
| 26       | `db 1, 1`                                                 | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 27       | `db 0, 0`                                                 | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 28       | `db 0, 1`                                                 | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 29       | `db 1, 0`                                                 | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 30       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 31       | `db "data %d write %d kept %d", 10, 0`                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `Nand:`                                                   | The function `Nand` begins here. What it does: Works like a NAND gate. |
| 49       | `.Nand_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Nand_Start`. |
| 50       | `and eax, ecx`                                            | It keeps the bits of `eax` where the number in `ecx` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 51       | `xor eax, 1`                                              | It turns every bit of `eax` around where the number 1 has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 52       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 62       | `main:`                                                   | The function `main` begins here. What it does: Writes to a bit and reads it back. |
| 63       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 64       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 65       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 66       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 67       | `push r14`                                                | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 68       | `push r15`                                                | It puts the number in `r15` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 69       | `lea rbx, [Inputs]`                                       | It works out the address of `Inputs` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `mov r12d, STEPS`                                         | It puts the number `STEPS` (that is 4) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 71       | `xor r13d, r13d`                                          | It compares `r13d` with itself, bit by bit. Equal bits give 0, so `r13d` becomes 0. This is the short way to write 0 into a register. Writing to `r13d` sets the upper half of `r13` to 0. ZF becomes 1. |
| 72       | `mov r14d, 1`                                             | It puts the number 1 into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 73       | `.main_Set:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Set`. |
| 74       | `movzx eax, byte [rbx]`                                   | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 75       | `movzx ecx, byte [rbx+1]`                                 | It copies the number in memory at the address in `rbx` plus 1 (1 byte) into the larger register `ecx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 76       | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 77       | `mov r15d, eax`                                           | It copies the number in `eax` into `r15d`. `eax` keeps its number, the old number in `r15d` is gone. Writing to `r15d` sets the upper half of `r15` to 0. No flag changes. |
| 78       | `movzx eax, byte [rbx]`                                   | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 79       | `xor eax, 1`                                              | It turns every bit of `eax` around where the number 1 has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 80       | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 81       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 82       | `.main_Loop:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Loop`. |
| 83       | `mov eax, r15d`                                           | It copies the number in `r15d` into `eax`. `r15d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 84       | `mov ecx, r14d`                                           | It copies the number in `r14d` into `ecx`. `r14d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 85       | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 86       | `mov r13d, eax`                                           | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 87       | `mov ecx, edx`                                            | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 88       | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 89       | `mov r14d, eax`                                           | It copies the number in `eax` into `r14d`. `eax` keeps its number, the old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 90       | `mov eax, r15d`                                           | It copies the number in `r15d` into `eax`. `r15d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 91       | `mov ecx, r14d`                                           | It copies the number in `r14d` into `ecx`. `r14d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 92       | `call Nand`                                               | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 93       | `mov r13d, eax`                                           | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 94       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 95       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `movzx esi, byte [rbx]`                                   | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 97       | `movzx edx, byte [rbx+1]`                                 | It copies the number in memory at the address in `rbx` plus 1 (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 98       | `mov ecx, r13d`                                           | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 99       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 100      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 101      | `add rbx, 2`                                              | It adds the number 2 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 102      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 103      | `jnz .main_Set`                                           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Set`. If no, it simply goes on with the next line. |
| 104      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `pop r15`                                                 | It takes the top number from the stack and puts it into `r15`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `pop r14`                                                 | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 108      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 110      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 111      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 117      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `latch` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK008
$ nasm -f elf64 latch.asm
$ gcc latch.o -o latch
$ gdb -q ./latch
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555146 in main ()
(gdb) x/i $rip
=> 0x555555555146 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 8 latch
```

#### Step 1 of 188, line 64: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555146 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555147     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555146
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555146` and is now `0x555555555147`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 188, line 65: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555147 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555146    0x00007fffffffea20
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeae8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555147` and is now `0x555555555149`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `e8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeae8`.

#### Step 3 of 188, line 66: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555149 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514b     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555146
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555149` and is now `0x55555555514b`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 188, line 67: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555514b <main+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555514d     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a0` becomes `0x7fffffffe998`. Then the number `0x7ffff7ffd000` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `00 d0 ff f7 ff 7f 00 00`. As a number that is `0x7ffff7ffd000`.

#### Step 5 of 188, line 68: `push r15`

*push r15 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555514d <main+7>:    push   r15
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514f     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `0x555555557dc0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x55555555514d` and is now `0x55555555514f`. The instruction is 2 bytes long (`41 57`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `c0 7d 55 55 55 55 00 00`. As a number that is `0x555555557dc0`.

#### Step 6 of 188, line 69: `lea rbx, [Inputs]`

*load address of the inputs*

```text
(gdb) x/i $rip
=> 0x55555555514f <main+9>:    lea    rbx,[rip+0x2eba]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555156     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rbx`. This is the address of `Inputs`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558010`. `rip` was `0x55555555514f` and is now `0x555555555156`. The instruction is 7 bytes long (`48 8d 1d ba 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 188, line 70: `mov r12d, STEPS`

*load the number of steps*

```text
(gdb) x/i $rip
=> 0x555555555156 <main+16>:    mov    r12d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944      * r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515c     <main+22>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `4` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeae8` and is now `0x4`. `rip` was `0x555555555156` and is now `0x55555555515c`. The instruction is 6 bytes long (`41 bc 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 188, line 71: `xor r13d, r13d`

*the kept bit is 0*

```text
(gdb) x/i $rip
=> 0x55555555515c <main+22>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928      * r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515f     <main+25>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held `1`.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x55555555515c` and is now `0x55555555515f`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 188, line 72: `mov r14d, 1`

*its opposite is 1*

```text
(gdb) x/i $rip
=> 0x55555555515f <main+25>:    mov    r14d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                    * r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555165     <main.main_Set>     gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `r14d`. That fills 4 bytes. Before, `r14d` held `0xf7ffd000`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x7ffff7ffd000` and is now `0x1`. `rip` was `0x55555555515f` and is now `0x555555555165`. The instruction is 6 bytes long (`41 be 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 188, line 74: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Set>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <main.main_Set+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Inputs`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x1`. `rip` was `0x555555555165` and is now `0x555555555168`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Inputs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 11 of 188, line 75: `movzx ecx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Set+3>:    movzx  ecx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <main.main_Set+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558011
0x555555558011:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x1` and gets `0x555555558011`. That is the place that we call `Inputs+1`. It takes the small number `1` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x1`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`0f b6 4b 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Inputs+1`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 12 of 188, line 76: `call Nand`

*0 only if a 1 must be written*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Set+7>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555516c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 13 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555171     <main.main_Set+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 188, line 77: `mov r15d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Set+12>:    mov    r15d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60       * r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555174     <main.main_Set+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r15d`. The number is `0`. Before, `r15d` held `0x55557dc0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r15` was `0x555555557dc0` and is now `0x0`. `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`41 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 188, line 78: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Set+15>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555177     <main.main_Set+18>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Inputs`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Inputs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 18 of 188, line 79: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Set+18>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517a     <main.main_Set+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 188, line 80: `call Nand`

*0 only if a 0 must be written*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Set+21>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555517f`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555517a` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `7f 51 55 55 55 55 00 00`. As a number that is `0x55555555517f`.

#### Step 20 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517f     <main.main_Set+26>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555517f`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x55555555517f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `7f 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 188, line 81: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Set+26>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
* rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555181     <main.main_Loop>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x1`. `rip` was `0x55555555517f` and is now `0x555555555181`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 188, line 83: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Loop>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555184     <main.main_Loop+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555181` and is now `0x555555555184`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 188, line 84: `mov ecx, r14d`

*load the opposite bit*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Loop+3>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555187     <main.main_Loop+6>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 188, line 85: `call Nand`

*first gate of the loop*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Loop+6>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555518c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555187` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `8c 51 55 55 55 55 00 00`. As a number that is `0x55555555518c`.

#### Step 27 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518c     <main.main_Loop+11>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555518c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x55555555518c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `8c 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 30 of 188, line 86: `mov r13d, eax`

*it is the kept bit*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Loop+11>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928      * r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518f     <main.main_Loop+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. Before, `r13d` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x55555555518c` and is now `0x55555555518f`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 188, line 87: `mov ecx, edx`

*load the signal for 0*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Loop+14>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555191     <main.main_Loop+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555518f` and is now `0x555555555191`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 188, line 88: `call Nand`

*second gate of the loop*

```text
(gdb) x/i $rip
=> 0x555555555191 <main.main_Loop+16>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555196`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555191` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `96 51 55 55 55 55 00 00`. As a number that is `0x555555555196`.

#### Step 33 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555196     <main.main_Loop+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555196`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x555555555196`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `96 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 36 of 188, line 89: `mov r14d, eax`

*it is the opposite bit*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Loop+21>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                    * r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555199     <main.main_Loop+24>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `0`. Before, `r14d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x1` and is now `0x0`. `rip` was `0x555555555196` and is now `0x555555555199`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 188, line 90: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Loop+24>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519c     <main.main_Loop+27>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555199` and is now `0x55555555519c`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 188, line 91: `mov ecx, r14d`

*load the new opposite bit*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_Loop+27>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519f     <main.main_Loop+30>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x55555555519c` and is now `0x55555555519f`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 188, line 92: `call Nand`

*the first gate sees the change*

```text
(gdb) x/i $rip
=> 0x55555555519f <main.main_Loop+30>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a4`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555519f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `a4 51 55 55 55 55 00 00`. As a number that is `0x5555555551a4`.

#### Step 40 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a4     <main.main_Loop+35>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551a4`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x5555555551a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `a4 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 188, line 93: `mov r13d, eax`

*now the bit is calm*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Loop+35>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a7     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551a4` and is now `0x5555555551a7`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 188, line 95: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <main.main_Show>:    lea    rdi,[rip+0x2e6a]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ae     <main.main_Show+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558018`. `rip` was `0x5555555551a7` and is now `0x5555555551ae`. The instruction is 7 bytes long (`48 8d 3d 6a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 188, line 96: `movzx esi, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main.main_Show+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b1     <main.main_Show+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Inputs`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x1`. `rip` was `0x5555555551ae` and is now `0x5555555551b1`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Inputs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 46 of 188, line 97: `movzx edx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main.main_Show+10>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b5     <main.main_Show+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558011
0x555555558011:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x1` and gets `0x555555558011`. That is the place that we call `Inputs+1`. It takes the small number `1` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x5555555551b1` and is now `0x5555555551b5`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Inputs+1`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 47 of 188, line 98: `mov ecx, r13d`

*load the kept bit*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <main.main_Show+14>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b8     <main.main_Show+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x5555555551b5` and is now `0x5555555551b8`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 188, line 99: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main.main_Show+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x4                4                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ba     <main.main_Show+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x5555555551b8` and is now `0x5555555551ba`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 188, line 100: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x5555555551ba <main.main_Show+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551bf     <main.main_Show+24>   gs_base 0x0                0
* r8  0x18               24                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x1` and is now `0x0`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe7e0`. `rdi` was `0x555555558018` and is now `0x7fffffffe7b0`. `r8` was `0x7ffff7e12680` and is now `0x18`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551ba` and is now `0x5555555551bf`. The instruction is 5 bytes long (`e8 71 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 188, line 101: `add rbx, 2`

*go to the next step*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Show+24>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c3     <main.main_Show+28>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x555555558010`. The processor calculates 0x555555558010 + 2 = 0x555555558012 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558010` and is now `0x555555558012`. `rip` was `0x5555555551bf` and is now `0x5555555551c3`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 188, line 102: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x5555555551c3 <main.main_Show+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c6     <main.main_Show+31>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x5555555551c3` and is now `0x5555555551c6`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 188, line 103: `jnz .main_Set`

*repeat for all steps*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Show+31>:    jne    0x555555555165 <main.main_Set>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555165     <main.main_Set>     gs_base 0x0                0
  r8  0x18               24                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Set`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c6` and is now `0x555555555165`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 188, line 74: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Set>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <main.main_Set+3>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558012
0x555555558012:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Inputs+2`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x555555555165` and is now `0x555555555168`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Inputs+2`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 54 of 188, line 75: `movzx ecx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Set+3>:    movzx  ecx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <main.main_Set+7>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558013
0x555555558013:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. It calculates `rbx+0x1` and gets `0x555555558013`. That is the place that we call `Inputs+3`. It takes the small number `0` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`0f b6 4b 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Inputs+3`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 55 of 188, line 76: `call Nand`

*0 only if a 1 must be written*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Set+7>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555516c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 56 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x0                0                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555171     <main.main_Set+12>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 188, line 77: `mov r15d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Set+12>:    mov    r15d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60       * r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555174     <main.main_Set+15>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r15d`. The number is `1`. Before, `r15d` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r15` was `0x0` and is now `0x1`. `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`41 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 188, line 78: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Set+15>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555177     <main.main_Set+18>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558012
0x555555558012:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Inputs+2`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Inputs+2`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 61 of 188, line 79: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Set+18>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517a     <main.main_Set+21>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 188, line 80: `call Nand`

*0 only if a 0 must be written*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Set+21>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555517f`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555517a` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `7f 51 55 55 55 55 00 00`. As a number that is `0x55555555517f`.

#### Step 63 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517f     <main.main_Set+26>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555517f`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x55555555517f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `7f 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 188, line 81: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Set+26>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555181     <main.main_Loop>    gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x55555555517f` and is now `0x555555555181`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 188, line 83: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Loop>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555184     <main.main_Loop+3>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555181` and is now `0x555555555184`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 188, line 84: `mov ecx, r14d`

*load the opposite bit*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Loop+3>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555187     <main.main_Loop+6>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 188, line 85: `call Nand`

*first gate of the loop*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Loop+6>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555518c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555187` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `8c 51 55 55 55 55 00 00`. As a number that is `0x55555555518c`.

#### Step 70 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518c     <main.main_Loop+11>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555518c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x55555555518c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `8c 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 73 of 188, line 86: `mov r13d, eax`

*it is the kept bit*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Loop+11>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518f     <main.main_Loop+14>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555518c` and is now `0x55555555518f`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 188, line 87: `mov ecx, edx`

*load the signal for 0*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Loop+14>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
* rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555191     <main.main_Loop+16>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x55555555518f` and is now `0x555555555191`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 188, line 88: `call Nand`

*second gate of the loop*

```text
(gdb) x/i $rip
=> 0x555555555191 <main.main_Loop+16>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555196`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555191` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `96 51 55 55 55 55 00 00`. As a number that is `0x555555555196`.

#### Step 76 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555196     <main.main_Loop+21>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555196`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x555555555196`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `96 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 79 of 188, line 89: `mov r14d, eax`

*it is the opposite bit*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Loop+21>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555199     <main.main_Loop+24>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555196` and is now `0x555555555199`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 188, line 90: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Loop+24>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519c     <main.main_Loop+27>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555199` and is now `0x55555555519c`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 188, line 91: `mov ecx, r14d`

*load the new opposite bit*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_Loop+27>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519f     <main.main_Loop+30>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x55555555519c` and is now `0x55555555519f`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 188, line 92: `call Nand`

*the first gate sees the change*

```text
(gdb) x/i $rip
=> 0x55555555519f <main.main_Loop+30>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a4`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555519f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `a4 51 55 55 55 55 00 00`. As a number that is `0x5555555551a4`.

#### Step 83 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a4     <main.main_Loop+35>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551a4`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x5555555551a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `a4 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 86 of 188, line 93: `mov r13d, eax`

*now the bit is calm*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Loop+35>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a7     <main.main_Show>    gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x5555555551a4` and is now `0x5555555551a7`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 188, line 95: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <main.main_Show>:    lea    rdi,[rip+0x2e6a]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ae     <main.main_Show+7>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558018`. `rip` was `0x5555555551a7` and is now `0x5555555551ae`. The instruction is 7 bytes long (`48 8d 3d 6a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 188, line 96: `movzx esi, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main.main_Show+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x1                1                      r12 0x3                3                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b1     <main.main_Show+10>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558012
0x555555558012:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Inputs+2`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe7e0` and is now `0x0`. `rip` was `0x5555555551ae` and is now `0x5555555551b1`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Inputs+2`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 89 of 188, line 97: `movzx edx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main.main_Show+10>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b5     <main.main_Show+14>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558013
0x555555558013:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. It calculates `rbx+0x1` and gets `0x555555558013`. That is the place that we call `Inputs+3`. It takes the small number `0` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x5555555551b1` and is now `0x5555555551b5`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Inputs+3`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 90 of 188, line 98: `mov ecx, r13d`

*load the kept bit*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <main.main_Show+14>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
* rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b8     <main.main_Show+17>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x5555555551b5` and is now `0x5555555551b8`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 188, line 99: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main.main_Show+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x1                1                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ba     <main.main_Show+19>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x5555555551b8` and is now `0x5555555551ba`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 188, line 100: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x5555555551ba <main.main_Show+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826       * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551bf     <main.main_Show+24>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558018` and is now `0x7fffffffe7b0`. `r8` was `0x18` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551ba` and is now `0x5555555551bf`. The instruction is 5 bytes long (`e8 71 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 188, line 101: `add rbx, 2`

*go to the next step*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Show+24>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c3     <main.main_Show+28>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x555555558012`. The processor calculates 0x555555558012 + 2 = 0x555555558014 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558012` and is now `0x555555558014`. `rip` was `0x5555555551bf` and is now `0x5555555551c3`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 188, line 102: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x5555555551c3 <main.main_Show+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c6     <main.main_Show+31>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x5555555551c3` and is now `0x5555555551c6`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 188, line 103: `jnz .main_Set`

*repeat for all steps*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Show+31>:    jne    0x555555555165 <main.main_Set>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555165     <main.main_Set>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Set`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c6` and is now `0x555555555165`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 188, line 74: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Set>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <main.main_Set+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558014
0x555555558014:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. That is the address: `0x555555558014`. That is the place that we call `Inputs+4`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x555555555165` and is now `0x555555555168`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Inputs+4`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 97 of 188, line 75: `movzx ecx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Set+3>:    movzx  ecx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558015
0x555555558015:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <main.main_Set+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558015
0x555555558015:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. It calculates `rbx+0x1` and gets `0x555555558015`. That is the place that we call `Inputs+5`. It takes the small number `1` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`0f b6 4b 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558015` (`Inputs+5`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 98 of 188, line 76: `call Nand`

*0 only if a 1 must be written*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Set+7>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555516c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 99 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555171     <main.main_Set+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 102 of 188, line 77: `mov r15d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Set+12>:    mov    r15d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555174     <main.main_Set+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r15d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`41 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 188, line 78: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Set+15>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555177     <main.main_Set+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558014
0x555555558014:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. That is the address: `0x555555558014`. That is the place that we call `Inputs+4`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Inputs+4`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 104 of 188, line 79: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Set+18>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517a     <main.main_Set+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 188, line 80: `call Nand`

*0 only if a 0 must be written*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Set+21>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555517f`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555517a` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `7f 51 55 55 55 55 00 00`. As a number that is `0x55555555517f`.

#### Step 106 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517f     <main.main_Set+26>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555517f`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x55555555517f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `7f 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 109 of 188, line 81: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Set+26>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555181     <main.main_Loop>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555517f` and is now `0x555555555181`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 188, line 83: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Loop>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555184     <main.main_Loop+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555181` and is now `0x555555555184`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 188, line 84: `mov ecx, r14d`

*load the opposite bit*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Loop+3>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555187     <main.main_Loop+6>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 188, line 85: `call Nand`

*first gate of the loop*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Loop+6>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555518c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555187` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `8c 51 55 55 55 55 00 00`. As a number that is `0x55555555518c`.

#### Step 113 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555518c    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518c     <main.main_Loop+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555518c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x55555555518c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `8c 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 116 of 188, line 86: `mov r13d, eax`

*it is the kept bit*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Loop+11>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518f     <main.main_Loop+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555518c` and is now `0x55555555518f`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 188, line 87: `mov ecx, edx`

*load the signal for 0*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Loop+14>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555191     <main.main_Loop+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555518f` and is now `0x555555555191`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 188, line 88: `call Nand`

*second gate of the loop*

```text
(gdb) x/i $rip
=> 0x555555555191 <main.main_Loop+16>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555196`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555191` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `96 51 55 55 55 55 00 00`. As a number that is `0x555555555196`.

#### Step 119 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555196    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555196     <main.main_Loop+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555196`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x555555555196`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `96 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 122 of 188, line 89: `mov r14d, eax`

*it is the opposite bit*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Loop+21>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104      * r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555199     <main.main_Loop+24>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `1`. Before, `r14d` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x0` and is now `0x1`. `rip` was `0x555555555196` and is now `0x555555555199`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 188, line 90: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Loop+24>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519c     <main.main_Loop+27>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555199` and is now `0x55555555519c`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 188, line 91: `mov ecx, r14d`

*load the new opposite bit*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_Loop+27>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519f     <main.main_Loop+30>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x55555555519c` and is now `0x55555555519f`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 188, line 92: `call Nand`

*the first gate sees the change*

```text
(gdb) x/i $rip
=> 0x55555555519f <main.main_Loop+30>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a4`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555519f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `a4 51 55 55 55 55 00 00`. As a number that is `0x5555555551a4`.

#### Step 126 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551a4    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a4     <main.main_Loop+35>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551a4`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x5555555551a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `a4 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 129 of 188, line 93: `mov r13d, eax`

*now the bit is calm*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Loop+35>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153      * r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a7     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `0`. Before, `r13d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x5555555551a4` and is now `0x5555555551a7`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 188, line 95: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a7 <main.main_Show>:    lea    rdi,[rip+0x2e6a]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ae     <main.main_Show+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558018`. `rip` was `0x5555555551a7` and is now `0x5555555551ae`. The instruction is 7 bytes long (`48 8d 3d 6a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 188, line 96: `movzx esi, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main.main_Show+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b1     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558014
0x555555558014:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. That is the address: `0x555555558014`. That is the place that we call `Inputs+4`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x0`. `rip` was `0x5555555551ae` and is now `0x5555555551b1`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Inputs+4`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 132 of 188, line 97: `movzx edx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main.main_Show+10>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558015
0x555555558015:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
* rdx 0x1                1                      r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b5     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558015
0x555555558015:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. It calculates `rbx+0x1` and gets `0x555555558015`. That is the place that we call `Inputs+5`. It takes the small number `1` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x5555555551b1` and is now `0x5555555551b5`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558015` (`Inputs+5`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 133 of 188, line 98: `mov ecx, r13d`

*load the kept bit*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <main.main_Show+14>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b8     <main.main_Show+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x5555555551b5` and is now `0x5555555551b8`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 188, line 99: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main.main_Show+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x1                1                      r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ba     <main.main_Show+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551b8` and is now `0x5555555551ba`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 188, line 100: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x5555555551ba <main.main_Show+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551bf     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558018` and is now `0x7fffffffe7b0`. `rip` was `0x5555555551ba` and is now `0x5555555551bf`. The instruction is 5 bytes long (`e8 71 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 136 of 188, line 101: `add rbx, 2`

*go to the next step*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Show+24>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c3     <main.main_Show+28>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x555555558014`. The processor calculates 0x555555558014 + 2 = 0x555555558016 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558014` and is now `0x555555558016`. `rip` was `0x5555555551bf` and is now `0x5555555551c3`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 188, line 102: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x5555555551c3 <main.main_Show+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c6     <main.main_Show+31>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x5555555551c3` and is now `0x5555555551c6`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 188, line 103: `jnz .main_Set`

*repeat for all steps*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Show+31>:    jne    0x555555555165 <main.main_Set>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555165     <main.main_Set>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Set`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c6` and is now `0x555555555165`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 188, line 74: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Set>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558016
0x555555558016:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555168     <main.main_Set+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558016
0x555555558016:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558016`. That is the address: `0x555555558016`. That is the place that we call `Inputs+6`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x18` and is now `0x1`. `rip` was `0x555555555165` and is now `0x555555555168`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558016` (`Inputs+6`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 140 of 188, line 75: `movzx ecx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Set+3>:    movzx  ecx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558017
0x555555558017:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516c     <main.main_Set+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558017
0x555555558017:    0x00
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558016`. It calculates `rbx+0x1` and gets `0x555555558017`. That is the place that we call `Inputs+7`. It takes the small number `0` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`0f b6 4b 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558017` (`Inputs+7`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 141 of 188, line 76: `call Nand`

*0 only if a 1 must be written*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Set+7>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555516c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 142 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555171    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 188, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555145 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555171     <main.main_Set+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555145` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 145 of 188, line 77: `mov r15d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Set+12>:    mov    r15d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555174     <main.main_Set+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r15d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`41 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 188, line 78: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Set+15>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558016
0x555555558016:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555177     <main.main_Set+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/1xb 0x555555558016
0x555555558016:    0x01
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558016`. That is the address: `0x555555558016`. That is the place that we call `Inputs+6`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558016` (`Inputs+6`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 147 of 188, line 79: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Set+18>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517a     <main.main_Set+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000555555557dc0    0x00007ffff7ffd000
0x7fffffffe9a0:    0x0000000000000001    0x00007fffffffeae8
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 188, line 80: `call Nand`

*0 only if a 0 must be written*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Set+21>:    call   0x555555555140 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Nand.Nand_Start>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555517f`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x55555555517a` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `7f 51 55 55 55 55 00 00`. As a number that is `0x55555555517f`.

#### Step 149 of 188, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x555555555140 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555142     <Nand.Nand_Start+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 188, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x555555555142 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558016     93824992247830         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x1                1                      fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555145     <Nand.Nand_Start+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x000055555555517f    0x0000555555557dc0
0x7fffffffe998:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe9a8:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/36xb 0x555555558010
0x555555558010:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x555555558018:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x555555558020:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x555555558028:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x555555558030:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 150 of the 188 steps of `latch`.** You find all of them in the extra book [07-remember.pdf](../textbook/steps/07-remember.pdf).

---

[Back to Week 8](WEEK008.md)
