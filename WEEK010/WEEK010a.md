# Week 10a: Every Line and Every Step in GDB

This is the second notebook of [Week 10](WEEK010.md), *The Processor: Parts, Instructions and the Three Steps Fetch, Decode, Execute*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `tiny.asm`: the source code

```nasm
;
; FILE: tiny.asm
;
; DESCRIPTION:
; A tiny processor that runs its own language of numbers.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

STOP                          equ 0                             ; instruction: stop
LOAD                          equ 1                             ; order: load the box
PLUS                          equ 2                             ; order: add to the box

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Program:
  db        LOAD, 5                                             ; put 5 into the box
  db        PLUS, 3                                             ; add 3
  db        PLUS, 34                                            ; add 34
  db        STOP, 0                                             ; stop
Text:
  db        "place %d  instruction %d  box %d", 10, 0           ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fetches, decodes and executes until the instruction STOP.
;
; @details rbx is the place in the program, r12d is the only box, r13d is the instruction.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  xor       ebx, ebx                                            ; begin at place 0
  xor       r12d, r12d                                          ; the box holds 0
.main_Fetch:
  lea       rax, [Program]                                      ; load address of the program
  movzx     r13d, byte [rax+rbx]                                ; fetch the instruction
  movzx     ecx, byte [rax+rbx+1]                               ; fetch its number
.main_Decode:
  cmp       r13d, STOP                                          ; is it STOP?
  je        .main_Pop_Registers                                 ; branch if it is
  cmp       r13d, LOAD                                          ; is it LOAD?
  je        .main_Load                                          ; branch if it is
.main_Plus:
  add       r12d, ecx                                           ; execute PLUS
  jmp       .main_Show                                          ; go on
.main_Load:
  mov       r12d, ecx                                           ; execute LOAD
.main_Show:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the place
  mov       edx, r13d                                           ; load the instruction
  mov       ecx, r12d                                           ; load the box
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show them
  add       ebx, 2                                              ; go to the next instruction
  jmp       .main_Fetch                                         ; repeat
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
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
| 18       | `STOP equ 0`                                              | It gives a number a name: `STOP` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `LOAD equ 1`                                              | It gives a number a name: `LOAD` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `PLUS equ 2`                                              | It gives a number a name: `PLUS` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Program:`                                                | A name for the memory that follows. In the code, `Program` is the address of its first byte, and `[Program]` is what lies there. |
| 28       | `db LOAD, 5`                                              | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 29       | `db PLUS, 3`                                              | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 30       | `db PLUS, 34`                                             | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 31       | `db STOP, 0`                                              | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 32       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 33       | `db "place %d instruction %d box %d", 10, 0`              | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 49       | `main:`                                                   | The function `main` begins here. What it does: Fetches, decodes and executes until the instruction STOP. |
| 50       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 51       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 53       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 54       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 55       | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 56       | `.main_Fetch:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fetch`. |
| 57       | `lea rax, [Program]`                                      | It works out the address of `Program` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `movzx r13d, byte [rax+rbx]`                              | It copies the number in memory at the address in `rax` plus `rbx` (1 byte) into the larger register `r13d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 59       | `movzx ecx, byte [rax+rbx+1]`                             | It copies the number in memory at the address in `rax` plus `rbx` plus 1 (1 byte) into the larger register `ecx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 60       | `.main_Decode:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Decode`. |
| 61       | `cmp r13d, STOP`                                          | It compares the number in `r13d` (4 bytes) with the number `STOP` (that is 0). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 62       | `je .main_Pop_Registers`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 63       | `cmp r13d, LOAD`                                          | It compares the number in `r13d` (4 bytes) with the number `LOAD` (that is 1). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 64       | `je .main_Load`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Load`. If no, it simply goes on with the next line. |
| 65       | `.main_Plus:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Plus`. |
| 66       | `add r12d, ecx`                                           | It adds the number in `ecx` to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 67       | `jmp .main_Show`                                          | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 68       | `.main_Load:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Load`. |
| 69       | `mov r12d, ecx`                                           | It copies the number in `ecx` into `r12d`. `ecx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 70       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 71       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 73       | `mov edx, r13d`                                           | It copies the number in `r13d` into `edx`. `r13d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 74       | `mov ecx, r12d`                                           | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 75       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 76       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 77       | `add ebx, 2`                                              | It adds the number 2 to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 78       | `jmp .main_Fetch`                                         | It jumps to `.main_Fetch`, always, without a question. The program goes on there. No flag changes. |
| 79       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 80       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 81       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 82       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 83       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 90       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `tiny` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK010
$ nasm -f elf64 tiny.asm
$ gcc tiny.o -o tiny
$ gdb -q ./tiny
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 10 tiny
```

#### Step 1 of 65, line 51: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 65, line 52: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 65, line 53: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555145     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555143` and is now `0x555555555145`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 65, line 54: `xor ebx, ebx`

*begin at place 0*

```text
(gdb) x/i $rip
=> 0x555555555145 <main+5>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555147     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555145` and is now `0x555555555147`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 65, line 55: `xor r12d, r12d`

*the box holds 0*

```text
(gdb) x/i $rip
=> 0x555555555147 <main+7>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514a     <main.main_Fetch>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0xffffeaf8` (with a sign that is -5384).
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x0`. `rip` was `0x555555555147` and is now `0x55555555514a`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 65, line 57: `lea rax, [Program]`

*load address of the program*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Fetch>:    lea    rax,[rip+0x2ebf]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555151     <main.main_Fetch+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Program`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558010`. `rip` was `0x55555555514a` and is now `0x555555555151`. The instruction is 7 bytes long (`48 8d 05 bf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 65, line 58: `movzx r13d, byte [rax+rbx]`

*fetch the instruction*

```text
(gdb) x/i $rip
=> 0x555555555151 <main.main_Fetch+7>:    movzx  r13d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555156     <main.main_Fetch+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `0`. It calculates `rax+rbx` and gets `0x555555558010`. That is the place that we call `Program`. It takes the small number `1` from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555156`. The instruction is 5 bytes long (`44 0f b6 2c 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Program`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 8 of 65, line 59: `movzx ecx, byte [rax+rbx+1]`

*fetch its number*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Fetch+12>:    movzx  ecx,BYTE PTR [rax+rbx*1+0x1]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Decode>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558011
0x555555558011:    0x05
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `0`. It calculates `rax+rbx+0x1` and gets `0x555555558011`. That is the place that we call `Program+1`. It takes the small number `5` from the memory at `[rax+rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x5`. `rip` was `0x555555555156` and is now `0x55555555515b`. The instruction is 5 bytes long (`0f b6 4c 18 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Program+1`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 9 of 65, line 61: `cmp r13d, STOP`

*is it STOP?*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Decode>:    cmp    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Decode+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`41 83 fd 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 65, line 62: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Decode+4>:    je     0x55555555518a <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <main.main_Decode+6>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`74 29`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 65, line 63: `cmp r13d, LOAD`

*is it LOAD?*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Decode+6>:    cmp    r13d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Decode+1…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555161` and is now `0x555555555165`. The instruction is 4 bytes long (`41 83 fd 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 65, line 64: `je .main_Load`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Decode+10>:    je     0x55555555516c <main.main_Load>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Load>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Load`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 65, line 69: `mov r12d, ecx`

*execute LOAD*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Load>:    mov    r12d,ecx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516f     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `r12d`. The number is `5`. Before, `r12d` held `0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x0` and is now `0x5`. `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`41 89 cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 65, line 71: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Show>:    lea    rdi,[rip+0x2ea2]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main.main_Show+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558018`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 3d a2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 65, line 72: `mov esi, ebx`

*load the place*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Show+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <main.main_Show+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `0`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 65, line 73: `mov edx, r13d`

*load the instruction*

```text
(gdb) x/i $rip
=> 0x555555555178 <main.main_Show+9>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
* rdx 0x1                1                      r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <main.main_Show+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `1`. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x1`. `rip` was `0x555555555178` and is now `0x55555555517b`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 65, line 74: `mov ecx, r12d`

*load the box*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Show+12>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Show+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `5`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 65, line 75: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Show+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555180     <main.main_Show+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517e` and is now `0x555555555180`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 65, line 76: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Show+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x1e               30                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Show+22>   gs_base 0x0                0
* r8  0x1e               30                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 30 (in hex `0x1e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1e`. `rcx` was `0x5` and is now `0x0`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe800`. `rdi` was `0x555555558018` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x1e`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 ab fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 65, line 77: `add ebx, 2`

*go to the next instruction*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Show+22>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Show+25>   gs_base 0x0                0
  r8  0x1e               30                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `ebx` held `0`. The processor calculates 0 + 2 = 2 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0x2`. `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 65, line 78: `jmp .main_Fetch`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Show+25>:    jmp    0x55555555514a <main.main_Fetch>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514a     <main.main_Fetch>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Fetch`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555188` and is now `0x55555555514a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 65, line 57: `lea rax, [Program]`

*load address of the program*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Fetch>:    lea    rax,[rip+0x2ebf]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555151     <main.main_Fetch+7>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Program`.
- **Registers:**  `rax` was `0x1e` and is now `0x555555558010`. `rip` was `0x55555555514a` and is now `0x555555555151`. The instruction is 7 bytes long (`48 8d 05 bf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 65, line 58: `movzx r13d, byte [rax+rbx]`

*fetch the instruction*

```text
(gdb) x/i $rip
=> 0x555555555151 <main.main_Fetch+7>:    movzx  r13d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x02
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184      * r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555156     <main.main_Fetch+12>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558012
0x555555558012:    0x02
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `2`. It calculates `rax+rbx` and gets `0x555555558012`. That is the place that we call `Program+2`. It takes the small number `2` from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x555555555151` and is now `0x555555555156`. The instruction is 5 bytes long (`44 0f b6 2c 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Program+2`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 24 of 65, line 59: `movzx ecx, byte [rax+rbx+1]`

*fetch its number*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Fetch+12>:    movzx  ecx,BYTE PTR [rax+rbx*1+0x1]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x03
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
* rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Decode>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558013
0x555555558013:    0x03
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `2`. It calculates `rax+rbx+0x1` and gets `0x555555558013`. That is the place that we call `Program+3`. It takes the small number `3` from the memory at `[rax+rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `rcx` was `0x0` and is now `0x3`. `rip` was `0x555555555156` and is now `0x55555555515b`. The instruction is 5 bytes long (`0f b6 4c 18 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Program+3`): `03`. The lowest byte stands first. Reading does not change them.

#### Step 25 of 65, line 61: `cmp r13d, STOP`

*is it STOP?*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Decode>:    cmp    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Decode+4>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with the number `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555515b` and is now `0x55555555515f`. The instruction is 4 bytes long (`41 83 fd 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 65, line 62: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Decode+4>:    je     0x55555555518a <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <main.main_Decode+6>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`74 29`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 65, line 63: `cmp r13d, LOAD`

*is it LOAD?*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Decode+6>:    cmp    r13d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Decode+1…   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555161` and is now `0x555555555165`. The instruction is 4 bytes long (`41 83 fd 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 65, line 64: `je .main_Load`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Decode+10>:    je     0x55555555516c <main.main_Load>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Plus>    gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555165` and is now `0x555555555167`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 65, line 66: `add r12d, ecx`

*execute PLUS*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Plus>:    add    r12d,ecx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516a     <main.main_Plus+3>   gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `r12d` held `5`. `ecx` holds `3`. The processor calculates 5 + 3 = 8 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x5` and is now `0x8`. `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`41 01 cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 65, line 67: `jmp .main_Show`

*go on*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Plus+3>:    jmp    0x55555555516f <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3                3                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516f     <main.main_Show>    gs_base 0x0                0
  r8  0x1e               30                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x01    0x05    0x02    0x03    0x02    0x22    0x00    0x00
0x555555558018:    0x70    0x6c    0x61    0x63    0x65    0x20    0x25    0x64
0x555555558020:    0x20    0x20    0x69    0x6e    0x73    0x74    0x72    0x75
0x555555558028:    0x63    0x74    0x69    0x6f    0x6e    0x20    0x25    0x64
0x555555558030:    0x20    0x20    0x62    0x6f    0x78    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555516a` and is now `0x55555555516f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 30 of the 65 steps of `tiny`.** You find all of them in the extra book [09-processor.pdf](../textbook/steps/09-processor.pdf).

The other steps follow in [Week 11a](../WEEK011/WEEK011a.md).

---

## More Programs

The extra book [09-processor.pdf](../textbook/steps/09-processor.pdf) shows the steps of the other programs of this chapter, too: `less` (87).

[Back to Week 10](WEEK010.md)
