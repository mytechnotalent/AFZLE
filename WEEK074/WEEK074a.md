# Week 74a: Every Line and Every Step in GDB

This is the second notebook of [Week 74](WEEK074.md), *Vectors: Length, Dot Product and Cross Product*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `sight.asm`: the source code

```nasm
;
; FILE: sight.asm
;
; DESCRIPTION:
; A guard sees what is in front of it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Dot                                                      ; measures how two arrows agree
extern DrawLine                                                 ; draws a line
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "What does the guard see?", 0                       ; title of the window
Guard_X:
  dd        320.0                                               ; place of the guard, across
Guard_Y:
  dd        200.0                                               ; place of the guard, down
Look_X:
  dd        0.8                                                 ; arrow where it looks, across
Look_Y:
  dd        -0.6                                                ; arrow where it looks, down

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Way_X:
  resd      1                                                   ; way to the point, across
Way_Y:
  resd      1                                                   ; way to the point, down

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for 160 points if a guard sees them.
;
; @details The sign of the dot product is the answer.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r14                                                 ; push r14 to the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       r12d, 20                                            ; begin at the top
.main_Row:
  mov       ebx, 20                                             ; begin at the left edge
.main_Point:
  cvtsi2ss  xmm2, ebx                                           ; load X of the point
  subss     xmm2, [Guard_X]                                     ; way from the guard, across
  movss     [Way_X], xmm2                                       ; keep it
  cvtsi2ss  xmm3, r12d                                          ; load Y of the point
  subss     xmm3, [Guard_Y]                                     ; way from the guard, down
  movss     [Way_Y], xmm3                                       ; keep it
  mov       r14d, GRAY                                          ; expect that it is not seen
  movss     xmm0, [Look_X]                                      ; load where it looks, across
  movss     xmm1, [Look_Y]                                      ; load where it looks, down
  call      Dot                                                 ; do both arrows agree?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is the result above 0?
  jbe       .main_Draw                                          ; branch if not
  mov       r14d, GREEN                                         ; it is in front
.main_Draw:
  lea       edi, [rbx-5]                                        ; its left edge
  lea       esi, [r12-5]                                        ; its top edge
  mov       edx, 10                                             ; load the width
  mov       ecx, 10                                             ; load the height
  mov       r8d, r14d                                           ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the point
  add       ebx, 40                                             ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Point                                         ; repeat for the whole row
  add       r12d, 40                                            ; go to the next row
  cmp       r12d, HEIGHT                                        ; compare with the bottom edge
  jb        .main_Row                                           ; repeat for all rows
  mov       edi, 312                                            ; left edge of the guard
  mov       esi, 192                                            ; top edge of the guard
  mov       edx, 16                                             ; load the width
  mov       ecx, 16                                             ; load the height
  mov       r8d, RED                                            ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the guard
  mov       edi, 320                                            ; load X of the guard
  mov       esi, 200                                            ; load Y of the guard
  mov       edx, 360                                            ; load X of the end
  mov       ecx, 170                                            ; load Y of the end
  mov       r8d, RED                                            ; load the color
  call      DrawLine wrt ..plt                                  ; draw where it looks
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r14                                                 ; pop r14 from the stack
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
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern Dot`                                              | `Dot` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawLine`                                         | `DrawLine` is not in this file. The linker finds it in a library. |
| 19       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 20       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 21       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 22       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 24       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 30       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 31       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 32       | `db "What does the guard see?", 0`                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Guard_X:`                                                | A name for the memory that follows. In the code, `Guard_X` is the address of its first byte, and `[Guard_X]` is what lies there. |
| 34       | `dd 320.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 35       | `Guard_Y:`                                                | A name for the memory that follows. In the code, `Guard_Y` is the address of its first byte, and `[Guard_Y]` is what lies there. |
| 36       | `dd 200.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 37       | `Look_X:`                                                 | A name for the memory that follows. In the code, `Look_X` is the address of its first byte, and `[Look_X]` is what lies there. |
| 38       | `dd 0.8`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `Look_Y:`                                                 | A name for the memory that follows. In the code, `Look_Y` is the address of its first byte, and `[Look_Y]` is what lies there. |
| 40       | `dd -0.6`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 46       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 47       | `Way_X:`                                                  | A name for the memory that follows. In the code, `Way_X` is the address of its first byte, and `[Way_X]` is what lies there. |
| 48       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 49       | `Way_Y:`                                                  | A name for the memory that follows. In the code, `Way_Y` is the address of its first byte, and `[Way_Y]` is what lies there. |
| 50       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 56       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 66       | `main:`                                                   | The function `main` begins here. What it does: Asks for 160 points if a guard sees them. |
| 67       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 68       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 69       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 70       | `push r14`                                                | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 71       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 73       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 74       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 75       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 76       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 77       | `mov r12d, 20`                                            | It puts the number 20 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 78       | `.main_Row:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Row`. |
| 79       | `mov ebx, 20`                                             | It puts the number 20 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 80       | `.main_Point:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 81       | `cvtsi2ss xmm2, ebx`                                      | It makes a float from the whole number: it takes the number in `ebx` and puts the result into `xmm2`. No flag changes. |
| 82       | `subss xmm2, [Guard_X]`                                   | It subtracts the number in memory at the place that is called `Guard_X` from `xmm2`. These are floats. The result stays in `xmm2`. No flag changes. |
| 83       | `movss [Way_X], xmm2`                                     | It copies the float (4 bytes) in `xmm2` into the memory at the place that is called `Way_X`. No flag changes. |
| 84       | `cvtsi2ss xmm3, r12d`                                     | It makes a float from the whole number: it takes the number in `r12d` and puts the result into `xmm3`. No flag changes. |
| 85       | `subss xmm3, [Guard_Y]`                                   | It subtracts the number in memory at the place that is called `Guard_Y` from `xmm3`. These are floats. The result stays in `xmm3`. No flag changes. |
| 86       | `movss [Way_Y], xmm3`                                     | It copies the float (4 bytes) in `xmm3` into the memory at the place that is called `Way_Y`. No flag changes. |
| 87       | `mov r14d, GRAY`                                          | It puts the number `GRAY` (that is 0xFF5A5446) into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 88       | `movss xmm0, [Look_X]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Look_X` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 89       | `movss xmm1, [Look_Y]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Look_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 90       | `call Dot`                                                | It calls the function `Dot`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Dot`. When `Dot` is done, its `ret` comes back to the next line. What `Dot` does: Measures how two arrows agree. |
| 91       | `xorps xmm1, xmm1`                                        | It compares `xmm1` with itself, bit by bit. Equal bits give 0, so all of `xmm1` becomes 0. That is 0.0 as a float. No flag changes. |
| 92       | `comiss xmm0, xmm1`                                       | It compares the float in `xmm0` with the number in `xmm1`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 93       | `jbe .main_Draw`                                          | It asks: was the first number below or equal, without a sign? The flags know it: yes means CF is 1 or ZF is 1. If yes, the program goes on at `.main_Draw`. If no, it simply goes on with the next line. |
| 94       | `mov r14d, GREEN`                                         | It puts the number `GREEN` (that is 0xFF88FF39) into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 95       | `.main_Draw:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Draw`. |
| 96       | `lea edi, [rbx-5]`                                        | It works out the address in `rbx` minus 5 and puts this address into `edi`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `lea esi, [r12-5]`                                        | It works out the address in `r12` minus 5 and puts this address into `esi`. It only calculates: it does not read the memory. No flag changes. |
| 98       | `mov edx, 10`                                             | It puts the number 10 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 99       | `mov ecx, 10`                                             | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 100      | `mov r8d, r14d`                                           | It copies the number in `r14d` into `r8d`. `r14d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 101      | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 102      | `add ebx, 40`                                             | It adds the number 40 to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 103      | `cmp ebx, WIDTH`                                          | It compares the number in `ebx` (4 bytes) with the number `WIDTH` (that is 640). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 104      | `jb .main_Point`                                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 105      | `add r12d, 40`                                            | It adds the number 40 to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 106      | `cmp r12d, HEIGHT`                                        | It compares the number in `r12d` (4 bytes) with the number `HEIGHT` (that is 400). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 107      | `jb .main_Row`                                            | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Row`. If no, it simply goes on with the next line. |
| 108      | `mov edi, 312`                                            | It puts the number 312 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 109      | `mov esi, 192`                                            | It puts the number 192 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 110      | `mov edx, 16`                                             | It puts the number 16 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 111      | `mov ecx, 16`                                             | It puts the number 16 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 112      | `mov r8d, RED`                                            | It puts the number `RED` (that is 0xFF3C28E6) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 113      | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 114      | `mov edi, 320`                                            | It puts the number 320 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 115      | `mov esi, 200`                                            | It puts the number 200 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 116      | `mov edx, 360`                                            | It puts the number 360 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 117      | `mov ecx, 170`                                            | It puts the number 170 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 118      | `mov r8d, RED`                                            | It puts the number `RED` (that is 0xFF3C28E6) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 119      | `call DrawLine wrt ..plt`                                 | It calls the function `DrawLine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawLine`. When `DrawLine` is done, its `ret` comes back to the next line. What `DrawLine` does: draws a line. The words `wrt ..plt` let the linker find it in a library. |
| 120      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 121      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 122      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 123      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 124      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 125      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 126      | `pop r14`                                                 | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 127      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 128      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 129      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 135      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `sight` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK074
$ ../engine/build.sh sight
Built: sight
$ gdb -q ./sight
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562bd0 in main ()
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 74 sight
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 766, line 68: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
0x7fffffffe810:    0x00007fffffffe840    0x00007ffff7ab3eff
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7e8` becomes `0x7fffffffe7e0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7e8` and is now `0x7fffffffe7e0`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7e0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 766, line 69: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7d8     0x7fffffffe7d8       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001ffffe928
0x7fffffffe808:    0x0000555555562bd0    0x00007fffffffe840
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7e0` becomes `0x7fffffffe7d8`. Then the number `0x7fffffffe918` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7e0` and is now `0x7fffffffe7d8`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7d8`, holds `18 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe918`.

#### Step 3 of 766, line 70: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bd5     <main+5>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7d8` becomes `0x7fffffffe7d0`. Then the number `0x7ffff7ffd000` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7d0`. `rip` was `0x555555562bd3` and is now `0x555555562bd5`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7d0`, holds `00 d0 ff f7 ff 7f 00 00`. As a number that is `0x7ffff7ffd000`.

#### Step 4 of 766, line 71: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd5 <main+5>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bdc     <main+12>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd5` and is now `0x555555562bdc`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 766, line 72: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdc <main+12>:    call   0x555555564ec0 <Open_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562be1
(gdb) continue
[New LWP 98436]
[New LWP 98437]
[New LWP 98438]
[New LWP 98439]
[New LWP 98440]
[New LWP 98441]
[New LWP 98442]
[New LWP 98443]
[New LWP 98444]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be1     <main.main_Next>    gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v8_half = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v4_float = {0x41000000, 0x41000000, 0x41000000, 0x41000000}, v2_double = {0x4100000041000000, 0x4100000041000000}, v16_int8 = {0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41}, v8_int16 = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v4_int32 = {0x41000000, 0x41000000, 0x41000000, 0x41000000}, v2_int64 = {0x4100000041000000, 0x4100000041000000}, uint128 = 0x41000000410000004100000041000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2, 0x0, 0x0, 0x0}, v2_double = {0x2, 0x0}, v16_int8 = {0x2, 0x0 <repeats 15 times>}, v8_int16 = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2, 0x0, 0x0, 0x0}, v2_int64 = {0x2, 0x0}, uint128 = 0x2}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_half = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_float = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_double = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, v16_int8 = {0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0}, v8_int16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_int32 = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_int64 = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, uint128 = 0xff00ff00ff00ff00ff00ff00ff00ff}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_half = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_float = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_double = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, v16_int8 = {0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0}, v8_int16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_int32 = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_int64 = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, uint128 = 0xff00ff00ff00ff00ff00ff00ff00ff}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3b4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3b4ccccd, 0x0}, uint128 = 0x3b4ccccd}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v8_half = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v4_float = {0xf4650360, 0x7fff, 0xf4650180, 0x7fff}, v2_double = {0x7ffff4650360, 0x7ffff4650180}, v16_int8 = {0x60, 0x3, 0x65, 0xf4, 0xff, 0x7f, 0x0, 0x0, 0x80, 0x1, 0x65, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v4_int32 = {0xf4650360, 0x7fff, 0xf4650180, 0x7fff}, v2_int64 = {0x7ffff4650360, 0x7ffff4650180}, uint128 = 0x7ffff465018000007ffff4650360}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v8_half = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v4_float = {0xf464da00, 0x7fff, 0xf464ea20, 0x7fff}, v2_double = {0x7ffff464da00, 0x7ffff464ea20}, v16_int8 = {0x0, 0xda, 0x64, 0xf4, 0xff, 0x7f, 0x0, 0x0, 0x20, 0xea, 0x64, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v4_int32 = {0xf464da00, 0x7fff, 0xf464ea20, 0x7fff}, v2_int64 = {0x7ffff464da00, 0x7ffff464ea20}, uint128 = 0x7ffff464ea2000007ffff464da00}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v8_half = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v4_float = {0x30201, 0x4070605, 0x80b0a09, 0xc0f0e0d}, v2_double = {0x407060500030201, 0xc0f0e0d080b0a09}, v16_int8 = {0x1, 0x2, 0x3, 0x0, 0x5, 0x6, 0x7, 0x4, 0x9, 0xa, 0xb, 0x8, 0xd, 0xe, 0xf, 0xc}, v8_int16 = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v4_int32 = {0x30201, 0x4070605, 0x80b0a09, 0xc0f0e0d}, v2_int64 = {0x407060500030201, 0xc0f0e0d080b0a09}, uint128 = 0xc0f0e0d080b0a090407060500030201}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe928` and is now `0x71c18690`. `rsi` was `0x7fffffffe918` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdc` and is now `0x555555562be1`. The instruction is 5 bytes long (`e8 df 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 766, line 74: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562be1 <main.main_Next>:    call   0x555555564ee5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe918     140737488349464        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be6     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe650, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe650, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe650, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe650, 0x7ffff4dbe82f}, v16_int8 = {0x50, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe650, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe650, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe650, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe650}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47000000, 0x0, 0x0, 0x0}, v2_double = {0x47000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47000000, 0x0, 0x0, 0x0}, v2_int64 = {0x47000000, 0x0}, uint128 = 0x47000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v8_half = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_float = {0x47000000, 0x47000000, 0x47000000, 0x47000000}, v2_double = {0x4700000047000000, 0x4700000047000000}, v16_int8 = {0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47}, v8_int16 = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_int32 = {0x47000000, 0x47000000, 0x47000000, 0x47000000}, v2_int64 = {0x4700000047000000, 0x4700000047000000}, uint128 = 0x47000000470000004700000047000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v8_half = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_float = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_double = {0x3f8000003f800000, 0x3f8000003f800000}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_int32 = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_int64 = {0x3f8000003f800000, 0x3f8000003f800000}, uint128 = 0x3f8000003f8000003f8000003f800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7f0000, 0x0, 0x0, 0x0}, v2_double = {0x3f7f0000, 0x0}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7f0000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7f0000, 0x0}, uint128 = 0x3f7f0000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x2`. `rdx` was `0x71c18690` and is now `0x0`. `rsi` was `0xbeeb8da01859f727` and is now `0x1`. `rdi` was `0x3c` and is now `0x7fffebd4d3ac`. `r8` was `0x910a2dedab16071a` and is now `0x1`. `r9` was `0x94d049bb133111eb` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5f0`. `r11` was `0x206` and is now `0x1`. `rip` was `0x555555562be1` and is now `0x555555562be6`. The instruction is 5 bytes long (`e8 ff 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 766, line 75: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562be6 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be8     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562be6` and is now `0x555555562be8`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 766, line 76: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+7>:    je     0x555555562cc9 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bee     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bee`. The instruction is 6 bytes long (`0f 84 db 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 766, line 77: `mov r12d, 20`

*begin at the top*

```text
(gdb) x/i $rip
=> 0x555555562bee <main.main_Next+13>:    mov    r12d,0x14
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf4     <main.main_Row>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 20 (in hex `0x14`) into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffe918` (with a sign that is -5864). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe918` and is now `0x14`. `rip` was `0x555555562bee` and is now `0x555555562bf4`. The instruction is 6 bytes long (`41 bc 14 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 766, line 79: `mov ebx, 20`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <main.main_Row>:    mov    ebx,0x14
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf9     <main.main_Point>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 20 (in hex `0x14`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x14`. `rip` was `0x555555562bf4` and is now `0x555555562bf9`. The instruction is 5 bytes long (`bb 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 766, line 81: `cvtsi2ss xmm2, ebx`

*load X of the point*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Point>:    cvtsi2ss xmm2,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bfd     <main.main_Point+4>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x0, 0x0, 0x0}, v2_double = {0x41a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41a00000, 0x0}, uint128 = 0x41a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562bfd`. The instruction is 4 bytes long (`f3 0f 2a d3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 766, line 82: `subss xmm2, [Guard_X]`

*way from the guard, across*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Point+4>:    subss  xmm2,DWORD PTR [rip+0x17f424]        # 0x5555556e2029
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c05     <main.main_Point+12>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3960000, 0x0, 0x0, 0x0}, v2_double = {0xc3960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3960000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3960000, 0x0}, uint128 = 0xc3960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2029`. That is the place that we call `Guard_X`. It calculates with the lowest float of each register: 20 − 320 = -300. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c05`. The instruction is 8 bytes long (`f3 0f 5c 15 24 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2029` (`Guard_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 13 of 766, line 83: `movss [Way_X], xmm2`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c05 <main.main_Point+12>:    movss  DWORD PTR [rip+0x1843c7],xmm2        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c0d     <main.main_Point+20>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x96    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3960000, 0x0, 0x0, 0x0}, v2_double = {0xc3960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3960000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3960000, 0x0}, uint128 = 0xc3960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm2` into the memory at `[Way_X]`. The number is -300.
- **Registers:**  `rip` was `0x555555562c05` and is now `0x555555562c0d`. The instruction is 8 bytes long (`f3 0f 11 15 c7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 00 00` and are now `00 00 96 c3`. The lowest byte stands first. As a float that is -300.

#### Step 14 of 766, line 84: `cvtsi2ss xmm3, r12d`

*load Y of the point*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Point+20>:    cvtsi2ss xmm3,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c12     <main.main_Point+25>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v8_half = {0x0, 0x41a0, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_float = {0x41a00000, 0x47000000, 0x47000000, 0x47000000}, v2_double = {0x4700000041a00000, 0x4700000047000000}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47}, v8_int16 = {0x0, 0x41a0, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_int32 = {0x41a00000, 0x47000000, 0x47000000, 0x47000000}, v2_int64 = {0x4700000041a00000, 0x4700000047000000}, uint128 = 0x47000000470000004700000041a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm3`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c12`. The instruction is 5 bytes long (`f3 41 0f 2a dc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 766, line 85: `subss xmm3, [Guard_Y]`

*way from the guard, down*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Point+25>:    subss  xmm3,DWORD PTR [rip+0x17f413]        # 0x5555556e202d
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1a     <main.main_Point+33>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v8_half = {0x0, 0xc334, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_float = {0xc3340000, 0x47000000, 0x47000000, 0x47000000}, v2_double = {0x47000000c3340000, 0x4700000047000000}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47}, v8_int16 = {0x0, 0xc334, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_int32 = {0xc3340000, 0x47000000, 0x47000000, 0x47000000}, v2_int64 = {0x47000000c3340000, 0x4700000047000000}, uint128 = 0x470000004700000047000000c3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202d`. That is the place that we call `Guard_Y`. It calculates with the lowest float of each register: 20 − 200 = -180. The result goes into the lowest 4 bytes of `xmm3`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c12` and is now `0x555555562c1a`. The instruction is 8 bytes long (`f3 0f 5c 1d 13 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Guard_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 16 of 766, line 86: `movss [Way_Y], xmm3`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Point+33>:    movss  DWORD PTR [rip+0x1843b6],xmm3        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c22     <main.main_Point+41>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v8_half = {0x0, 0xc334, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_float = {0xc3340000, 0x47000000, 0x47000000, 0x47000000}, v2_double = {0x47000000c3340000, 0x4700000047000000}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47}, v8_int16 = {0x0, 0xc334, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_int32 = {0xc3340000, 0x47000000, 0x47000000, 0x47000000}, v2_int64 = {0x47000000c3340000, 0x4700000047000000}, uint128 = 0x470000004700000047000000c3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm3` into the memory at `[Way_Y]`. The number is -180.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c22`. The instruction is 8 bytes long (`f3 0f 11 1d b6 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd8` were `00 00 00 00` and are now `00 00 34 c3`. The lowest byte stands first. As a float that is -180.

#### Step 17 of 766, line 87: `mov r14d, GRAY`

*expect that it is not seen*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Point+41>:    mov    r14d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612      * r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c28     <main.main_Point+47>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number `0xff5a5446` into `r14d`. That fills 4 bytes. Before, `r14d` held `0xf7ffd000`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x7ffff7ffd000` and is now `0xff5a5446`. `rip` was `0x555555562c22` and is now `0x555555562c28`. The instruction is 6 bytes long (`41 be 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 766, line 88: `movss xmm0, [Look_X]`

*load where it looks, across*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Point+47>:    movss  xmm0,DWORD PTR [rip+0x17f401]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c30     <main.main_Point+55>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `Look_X`. It copies one float, 4 bytes, from the memory at `[Look_X]` into `xmm0`. The number is 0.8. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562c30`. The instruction is 8 bytes long (`f3 0f 10 05 01 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`Look_X`): `cd cc 4c 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8.

#### Step 19 of 766, line 89: `movss xmm1, [Look_Y]`

*load where it looks, down*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Point+55>:    movss  xmm1,DWORD PTR [rip+0x17f3fd]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c38     <main.main_Point+63>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf19999a, 0x0, 0x0, 0x0}, v2_double = {0xbf19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf19999a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf19999a, 0x0}, uint128 = 0xbf19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Look_Y`. It copies one float, 4 bytes, from the memory at `[Look_Y]` into `xmm1`. The number is -0.6. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c30` and is now `0x555555562c38`. The instruction is 8 bytes long (`f3 0f 10 0d fd f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Look_Y`): `9a 99 19 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.6.

#### Step 20 of 766, line 90: `call Dot`

*do both arrows agree?*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Point+63>:    call   0x555555565bf1 <Dot>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Point+68>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3040000, 0x0, 0x0, 0x0}, v2_double = {0xc3040000, 0x0}, v16_int8 = {0x0, 0x0, 0x4, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3040000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3040000, 0x0}, uint128 = 0xc3040000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d80001, 0x0, 0x0, 0x0}, v2_double = {0x42d80001, 0x0}, v16_int8 = {0x1, 0x0, 0xd8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d80001, 0x0, 0x0, 0x0}, v2_int64 = {0x42d80001, 0x0}, uint128 = 0x42d80001}
```

- **What:** It calls a function that we did not write: `Dot`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -132. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 b4 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 766, line 91: `xorps xmm1, xmm1`

*load 0*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Point+68>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c40     <main.main_Point+71>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x555555562c3d` and is now `0x555555562c40`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 766, line 92: `comiss xmm0, xmm1`

*is the result above 0?*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Point+71>:    comiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c43     <main.main_Point+74>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3040000, 0x0, 0x0, 0x0}, v2_double = {0xc3040000, 0x0}, v16_int8 = {0x0, 0x0, 0x4, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3040000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3040000, 0x0}, uint128 = 0xc3040000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: -132 and 0. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c43`. The instruction is 3 bytes long (`0f 2f c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `CF` was 0 and is now 1. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 766, line 93: `jbe .main_Draw`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Point+74>:    jbe    0x555555562c4b <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4b     <main.main_Draw>    gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c43` and is now `0x555555562c4b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 766, line 96: `lea edi, [rbx-5]`

*its left edge*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Draw>:    lea    edi,[rbx-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0xf                15                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4e     <main.main_Draw+3>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `edi`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0xf`. `rip` was `0x555555562c4b` and is now `0x555555562c4e`. The instruction is 3 bytes long (`8d 7b fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 766, line 97: `lea esi, [r12-5]`

*its top edge*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Draw+3>:    lea    esi,[r12-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x14               20                     es     0x0                0
* rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xf                15                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c53     <main.main_Draw+8>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `esi`.
- **Registers:**  `rsi` was `0x1` and is now `0xf`. `rip` was `0x555555562c4e` and is now `0x555555562c53`. The instruction is 5 bytes long (`41 8d 74 24 fb`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 766, line 98: `mov edx, 10`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Draw+8>:    mov    edx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xf                15                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c58     <main.main_Draw+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xa`. `rip` was `0x555555562c53` and is now `0x555555562c58`. The instruction is 5 bytes long (`ba 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 766, line 99: `mov ecx, 10`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c58 <main.main_Draw+13>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xf                15                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5d     <main.main_Draw+18>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0xa`. `rip` was `0x555555562c58` and is now `0x555555562c5d`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 766, line 100: `mov r8d, r14d`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c5d <main.main_Draw+18>:    mov    r8d,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xf                15                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c60     <main.main_Draw+21>   gs_base 0x0                0
* r8  0xff5a5446         4284109894             eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It copies 4 bytes from `r14d` into `r8d`. The number is `0xff5a5446` (with a sign that is -10857402). Before, `r8d` held `1`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff5a5446`. `rip` was `0x555555562c5d` and is now `0x555555562c60`. The instruction is 3 bytes long (`45 89 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 766, line 101: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Draw+21>:    call   0x55555561b270 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x14               20                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c65     <main.main_Draw+26>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42380000, 0x0, 0x0, 0x0}, v2_double = {0x42380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42380000, 0x0, 0x0, 0x0}, v2_int64 = {0x42380000, 0x0}, uint128 = 0x42380000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x41700000, 0x0, 0x0}, v2_double = {0x4170000041700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0, 0x0, 0x70, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4170, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x41700000, 0x0, 0x0}, v2_int64 = {0x4170000041700000, 0x0}, uint128 = 0x4170000041700000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x41c8, 0x0, 0x4120, 0x0, 0x4120, 0x0, 0x4120}, v8_half = {0x0, 0x41c8, 0x0, 0x4120, 0x0, 0x4120, 0x0, 0x4120}, v4_float = {0x41c80000, 0x41200000, 0x41200000, 0x41200000}, v2_double = {0x4120000041c80000, 0x4120000041200000}, v16_int8 = {0x0, 0x0, 0xc8, 0x41, 0x0, 0x0, 0x20, 0x41, 0x0, 0x0, 0x20, 0x41, 0x0, 0x0, 0x20, 0x41}, v8_int16 = {0x0, 0x41c8, 0x0, 0x4120, 0x0, 0x4120, 0x0, 0x4120}, v4_int32 = {0x41c80000, 0x41200000, 0x41200000, 0x41200000}, v2_int64 = {0x4120000041c80000, 0x4120000041200000}, uint128 = 0x41200000412000004120000041c80000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xa` and is now `0x0`. `rdx` was `0xa` and is now `0x555558043300`. `rsi` was `0xf` and is now `0x555558043300`. `rdi` was `0xf` and is now `0x555555905ea8`. `r8` was `0xff5a5446` and is now `0x5555580a4be0`. `rip` was `0x555555562c60` and is now `0x555555562c65`. The instruction is 5 bytes long (`e8 0b 86 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 766, line 102: `add ebx, 40`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Draw+26>:    add    ebx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c68     <main.main_Draw+29>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `ebx` held 20 (in hex `0x14`). The processor calculates 20 + 40 = 60 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x14` and is now `0x3c`. `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`83 c3 28`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 766, line 103: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Draw+29>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6e     <main.main_Draw+35>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `cmp` compares `ebx`, which holds 60 (in hex `0x3c`), with the number 640 (in hex `0x280`). Secretly it subtracts: 60 − 640 = -580. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c6e`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 766, line 104: `jb .main_Point`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Draw+35>:    jb     0x555555562bf9 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf9     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c6e` and is now `0x555555562bf9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 766, line 81: `cvtsi2ss xmm2, ebx`

*load X of the point*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Point>:    cvtsi2ss xmm2,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bfd     <main.main_Point+4>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** It makes a float from the whole number 60. The result 60 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562bfd`. The instruction is 4 bytes long (`f3 0f 2a d3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 766, line 82: `subss xmm2, [Guard_X]`

*way from the guard, across*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Point+4>:    subss  xmm2,DWORD PTR [rip+0x17f424]        # 0x5555556e2029
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c05     <main.main_Point+12>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc382, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc382, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3820000, 0x0, 0x0, 0x0}, v2_double = {0xc3820000, 0x0}, v16_int8 = {0x0, 0x0, 0x82, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc382, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3820000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3820000, 0x0}, uint128 = 0xc3820000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2029`. That is the place that we call `Guard_X`. It calculates with the lowest float of each register: 60 − 320 = -260. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c05`. The instruction is 8 bytes long (`f3 0f 5c 15 24 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2029` (`Guard_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 35 of 766, line 83: `movss [Way_X], xmm2`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c05 <main.main_Point+12>:    movss  DWORD PTR [rip+0x1843c7],xmm2        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x96    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c0d     <main.main_Point+20>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x82    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc382, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc382, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3820000, 0x0, 0x0, 0x0}, v2_double = {0xc3820000, 0x0}, v16_int8 = {0x0, 0x0, 0x82, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc382, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3820000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3820000, 0x0}, uint128 = 0xc3820000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm2` into the memory at `[Way_X]`. The number is -260.
- **Registers:**  `rip` was `0x555555562c05` and is now `0x555555562c0d`. The instruction is 8 bytes long (`f3 0f 11 15 c7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 96 c3` and are now `00 00 82 c3`. The lowest byte stands first. As a float that is -260.

#### Step 36 of 766, line 84: `cvtsi2ss xmm3, r12d`

*load Y of the point*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Point+20>:    cvtsi2ss xmm3,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c12     <main.main_Point+25>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x0, 0x0, 0x0}, v2_double = {0x41a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41a00000, 0x0}, uint128 = 0x41a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm3`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c12`. The instruction is 5 bytes long (`f3 41 0f 2a dc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 766, line 85: `subss xmm3, [Guard_Y]`

*way from the guard, down*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Point+25>:    subss  xmm3,DWORD PTR [rip+0x17f413]        # 0x5555556e202d
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1a     <main.main_Point+33>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202d`. That is the place that we call `Guard_Y`. It calculates with the lowest float of each register: 20 − 200 = -180. The result goes into the lowest 4 bytes of `xmm3`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c12` and is now `0x555555562c1a`. The instruction is 8 bytes long (`f3 0f 5c 1d 13 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Guard_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 38 of 766, line 86: `movss [Way_Y], xmm3`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Point+33>:    movss  DWORD PTR [rip+0x1843b6],xmm3        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c22     <main.main_Point+41>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm3` into the memory at `[Way_Y]`. The number is -180.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c22`. The instruction is 8 bytes long (`f3 0f 11 1d b6 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd8`: `00 00 34 c3`. The same bytes stood there before, so nothing looks different.

#### Step 39 of 766, line 87: `mov r14d, GRAY`

*expect that it is not seen*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Point+41>:    mov    r14d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c28     <main.main_Point+47>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number `0xff5a5446` into `r14d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c28`. The instruction is 6 bytes long (`41 be 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 766, line 88: `movss xmm0, [Look_X]`

*load where it looks, across*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Point+47>:    movss  xmm0,DWORD PTR [rip+0x17f401]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c30     <main.main_Point+55>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `Look_X`. It copies one float, 4 bytes, from the memory at `[Look_X]` into `xmm0`. The number is 0.8. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562c30`. The instruction is 8 bytes long (`f3 0f 10 05 01 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`Look_X`): `cd cc 4c 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8.

#### Step 41 of 766, line 89: `movss xmm1, [Look_Y]`

*load where it looks, down*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Point+55>:    movss  xmm1,DWORD PTR [rip+0x17f3fd]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c38     <main.main_Point+63>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf19999a, 0x0, 0x0, 0x0}, v2_double = {0xbf19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf19999a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf19999a, 0x0}, uint128 = 0xbf19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Look_Y`. It copies one float, 4 bytes, from the memory at `[Look_Y]` into `xmm1`. The number is -0.6. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c30` and is now `0x555555562c38`. The instruction is 8 bytes long (`f3 0f 10 0d fd f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Look_Y`): `9a 99 19 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.6.

#### Step 42 of 766, line 90: `call Dot`

*do both arrows agree?*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Point+63>:    call   0x555555565bf1 <Dot>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Point+68>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x283              [ CF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xc2c7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xc2c7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c7ffff, 0x0, 0x0, 0x0}, v2_double = {0xc2c7ffff, 0x0}, v16_int8 = {0xff, 0xff, 0xc7, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0xffff, 0xc2c7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c7ffff, 0x0, 0x0, 0x0}, v2_int64 = {0xc2c7ffff, 0x0}, uint128 = 0xc2c7ffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d80001, 0x0, 0x0, 0x0}, v2_double = {0x42d80001, 0x0}, v16_int8 = {0x1, 0x0, 0xd8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d80001, 0x0, 0x0, 0x0}, v2_int64 = {0x42d80001, 0x0}, uint128 = 0x42d80001}
```

- **What:** It calls a function that we did not write: `Dot`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -99.99999. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 b4 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 766, line 91: `xorps xmm1, xmm1`

*load 0*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Point+68>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c40     <main.main_Point+71>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x555555562c3d` and is now `0x555555562c40`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 766, line 92: `comiss xmm0, xmm1`

*is the result above 0?*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Point+71>:    comiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c43     <main.main_Point+74>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xc2c7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xc2c7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c7ffff, 0x0, 0x0, 0x0}, v2_double = {0xc2c7ffff, 0x0}, v16_int8 = {0xff, 0xff, 0xc7, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0xffff, 0xc2c7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c7ffff, 0x0, 0x0, 0x0}, v2_int64 = {0xc2c7ffff, 0x0}, uint128 = 0xc2c7ffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: -99.99999 and 0. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c43`. The instruction is 3 bytes long (`0f 2f c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `SF` was 1 and is now 0. Now: `CF=1` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 766, line 93: `jbe .main_Draw`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Point+74>:    jbe    0x555555562c4b <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4b     <main.main_Draw>    gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c43` and is now `0x555555562c4b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 766, line 96: `lea edi, [rbx-5]`

*its left edge*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Draw>:    lea    edi,[rbx-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x37               55                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4e     <main.main_Draw+3>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 60 (in hex `0x3c`). The result 55 (in hex `0x37`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555905ea8` and is now `0x37`. `rip` was `0x555555562c4b` and is now `0x555555562c4e`. The instruction is 3 bytes long (`8d 7b fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 766, line 97: `lea esi, [r12-5]`

*its top edge*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Draw+3>:    lea    esi,[r12-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x37               55                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c53     <main.main_Draw+8>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `esi`.
- **Registers:**  `rsi` was `0x555558043300` and is now `0xf`. `rip` was `0x555555562c4e` and is now `0x555555562c53`. The instruction is 5 bytes long (`41 8d 74 24 fb`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 766, line 98: `mov edx, 10`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Draw+8>:    mov    edx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x37               55                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c58     <main.main_Draw+13>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `edx`. That fills 4 bytes. Before, `edx` held `0x58043300`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043300` and is now `0xa`. `rip` was `0x555555562c53` and is now `0x555555562c58`. The instruction is 5 bytes long (`ba 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 766, line 99: `mov ecx, 10`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c58 <main.main_Draw+13>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x37               55                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5d     <main.main_Draw+18>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xa`. `rip` was `0x555555562c58` and is now `0x555555562c5d`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 766, line 100: `mov r8d, r14d`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c5d <main.main_Draw+18>:    mov    r8d,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x37               55                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c60     <main.main_Draw+21>   gs_base 0x0                0
* r8  0xff5a5446         4284109894             eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It copies 4 bytes from `r14d` into `r8d`. The number is `0xff5a5446` (with a sign that is -10857402). Before, `r8d` held `0x580a4be0`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4be0` and is now `0xff5a5446`. `rip` was `0x555555562c5d` and is now `0x555555562c60`. The instruction is 3 bytes long (`45 89 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 766, line 101: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Draw+21>:    call   0x55555561b270 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3c               60                     r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c65     <main.main_Draw+26>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x425c, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x425c, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x425c0000, 0x41700000, 0x0, 0x0}, v2_double = {0x41700000425c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x42, 0x0, 0x0, 0x70, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x425c, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x425c0000, 0x41700000, 0x0, 0x0}, v2_int64 = {0x41700000425c0000, 0x0}, uint128 = 0x41700000425c0000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xa` and is now `0x0`. `rdx` was `0xa` and is now `0x555558043300`. `rsi` was `0xf` and is now `0x555558043300`. `rdi` was `0x37` and is now `0x555555905ea8`. `r8` was `0xff5a5446` and is now `0x5555580a4be0`. `rip` was `0x555555562c60` and is now `0x555555562c65`. The instruction is 5 bytes long (`e8 0b 86 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 766, line 102: `add ebx, 40`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Draw+26>:    add    ebx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c68     <main.main_Draw+29>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `ebx` held 60 (in hex `0x3c`). The processor calculates 60 + 40 = 100 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x3c` and is now `0x64`. `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`83 c3 28`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 766, line 103: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Draw+29>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6e     <main.main_Draw+35>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `cmp` compares `ebx`, which holds 100 (in hex `0x64`), with the number 640 (in hex `0x280`). Secretly it subtracts: 100 − 640 = -540. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c6e`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 766, line 104: `jb .main_Point`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Draw+35>:    jb     0x555555562bf9 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf9     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c6e` and is now `0x555555562bf9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 766, line 81: `cvtsi2ss xmm2, ebx`

*load X of the point*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Point>:    cvtsi2ss xmm2,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bfd     <main.main_Point+4>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c80000, 0x0, 0x0, 0x0}, v2_double = {0x42c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x42c80000, 0x0}, uint128 = 0x42c80000}
```

- **What:** It makes a float from the whole number 100. The result 100 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562bfd`. The instruction is 4 bytes long (`f3 0f 2a d3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 766, line 82: `subss xmm2, [Guard_X]`

*way from the guard, across*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Point+4>:    subss  xmm2,DWORD PTR [rip+0x17f424]        # 0x5555556e2029
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c05     <main.main_Point+12>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc35c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc35c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35c0000, 0x0, 0x0, 0x0}, v2_double = {0xc35c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc35c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35c0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc35c0000, 0x0}, uint128 = 0xc35c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2029`. That is the place that we call `Guard_X`. It calculates with the lowest float of each register: 100 − 320 = -220. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c05`. The instruction is 8 bytes long (`f3 0f 5c 15 24 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2029` (`Guard_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 57 of 766, line 83: `movss [Way_X], xmm2`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c05 <main.main_Point+12>:    movss  DWORD PTR [rip+0x1843c7],xmm2        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x82    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c0d     <main.main_Point+20>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x5c    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc35c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc35c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35c0000, 0x0, 0x0, 0x0}, v2_double = {0xc35c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc35c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35c0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc35c0000, 0x0}, uint128 = 0xc35c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm2` into the memory at `[Way_X]`. The number is -220.
- **Registers:**  `rip` was `0x555555562c05` and is now `0x555555562c0d`. The instruction is 8 bytes long (`f3 0f 11 15 c7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 82 c3` and are now `00 00 5c c3`. The lowest byte stands first. As a float that is -220.

#### Step 58 of 766, line 84: `cvtsi2ss xmm3, r12d`

*load Y of the point*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Point+20>:    cvtsi2ss xmm3,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c12     <main.main_Point+25>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x0, 0x0, 0x0}, v2_double = {0x41a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41a00000, 0x0}, uint128 = 0x41a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm3`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c12`. The instruction is 5 bytes long (`f3 41 0f 2a dc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 766, line 85: `subss xmm3, [Guard_Y]`

*way from the guard, down*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Point+25>:    subss  xmm3,DWORD PTR [rip+0x17f413]        # 0x5555556e202d
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1a     <main.main_Point+33>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202d`. That is the place that we call `Guard_Y`. It calculates with the lowest float of each register: 20 − 200 = -180. The result goes into the lowest 4 bytes of `xmm3`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c12` and is now `0x555555562c1a`. The instruction is 8 bytes long (`f3 0f 5c 1d 13 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Guard_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 60 of 766, line 86: `movss [Way_Y], xmm3`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Point+33>:    movss  DWORD PTR [rip+0x1843b6],xmm3        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c22     <main.main_Point+41>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm3` into the memory at `[Way_Y]`. The number is -180.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c22`. The instruction is 8 bytes long (`f3 0f 11 1d b6 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd8`: `00 00 34 c3`. The same bytes stood there before, so nothing looks different.

#### Step 61 of 766, line 87: `mov r14d, GRAY`

*expect that it is not seen*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Point+41>:    mov    r14d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c28     <main.main_Point+47>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number `0xff5a5446` into `r14d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c28`. The instruction is 6 bytes long (`41 be 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 766, line 88: `movss xmm0, [Look_X]`

*load where it looks, across*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Point+47>:    movss  xmm0,DWORD PTR [rip+0x17f401]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c30     <main.main_Point+55>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `Look_X`. It copies one float, 4 bytes, from the memory at `[Look_X]` into `xmm0`. The number is 0.8. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562c30`. The instruction is 8 bytes long (`f3 0f 10 05 01 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`Look_X`): `cd cc 4c 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8.

#### Step 63 of 766, line 89: `movss xmm1, [Look_Y]`

*load where it looks, down*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Point+55>:    movss  xmm1,DWORD PTR [rip+0x17f3fd]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c38     <main.main_Point+63>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf19999a, 0x0, 0x0, 0x0}, v2_double = {0xbf19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf19999a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf19999a, 0x0}, uint128 = 0xbf19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Look_Y`. It copies one float, 4 bytes, from the memory at `[Look_Y]` into `xmm1`. The number is -0.6. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c30` and is now `0x555555562c38`. The instruction is 8 bytes long (`f3 0f 10 0d fd f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Look_Y`): `9a 99 19 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.6.

#### Step 64 of 766, line 90: `call Dot`

*do both arrows agree?*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Point+63>:    call   0x555555565bf1 <Dot>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Point+68>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x287              [ CF PF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xc287, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xc287, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc287ffff, 0x0, 0x0, 0x0}, v2_double = {0xc287ffff, 0x0}, v16_int8 = {0xff, 0xff, 0x87, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0xffff, 0xc287, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc287ffff, 0x0, 0x0, 0x0}, v2_int64 = {0xc287ffff, 0x0}, uint128 = 0xc287ffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d80001, 0x0, 0x0, 0x0}, v2_double = {0x42d80001, 0x0}, v16_int8 = {0x1, 0x0, 0xd8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d80001, 0x0, 0x0, 0x0}, v2_int64 = {0x42d80001, 0x0}, uint128 = 0x42d80001}
```

- **What:** It calls a function that we did not write: `Dot`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -67.99999. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 b4 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 766, line 91: `xorps xmm1, xmm1`

*load 0*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Point+68>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c40     <main.main_Point+71>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x555555562c3d` and is now `0x555555562c40`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 766, line 92: `comiss xmm0, xmm1`

*is the result above 0?*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Point+71>:    comiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c43     <main.main_Point+74>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xc287, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xc287, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc287ffff, 0x0, 0x0, 0x0}, v2_double = {0xc287ffff, 0x0}, v16_int8 = {0xff, 0xff, 0x87, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0xffff, 0xc287, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc287ffff, 0x0, 0x0, 0x0}, v2_int64 = {0xc287ffff, 0x0}, uint128 = 0xc287ffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: -67.99999 and 0. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c43`. The instruction is 3 bytes long (`0f 2f c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `PF` was 1 and is now 0, `SF` was 1 and is now 0. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 766, line 93: `jbe .main_Draw`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Point+74>:    jbe    0x555555562c4b <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4b     <main.main_Draw>    gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c43` and is now `0x555555562c4b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 766, line 96: `lea edi, [rbx-5]`

*its left edge*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Draw>:    lea    edi,[rbx-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x5f               95                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4e     <main.main_Draw+3>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 100 (in hex `0x64`). The result 95 (in hex `0x5f`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555905ea8` and is now `0x5f`. `rip` was `0x555555562c4b` and is now `0x555555562c4e`. The instruction is 3 bytes long (`8d 7b fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 766, line 97: `lea esi, [r12-5]`

*its top edge*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Draw+3>:    lea    esi,[r12-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x5f               95                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c53     <main.main_Draw+8>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `esi`.
- **Registers:**  `rsi` was `0x555558043300` and is now `0xf`. `rip` was `0x555555562c4e` and is now `0x555555562c53`. The instruction is 5 bytes long (`41 8d 74 24 fb`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 766, line 98: `mov edx, 10`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Draw+8>:    mov    edx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x5f               95                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c58     <main.main_Draw+13>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `edx`. That fills 4 bytes. Before, `edx` held `0x58043300`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043300` and is now `0xa`. `rip` was `0x555555562c53` and is now `0x555555562c58`. The instruction is 5 bytes long (`ba 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 766, line 99: `mov ecx, 10`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c58 <main.main_Draw+13>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x5f               95                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5d     <main.main_Draw+18>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xa`. `rip` was `0x555555562c58` and is now `0x555555562c5d`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 766, line 100: `mov r8d, r14d`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c5d <main.main_Draw+18>:    mov    r8d,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x5f               95                     r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c60     <main.main_Draw+21>   gs_base 0x0                0
* r8  0xff5a5446         4284109894             eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It copies 4 bytes from `r14d` into `r8d`. The number is `0xff5a5446` (with a sign that is -10857402). Before, `r8d` held `0x580a4be0`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4be0` and is now `0xff5a5446`. `rip` was `0x555555562c5d` and is now `0x555555562c60`. The instruction is 3 bytes long (`45 89 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 766, line 101: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Draw+21>:    call   0x55555561b270 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x64               100                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c65     <main.main_Draw+26>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x42be, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42be, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42be0000, 0x41700000, 0x0, 0x0}, v2_double = {0x4170000042be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x42, 0x0, 0x0, 0x70, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x42be, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42be0000, 0x41700000, 0x0, 0x0}, v2_int64 = {0x4170000042be0000, 0x0}, uint128 = 0x4170000042be0000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xa` and is now `0x0`. `rdx` was `0xa` and is now `0x555558043300`. `rsi` was `0xf` and is now `0x555558043300`. `rdi` was `0x5f` and is now `0x555555905ea8`. `r8` was `0xff5a5446` and is now `0x5555580a4be0`. `rip` was `0x555555562c60` and is now `0x555555562c65`. The instruction is 5 bytes long (`e8 0b 86 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 766, line 102: `add ebx, 40`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Draw+26>:    add    ebx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c68     <main.main_Draw+29>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `ebx` held 100 (in hex `0x64`). The processor calculates 100 + 40 = 140 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x64` and is now `0x8c`. `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`83 c3 28`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 766, line 103: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Draw+29>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6e     <main.main_Draw+35>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `cmp` compares `ebx`, which holds 140 (in hex `0x8c`), with the number 640 (in hex `0x280`). Secretly it subtracts: 140 − 640 = -500. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c6e`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 766, line 104: `jb .main_Point`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Draw+35>:    jb     0x555555562bf9 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf9     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c6e` and is now `0x555555562bf9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 766, line 81: `cvtsi2ss xmm2, ebx`

*load X of the point*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Point>:    cvtsi2ss xmm2,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bfd     <main.main_Point+4>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x430c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x430c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x430c0000, 0x0, 0x0, 0x0}, v2_double = {0x430c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x430c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x430c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x430c0000, 0x0}, uint128 = 0x430c0000}
```

- **What:** It makes a float from the whole number 140. The result 140 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562bfd`. The instruction is 4 bytes long (`f3 0f 2a d3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 766, line 82: `subss xmm2, [Guard_X]`

*way from the guard, across*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Point+4>:    subss  xmm2,DWORD PTR [rip+0x17f424]        # 0x5555556e2029
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c05     <main.main_Point+12>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2029`. That is the place that we call `Guard_X`. It calculates with the lowest float of each register: 140 − 320 = -180. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c05`. The instruction is 8 bytes long (`f3 0f 5c 15 24 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2029` (`Guard_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 79 of 766, line 83: `movss [Way_X], xmm2`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c05 <main.main_Point+12>:    movss  DWORD PTR [rip+0x1843c7],xmm2        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c0d     <main.main_Point+20>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm2` into the memory at `[Way_X]`. The number is -180.
- **Registers:**  `rip` was `0x555555562c05` and is now `0x555555562c0d`. The instruction is 8 bytes long (`f3 0f 11 15 c7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 5c c3` and are now `00 00 34 c3`. The lowest byte stands first. As a float that is -180.

#### Step 80 of 766, line 84: `cvtsi2ss xmm3, r12d`

*load Y of the point*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Point+20>:    cvtsi2ss xmm3,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c12     <main.main_Point+25>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x0, 0x0, 0x0}, v2_double = {0x41a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41a00000, 0x0}, uint128 = 0x41a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm3`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c12`. The instruction is 5 bytes long (`f3 41 0f 2a dc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 766, line 85: `subss xmm3, [Guard_Y]`

*way from the guard, down*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Point+25>:    subss  xmm3,DWORD PTR [rip+0x17f413]        # 0x5555556e202d
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1a     <main.main_Point+33>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202d`. That is the place that we call `Guard_Y`. It calculates with the lowest float of each register: 20 − 200 = -180. The result goes into the lowest 4 bytes of `xmm3`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c12` and is now `0x555555562c1a`. The instruction is 8 bytes long (`f3 0f 5c 1d 13 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Guard_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 82 of 766, line 86: `movss [Way_Y], xmm3`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Point+33>:    movss  DWORD PTR [rip+0x1843b6],xmm3        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c22     <main.main_Point+41>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm3` into the memory at `[Way_Y]`. The number is -180.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c22`. The instruction is 8 bytes long (`f3 0f 11 1d b6 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd8`: `00 00 34 c3`. The same bytes stood there before, so nothing looks different.

#### Step 83 of 766, line 87: `mov r14d, GRAY`

*expect that it is not seen*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Point+41>:    mov    r14d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c28     <main.main_Point+47>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number `0xff5a5446` into `r14d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c28`. The instruction is 6 bytes long (`41 be 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 766, line 88: `movss xmm0, [Look_X]`

*load where it looks, across*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Point+47>:    movss  xmm0,DWORD PTR [rip+0x17f401]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c30     <main.main_Point+55>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `Look_X`. It copies one float, 4 bytes, from the memory at `[Look_X]` into `xmm0`. The number is 0.8. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562c30`. The instruction is 8 bytes long (`f3 0f 10 05 01 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`Look_X`): `cd cc 4c 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8.

#### Step 85 of 766, line 89: `movss xmm1, [Look_Y]`

*load where it looks, down*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Point+55>:    movss  xmm1,DWORD PTR [rip+0x17f3fd]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c38     <main.main_Point+63>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf19999a, 0x0, 0x0, 0x0}, v2_double = {0xbf19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf19999a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf19999a, 0x0}, uint128 = 0xbf19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Look_Y`. It copies one float, 4 bytes, from the memory at `[Look_Y]` into `xmm1`. The number is -0.6. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c30` and is now `0x555555562c38`. The instruction is 8 bytes long (`f3 0f 10 0d fd f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Look_Y`): `9a 99 19 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.6.

#### Step 86 of 766, line 90: `call Dot`

*do both arrows agree?*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Point+63>:    call   0x555555565bf1 <Dot>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Point+68>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x287              [ CF PF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfffe, 0xc20f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfffe, 0xc20f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc20ffffe, 0x0, 0x0, 0x0}, v2_double = {0xc20ffffe, 0x0}, v16_int8 = {0xfe, 0xff, 0xf, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0xfffe, 0xc20f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc20ffffe, 0x0, 0x0, 0x0}, v2_int64 = {0xc20ffffe, 0x0}, uint128 = 0xc20ffffe}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d80001, 0x0, 0x0, 0x0}, v2_double = {0x42d80001, 0x0}, v16_int8 = {0x1, 0x0, 0xd8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d80001, 0x0, 0x0, 0x0}, v2_int64 = {0x42d80001, 0x0}, uint128 = 0x42d80001}
```

- **What:** It calls a function that we did not write: `Dot`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -35.99999. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 b4 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 766, line 91: `xorps xmm1, xmm1`

*load 0*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Point+68>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c40     <main.main_Point+71>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x555555562c3d` and is now `0x555555562c40`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 766, line 92: `comiss xmm0, xmm1`

*is the result above 0?*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Point+71>:    comiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c43     <main.main_Point+74>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfffe, 0xc20f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfffe, 0xc20f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc20ffffe, 0x0, 0x0, 0x0}, v2_double = {0xc20ffffe, 0x0}, v16_int8 = {0xfe, 0xff, 0xf, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0xfffe, 0xc20f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc20ffffe, 0x0, 0x0, 0x0}, v2_int64 = {0xc20ffffe, 0x0}, uint128 = 0xc20ffffe}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: -35.99999 and 0. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c43`. The instruction is 3 bytes long (`0f 2f c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `PF` was 1 and is now 0, `SF` was 1 and is now 0. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 766, line 93: `jbe .main_Draw`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Point+74>:    jbe    0x555555562c4b <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4b     <main.main_Draw>    gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c43` and is now `0x555555562c4b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 766, line 96: `lea edi, [rbx-5]`

*its left edge*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Draw>:    lea    edi,[rbx-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x87               135                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4e     <main.main_Draw+3>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 140 (in hex `0x8c`). The result 135 (in hex `0x87`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555905ea8` and is now `0x87`. `rip` was `0x555555562c4b` and is now `0x555555562c4e`. The instruction is 3 bytes long (`8d 7b fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 766, line 97: `lea esi, [r12-5]`

*its top edge*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Draw+3>:    lea    esi,[r12-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x87               135                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c53     <main.main_Draw+8>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `esi`.
- **Registers:**  `rsi` was `0x555558043300` and is now `0xf`. `rip` was `0x555555562c4e` and is now `0x555555562c53`. The instruction is 5 bytes long (`41 8d 74 24 fb`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 766, line 98: `mov edx, 10`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Draw+8>:    mov    edx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x87               135                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c58     <main.main_Draw+13>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `edx`. That fills 4 bytes. Before, `edx` held `0x58043300`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043300` and is now `0xa`. `rip` was `0x555555562c53` and is now `0x555555562c58`. The instruction is 5 bytes long (`ba 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 766, line 99: `mov ecx, 10`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c58 <main.main_Draw+13>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x87               135                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5d     <main.main_Draw+18>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xa`. `rip` was `0x555555562c58` and is now `0x555555562c5d`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 766, line 100: `mov r8d, r14d`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c5d <main.main_Draw+18>:    mov    r8d,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0x87               135                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c60     <main.main_Draw+21>   gs_base 0x0                0
* r8  0xff5a5446         4284109894             eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It copies 4 bytes from `r14d` into `r8d`. The number is `0xff5a5446` (with a sign that is -10857402). Before, `r8d` held `0x580a4be0`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4be0` and is now `0xff5a5446`. `rip` was `0x555555562c5d` and is now `0x555555562c60`. The instruction is 3 bytes long (`45 89 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 766, line 101: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Draw+21>:    call   0x55555561b270 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8c               140                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c65     <main.main_Draw+26>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x41700000, 0x0, 0x0}, v2_double = {0x4170000043070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0, 0x0, 0x70, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4307, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x41700000, 0x0, 0x0}, v2_int64 = {0x4170000043070000, 0x0}, uint128 = 0x4170000043070000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xa` and is now `0x0`. `rdx` was `0xa` and is now `0x555558043300`. `rsi` was `0xf` and is now `0x555558043300`. `rdi` was `0x87` and is now `0x555555905ea8`. `r8` was `0xff5a5446` and is now `0x5555580a4be0`. `rip` was `0x555555562c60` and is now `0x555555562c65`. The instruction is 5 bytes long (`e8 0b 86 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 766, line 102: `add ebx, 40`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Draw+26>:    add    ebx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c68     <main.main_Draw+29>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `ebx` held 140 (in hex `0x8c`). The processor calculates 140 + 40 = 180 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x8c` and is now `0xb4`. `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`83 c3 28`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 766, line 103: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Draw+29>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6e     <main.main_Draw+35>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `cmp` compares `ebx`, which holds 180 (in hex `0xb4`), with the number 640 (in hex `0x280`). Secretly it subtracts: 180 − 640 = -460. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c6e`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 766, line 104: `jb .main_Point`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Draw+35>:    jb     0x555555562bf9 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf9     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c6e` and is now `0x555555562bf9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 766, line 81: `cvtsi2ss xmm2, ebx`

*load X of the point*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Point>:    cvtsi2ss xmm2,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bfd     <main.main_Point+4>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** It makes a float from the whole number 180. The result 180 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562bfd`. The instruction is 4 bytes long (`f3 0f 2a d3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 766, line 82: `subss xmm2, [Guard_X]`

*way from the guard, across*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Point+4>:    subss  xmm2,DWORD PTR [rip+0x17f424]        # 0x5555556e2029
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c05     <main.main_Point+12>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc30c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc30c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc30c0000, 0x0, 0x0, 0x0}, v2_double = {0xc30c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc30c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc30c0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc30c0000, 0x0}, uint128 = 0xc30c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2029`. That is the place that we call `Guard_X`. It calculates with the lowest float of each register: 180 − 320 = -140. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c05`. The instruction is 8 bytes long (`f3 0f 5c 15 24 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2029` (`Guard_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 101 of 766, line 83: `movss [Way_X], xmm2`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c05 <main.main_Point+12>:    movss  DWORD PTR [rip+0x1843c7],xmm2        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c0d     <main.main_Point+20>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x0c    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc30c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc30c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc30c0000, 0x0, 0x0, 0x0}, v2_double = {0xc30c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc30c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc30c0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc30c0000, 0x0}, uint128 = 0xc30c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm2` into the memory at `[Way_X]`. The number is -140.
- **Registers:**  `rip` was `0x555555562c05` and is now `0x555555562c0d`. The instruction is 8 bytes long (`f3 0f 11 15 c7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 34 c3` and are now `00 00 0c c3`. The lowest byte stands first. As a float that is -140.

#### Step 102 of 766, line 84: `cvtsi2ss xmm3, r12d`

*load Y of the point*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Point+20>:    cvtsi2ss xmm3,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c12     <main.main_Point+25>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x0, 0x0, 0x0}, v2_double = {0x41a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41a00000, 0x0}, uint128 = 0x41a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm3`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c12`. The instruction is 5 bytes long (`f3 41 0f 2a dc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 766, line 85: `subss xmm3, [Guard_Y]`

*way from the guard, down*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Point+25>:    subss  xmm3,DWORD PTR [rip+0x17f413]        # 0x5555556e202d
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1a     <main.main_Point+33>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202d`. That is the place that we call `Guard_Y`. It calculates with the lowest float of each register: 20 − 200 = -180. The result goes into the lowest 4 bytes of `xmm3`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c12` and is now `0x555555562c1a`. The instruction is 8 bytes long (`f3 0f 5c 1d 13 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Guard_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 104 of 766, line 86: `movss [Way_Y], xmm3`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Point+33>:    movss  DWORD PTR [rip+0x1843b6],xmm3        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c22     <main.main_Point+41>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm3` into the memory at `[Way_Y]`. The number is -180.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c22`. The instruction is 8 bytes long (`f3 0f 11 1d b6 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd8`: `00 00 34 c3`. The same bytes stood there before, so nothing looks different.

#### Step 105 of 766, line 87: `mov r14d, GRAY`

*expect that it is not seen*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Point+41>:    mov    r14d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c28     <main.main_Point+47>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number `0xff5a5446` into `r14d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c28`. The instruction is 6 bytes long (`41 be 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 766, line 88: `movss xmm0, [Look_X]`

*load where it looks, across*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Point+47>:    movss  xmm0,DWORD PTR [rip+0x17f401]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c30     <main.main_Point+55>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `Look_X`. It copies one float, 4 bytes, from the memory at `[Look_X]` into `xmm0`. The number is 0.8. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562c30`. The instruction is 8 bytes long (`f3 0f 10 05 01 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`Look_X`): `cd cc 4c 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8.

#### Step 107 of 766, line 89: `movss xmm1, [Look_Y]`

*load where it looks, down*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Point+55>:    movss  xmm1,DWORD PTR [rip+0x17f3fd]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c38     <main.main_Point+63>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf19999a, 0x0, 0x0, 0x0}, v2_double = {0xbf19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf19999a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf19999a, 0x0}, uint128 = 0xbf19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Look_Y`. It copies one float, 4 bytes, from the memory at `[Look_Y]` into `xmm1`. The number is -0.6. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c30` and is now `0x555555562c38`. The instruction is 8 bytes long (`f3 0f 10 0d fd f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Look_Y`): `9a 99 19 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.6.

#### Step 108 of 766, line 90: `call Dot`

*do both arrows agree?*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Point+63>:    call   0x555555565bf1 <Dot>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Point+68>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x283              [ CF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffe0, 0xc07f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffe0, 0xc07f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc07fffe0, 0x0, 0x0, 0x0}, v2_double = {0xc07fffe0, 0x0}, v16_int8 = {0xe0, 0xff, 0x7f, 0xc0, 0x0 <repeats 12 times>}, v8_int16 = {0xffe0, 0xc07f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc07fffe0, 0x0, 0x0, 0x0}, v2_int64 = {0xc07fffe0, 0x0}, uint128 = 0xc07fffe0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d80001, 0x0, 0x0, 0x0}, v2_double = {0x42d80001, 0x0}, v16_int8 = {0x1, 0x0, 0xd8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d80001, 0x0, 0x0, 0x0}, v2_int64 = {0x42d80001, 0x0}, uint128 = 0x42d80001}
```

- **What:** It calls a function that we did not write: `Dot`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -3.999992. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 b4 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 109 of 766, line 91: `xorps xmm1, xmm1`

*load 0*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Point+68>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c40     <main.main_Point+71>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x555555562c3d` and is now `0x555555562c40`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 766, line 92: `comiss xmm0, xmm1`

*is the result above 0?*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Point+71>:    comiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c43     <main.main_Point+74>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffe0, 0xc07f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffe0, 0xc07f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc07fffe0, 0x0, 0x0, 0x0}, v2_double = {0xc07fffe0, 0x0}, v16_int8 = {0xe0, 0xff, 0x7f, 0xc0, 0x0 <repeats 12 times>}, v8_int16 = {0xffe0, 0xc07f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc07fffe0, 0x0, 0x0, 0x0}, v2_int64 = {0xc07fffe0, 0x0}, uint128 = 0xc07fffe0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: -3.999992 and 0. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c43`. The instruction is 3 bytes long (`0f 2f c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `SF` was 1 and is now 0. Now: `CF=1` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 766, line 93: `jbe .main_Draw`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Point+74>:    jbe    0x555555562c4b <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4b     <main.main_Draw>    gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c43` and is now `0x555555562c4b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 766, line 96: `lea edi, [rbx-5]`

*its left edge*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Draw>:    lea    edi,[rbx-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0xaf               175                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4e     <main.main_Draw+3>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 180 (in hex `0xb4`). The result 175 (in hex `0xaf`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555905ea8` and is now `0xaf`. `rip` was `0x555555562c4b` and is now `0x555555562c4e`. The instruction is 3 bytes long (`8d 7b fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 766, line 97: `lea esi, [r12-5]`

*its top edge*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Draw+3>:    lea    esi,[r12-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xaf               175                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c53     <main.main_Draw+8>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `esi`.
- **Registers:**  `rsi` was `0x555558043300` and is now `0xf`. `rip` was `0x555555562c4e` and is now `0x555555562c53`. The instruction is 5 bytes long (`41 8d 74 24 fb`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 766, line 98: `mov edx, 10`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Draw+8>:    mov    edx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xaf               175                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c58     <main.main_Draw+13>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `edx`. That fills 4 bytes. Before, `edx` held `0x58043300`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043300` and is now `0xa`. `rip` was `0x555555562c53` and is now `0x555555562c58`. The instruction is 5 bytes long (`ba 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 766, line 99: `mov ecx, 10`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c58 <main.main_Draw+13>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xaf               175                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5d     <main.main_Draw+18>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xa`. `rip` was `0x555555562c58` and is now `0x555555562c5d`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 766, line 100: `mov r8d, r14d`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c5d <main.main_Draw+18>:    mov    r8d,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xaf               175                    r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c60     <main.main_Draw+21>   gs_base 0x0                0
* r8  0xff5a5446         4284109894             eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It copies 4 bytes from `r14d` into `r8d`. The number is `0xff5a5446` (with a sign that is -10857402). Before, `r8d` held `0x580a4be0`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4be0` and is now `0xff5a5446`. `rip` was `0x555555562c5d` and is now `0x555555562c60`. The instruction is 3 bytes long (`45 89 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 766, line 101: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Draw+21>:    call   0x55555561b270 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xb4               180                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c65     <main.main_Draw+26>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x432f, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x432f, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x432f0000, 0x41700000, 0x0, 0x0}, v2_double = {0x41700000432f0000, 0x0}, v16_int8 = {0x0, 0x0, 0x2f, 0x43, 0x0, 0x0, 0x70, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x432f, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x432f0000, 0x41700000, 0x0, 0x0}, v2_int64 = {0x41700000432f0000, 0x0}, uint128 = 0x41700000432f0000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xa` and is now `0x0`. `rdx` was `0xa` and is now `0x555558043300`. `rsi` was `0xf` and is now `0x555558043300`. `rdi` was `0xaf` and is now `0x555555905ea8`. `r8` was `0xff5a5446` and is now `0x5555580a4be0`. `rip` was `0x555555562c60` and is now `0x555555562c65`. The instruction is 5 bytes long (`e8 0b 86 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 118 of 766, line 102: `add ebx, 40`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Draw+26>:    add    ebx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c68     <main.main_Draw+29>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `ebx` held 180 (in hex `0xb4`). The processor calculates 180 + 40 = 220 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0xb4` and is now `0xdc`. `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`83 c3 28`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 766, line 103: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Draw+29>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6e     <main.main_Draw+35>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `cmp` compares `ebx`, which holds 220 (in hex `0xdc`), with the number 640 (in hex `0x280`). Secretly it subtracts: 220 − 640 = -420. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c6e`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 766, line 104: `jb .main_Point`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Draw+35>:    jb     0x555555562bf9 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf9     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c6e` and is now `0x555555562bf9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 766, line 81: `cvtsi2ss xmm2, ebx`

*load X of the point*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Point>:    cvtsi2ss xmm2,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bfd     <main.main_Point+4>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x435c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x435c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x435c0000, 0x0, 0x0, 0x0}, v2_double = {0x435c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x435c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x435c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x435c0000, 0x0}, uint128 = 0x435c0000}
```

- **What:** It makes a float from the whole number 220. The result 220 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562bfd`. The instruction is 4 bytes long (`f3 0f 2a d3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 766, line 82: `subss xmm2, [Guard_X]`

*way from the guard, across*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Point+4>:    subss  xmm2,DWORD PTR [rip+0x17f424]        # 0x5555556e2029
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c05     <main.main_Point+12>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2029
0x5555556e2029:    0x00    0x00    0xa0    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc2c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c80000, 0x0, 0x0, 0x0}, v2_double = {0xc2c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c80000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2c80000, 0x0}, uint128 = 0xc2c80000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2029`. That is the place that we call `Guard_X`. It calculates with the lowest float of each register: 220 − 320 = -100. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c05`. The instruction is 8 bytes long (`f3 0f 5c 15 24 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2029` (`Guard_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 123 of 766, line 83: `movss [Way_X], xmm2`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c05 <main.main_Point+12>:    movss  DWORD PTR [rip+0x1843c7],xmm2        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x0c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c0d     <main.main_Point+20>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xc8    0xc2
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc2c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c80000, 0x0, 0x0, 0x0}, v2_double = {0xc2c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c80000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2c80000, 0x0}, uint128 = 0xc2c80000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm2` into the memory at `[Way_X]`. The number is -100.
- **Registers:**  `rip` was `0x555555562c05` and is now `0x555555562c0d`. The instruction is 8 bytes long (`f3 0f 11 15 c7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 0c c3` and are now `00 00 c8 c2`. The lowest byte stands first. As a float that is -100.

#### Step 124 of 766, line 84: `cvtsi2ss xmm3, r12d`

*load Y of the point*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Point+20>:    cvtsi2ss xmm3,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c12     <main.main_Point+25>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x0, 0x0, 0x0}, v2_double = {0x41a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41a00000, 0x0}, uint128 = 0x41a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm3`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c12`. The instruction is 5 bytes long (`f3 41 0f 2a dc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 766, line 85: `subss xmm3, [Guard_Y]`

*way from the guard, down*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Point+25>:    subss  xmm3,DWORD PTR [rip+0x17f413]        # 0x5555556e202d
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1a     <main.main_Point+33>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x48    0x43
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202d`. That is the place that we call `Guard_Y`. It calculates with the lowest float of each register: 20 − 200 = -180. The result goes into the lowest 4 bytes of `xmm3`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c12` and is now `0x555555562c1a`. The instruction is 8 bytes long (`f3 0f 5c 1d 13 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Guard_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 126 of 766, line 86: `movss [Way_Y], xmm3`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Point+33>:    movss  DWORD PTR [rip+0x1843b6],xmm3        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c22     <main.main_Point+41>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x34    0xc3
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm3` into the memory at `[Way_Y]`. The number is -180.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c22`. The instruction is 8 bytes long (`f3 0f 11 1d b6 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd8`: `00 00 34 c3`. The same bytes stood there before, so nothing looks different.

#### Step 127 of 766, line 87: `mov r14d, GRAY`

*expect that it is not seen*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Point+41>:    mov    r14d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c28     <main.main_Point+47>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number `0xff5a5446` into `r14d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c28`. The instruction is 6 bytes long (`41 be 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 766, line 88: `movss xmm0, [Look_X]`

*load where it looks, across*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Point+47>:    movss  xmm0,DWORD PTR [rip+0x17f401]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c30     <main.main_Point+55>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0xcd    0xcc    0x4c    0x3f
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `Look_X`. It copies one float, 4 bytes, from the memory at `[Look_X]` into `xmm0`. The number is 0.8. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562c30`. The instruction is 8 bytes long (`f3 0f 10 05 01 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`Look_X`): `cd cc 4c 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8.

#### Step 129 of 766, line 89: `movss xmm1, [Look_Y]`

*load where it looks, down*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Point+55>:    movss  xmm1,DWORD PTR [rip+0x17f3fd]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c38     <main.main_Point+63>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x9a    0x99    0x19    0xbf
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf19999a, 0x0, 0x0, 0x0}, v2_double = {0xbf19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf19999a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf19999a, 0x0}, uint128 = 0xbf19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Look_Y`. It copies one float, 4 bytes, from the memory at `[Look_Y]` into `xmm1`. The number is -0.6. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c30` and is now `0x555555562c38`. The instruction is 8 bytes long (`f3 0f 10 0d fd f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Look_Y`): `9a 99 19 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.6.

#### Step 130 of 766, line 90: `call Dot`

*do both arrows agree?*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Point+63>:    call   0x555555565bf1 <Dot>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Point+68>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x287              [ CF PF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4, 0x41e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4, 0x41e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41e00004, 0x0, 0x0, 0x0}, v2_double = {0x41e00004, 0x0}, v16_int8 = {0x4, 0x0, 0xe0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x4, 0x41e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41e00004, 0x0, 0x0, 0x0}, v2_int64 = {0x41e00004, 0x0}, uint128 = 0x41e00004}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d80001, 0x0, 0x0, 0x0}, v2_double = {0x42d80001, 0x0}, v16_int8 = {0x1, 0x0, 0xd8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d80001, 0x0, 0x0, 0x0}, v2_int64 = {0x42d80001, 0x0}, uint128 = 0x42d80001}
```

- **What:** It calls a function that we did not write: `Dot`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 28.00001. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 b4 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 131 of 766, line 91: `xorps xmm1, xmm1`

*load 0*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Point+68>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c40     <main.main_Point+71>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x555555562c3d` and is now `0x555555562c40`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 766, line 92: `comiss xmm0, xmm1`

*is the result above 0?*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Point+71>:    comiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c43     <main.main_Point+74>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4, 0x41e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4, 0x41e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41e00004, 0x0, 0x0, 0x0}, v2_double = {0x41e00004, 0x0}, v16_int8 = {0x4, 0x0, 0xe0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x4, 0x41e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41e00004, 0x0, 0x0, 0x0}, v2_int64 = {0x41e00004, 0x0}, uint128 = 0x41e00004}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: 28.00001 and 0. The first one is larger. The answer is only in the flags: `ZF` = 0, `CF` = 0, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c43`. The instruction is 3 bytes long (`0f 2f c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `CF` was 1 and is now 0, `PF` was 1 and is now 0, `SF` was 1 and is now 0. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 766, line 93: `jbe .main_Draw`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Point+74>:    jbe    0x555555562c4b <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896         r14 0xff5a5446         4284109894             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c45     <main.main_Point+76>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 0, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c43` and is now `0x555555562c45`. The instruction is 2 bytes long (`76 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 766, line 94: `mov r14d, GREEN`

*it is in front*

```text
(gdb) x/i $rip
=> 0x555555562c45 <main.main_Point+76>:    mov    r14d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905ea8     93824996105896       * r14 0xff88ff39         4287168313             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4b     <main.main_Draw>    gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number `0xff88ff39` into `r14d`. That fills 4 bytes. Before, `r14d` held `0xff5a5446`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0xff5a5446` and is now `0xff88ff39`. `rip` was `0x555555562c45` and is now `0x555555562c4b`. The instruction is 6 bytes long (`41 be 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 766, line 96: `lea edi, [rbx-5]`

*its left edge*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Draw>:    lea    edi,[rbx-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
  rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0xd7               215                    r14 0xff88ff39         4287168313             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4e     <main.main_Draw+3>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 220 (in hex `0xdc`). The result 215 (in hex `0xd7`) goes into `edi`.
- **Registers:**  `rdi` was `0x555555905ea8` and is now `0xd7`. `rip` was `0x555555562c4b` and is now `0x555555562c4e`. The instruction is 3 bytes long (`8d 7b fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 766, line 97: `lea esi, [r12-5]`

*its top edge*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Draw+3>:    lea    esi,[r12-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xd7               215                    r14 0xff88ff39         4287168313             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c53     <main.main_Draw+8>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `esi`.
- **Registers:**  `rsi` was `0x555558043300` and is now `0xf`. `rip` was `0x555555562c4e` and is now `0x555555562c53`. The instruction is 5 bytes long (`41 8d 74 24 fb`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 766, line 98: `mov edx, 10`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Draw+8>:    mov    edx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xd7               215                    r14 0xff88ff39         4287168313             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c58     <main.main_Draw+13>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `edx`. That fills 4 bytes. Before, `edx` held `0x58043300`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043300` and is now `0xa`. `rip` was `0x555555562c53` and is now `0x555555562c58`. The instruction is 5 bytes long (`ba 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 766, line 99: `mov ecx, 10`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c58 <main.main_Draw+13>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xd7               215                    r14 0xff88ff39         4287168313             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5d     <main.main_Draw+18>   gs_base 0x0                0
  r8  0x5555580a4be0     93825037650912         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xa`. `rip` was `0x555555562c58` and is now `0x555555562c5d`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 766, line 100: `mov r8d, r14d`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c5d <main.main_Draw+18>:    mov    r8d,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0xa                10                     r11 0x1                1                      ds     0x0                0
  rdx 0xa                10                     r12 0x14               20                     es     0x0                0
  rsi 0xf                15                     r13 0x1                1                      fs     0x0                0
  rdi 0xd7               215                    r14 0xff88ff39         4287168313             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c60     <main.main_Draw+21>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
```

- **What:** It copies 4 bytes from `r14d` into `r8d`. The number is `0xff88ff39` (with a sign that is -7798983). Before, `r8d` held `0x580a4be0`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4be0` and is now `0xff88ff39`. `rip` was `0x555555562c5d` and is now `0x555555562c60`. The instruction is 3 bytes long (`45 89 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 766, line 101: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Draw+21>:    call   0x55555561b270 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0xdc               220                    r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043300     93825037251328         r12 0x14               20                     es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905ea8     93824996105896         r14 0xff88ff39         4287168313             gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c65     <main.main_Draw+26>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x00007ffff7ffd000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/41xb 0x5555556e2010
0x5555556e2010:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x5555556e2018:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x5555556e2020:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x5555556e2028:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x5555556e2030:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x5555556e2038:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_double = {0xbf7fec56, 0x0}, v16_int8 = {0x56, 0xec, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fec56, 0x0}, uint128 = 0xbf7fec56}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x4357, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4357, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43570000, 0x41700000, 0x0, 0x0}, v2_double = {0x4170000043570000, 0x0}, v16_int8 = {0x0, 0x0, 0x57, 0x43, 0x0, 0x0, 0x70, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4357, 0x0, 0x4170, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43570000, 0x41700000, 0x0, 0x0}, v2_int64 = {0x4170000043570000, 0x0}, uint128 = 0x4170000043570000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xa` and is now `0x0`. `rdx` was `0xa` and is now `0x555558043300`. `rsi` was `0xf` and is now `0x555558043300`. `rdi` was `0xd7` and is now `0x555555905ea8`. `r8` was `0xff88ff39` and is now `0x5555580a4be0`. `rip` was `0x555555562c60` and is now `0x555555562c65`. The instruction is 5 bytes long (`e8 0b 86 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 140 of the 766 steps of `sight`.** You find all of them in the extra book [52-vectors.pdf](../textbook/steps/52-vectors.pdf).

---

## More Programs

The extra book [52-vectors.pdf](../textbook/steps/52-vectors.pdf) shows the steps of the other programs of this chapter, too: `broken` (647), `cone` (843), `fixed` (766), `hunter` (136), `side` (867).

[Back to Week 74](WEEK074.md)
