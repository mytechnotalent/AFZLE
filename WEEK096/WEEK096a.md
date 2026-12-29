# Week 96a: Every Line and Every Step in GDB

This is the second notebook of [Week 96](WEEK096.md), *Sound and Music: Numbers That You Can Hear*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `scope.asm`: the source code

```nasm
;
; FILE: scope.asm
;
; DESCRIPTION:
; Shows a sound of the game as a picture.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Read_Sound                                               ; reads the samples of a sound
extern Show_Picture                                             ; shows the finished picture
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Scope", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
  align     8                                                   ; begin at a multiple of 8
My_Sound:
  dq        "DSPISTOL"                                          ; name of the sound

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a sound as a line.
;
; @details Each sample becomes one box. Silence is in the middle.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  mov       rdi, [My_Sound]                                     ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin at the left edge
.main_Sample:
  imul      eax, ebx, 8                                         ; eight samples for one column
  cmp       eax, [Sound_Wave]                                   ; is there such a sample?
  jae       .main_Column                                        ; branch if not
  mov       r10, [Sound_Wave+16]                                ; load address of the samples
  movzx     r12d, byte [r10+rax]                                ; load the sample
  sub       r12d, 128                                           ; silence is 128, so now it is 0
  neg       r12d                                                ; the window counts down
  add       r12d, HEIGHT/2                                      ; around the middle
  mov       r8d, GREEN                                          ; load the color
  mov       edi, ebx                                            ; load X
  mov       esi, r12d                                           ; load Y
  mov       edx, 2                                              ; load the width
  mov       ecx, 3                                              ; load the height
  call      DrawRectangle wrt ..plt                             ; draw the sample
.main_Column:
  inc       ebx                                                 ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Sample                                        ; repeat for the whole width
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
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
| 16       | `extern Add_Wad`                                          | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 19       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 20       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 21       | `extern Read_Sound`                                       | `Read_Sound` is not in this file. The linker finds it in another file. |
| 22       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Sound_Wave`                                       | `Sound_Wave` is not in this file. The linker finds it in a library. |
| 25       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 31       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 32       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 33       | `db "Scope", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 34       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 35       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `align 8`                                                 | It leaves bytes empty until the address is divisible by 8.   |
| 37       | `My_Sound:`                                               | A name for the memory that follows. In the code, `My_Sound` is the address of its first byte, and `[My_Sound]` is what lies there. |
| 38       | `dq "DSPISTOL"`                                           | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 44       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 54       | `main:`                                                   | The function `main` begins here. What it does: Draws a sound as a line. |
| 55       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 56       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 57       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 61       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 63       | `mov rdi, [My_Sound]`                                     | It goes to the memory at the place that is called `My_Sound`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 64       | `call Read_Sound`                                         | It calls the function `Read_Sound`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Sound`. When `Read_Sound` is done, its `ret` comes back to the next line. What `Read_Sound` does: Reads the samples of a sound. |
| 65       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 66       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 67       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 68       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 69       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 70       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 71       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 72       | `.main_Sample:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Sample`. |
| 73       | `imul eax, ebx, 8`                                        | It multiplies the number in `ebx` by 8 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 74       | `cmp eax, [Sound_Wave]`                                   | It compares the number in `eax` (4 bytes) with the number in memory at the place that is called `Sound_Wave`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 75       | `jae .main_Column`                                        | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.main_Column`. If no, it simply goes on with the next line. |
| 76       | `mov r10, [Sound_Wave+16]`                                | It goes to the memory at the address of `Sound_Wave` plus 16, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 77       | `movzx r12d, byte [r10+rax]`                              | It copies the number in memory at the address in `r10` plus `rax` (1 byte) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 78       | `sub r12d, 128`                                           | It subtracts the number 128 from `r12d` (4 bytes). The difference stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 79       | `neg r12d`                                                | It turns the sign of `r12d` around: 5 becomes -5, and -5 becomes 5. Writing to `r12d` sets the upper half of `r12` to 0. CF becomes 1 if the number was not 0, ZF if the result is 0, and SF if it is below 0. |
| 80       | `add r12d, HEIGHT/2`                                      | It adds the number `HEIGHT/2` to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 81       | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 82       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 83       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 84       | `mov edx, 2`                                              | It puts the number 2 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 85       | `mov ecx, 3`                                              | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 86       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 87       | `.main_Column:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Column`. |
| 88       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 89       | `cmp ebx, WIDTH`                                          | It compares the number in `ebx` (4 bytes) with the number `WIDTH` (that is 640). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 90       | `jb .main_Sample`                                         | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Sample`. If no, it simply goes on with the next line. |
| 91       | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 92       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 93       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 94       | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 95       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 96       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 97       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 98       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 99       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 100      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 106      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `scope` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK096
$ ../engine/build.sh scope
Built: scope
$ gdb -q ./scope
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
$ ./step.sh 96 scope
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 60, line 56: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe848` becomes `0x7fffffffe840`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe848` and is now `0x7fffffffe840`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe840`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 60, line 57: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe858:    0x00007fffffffe978    0x00000001ffffe988
0x7fffffffe868:    0x0000555555562bd0    0x00007fffffffe8a0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe840` becomes `0x7fffffffe838`. Then the number `0x7fffffffe978` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe840` and is now `0x7fffffffe838`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe838`, holds `78 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe978`.

#### Step 3 of 60, line 58: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `rsp` held `0x7fffffffe838`. The processor calculates 0x7fffffffe838 − 8 = 0x7fffffffe830 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe830`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 60, line 59: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    rdi,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 60, line 60: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    call   0x555555564e50 <Open_Screen>
(gdb) nexti
[New LWP 108580]
[New LWP 108581]
[New LWP 108582]
[New LWP 108585]
[New LWP 108586]
[New LWP 108587]
[New LWP 108588]
[New LWP 108589]
[New LWP 108590]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562be3     <main+19>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe988` and is now `0x71c18690`. `rsi` was `0x7fffffffe978` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`e8 6d 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 60, line 61: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main+19>:    lea    rdi,[rip+0x17f42c]        # 0x5555556e2016
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bea     <main+26>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2016` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2016`. `rip` was `0x555555562be3` and is now `0x555555562bea`. The instruction is 7 bytes long (`48 8d 3d 2c f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 60, line 62: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562bea <main+26>:    call   0x5555555660d9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0xe7736dc9ae244a4  1042362159878784164    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bef     <main+31>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2016` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0xe7736dc9ae244a4`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562bea` and is now `0x555555562bef`. The instruction is 5 bytes long (`e8 ea 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 60, line 63: `mov rdi, [My_Sound]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555562bef <main+31>:    mov    rdi,QWORD PTR [rip+0x17f43a]        # 0x5555556e2030
(gdb) x/8xb 0x5555556e2030
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xe7736dc9ae244a4  1042362159878784164    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c4f545349505344 5498706386731684676    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bf6     <main+38>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/8xb 0x5555556e2030
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2030`. That is the place that we call `My_Sound`. It copies 8 bytes from the memory at `[My_Sound]` into `rdi`. The number is `0x4c4f545349505344`. Before, `rdi` held `0x7fffd2b03431`. That old number is gone now. The memory at `[My_Sound]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x4c4f545349505344`. `rip` was `0x555555562bef` and is now `0x555555562bf6`. The instruction is 7 bytes long (`48 8b 3d 3a f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2030` (`My_Sound`): `44 53 50 49 53 54 4f 4c`. The lowest byte stands first. Reading does not change them. As a number that is `0x4c4f545349505344`.

#### Step 9 of 60, line 64: `call Read_Sound`

*read the lump*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main+38>:    call   0x555555565270 <Read_Sound>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xe7736dc9ae244a4  1042362159878784164    cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x555557976        22906501494          * r11 0x2b12             11026                  ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x4c4f545349505344 5498706386731684676    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bfb     <main+43>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Read_Sound`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x7fffd186c08c`. `r11` was `0x0` and is now `0x2b12`. `rip` was `0x555555562bf6` and is now `0x555555562bfb`. The instruction is 5 bytes long (`e8 75 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 60, line 65: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562bfb <main+43>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xe7736dc9ae244a4  1042362159878784164    cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x2b12             11026                  ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x4c4f545349505344 5498706386731684676    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bfd     <main+45>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562bfb` and is now `0x555555562bfd`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 60, line 66: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main+45>:    je     0x555555562c5d <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xe7736dc9ae244a4  1042362159878784164    cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x2b12             11026                  ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x4c4f545349505344 5498706386731684676    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bff     <main.main_Next>    gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562bff`. The instruction is 2 bytes long (`74 5e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 60, line 68: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next>:    call   0x555555564e75 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c04     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x2`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592f0d0` and is now `0x1`. `rdi` was `0x4c4f545349505344` and is now `0x7fffebd4d3ac`. `r8` was `0x1e0` and is now `0x1`. `r9` was `0xe7736dc9ae244a4` and is now `0x1`. `r10` was `0x7fffd186c08c` and is now `0x7fffffffe650`. `r11` was `0x2b12` and is now `0x1`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 71 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 60, line 69: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c06     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c04` and is now `0x555555562c06`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 60, line 70: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Next+7>:    je     0x555555562c5d <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c08     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c06` and is now `0x555555562c08`. The instruction is 2 bytes long (`74 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 60, line 71: `xor ebx, ebx`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+9>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c0a     <main.main_Sample>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0a`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 60, line 73: `imul eax, ebx, 8`

*eight samples for one column*

```text
(gdb) x/i $rip
=> 0x555555562c0a <main.main_Sample>:    imul   eax,ebx,0x8
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c0d     <main.main_Sample+3>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It multiplies with a sign: 0 × 8 = 0. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c0a` and is now `0x555555562c0d`. The instruction is 3 bytes long (`6b c3 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 60, line 74: `cmp eax, [Sound_Wave]`

*is there such a sample?*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Sample+3>:    cmp    eax,DWORD PTR [rip+0x32d56d]        # 0x555555890180
(gdb) x/4xb 0x555555890180
0x555555890180:    0x12    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c13     <main.main_Sample+9>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/4xb 0x555555890180
0x555555890180:    0x12    0x2b    0x00    0x00
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555890180`. `cmp` compares `eax`, which holds `0`, with the memory at `[Sound_Wave]`, which holds 11026 (in hex `0x2b12`). Secretly it subtracts: 0 − 11026 = -11026. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c13`. The instruction is 6 bytes long (`3b 05 6d d5 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555890180`: `12 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11026 (in hex `0x2b12`).

#### Step 18 of 60, line 75: `jae .main_Column`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Sample+9>:    jae    0x555555562c4c <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c15     <main.main_Sample+1…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c15`. The instruction is 2 bytes long (`73 37`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 60, line 76: `mov r10, [Sound_Wave+16]`

*load address of the samples*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main.main_Sample+11>:    mov    r10,QWORD PTR [rip+0x32d574]        # 0x555555890190
(gdb) x/8xb 0x555555890190
0x555555890190:    0x8c    0xc0    0x86    0xd1    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c1c     <main.main_Sample+1…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/8xb 0x555555890190
0x555555890190:    0x8c    0xc0    0x86    0xd1    0xff    0x7f    0x00    0x00
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555890190`. It copies 8 bytes from the memory at `[Sound_Wave+16]` into `r10`. The number is `0x7fffd186c08c`. Before, `r10` held `0x7fffffffe650`. That old number is gone now. The memory at `[Sound_Wave+16]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x7fffffffe650` and is now `0x7fffd186c08c`. `rip` was `0x555555562c15` and is now `0x555555562c1c`. The instruction is 7 bytes long (`4c 8b 15 74 d5 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555890190`: `8c c0 86 d1 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7fffd186c08c`.

#### Step 20 of 60, line 77: `movzx r12d, byte [r10+rax]`

*load the sample*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Sample+18>:    movzx  r12d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x7fffd186c08c
0x7fffd186c08c:    0x91
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x91               145                    es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c21     <main.main_Sample+2…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/1xb 0x7fffd186c08c
0x7fffd186c08c:    0x91
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. `r10` holds `0x7fffd186c08c` and `rax` holds `0`. It calculates `r10+rax` and gets `0x7fffd186c08c`. It takes the small number `0x91` (with a sign that is -111) from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r12d` (4 bytes). The new upper bits are filled with 0. The result is 145 (in hex `0x91`).
- **Registers:**  `r12` was `0x7fffffffe978` and is now `0x91`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`45 0f b6 24 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffd186c08c`: `91`. The lowest byte stands first. Reading does not change them.

#### Step 21 of 60, line 78: `sub r12d, 128`

*silence is 128, so now it is 0*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Sample+23>:    sub    r12d,0x80
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x11               17                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c28     <main.main_Sample+3…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `r12d` held 145 (in hex `0x91`). The processor calculates 145 − 128 = 17 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x91` and is now `0x11`. `rip` was `0x555555562c21` and is now `0x555555562c28`. The instruction is 7 bytes long (`41 81 ec 80 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 60, line 79: `neg r12d`

*the window counts down*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Sample+30>:    neg    r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0xffffffef         4294967279             es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c2b     <main.main_Sample+3…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It turns the sign around: 0 − 17 = -17.
- **Registers:**  `r12` was `0x11` and is now `0xffffffef`. `rip` was `0x555555562c28` and is now `0x555555562c2b`. The instruction is 3 bytes long (`41 f7 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because the number was not 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 60, line 80: `add r12d, HEIGHT/2`

*around the middle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Sample+33>:    add    r12d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0xb7               183                    es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c32     <main.main_Sample+4…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `r12d` held `0xffffffef` (with a sign that is -17). The processor calculates -17 + 200 = 183 and puts the result into `r12d`.
- **Registers:**  `r12` was `0xffffffef` and is now `0xb7`. `rip` was `0x555555562c2b` and is now `0x555555562c32`. The instruction is 7 bytes long (`41 81 c4 c8 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 60, line 81: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c32 <main.main_Sample+40>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0xb7               183                    es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c38     <main.main_Sample+4…   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562c32` and is now `0x555555562c38`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 60, line 82: `mov edi, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Sample+46>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0xb7               183                    es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c3a     <main.main_Sample+4…   gs_base 0x0                0
  r8  0xff88ff39         4287168313             eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `0`. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x0`. `rip` was `0x555555562c38` and is now `0x555555562c3a`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 60, line 83: `mov esi, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c3a <main.main_Sample+48>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0xb7               183                    es     0x0                0
* rsi 0xb7               183                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c3d     <main.main_Sample+5…   gs_base 0x0                0
  r8  0xff88ff39         4287168313             eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is 183 (in hex `0xb7`). Before, `esi` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xb7`. `rip` was `0x555555562c3a` and is now `0x555555562c3d`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 60, line 84: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Sample+51>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0xb7               183                    es     0x0                0
  rsi 0xb7               183                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c42     <main.main_Sample+5…   gs_base 0x0                0
  r8  0xff88ff39         4287168313             eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 60, line 85: `mov ecx, 3`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Sample+56>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
* rcx 0x3                3                      r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xb7               183                    es     0x0                0
  rsi 0xb7               183                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c47     <main.main_Sample+6…   gs_base 0x0                0
  r8  0xff88ff39         4287168313             eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x3`. `rip` was `0x555555562c42` and is now `0x555555562c47`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 60, line 86: `call DrawRectangle wrt ..plt`

*draw the sample*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Sample+61>:    call   0x55555561b230 <DrawRectangle>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c4c
(gdb) continue
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043450     93825037251664         r12 0xb7               183                    es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c4c     <main.main_Column>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x2` and is now `0x555558043450`. `rsi` was `0xb7` and is now `0x555558043450`. `rdi` was `0x0` and is now `0x555555905e88`. `r8` was `0xff88ff39` and is now `0x5555580a4d10`. `rip` was `0x555555562c47` and is now `0x555555562c4c`. The instruction is 5 bytes long (`e8 e4 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 60, line 88: `inc ebx`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Column>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xb7               183                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c4e     <main.main_Column+2>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555562c4c` and is now `0x555555562c4e`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 60, line 89: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Column+2>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xb7               183                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c54     <main.main_Column+8>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 640 (in hex `0x280`). Secretly it subtracts: 1 − 640 = -639. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c4e` and is now `0x555555562c54`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 60, line 90: `jb .main_Sample`

*repeat for the whole width*

```text
(gdb) x/i $rip
=> 0x555555562c54 <main.main_Column+8>:    jb     0x555555562c0a <main.main_Sample>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xb7               183                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c0a     <main.main_Sample>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Sample`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c54` and is now `0x555555562c0a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 60, line 73: `imul eax, ebx, 8`

*eight samples for one column*

```text
(gdb) x/i $rip
=> 0x555555562c0a <main.main_Sample>:    imul   eax,ebx,0x8
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xb7               183                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c0d     <main.main_Sample+3>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It multiplies with a sign: 1 × 8 = 8. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x8`. `rip` was `0x555555562c0a` and is now `0x555555562c0d`. The instruction is 3 bytes long (`6b c3 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 60, line 74: `cmp eax, [Sound_Wave]`

*is there such a sample?*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Sample+3>:    cmp    eax,DWORD PTR [rip+0x32d56d]        # 0x555555890180
(gdb) x/4xb 0x555555890180
0x555555890180:    0x12    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xb7               183                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c13     <main.main_Sample+9>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/4xb 0x555555890180
0x555555890180:    0x12    0x2b    0x00    0x00
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555890180`. `cmp` compares `eax`, which holds `8`, with the memory at `[Sound_Wave]`, which holds 11026 (in hex `0x2b12`). Secretly it subtracts: 8 − 11026 = -11018. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c13`. The instruction is 6 bytes long (`3b 05 6d d5 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555890180`: `12 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11026 (in hex `0x2b12`).

#### Step 35 of 60, line 75: `jae .main_Column`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Sample+9>:    jae    0x555555562c4c <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xb7               183                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c15     <main.main_Sample+1…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c15`. The instruction is 2 bytes long (`73 37`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 60, line 76: `mov r10, [Sound_Wave+16]`

*load address of the samples*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main.main_Sample+11>:    mov    r10,QWORD PTR [rip+0x32d574]        # 0x555555890190
(gdb) x/8xb 0x555555890190
0x555555890190:    0x8c    0xc0    0x86    0xd1    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xb7               183                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c1c     <main.main_Sample+1…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/8xb 0x555555890190
0x555555890190:    0x8c    0xc0    0x86    0xd1    0xff    0x7f    0x00    0x00
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555890190`. It copies 8 bytes from the memory at `[Sound_Wave+16]` into `r10`. The number is `0x7fffd186c08c`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[Sound_Wave+16]` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c15` and is now `0x555555562c1c`. The instruction is 7 bytes long (`4c 8b 15 74 d5 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555890190`: `8c c0 86 d1 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7fffd186c08c`.

#### Step 37 of 60, line 77: `movzx r12d, byte [r10+rax]`

*load the sample*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Sample+18>:    movzx  r12d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x7fffd186c094
0x7fffd186c094:    0x7c
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664       * r12 0x7c               124                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c21     <main.main_Sample+2…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/1xb 0x7fffd186c094
0x7fffd186c094:    0x7c
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. `r10` holds `0x7fffd186c08c` and `rax` holds `8`. It calculates `r10+rax` and gets `0x7fffd186c094`. It takes the small number 124 (in hex `0x7c`) from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r12d` (4 bytes). The new upper bits are filled with 0. The result is 124 (in hex `0x7c`).
- **Registers:**  `r12` was `0xb7` and is now `0x7c`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`45 0f b6 24 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffd186c094`: `7c`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 60, line 78: `sub r12d, 128`

*silence is 128, so now it is 0*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Sample+23>:    sub    r12d,0x80
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664       * r12 0xfffffffc         4294967292             es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c28     <main.main_Sample+3…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `r12d` held 124 (in hex `0x7c`). The processor calculates 124 − 128 = -4 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x7c` and is now `0xfffffffc`. `rip` was `0x555555562c21` and is now `0x555555562c28`. The instruction is 7 bytes long (`41 81 ec 80 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 60, line 79: `neg r12d`

*the window counts down*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Sample+30>:    neg    r12d
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664       * r12 0x4                4                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c2b     <main.main_Sample+3…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It turns the sign around: 0 − -4 = 4.
- **Registers:**  `r12` was `0xfffffffc` and is now `0x4`. `rip` was `0x555555562c28` and is now `0x555555562c2b`. The instruction is 3 bytes long (`41 f7 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the number was not 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 60, line 80: `add r12d, HEIGHT/2`

*around the middle*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Sample+33>:    add    r12d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664       * r12 0xcc               204                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c32     <main.main_Sample+4…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `r12d` held `4`. The processor calculates 4 + 200 = 204 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x4` and is now `0xcc`. `rip` was `0x555555562c2b` and is now `0x555555562c32`. The instruction is 7 bytes long (`41 81 c4 c8 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 60, line 81: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c32 <main.main_Sample+40>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xcc               204                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c38     <main.main_Sample+4…   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x580a4d10`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4d10` and is now `0xff88ff39`. `rip` was `0x555555562c32` and is now `0x555555562c38`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 60, line 82: `mov edi, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Sample+46>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xcc               204                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c3a     <main.main_Sample+4…   gs_base 0x0                0
  r8  0xff88ff39         4287168313             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `1`. Before, `edi` held `0x55905e88`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555905e88` and is now `0x1`. `rip` was `0x555555562c38` and is now `0x555555562c3a`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 60, line 83: `mov esi, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c3a <main.main_Sample+48>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xcc               204                    es     0x0                0
* rsi 0xcc               204                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c3d     <main.main_Sample+5…   gs_base 0x0                0
  r8  0xff88ff39         4287168313             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is 204 (in hex `0xcc`). Before, `esi` held `0x58043450`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555558043450` and is now `0xcc`. `rip` was `0x555555562c3a` and is now `0x555555562c3d`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 60, line 84: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Sample+51>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0xcc               204                    es     0x0                0
  rsi 0xcc               204                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c42     <main.main_Sample+5…   gs_base 0x0                0
  r8  0xff88ff39         4287168313             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0x58043450`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043450` and is now `0x2`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 60, line 85: `mov ecx, 3`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Sample+56>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
* rcx 0x3                3                      r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xcc               204                    es     0x0                0
  rsi 0xcc               204                    r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c47     <main.main_Sample+6…   gs_base 0x0                0
  r8  0xff88ff39         4287168313             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3`. `rip` was `0x555555562c42` and is now `0x555555562c47`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 60, line 86: `call DrawRectangle wrt ..plt`

*draw the sample*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Sample+61>:    call   0x55555561b230 <DrawRectangle>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c4c
(gdb) continue
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043450     93825037251664         r12 0xcc               204                    es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c4c     <main.main_Column>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x8` and is now `0x1`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x2` and is now `0x555558043450`. `rsi` was `0xcc` and is now `0x555558043450`. `rdi` was `0x1` and is now `0x555555905e88`. `r8` was `0xff88ff39` and is now `0x5555580a4d10`. `rip` was `0x555555562c47` and is now `0x555555562c4c`. The instruction is 5 bytes long (`e8 e4 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 60, line 88: `inc ebx`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Column>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x2                2                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xcc               204                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c4e     <main.main_Column+2>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x555555562c4c` and is now `0x555555562c4e`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 60, line 89: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main.main_Column+2>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xcc               204                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c54     <main.main_Column+8>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 640 (in hex `0x280`). Secretly it subtracts: 2 − 640 = -638. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c4e` and is now `0x555555562c54`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 60, line 90: `jb .main_Sample`

*repeat for the whole width*

```text
(gdb) x/i $rip
=> 0x555555562c54 <main.main_Column+8>:    jb     0x555555562c0a <main.main_Sample>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffd186c08c     140736708657292        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xcc               204                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c0a     <main.main_Sample>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Sample`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c54` and is now `0x555555562c0a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+134
(gdb) continue
```

#### Step 50 of 60, line 91: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c56 <main.main_Column+10>:    call   0x555555564eb4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a814            108564               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0xc7               199                    es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c5b     <main.main_Column+1…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x1a814`. `rdx` was `0x555558043450` and is now `0x1`. `rsi` was `0x555558043450` and is now `0x0`. `rdi` was `0x555555905e88` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d10` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffd186c08c` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x555555562c56` and is now `0x555555562c5b`. The instruction is 5 bytes long (`e8 59 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 60, line 92: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c5b <main.main_Column+15>:    jmp    0x555555562bff <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x1a814            108564                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xc7               199                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bff     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c5b` and is now `0x555555562bff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 60, line 68: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next>:    call   0x555555564e75 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                  * r10 0x2                2                      ss     0x2b               43
  rcx 0x1a814            108564                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xc7               199                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c04     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 71 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 60, line 69: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x2                2                      ss     0x2b               43
  rcx 0x1a814            108564                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xc7               199                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c06     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c04` and is now `0x555555562c06`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 60, line 70: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Next+7>:    je     0x555555562c5d <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x2                2                      ss     0x2b               43
  rcx 0x1a814            108564                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xc7               199                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c5d     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c06` and is now `0x555555562c5d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 60, line 94: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c5d <main.main_Close>:    call   0x555555564ec2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 60 at 0x555555562c62
(gdb) continue
[LWP 108589 exited]
[LWP 108588 exited]
[LWP 108586 exited]
[LWP 108587 exited]
[LWP 108585 exited]
[LWP 108582 exited]
[LWP 108580 exited]
[LWP 108581 exited]
[LWP 108590 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a40     93824996248128         r12 0xc7               199                    es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c62     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x1a814` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a40`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c5d` and is now `0x555555562c62`. The instruction is 5 bytes long (`e8 60 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 60, line 96: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c62 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0xc7               199                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c64     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c62` and is now `0x555555562c64`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 60, line 97: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c64 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0xc7               199                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x555555562c68     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe858:    0x00007fffffffe978    0x00000001ffffe988
0x7fffffffe868:    0x0000555555562bd0    0x00007fffffffe8a0
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `rsp` held `0x7fffffffe830`. The processor calculates 0x7fffffffe830 + 8 = 0x7fffffffe838 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe838`. `rip` was `0x555555562c64` and is now `0x555555562c68`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 58 of 60, line 98: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128       * r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c6a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe978`. Then `rsp` becomes 8 larger: `0x7fffffffe838` becomes `0x7fffffffe840`.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe840`. `r12` was `0xc7` and is now `0x7fffffffe978`. `rip` was `0x555555562c68` and is now `0x555555562c6a`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe838`. There stood `78 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 60, line 99: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c6a <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe848     0x7fffffffe848       * rip    0x555555562c6b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe848:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe858:    0x00007fffffffe978    0x00000001ffffe988
0x7fffffffe868:    0x0000555555562bd0    0x00007fffffffe8a0
0x7fffffffe878:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe840` becomes `0x7fffffffe848`.
- **Registers:**  `rbx` was `0x280` and is now `0x0`. `rsp` was `0x7fffffffe840` and is now `0x7fffffffe848`. `rip` was `0x555555562c6a` and is now `0x555555562c6b`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe840`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 60, line 100: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c6b <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
0x7fffffffe880:    0x0000000000000000    0x8b384641bf345a13
(gdb) x/40xb 0x5555556e2010
0x5555556e2010:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x5555556e2018:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x5555556e2020:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x5555556e2028:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x5555556e2030:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe848` and is now `0x7fffffffe850`. `rip` was `0x555555562c6b` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe848`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `game.asm`: the source code

```nasm
;
; FILE: game.asm
;
; DESCRIPTION:
; The whole game, with sound. Name a WAD to play your own map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DisableCursor                                            ; hides the mouse pointer
extern Draw_Level_Now                                           ; draws the whole level
extern Health                                                   ; health of the player
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Level_Done                                               ; says if the level is finished
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Song                                                ; opens the music and starts it
extern Load_Sounds                                              ; loads all sounds
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern printf                                                   ; writes text on the screen
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level
extern Step_Sounds                                              ; plays what was asked for

global main                                                     ; let the linker see main

KEY_ENTER                     equ 257                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My engine", 0                                      ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
File_Song:
  db        "../wads/music.mp3", 0                              ; your own music, if you like
Text_Fault:
  db        "A WAD file or the map is missing.", 10, 0          ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays a map from Ultimate Doom Builder.
;
; @details There is no word about any level in the whole engine.
;
; @param   edi  number of words in the command
; @param   rsi  address of their addresses
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       edi, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rsi+8]                                        ; load its name
.main_Open:
  lea       rdi, [Title]                                        ; load the title
  call      Open_Screen                                         ; open the window
  call      DisableCursor wrt ..plt                             ; the mouse turns the player
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  mov       ebx, eax                                            ; keep if it worked
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  and       ebx, eax                                            ; both must work
  mov       rdi, r12                                            ; load the name of the file
  call      Add_Wad                                             ; the map
  and       ebx, eax                                            ; all three must work
  jz        .main_Fault                                         ; branch if one didn't
  call      Load_Colors                                         ; load the colors
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  call      Load_Sounds                                         ; load the sounds
  lea       rdi, [File_Song]                                    ; load the name of the file
  call      Load_Song                                           ; start the music
  lea       rdi, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Step_Sounds                                         ; then what is heard
  call      Draw_Level_Now                                      ; then one picture of it
  call      Show_Picture                                        ; show it
  mov       edi, KEY_ENTER                                      ; load the key
  call      IsKeyPressed wrt ..plt                              ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Next                                          ; next picture
  mov       eax, [Health]                                       ; load the health
  test      eax, eax                                            ; is the player dead?
  jz        .main_Again                                         ; branch if so
  cmp       dword [Level_Done], 0                               ; or is the level finished?
  je        .main_Next                                          ; if not, just go on
.main_Again:
  lea       rdi, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; begin it again
  jmp       .main_Next                                          ; next picture
.main_Fault:
  lea       rdi, [Text_Fault]                                   ; load the text
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; say what is wrong
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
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
| 16       | `extern Add_Wad`                                          | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern DisableCursor`                                    | `DisableCursor` is not in this file. The linker finds it in a library. |
| 19       | `extern Draw_Level_Now`                                   | `Draw_Level_Now` is not in this file. The linker finds it in another file. |
| 20       | `extern Health`                                           | `Health` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyPressed`                                     | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 22       | `extern Level_Done`                                       | `Level_Done` is not in this file. The linker finds it in a library. |
| 23       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Light`                                       | `Load_Light` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Screen`                                      | `Load_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Load_Song`                                        | `Load_Song` is not in this file. The linker finds it in another file. |
| 27       | `extern Load_Sounds`                                      | `Load_Sounds` is not in this file. The linker finds it in another file. |
| 28       | `extern Load_Weapons`                                     | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 29       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 30       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 31       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 32       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 33       | `extern Start_Level`                                      | `Start_Level` is not in this file. The linker finds it in another file. |
| 34       | `extern Step_Level`                                       | `Step_Level` is not in this file. The linker finds it in another file. |
| 35       | `extern Step_Sounds`                                      | `Step_Sounds` is not in this file. The linker finds it in another file. |
| 37       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 39       | `KEY_ENTER equ 257`                                       | It gives a number a name: `KEY_ENTER` means `257` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 45       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 46       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 47       | `db "My engine", 0`                                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 48       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 49       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 50       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 51       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 52       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 53       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 54       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 55       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 56       | `File_Song:`                                              | A name for the memory that follows. In the code, `File_Song` is the address of its first byte, and `[File_Song]` is what lies there. |
| 57       | `db "../wads/music.mp3", 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 58       | `Text_Fault:`                                             | A name for the memory that follows. In the code, `Text_Fault` is the address of its first byte, and `[Text_Fault]` is what lies there. |
| 59       | `db "A WAD file or the map is missing.", 10, 0`           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 65       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 76       | `main:`                                                   | The function `main` begins here. What it does: Plays a map from Ultimate Doom Builder. |
| 77       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 78       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 79       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 81       | `lea r12, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `cmp edi, 2`                                              | It compares the number in `edi` (4 bytes) with the number 2. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 83       | `jb .main_Open`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Open`. If no, it simply goes on with the next line. |
| 84       | `mov r12, [rsi+8]`                                        | It goes to the memory at the address in `rsi` plus 8, reads 8 bytes and copies them into `r12`. The memory keeps its number. The old number in `r12` is gone. No flag changes. |
| 85       | `.main_Open:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 86       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 88       | `call DisableCursor wrt ..plt`                            | It calls the function `DisableCursor`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DisableCursor`. When `DisableCursor` is done, its `ret` comes back to the next line. What `DisableCursor` does: hides the mouse pointer. The words `wrt ..plt` let the linker find it in a library. |
| 89       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 91       | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 92       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 94       | `and ebx, eax`                                            | It keeps the bits of `ebx` where the number in `eax` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 95       | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 96       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 97       | `and ebx, eax`                                            | It keeps the bits of `ebx` where the number in `eax` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 98       | `jz .main_Fault`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 99       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 100      | `call Load_Light`                                         | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 101      | `call Load_Weapons`                                       | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 102      | `call Load_Screen`                                        | It calls the function `Load_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Screen`. When `Load_Screen` is done, its `ret` comes back to the next line. What `Load_Screen` does: Loads numbers and letters. |
| 103      | `call Load_Sounds`                                        | It calls the function `Load_Sounds`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Sounds`. When `Load_Sounds` is done, its `ret` comes back to the next line. What `Load_Sounds` does: Loads all sounds. |
| 104      | `lea rdi, [File_Song]`                                    | It works out the address of `File_Song` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 105      | `call Load_Song`                                          | It calls the function `Load_Song`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Song`. When `Load_Song` is done, its `ret` comes back to the next line. What `Load_Song` does: Opens the music and starts it. |
| 106      | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 107      | `call Start_Level`                                        | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 108      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 109      | `jz .main_Fault`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 110      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 111      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 112      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 113      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 114      | `call Step_Level`                                         | It calls the function `Step_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Level`. When `Step_Level` is done, its `ret` comes back to the next line. What `Step_Level` does: Runs the whole level. |
| 115      | `call Step_Sounds`                                        | It calls the function `Step_Sounds`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Sounds`. When `Step_Sounds` is done, its `ret` comes back to the next line. What `Step_Sounds` does: Plays what was asked for. |
| 116      | `call Draw_Level_Now`                                     | It calls the function `Draw_Level_Now`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Level_Now`. When `Draw_Level_Now` is done, its `ret` comes back to the next line. What `Draw_Level_Now` does: Draws the whole level. |
| 117      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 118      | `mov edi, KEY_ENTER`                                      | It puts the number `KEY_ENTER` (that is 257) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 119      | `call IsKeyPressed wrt ..plt`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. The words `wrt ..plt` let the linker find it in a library. |
| 120      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 121      | `jz .main_Next`                                           | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 122      | `mov eax, [Health]`                                       | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 123      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 124      | `jz .main_Again`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Again`. If no, it simply goes on with the next line. |
| 125      | `cmp dword [Level_Done], 0`                               | It compares the number in memory at the place that is called `Level_Done` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 126      | `je .main_Next`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 127      | `.main_Again:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Again`. |
| 128      | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 129      | `call Start_Level`                                        | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 130      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 131      | `.main_Fault:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fault`. |
| 132      | `lea rdi, [Text_Fault]`                                   | It works out the address of `Text_Fault` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 133      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 134      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 135      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 136      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 137      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 138      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 139      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 140      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 141      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 142      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 148      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `game` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK096
$ ../engine/build.sh game
Built: game
$ gdb -q ./game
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
$ ./step.sh 96 game
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 66, line 78: `push rbx`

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
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7e8` becomes `0x7fffffffe7e0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7e8` and is now `0x7fffffffe7e0`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7e0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 66, line 79: `push r12`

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
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7e0` becomes `0x7fffffffe7d8`. Then the number `0x7fffffffe918` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7e0` and is now `0x7fffffffe7d8`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7d8`, holds `18 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe918`.

#### Step 3 of 66, line 80: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `rsp` held `0x7fffffffe7d8`. The processor calculates 0x7fffffffe7d8 − 8 = 0x7fffffffe7d0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7d0`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 66, line 81: `lea r12, [File_Map]`

*expect our own map*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    r12,[rip+0x17f463]        # 0x5555556e2041
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480      * r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2041` goes into `r12`. This is the address of `File_Map`.
- **Registers:**  `r12` was `0x7fffffffe918` and is now `0x5555556e2041`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`4c 8d 25 63 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 66, line 82: `cmp edi, 2`

*was a file named?*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    cmp    edi,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be1     <main+17>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `cmp` compares `edi`, which holds `1`, with the number `2`. Secretly it subtracts: 1 − 2 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bde` and is now `0x555555562be1`. The instruction is 3 bytes long (`83 ff 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 66, line 83: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562be1 <main+17>:    jb     0x555555562be7 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be7     <main.main_Open>    gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Open`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562be1` and is now `0x555555562be7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 66, line 86: `lea rdi, [Title]`

*load the title*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Open>:    lea    rdi,[rip+0x17f422]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bee     <main.main_Open+7>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562be7` and is now `0x555555562bee`. The instruction is 7 bytes long (`48 8d 3d 22 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 66, line 87: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bee <main.main_Open+7>:    call   0x555555564eb0 <Open_Screen>
(gdb) nexti
[New LWP 108222]
[New LWP 108223]
[New LWP 108224]
[New LWP 108225]
[New LWP 108226]
[New LWP 108227]
[New LWP 108228]
[New LWP 108229]
[New LWP 108230]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf3     <main.main_Open+12>   gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe928` and is now `0x71c18690`. `rsi` was `0x7fffffffe918` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bee` and is now `0x555555562bf3`. The instruction is 5 bytes long (`e8 bd 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 66, line 88: `call DisableCursor wrt ..plt`

*the mouse turns the player*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main.main_Open+12>:    call   0x555555562e02 <DisableCursor>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf8     <main.main_Open+17>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `DisableCursor wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bf3` and is now `0x555555562bf8`. The instruction is 5 bytes long (`e8 0a 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 66, line 89: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main.main_Open+17>:    lea    rdi,[rip+0x17f41b]        # 0x5555556e201a
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e201a     93824993861658         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bff     <main.main_Open+24>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201a` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e201a`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 1b f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 66, line 90: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Open+24>:    call   0x555555566139 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffcab03431     140736593933361        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c04     <main.main_Open+29>   gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e201a` and is now `0x7fffcab03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x8d87e630f6de5489`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 35 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 66, line 91: `mov ebx, eax`

*keep if it worked*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main.main_Open+29>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
* rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffcab03431     140736593933361        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c06     <main.main_Open+31>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `1`. Before, `ebx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555562c04` and is now `0x555555562c06`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 66, line 92: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Open+31>:    lea    rdi,[rip+0x17f423]        # 0x5555556e2030
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2030     93824993861680         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c0d     <main.main_Open+38>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2030` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffcab03431` and is now `0x5555556e2030`. `rip` was `0x555555562c06` and is now `0x555555562c0d`. The instruction is 7 bytes long (`48 8d 3d 23 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 66, line 93: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Open+38>:    call   0x555555566139 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbbfff8e4     140736347502820        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c12     <main.main_Open+43>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e2030` and is now `0x7fffbbfff8e4`. `rip` was `0x555555562c0d` and is now `0x555555562c12`. The instruction is 5 bytes long (`e8 27 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 66, line 94: `and ebx, eax`

*both must work*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Open+43>:    and    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffbbfff8e4     140736347502820        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c14     <main.main_Open+45>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555562c12` and is now `0x555555562c14`. The instruction is 2 bytes long (`21 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 66, line 95: `mov rdi, r12`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Open+45>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2041     93824993861697         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c17     <main.main_Open+48>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x5555556e2041`. Before, `rdi` held `0x7fffbbfff8e4`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffbbfff8e4` and is now `0x5555556e2041`. `rip` was `0x555555562c14` and is now `0x555555562c17`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 66, line 96: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Open+48>:    call   0x555555566139 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x1                1                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1c     <main.main_Open+53>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e2041` and is now `0x55555796b8f8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562c17` and is now `0x555555562c1c`. The instruction is 5 bytes long (`e8 1d 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 66, line 97: `and ebx, eax`

*all three must work*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Open+53>:    and    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1e     <main.main_Open+55>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555562c1c` and is now `0x555555562c1e`. The instruction is 2 bytes long (`21 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 66, line 98: `jz .main_Fault`

*branch if one didn't*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Open+55>:    je     0x555555562ca5 <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c24     <main.main_Open+61>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c24`. The instruction is 6 bytes long (`0f 84 81 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 66, line 99: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Open+61>:    call   0x555555564760 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8d87e630f6de5489 -8248371094531189623   cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffc983313c     140736574206268        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787be4     93824994540516         ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c29     <main.main_Open+66>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b8f8` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffc983313c`. `r11` was `0x0` and is now `0x555555787be4`. `rip` was `0x555555562c24` and is now `0x555555562c29`. The instruction is 5 bytes long (`e8 37 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 66, line 100: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Open+66>:    call   0x5555555643e0 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r9  0x8                8                      cs     0x33               51
  rbx 0x1                1                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x32               50                   * r11 0x0                0                      ds     0x0                0
* rdx 0x555555afddf0     93824998170096         r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x555557978240     93825030128192         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c2e     <main.main_Open+71>   gs_base 0x0                0
* r8  0xaf286bca2203bab8 -5825287602105501000   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x100` and is now `0x32`. `rdx` was `0xf` and is now `0x555555afddf0`. `rsi` was `0x55555592f0d0` and is now `0x5555556ad88a`. `rdi` was `0x4c415059414c50` and is now `0x555557978240`. `r8` was `0x1e0` and is now `0xaf286bca2203bab8`. `r9` was `0x8d87e630f6de5489` and is now `0x8`. `r10` was `0x7fffc983313c` and is now `0x8`. `r11` was `0x555555787be4` and is now `0x0`. `rip` was `0x555555562c29` and is now `0x555555562c2e`. The instruction is 5 bytes long (`e8 b2 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 66, line 101: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x555555562c2e <main.main_Open+71>:    call   0x55555556685d <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296           * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                    * r10 0x7                7                      ss     0x2b               43
* rcx 0x6c               108                  * r11 0x5555558fd700     93824996071168         ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c33     <main.main_Open+76>   gs_base 0x0                0
* r8  0x81               129                    eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x100000000`. `rcx` was `0x32` and is now `0x6c`. `rdx` was `0x555555afddf0` and is now `0x0`. `rsi` was `0x5555556ad88a` and is now `0x555555684da8`. `rdi` was `0x555557978240` and is now `0x3`. `r8` was `0xaf286bca2203bab8` and is now `0x81`. `r9` was `0x8` and is now `0x5555556ad660`. `r10` was `0x8` and is now `0x7`. `r11` was `0x0` and is now `0x5555558fd700`. `rip` was `0x555555562c2e` and is now `0x555555562c33`. The instruction is 5 bytes long (`e8 2a 3c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 66, line 102: `call Load_Screen`

*load numbers and letters*

```text
(gdb) x/i $rip
=> 0x555555562c33 <main.main_Open+76>:    call   0x555555563dc0 <Load_Screen>
(gdb) nexti
(gdb) info registers
* rax 0x53               83                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                    * r10 0x555555787ac4     93824994540228         ss     0x2b               43
* rcx 0x7                7                    * r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c38     <main.main_Open+81>   gs_base 0x0                0
* r8  0x7                7                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x53`. `rcx` was `0x6c` and is now `0x7`. `r8` was `0x81` and is now `0x7`. `r10` was `0x7` and is now `0x555555787ac4`. `r11` was `0x5555558fd700` and is now `0x5555579562a0`. `rip` was `0x555555562c33` and is now `0x555555562c38`. The instruction is 5 bytes long (`e8 88 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 66, line 103: `call Load_Sounds`

*load the sounds*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Open+81>:    call   0x55555556533e <Load_Sounds>
(gdb) nexti
(gdb) info registers
* rax 0x7fffc99198f8     140736575150328        r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffc99198f8     140736575150328        ss     0x2b               43
  rcx 0x7                7                    * r11 0x25a3             9635                   ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x5555558901b8     93824995623352         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Open+86>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Sounds`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x53` and is now `0x7fffc99198f8`. `rdi` was `0x3` and is now `0x5555558901b8`. `r10` was `0x555555787ac4` and is now `0x7fffc99198f8`. `r11` was `0x5555579562a0` and is now `0x25a3`. `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 01 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 66, line 104: `lea rdi, [File_Song]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Open+86>:    lea    rdi,[rip+0x17f414]        # 0x5555556e2058
(gdb) stepi
(gdb) info registers
  rax 0x7fffc99198f8     140736575150328        r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffc99198f8     140736575150328        ss     0x2b               43
  rcx 0x7                7                      r11 0x25a3             9635                   ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2058     93824993861720         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c44     <main.main_Open+93>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2058` goes into `rdi`. This is the address of `File_Song`.
- **Registers:**  `rdi` was `0x5555558901b8` and is now `0x5555556e2058`. `rip` was `0x555555562c3d` and is now `0x555555562c44`. The instruction is 7 bytes long (`48 8d 3d 14 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 66, line 105: `call Load_Song`

*start the music*

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Open+93>:    call   0x5555555653e2 <Load_Song>
(gdb) nexti
(gdb) info registers
* rax 0xffffff00         4294967040             r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffc99198f8     140736575150328        ss     0x2b               43
* rcx 0x7ffff7b22e0b     140737349037579      * r11 0x246              582                    ds     0x0                0
* rdx 0xffffffffffffffb0 -80                    r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2058     93824993861720         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c49     <main.main_Open+98>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Song`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7fffc99198f8` and is now `0xffffff00`. `rcx` was `0x7` and is now `0x7ffff7b22e0b`. `rdx` was `0x0` and is now `0xffffffffffffffb0`. `rsi` was `0x555555684da8` and is now `0x0`. `r11` was `0x25a3` and is now `0x246`. `rip` was `0x555555562c44` and is now `0x555555562c49`. The instruction is 5 bytes long (`e8 99 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 66, line 106: `lea rdi, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Open+98>:    lea    rdi,[rip+0x17f402]        # 0x5555556e2052
(gdb) stepi
(gdb) info registers
  rax 0xffffff00         4294967040             r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffc99198f8     140736575150328        ss     0x2b               43
  rcx 0x7ffff7b22e0b     140737349037579        r11 0x246              582                    ds     0x0                0
  rdx 0xffffffffffffffb0 -80                    r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2052     93824993861714         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c50     <main.main_Open+105>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2052` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x5555556e2058` and is now `0x5555556e2052`. `rip` was `0x555555562c49` and is now `0x555555562c50`. The instruction is 7 bytes long (`48 8d 3d 02 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 66, line 107: `call Start_Level`

*load the map*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Open+105>:    call   0x555555564378 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                    * r10 0x55555847b250     93825041674832         ss     0x2b               43
* rcx 0xee               238                  * r11 0x15               21                     ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c55     <main.main_Open+110>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffffff00` and is now `0x1`. `rcx` was `0x7ffff7b22e0b` and is now `0xee`. `rdx` was `0xffffffffffffffb0` and is now `0xffffffff`. `rsi` was `0x0` and is now `0x2`. `rdi` was `0x5555556e2052` and is now `0x55555796ad06`. `r10` was `0x7fffc99198f8` and is now `0x55555847b250`. `r11` was `0x246` and is now `0x15`. `rip` was `0x555555562c50` and is now `0x555555562c55`. The instruction is 5 bytes long (`e8 23 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 66, line 108: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c55 <main.main_Open+110>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x55555847b250     93825041674832         ss     0x2b               43
  rcx 0xee               238                    r11 0x15               21                     ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c57     <main.main_Open+112>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c55` and is now `0x555555562c57`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 66, line 109: `jz .main_Fault`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Open+112>:    je     0x555555562ca5 <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x55555847b250     93825041674832         ss     0x2b               43
  rcx 0xee               238                    r11 0x15               21                     ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c59     <main.main_Next>    gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c59`. The instruction is 2 bytes long (`74 4c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 66, line 111: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c59 <main.main_Next>:    call   0x555555564ed5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5e     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xee` and is now `0x2`. `rdx` was `0xffffffff` and is now `0x0`. `rsi` was `0x2` and is now `0x1`. `rdi` was `0x55555796ad06` and is now `0x7fffebd4d3ac`. `r8` was `0x7` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x55555847b250` and is now `0x7fffffffe5f0`. `r11` was `0x15` and is now `0x1`. `rip` was `0x555555562c59` and is now `0x555555562c5e`. The instruction is 5 bytes long (`e8 77 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 66, line 112: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c60     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c5e` and is now `0x555555562c60`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 66, line 113: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Next+7>:    je     0x555555562cb3 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c62     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c60` and is now `0x555555562c62`. The instruction is 2 bytes long (`74 51`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 66, line 114: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c62 <main.main_Next+9>:    call   0x5555555642e6 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x555558479dd0     93825041669584         ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x5555558fd744     93824996071236         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c030     93825041678384         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c67     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd744`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c030`. `r10` was `0x7fffffffe5f0` and is now `0x0`. `r11` was `0x1` and is now `0x555558479dd0`. `rip` was `0x555555562c62` and is now `0x555555562c67`. The instruction is 5 bytes long (`e8 7f 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 66, line 115: `call Step_Sounds`

*then what is heard*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Next+14>:    call   0x55555556542e <Step_Sounds>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x43600000         1130364928             r11 0x555558479dd0     93825041669584         ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x5555558fd744     93824996071236         r13 0x1                1                      fs     0x0                0
  rdi 0x55555847c030     93825041678384         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6c     <main.main_Next+19>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Step_Sounds`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c67` and is now `0x555555562c6c`. The instruction is 5 bytes long (`e8 c2 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 66, line 116: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c6c <main.main_Next+19>:    call   0x555555564334 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960       * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x555555887fec     93824995590124         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd700     93824996071168         ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c71     <main.main_Next+24>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ee8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ee8`. `rsi` was `0x5555558fd744` and is now `0x555558043450`. `rdi` was `0x55555847c030` and is now `0x555558043450`. `r8` was `0x1` and is now `0x5555580a4d10`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fec`. `r11` was `0x555558479dd0` and is now `0x5555558fd700`. `rip` was `0x555555562c6c` and is now `0x555555562c71`. The instruction is 5 bytes long (`e8 c3 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 66, line 117: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c71 <main.main_Next+24>:    call   0x555555564f14 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a6bb            108219               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c76     <main.main_Next+29>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a6bb`. `rdx` was `0x555555905ee8` and is now `0x1`. `rsi` was `0x555558043450` and is now `0x0`. `rdi` was `0x555558043450` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d10` and is now `0x0`. `r10` was `0x555555887fec` and is now `0x0`. `r11` was `0x5555558fd700` and is now `0x7ffff7d00740`. `rip` was `0x555555562c71` and is now `0x555555562c76`. The instruction is 5 bytes long (`e8 9e 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 66, line 118: `mov edi, KEY_ENTER`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main.main_Next+29>:    mov    edi,0x101
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a6bb            108219                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c7b     <main.main_Next+34>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It puts the number 257 (in hex `0x101`) into `edi`. That fills 4 bytes. Before, `edi` held `0x559d9de0`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555559d9de0` and is now `0x101`. `rip` was `0x555555562c76` and is now `0x555555562c7b`. The instruction is 5 bytes long (`bf 01 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 66, line 119: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562c7b <main.main_Next+34>:    call   0x555555562db6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a6bb            108219               * r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c80     <main.main_Next+39>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x5555556e20b4`. `r11` was `0x7ffff7d00740` and is now `0x2`. `rip` was `0x555555562c7b` and is now `0x555555562c80`. The instruction is 5 bytes long (`e8 36 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 66, line 120: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c80 <main.main_Next+39>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a6bb            108219                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c82     <main.main_Next+41>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c80` and is now `0x555555562c82`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 66, line 121: `jz .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+41>:    je     0x555555562c59 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a6bb            108219                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c59     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c59`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 66, line 111: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562c59 <main.main_Next>:    call   0x555555564ed5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x1a6bb            108219                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5e     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x5555556e20b4` and is now `0x2`. `rip` was `0x555555562c59` and is now `0x555555562c5e`. The instruction is 5 bytes long (`e8 77 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 66, line 112: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x2                2                      ss     0x2b               43
  rcx 0x1a6bb            108219                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c60     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c5e` and is now `0x555555562c60`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 66, line 113: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Next+7>:    je     0x555555562cb3 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x2                2                      ss     0x2b               43
  rcx 0x1a6bb            108219                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb3     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c60` and is now `0x555555562cb3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 66, line 136: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562cb3 <main.main_Close>:    call   0x555555564f22 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562cb8
(gdb) continue
[LWP 108229 exited]
[LWP 108228 exited]
[LWP 108227 exited]
[LWP 108226 exited]
[LWP 108225 exited]
[LWP 108224 exited]
[LWP 108223 exited]
[LWP 108222 exited]
[LWP 108230 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                    * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928aa0     93824996248224         r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb8     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x1a6bb` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928aa0`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x101` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `r11` was `0x2` and is now `0x7ffff7d00740`. `rip` was `0x555555562cb3` and is now `0x555555562cb8`. The instruction is 5 bytes long (`e8 6a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 66, line 138: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cba     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562cb8` and is now `0x555555562cba`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 66, line 139: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562cba <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7d8     0x7fffffffe7d8       * rip    0x555555562cbe     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001ffffe928
0x7fffffffe808:    0x0000555555562bd0    0x00007fffffffe840
```

- **What:** `rsp` held `0x7fffffffe7d0`. The processor calculates 0x7fffffffe7d0 + 8 = 0x7fffffffe7d8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7d0` and is now `0x7fffffffe7d8`. `rip` was `0x555555562cba` and is now `0x555555562cbe`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 66, line 140: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562cbe <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224       * r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562cc0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
0x7fffffffe810:    0x00007fffffffe840    0x00007ffff7ab3eff
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe918`. Then `rsp` becomes 8 larger: `0x7fffffffe7d8` becomes `0x7fffffffe7e0`.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7e0`. `r12` was `0x5555556e2041` and is now `0x7fffffffe918`. `rip` was `0x555555562cbe` and is now `0x555555562cc0`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7d8`. There stood `18 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 66, line 141: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562cc0 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7e8     0x7fffffffe7e8       * rip    0x555555562cc1     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001ffffe928
0x7fffffffe808:    0x0000555555562bd0    0x00007fffffffe840
0x7fffffffe818:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe7e0` becomes `0x7fffffffe7e8`.
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rsp` was `0x7fffffffe7e0` and is now `0x7fffffffe7e8`. `rip` was `0x555555562cc0` and is now `0x555555562cc1`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7e0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 66, line 142: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562cc1 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
0x7fffffffe810:    0x00007fffffffe840    0x00007ffff7ab3eff
0x7fffffffe820:    0x0000000000000000    0x29eba52445172c6a
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7e8` and is now `0x7fffffffe7f0`. `rip` was `0x555555562cc1` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7e8`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `CF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x1` is the place of `CF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+17
(gdb) continue
(gdb) set $eflags &= ~0x1
```

#### Step 51 of 66, line 83: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562be1 <main+17>:    jb     0x555555562be7 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be3     <main+19>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562be1` and is now `0x555555562be3`. The instruction is 2 bytes long (`72 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 66, line 84: `mov r12, [rsi+8]`

*load its name*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main+19>:    mov    r12,QWORD PTR [rsi+0x8]
(gdb) x/8xb 0x7fffffffe920
0x7fffffffe920:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe928     140737488349480      * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be7     <main.main_Open>    gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/8xb 0x7fffffffe920
0x7fffffffe920:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsi` holds `0x7fffffffe918`. It calculates `rsi+0x8` and gets `0x7fffffffe920`. It copies 8 bytes from the memory at `[rsi+8]` into `r12`. The number is `0`. Before, `r12` held `0x5555556e2041`. That old number is gone now. The memory at `[rsi+8]` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x5555556e2041` and is now `0x0`. `rip` was `0x555555562be3` and is now `0x555555562be7`. The instruction is 4 bytes long (`4c 8b 66 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe920`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+78
(gdb) continue
(gdb) set $eflags |= 0x40
```

#### Step 53 of 66, line 98: `jz .main_Fault`

*branch if one didn't*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Open+55>:    je     0x555555562ca5 <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7f63b3e077ee93ba 9179378242177373114    cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562ca5     <main.main_Fault>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fault`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562ca5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 66, line 132: `lea rdi, [Text_Fault]`

*load the text*

```text
(gdb) x/i $rip
=> 0x555555562ca5 <main.main_Fault>:    lea    rdi,[rip+0x17f3be]        # 0x5555556e206a
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7f63b3e077ee93ba 9179378242177373114    cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e206a     93824993861738         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cac     <main.main_Fault+7>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e206a` goes into `rdi`. This is the address of `Text_Fault`.
- **Registers:**  `rdi` was `0x55555796b8f8` and is now `0x5555556e206a`. `rip` was `0x555555562ca5` and is now `0x555555562cac`. The instruction is 7 bytes long (`48 8d 3d be f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 66, line 133: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562cac <main.main_Fault+7>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7f63b3e077ee93ba 9179378242177373114    cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e206a     93824993861738         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cae     <main.main_Fault+9>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562cac` and is now `0x555555562cae`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 66, line 134: `call printf wrt ..plt`

*say what is wrong*

```text
(gdb) x/i $rip
=> 0x555555562cae <main.main_Fault+9>:    call   0x55555555c080 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 6 at 0x555555562cb3
(gdb) continue
(gdb) info registers
* rax 0x22               34                   * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x7fffffffe620     140737488348704        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb3     <main.main_Close>   gs_base 0x0                0
* r8  0x22               34                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x555557976` and is now `0x0`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592f0d0` and is now `0x7fffffffe620`. `rdi` was `0x5555556e206a` and is now `0x7fffffffe5d0`. `r8` was `0x1e0` and is now `0x22`. `r9` was `0x7f63b3e077ee93ba` and is now `0x0`. `r10` was `0x5000000000000000` and is now `0x1010`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562cae` and is now `0x555555562cb3`. The instruction is 5 bytes long (`e8 cd 93 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+178
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 57 of 66, line 121: `jz .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+41>:    je     0x555555562c59 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a745            108357                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c84     <main.main_Next+43>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c84`. The instruction is 2 bytes long (`74 d5`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 66, line 122: `mov eax, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Next+43>:    mov    eax,DWORD PTR [rip+0x1823e6]        # 0x5555556e5070
(gdb) x/4xb 0x5555556e5070
0x5555556e5070:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a745            108357                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c8a     <main.main_Next+49>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e5070
0x5555556e5070:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5070`. It copies 4 bytes from the memory at `[Health]` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `0`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x64`. `rip` was `0x555555562c84` and is now `0x555555562c8a`. The instruction is 6 bytes long (`8b 05 e6 23 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5070`: `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 59 of 66, line 123: `test eax, eax`

*is the player dead?*

```text
(gdb) x/i $rip
=> 0x555555562c8a <main.main_Next+49>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a745            108357                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c8c     <main.main_Next+51>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds 100 (in hex `0x64`). It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c8a` and is now `0x555555562c8c`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 66, line 124: `jz .main_Again`

*branch if so*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+51>:    je     0x555555562c97 <main.main_Again>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a745            108357                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c8e     <main.main_Next+53>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c8c` and is now `0x555555562c8e`. The instruction is 2 bytes long (`74 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 66, line 125: `cmp dword [Level_Done], 0`

*or is the level finished?*

```text
(gdb) x/i $rip
=> 0x555555562c8e <main.main_Next+53>:    cmp    DWORD PTR [rip+0x184dab],0x0        # 0x5555556e7a40
(gdb) x/4xb 0x5555556e7a40
0x5555556e7a40:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a745            108357                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c95     <main.main_Next+60>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
(gdb) x/4xb 0x5555556e7a40
0x5555556e7a40:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e7a40`. `cmp` compares the memory at `[Level_Done]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c8e` and is now `0x555555562c95`. The instruction is 7 bytes long (`83 3d ab 4d 18 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e7a40`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 62 of 66, line 126: `je .main_Next`

*if not, just go on*

```text
(gdb) x/i $rip
=> 0x555555562c95 <main.main_Next+60>:    je     0x555555562c59 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a745            108357                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c59     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c95` and is now `0x555555562c59`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+178
(gdb) continue
(gdb) set $eflags ^= 0x40
(gdb) tbreak *main+188
(gdb) continue
(gdb) set $eflags |= 0x40
```

#### Step 63 of 66, line 124: `jz .main_Again`

*branch if so*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+51>:    je     0x555555562c97 <main.main_Again>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a790            108432                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c97     <main.main_Again>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Again`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c8c` and is now `0x555555562c97`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 66, line 128: `lea rdi, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555562c97 <main.main_Again>:    lea    rdi,[rip+0x17f3b4]        # 0x5555556e2052
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20b4     93824993861812         ss     0x2b               43
  rcx 0x1a790            108432                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2052     93824993861714         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c9e     <main.main_Again+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2052` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x101` and is now `0x5555556e2052`. `rip` was `0x555555562c97` and is now `0x555555562c9e`. The instruction is 7 bytes long (`48 8d 3d b4 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 66, line 129: `call Start_Level`

*begin it again*

```text
(gdb) x/i $rip
=> 0x555555562c9e <main.main_Again+7>:    call   0x555555564378 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x555558728880     93825044482176         ss     0x2b               43
* rcx 0x84               132                  * r11 0x15               21                     ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x555557f6a6b0     93825036363440         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562ca3     <main.main_Again+12>   gs_base 0x0                0
* r8  0xe0               224                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64` and is now `0x1`. `rcx` was `0x1a790` and is now `0x84`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x555557f6a6b0`. `rdi` was `0x5555556e2052` and is now `0x55555796ad06`. `r8` was `0x0` and is now `0xe0`. `r9` was `0x0` and is now `0x7ffff7c12ac8`. `r10` was `0x5555556e20b4` and is now `0x555558728880`. `r11` was `0x2` and is now `0x15`. `rip` was `0x555555562c9e` and is now `0x555555562ca3`. The instruction is 5 bytes long (`e8 d5 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 66, line 130: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562ca3 <main.main_Again+12>:    jmp    0x555555562c59 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555558728880     93825044482176         ss     0x2b               43
  rcx 0x84               132                    r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x555557f6a6b0     93825036363440         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c59     <main.main_Next>    gs_base 0x0                0
  r8  0xe0               224                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000020fa1    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7f0:    0x0000000000000001    0x00007fffffffe918
0x7fffffffe800:    0x00000001ffffe928    0x0000555555562bd0
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562ca3` and is now `0x555555562c59`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `list.asm`: the source code

```nasm
;
; FILE: list.asm
;
; DESCRIPTION:
; Solution: tells rate and length of all sounds of the game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern printf                                                   ; writes text on the screen
extern Read_Sound                                               ; reads the samples of a sound
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
Form:
  db        "%.8s  %5d per second  %6d samples", 10, 0          ; one line
  align     8                                                   ; begin at a multiple of 8
Names:
  dq        "DSPISTOL", "DSSHOTGN", "DSDOROPN", "DSITEMUP"      ; names
Names_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads four sounds without playing them.
;
; @details A name with eight letters has no 0 at the end, so %.8s.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rbx, [Names]                                        ; begin with the first name
.main_Next:
  mov       rdi, [rbx]                                          ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .main_Skip                                          ; branch if not
  lea       rdi, [Form]                                         ; load address of the form
  mov       rsi, rbx                                            ; load address of the name
  mov       edx, [Sound_Wave+4]                                 ; load the samples per second
  mov       ecx, [Sound_Wave]                                   ; load the number of samples
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; write the line
.main_Skip:
  add       rbx, 8                                              ; go to the next name
  lea       rax, [Names_End]                                    ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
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
| 16       | `extern Add_Wad`                                          | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `extern Read_Sound`                                       | `Read_Sound` is not in this file. The linker finds it in another file. |
| 19       | `extern Sound_Wave`                                       | `Sound_Wave` is not in this file. The linker finds it in a library. |
| 21       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 27       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 28       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 29       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 31       | `db "%.8s %5d per second %6d samples", 10, 0`             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `align 8`                                                 | It leaves bytes empty until the address is divisible by 8.   |
| 33       | `Names:`                                                  | A name for the memory that follows. In the code, `Names` is the address of its first byte, and `[Names]` is what lies there. |
| 34       | `dq "DSPISTOL", "DSSHOTGN", "DSDOROPN", "DSITEMUP"`       | It writes 4 groups of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 35       | `Names_End:`                                              | A name for the memory that follows. In the code, `Names_End` is the address of its first byte, and `[Names_End]` is what lies there. |
| 41       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 51       | `main:`                                                   | The function `main` begins here. What it does: Reads four sounds without playing them. |
| 52       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 53       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 54       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 56       | `lea rbx, [Names]`                                        | It works out the address of `Names` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 58       | `mov rdi, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 59       | `call Read_Sound`                                         | It calls the function `Read_Sound`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Sound`. When `Read_Sound` is done, its `ret` comes back to the next line. What `Read_Sound` does: Reads the samples of a sound. |
| 60       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 61       | `jz .main_Skip`                                           | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 62       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov rsi, rbx`                                            | It copies the number in `rbx` into `rsi`. `rbx` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 64       | `mov edx, [Sound_Wave+4]`                                 | It goes to the memory at the address of `Sound_Wave` plus 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 65       | `mov ecx, [Sound_Wave]`                                   | It goes to the memory at the place that is called `Sound_Wave`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `.main_Skip:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 69       | `add rbx, 8`                                              | It adds the number 8 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 70       | `lea rax, [Names_End]`                                    | It works out the address of `Names_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 72       | `jb .main_Next`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 73       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 74       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 82       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `list` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK096
$ ../engine/build.sh list
Built: list
$ gdb -q ./list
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
$ ./step.sh 96 list
```

#### Step 1 of 63, line 53: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9e8     140737488349672        r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe9d8     140737488349656        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8a8` becomes `0x7fffffffe8a0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8a8` and is now `0x7fffffffe8a0`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8a0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 63, line 54: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    lea    rdi,[rip+0x17f438]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9e8     140737488349672        r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe9d8     140737488349656        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bd8     <main+8>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd1` and is now `0x555555562bd8`. The instruction is 7 bytes long (`48 8d 3d 38 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 63, line 55: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main+8>:    call   0x555555566099 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x55555592e        22906493230          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff79ff431     140737347843121        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bdd     <main+13>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x1`. `rcx` was `0x5555556e0d58` and is now `0x55555592e`. `rdx` was `0x7fffffffe9e8` and is now `0xf`. `rsi` was `0x7fffffffe9d8` and is now `0x55555592e280`. `rdi` was `0x5555556e2010` and is now `0x7ffff79ff431`. `r8` was `0x7ffff7c12680` and is now `0x1e0`. `r9` was `0x7ffff7c13fa0` and is now `0xdfe164c20ebe7411`. `r11` was `0x7ffff7aa6ee0` and is now `0x0`. `rip` was `0x555555562bd8` and is now `0x555555562bdd`. The instruction is 5 bytes long (`e8 bc 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 63, line 56: `lea rbx, [Names]`

*begin with the first name*

```text
(gdb) x/i $rip
=> 0x555555562bdd <main+13>:    lea    rbx,[rip+0x17f46c]        # 0x5555556e2050
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
* rbx 0x5555556e2050     93824993861712         r10 0x0                0                      ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff79ff431     140737347843121        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be4     <main.main_Next>    gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2050` goes into `rbx`. This is the address of `Names`.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e2050`. `rip` was `0x555555562bdd` and is now `0x555555562be4`. The instruction is 7 bytes long (`48 8d 1d 6c f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 63, line 58: `mov rdi, [rbx]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next>:    mov    rdi,QWORD PTR [rbx]
(gdb) x/8xb 0x5555556e2050
0x5555556e2050:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712         r10 0x0                0                      ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x4c4f545349505344 5498706386731684676    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be7     <main.main_Next+3>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e2050
0x5555556e2050:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2050`. That is the address: `0x5555556e2050`. That is the place that we call `Names`. It copies 8 bytes from the memory at `[rbx]` into `rdi`. The number is `0x4c4f545349505344`. Before, `rdi` held `0x7ffff79ff431`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7ffff79ff431` and is now `0x4c4f545349505344`. `rip` was `0x555555562be4` and is now `0x555555562be7`. The instruction is 3 bytes long (`48 8b 3b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2050` (`Names`): `44 53 50 49 53 54 4f 4c`. The lowest byte stands first. Reading does not change them. As a number that is `0x4c4f545349505344`.

#### Step 6 of 63, line 59: `call Read_Sound`

*read the lump*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+3>:    call   0x555555565230 <Read_Sound>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712       * r10 0x7ffff676808c     140737328349324        ss     0x2b               43
  rcx 0x55555592e        22906493230          * r11 0x2b12             11026                  ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
  rdi 0x4c4f545349505344 5498706386731684676    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bec     <main.main_Next+8>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Read_Sound`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x7ffff676808c`. `r11` was `0x0` and is now `0x2b12`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 44 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 63, line 60: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+8>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712         r10 0x7ffff676808c     140737328349324        ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x2b12             11026                  ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
  rdi 0x4c4f545349505344 5498706386731684676    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bee     <main.main_Next+10>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bee`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 63, line 61: `jz .main_Skip`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562bee <main.main_Next+10>:    je     0x555555562c0d <main.main_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712         r10 0x7ffff676808c     140737328349324        ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x2b12             11026                  ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
  rdi 0x4c4f545349505344 5498706386731684676    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bf0     <main.main_Next+12>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bee` and is now `0x555555562bf0`. The instruction is 2 bytes long (`74 1d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 63, line 62: `lea rdi, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main.main_Next+12>:    lea    rdi,[rip+0x17f42f]        # 0x5555556e2026
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712         r10 0x7ffff676808c     140737328349324        ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x2b12             11026                  ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bf7     <main.main_Next+19>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2026` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x4c4f545349505344` and is now `0x5555556e2026`. `rip` was `0x555555562bf0` and is now `0x555555562bf7`. The instruction is 7 bytes long (`48 8d 3d 2f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 63, line 63: `mov rsi, rbx`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562bf7 <main.main_Next+19>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712         r10 0x7ffff676808c     140737328349324        ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x2b12             11026                  ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x5555556e2050     93824993861712         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bfa     <main.main_Next+22>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x5555556e2050`. Before, `rsi` held `0x55555592e280`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x55555592e280` and is now `0x5555556e2050`. `rip` was `0x555555562bf7` and is now `0x555555562bfa`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 63, line 64: `mov edx, [Sound_Wave+4]`

*load the samples per second*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+22>:    mov    edx,DWORD PTR [rip+0x32d5c4]        # 0x5555558901c4
(gdb) x/4xb 0x5555558901c4
0x5555558901c4:    0x22    0x56    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712         r10 0x7ffff676808c     140737328349324        ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x2b12             11026                  ds     0x0                0
* rdx 0x5622             22050                  r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556e2050     93824993861712         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c00     <main.main_Next+28>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555558901c4
0x5555558901c4:    0x22    0x56    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555558901c4`. It copies 4 bytes from the memory at `[Sound_Wave+4]` into `edx`. The number is 22050 (in hex `0x5622`). Before, `edx` held 15 (in hex `0xf`). That old number is gone now. The memory at `[Sound_Wave+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xf` and is now `0x5622`. `rip` was `0x555555562bfa` and is now `0x555555562c00`. The instruction is 6 bytes long (`8b 15 c4 d5 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555558901c4`: `22 56 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 22050 (in hex `0x5622`).

#### Step 12 of 63, line 65: `mov ecx, [Sound_Wave]`

*load the number of samples*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Next+28>:    mov    ecx,DWORD PTR [rip+0x32d5ba]        # 0x5555558901c0
(gdb) x/4xb 0x5555558901c0
0x5555558901c0:    0x12    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712         r10 0x7ffff676808c     140737328349324        ss     0x2b               43
* rcx 0x2b12             11026                  r11 0x2b12             11026                  ds     0x0                0
  rdx 0x5622             22050                  r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556e2050     93824993861712         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c06     <main.main_Next+34>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555558901c0
0x5555558901c0:    0x12    0x2b    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555558901c0`. It copies 4 bytes from the memory at `[Sound_Wave]` into `ecx`. The number is 11026 (in hex `0x2b12`). Before, `ecx` held `0x5555592e`. That old number is gone now. The memory at `[Sound_Wave]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x55555592e` and is now `0x2b12`. `rip` was `0x555555562c00` and is now `0x555555562c06`. The instruction is 6 bytes long (`8b 0d ba d5 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555558901c0`: `12 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11026 (in hex `0x2b12`).

#### Step 13 of 63, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Next+34>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0xdfe164c20ebe7411 -2314457948857928687   cs     0x33               51
  rbx 0x5555556e2050     93824993861712         r10 0x7ffff676808c     140737328349324        ss     0x2b               43
  rcx 0x2b12             11026                  r11 0x2b12             11026                  ds     0x0                0
  rdx 0x5622             22050                  r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556e2050     93824993861712         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c08     <main.main_Next+36>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c06` and is now `0x555555562c08`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 63, line 67: `call printf wrt ..plt`

*write the line*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+36>:    call   0x55555555c080 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c0d
(gdb) continue
(gdb) info registers
* rax 0x2b               43                   * r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2050     93824993861712       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c0d     <main.main_Skip>    gs_base 0x0                0
* r8  0x2b               43                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 43 (in hex `0x2b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2b`. `rcx` was `0x2b12` and is now `0x0`. `rdx` was `0x5622` and is now `0x0`. `rsi` was `0x5555556e2050` and is now `0x7fffffffe6f0`. `rdi` was `0x5555556e2026` and is now `0x7fffffffe6c0`. `r8` was `0x1e0` and is now `0x2b`. `r9` was `0xdfe164c20ebe7411` and is now `0x0`. `r10` was `0x7ffff676808c` and is now `0x1010`. `r11` was `0x2b12` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 73 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 63, line 69: `add rbx, 8`

*go to the next name*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Skip>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2058     93824993861720         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c11     <main.main_Skip+4>   gs_base 0x0                0
  r8  0x2b               43                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `rbx` held `0x5555556e2050`. The processor calculates 0x5555556e2050 + 8 = 0x5555556e2058 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2050` and is now `0x5555556e2058`. `rip` was `0x555555562c0d` and is now `0x555555562c11`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 63, line 70: `lea rax, [Names_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Skip+4>:    lea    rax,[rip+0x17f458]        # 0x5555556e2070
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2070     93824993861744         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c18     <main.main_Skip+11>   gs_base 0x0                0
  r8  0x2b               43                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2070` goes into `rax`. This is the address of `Names+32`.
- **Registers:**  `rax` was `0x2b` and is now `0x5555556e2070`. `rip` was `0x555555562c11` and is now `0x555555562c18`. The instruction is 7 bytes long (`48 8d 05 58 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 63, line 71: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Skip+11>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2070     93824993861744         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c1b     <main.main_Skip+14>   gs_base 0x0                0
  r8  0x2b               43                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2058`, with `rax`, which holds `0x5555556e2070`. Secretly it subtracts: 0x5555556e2058 − 0x5555556e2070 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 63, line 72: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Skip+14>:    jb     0x555555562be4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2070     93824993861744         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be4     <main.main_Next>    gs_base 0x0                0
  r8  0x2b               43                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562be4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 63, line 58: `mov rdi, [rbx]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next>:    mov    rdi,QWORD PTR [rbx]
(gdb) x/8xb 0x5555556e2058
0x5555556e2058:    0x44    0x53    0x53    0x48    0x4f    0x54    0x47    0x4e
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2070     93824993861744         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
* rdi 0x4e47544f48535344 5640569757797405508    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be7     <main.main_Next+3>   gs_base 0x0                0
  r8  0x2b               43                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e2058
0x5555556e2058:    0x44    0x53    0x53    0x48    0x4f    0x54    0x47    0x4e
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2058`. That is the address: `0x5555556e2058`. That is the place that we call `Names+8`. It copies 8 bytes from the memory at `[rbx]` into `rdi`. The number is `0x4e47544f48535344`. Before, `rdi` held `0x7fffffffe6c0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe6c0` and is now `0x4e47544f48535344`. `rip` was `0x555555562be4` and is now `0x555555562be7`. The instruction is 3 bytes long (`48 8b 3b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2058` (`Names+8`): `44 53 53 48 4f 54 47 4e`. The lowest byte stands first. Reading does not change them. As a number that is `0x4e47544f48535344`.

#### Step 20 of 63, line 59: `call Read_Sound`

*read the lump*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+3>:    call   0x555555565230 <Read_Sound>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720       * r10 0x7ffff676aba8     140737328360360        ss     0x2b               43
  rcx 0x0                0                    * r11 0x2bb7             11191                  ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
  rdi 0x4e47544f48535344 5640569757797405508    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bec     <main.main_Next+8>   gs_base 0x0                0
  r8  0x2b               43                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Read_Sound`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5555556e2070` and is now `0x1`. `r10` was `0x1010` and is now `0x7ffff676aba8`. `r11` was `0x7ffff7c12ac0` and is now `0x2bb7`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 44 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 63, line 60: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+8>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x7ffff676aba8     140737328360360        ss     0x2b               43
  rcx 0x0                0                      r11 0x2bb7             11191                  ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
  rdi 0x4e47544f48535344 5640569757797405508    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bee     <main.main_Next+10>   gs_base 0x0                0
  r8  0x2b               43                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bee`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 63, line 61: `jz .main_Skip`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562bee <main.main_Next+10>:    je     0x555555562c0d <main.main_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x7ffff676aba8     140737328360360        ss     0x2b               43
  rcx 0x0                0                      r11 0x2bb7             11191                  ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
  rdi 0x4e47544f48535344 5640569757797405508    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bf0     <main.main_Next+12>   gs_base 0x0                0
  r8  0x2b               43                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bee` and is now `0x555555562bf0`. The instruction is 2 bytes long (`74 1d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 63, line 62: `lea rdi, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main.main_Next+12>:    lea    rdi,[rip+0x17f42f]        # 0x5555556e2026
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x7ffff676aba8     140737328360360        ss     0x2b               43
  rcx 0x0                0                      r11 0x2bb7             11191                  ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f0     140737488348912        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bf7     <main.main_Next+19>   gs_base 0x0                0
  r8  0x2b               43                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2026` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x4e47544f48535344` and is now `0x5555556e2026`. `rip` was `0x555555562bf0` and is now `0x555555562bf7`. The instruction is 7 bytes long (`48 8d 3d 2f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 63, line 63: `mov rsi, rbx`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562bf7 <main.main_Next+19>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x7ffff676aba8     140737328360360        ss     0x2b               43
  rcx 0x0                0                      r11 0x2bb7             11191                  ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x5555556e2058     93824993861720         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bfa     <main.main_Next+22>   gs_base 0x0                0
  r8  0x2b               43                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x5555556e2058`. Before, `rsi` held `0x7fffffffe6f0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe6f0` and is now `0x5555556e2058`. `rip` was `0x555555562bf7` and is now `0x555555562bfa`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 63, line 64: `mov edx, [Sound_Wave+4]`

*load the samples per second*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+22>:    mov    edx,DWORD PTR [rip+0x32d5c4]        # 0x5555558901c4
(gdb) x/4xb 0x5555558901c4
0x5555558901c4:    0x11    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x7ffff676aba8     140737328360360        ss     0x2b               43
  rcx 0x0                0                      r11 0x2bb7             11191                  ds     0x0                0
* rdx 0x2b11             11025                  r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556e2058     93824993861720         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c00     <main.main_Next+28>   gs_base 0x0                0
  r8  0x2b               43                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555558901c4
0x5555558901c4:    0x11    0x2b    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555558901c4`. It copies 4 bytes from the memory at `[Sound_Wave+4]` into `edx`. The number is 11025 (in hex `0x2b11`). Before, `edx` held `0`. That old number is gone now. The memory at `[Sound_Wave+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2b11`. `rip` was `0x555555562bfa` and is now `0x555555562c00`. The instruction is 6 bytes long (`8b 15 c4 d5 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555558901c4`: `11 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11025 (in hex `0x2b11`).

#### Step 26 of 63, line 65: `mov ecx, [Sound_Wave]`

*load the number of samples*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Next+28>:    mov    ecx,DWORD PTR [rip+0x32d5ba]        # 0x5555558901c0
(gdb) x/4xb 0x5555558901c0
0x5555558901c0:    0xb7    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x7ffff676aba8     140737328360360        ss     0x2b               43
* rcx 0x2bb7             11191                  r11 0x2bb7             11191                  ds     0x0                0
  rdx 0x2b11             11025                  r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556e2058     93824993861720         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c06     <main.main_Next+34>   gs_base 0x0                0
  r8  0x2b               43                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555558901c0
0x5555558901c0:    0xb7    0x2b    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555558901c0`. It copies 4 bytes from the memory at `[Sound_Wave]` into `ecx`. The number is 11191 (in hex `0x2bb7`). Before, `ecx` held `0`. That old number is gone now. The memory at `[Sound_Wave]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x2bb7`. `rip` was `0x555555562c00` and is now `0x555555562c06`. The instruction is 6 bytes long (`8b 0d ba d5 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555558901c0`: `b7 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11191 (in hex `0x2bb7`).

#### Step 27 of 63, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Next+34>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720         r10 0x7ffff676aba8     140737328360360        ss     0x2b               43
  rcx 0x2bb7             11191                  r11 0x2bb7             11191                  ds     0x0                0
  rdx 0x2b11             11025                  r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556e2058     93824993861720         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c08     <main.main_Next+36>   gs_base 0x0                0
  r8  0x2b               43                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c06` and is now `0x555555562c08`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 63, line 67: `call printf wrt ..plt`

*write the line*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+36>:    call   0x55555555c080 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c0d
(gdb) continue
(gdb) info registers
* rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2058     93824993861720       * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x7fffffffe6f1     140737488348913        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c0d     <main.main_Skip>    gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 43 (in hex `0x2b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2b`. `rcx` was `0x2bb7` and is now `0x0`. `rdx` was `0x2b11` and is now `0x0`. `rsi` was `0x5555556e2058` and is now `0x7fffffffe6f1`. `rdi` was `0x5555556e2026` and is now `0x7fffffffe6c0`. `r8` was `0x2b` and is now `0x0`. `r10` was `0x7ffff676aba8` and is now `0x1`. `r11` was `0x2bb7` and is now `0x0`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 73 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 63, line 69: `add rbx, 8`

*go to the next name*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Skip>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2060     93824993861728         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe6f1     140737488348913        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c11     <main.main_Skip+4>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
```

- **What:** `rbx` held `0x5555556e2058`. The processor calculates 0x5555556e2058 + 8 = 0x5555556e2060 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2058` and is now `0x5555556e2060`. `rip` was `0x555555562c0d` and is now `0x555555562c11`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 29 of the 63 steps of `list`.** You find all of them in the extra book [67-sound.pdf](../textbook/steps/67-sound.pdf).

---

## More Programs

The extra book [67-sound.pdf](../textbook/steps/67-sound.pdf) shows the steps of the other programs of this chapter, too: `board` (685), `broken` (58), `coin` (93), `fixed` (60), `hit` (98), `laser` (94), `tone` (86).

[Back to Week 96](WEEK096.md)
