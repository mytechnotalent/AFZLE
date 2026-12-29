# Week 72a: Every Line and Every Step in GDB

This is the second notebook of [Week 72](WEEK072.md), *Angles, Sine and Cosine: One Number for Every Direction*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `circle.asm`: the source code

```nasm
;
; FILE: circle.asm
;
; DESCRIPTION:
; Draws a circle out of 72 points.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Circle", 0                                         ; title of the window
Middle_X:
  dd        320.0                                               ; middle of the window
Middle_Y:
  dd        200.0                                               ; middle of the window
Radius:
  dd        150.0                                               ; pixels from the middle
Small_Step:
  dd        5.0                                                 ; degrees between two points

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Angle:
  resd      1                                                   ; angle of this point

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks around the middle, five degrees at a time.
;
; @details Cosine says how far across, sine how far up.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       dword [Angle], 0                                    ; begin in the east
  mov       r13d, 72                                            ; 72 points
.main_Point:
  movss     xmm0, [Angle]                                       ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Radius]                                      ; as far as the radius
  addss     xmm0, [Middle_X]                                    ; from the middle
  cvtss2si  ebx, xmm0                                           ; X as a whole number
  movss     xmm0, [Angle]                                       ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Radius]                                      ; as far as the radius
  movss     xmm1, [Middle_Y]                                    ; load the middle
  subss     xmm1, xmm0                                          ; the screen counts down
  cvtss2si  r12d, xmm1                                          ; Y as a whole number
  mov       edi, ebx                                            ; load X
  mov       esi, r12d                                           ; load Y
  mov       edx, 4                                              ; load the width
  mov       ecx, 4                                              ; load the height
  mov       r8d, GREEN                                          ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the point
  movss     xmm0, [Angle]                                       ; load the angle
  addss     xmm0, [Small_Step]                                  ; a little further
  movss     [Angle], xmm0                                       ; store it
  dec       r13d                                                ; one point less to do
  jnz       .main_Point                                         ; repeat for all
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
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
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern Cosine`                                           | `Cosine` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 19       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 20       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 21       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 22       | `extern Sine`                                             | `Sine` is not in this file. The linker finds it in another file. |
| 24       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 30       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 31       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 32       | `db "Circle", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Middle_X:`                                               | A name for the memory that follows. In the code, `Middle_X` is the address of its first byte, and `[Middle_X]` is what lies there. |
| 34       | `dd 320.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 35       | `Middle_Y:`                                               | A name for the memory that follows. In the code, `Middle_Y` is the address of its first byte, and `[Middle_Y]` is what lies there. |
| 36       | `dd 200.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 37       | `Radius:`                                                 | A name for the memory that follows. In the code, `Radius` is the address of its first byte, and `[Radius]` is what lies there. |
| 38       | `dd 150.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `Small_Step:`                                             | A name for the memory that follows. In the code, `Small_Step` is the address of its first byte, and `[Small_Step]` is what lies there. |
| 40       | `dd 5.0`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 46       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 47       | `Angle:`                                                  | A name for the memory that follows. In the code, `Angle` is the address of its first byte, and `[Angle]` is what lies there. |
| 48       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 54       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 64       | `main:`                                                   | The function `main` begins here. What it does: Walks around the middle, five degrees at a time. |
| 65       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 66       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 67       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 68       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 69       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 71       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 72       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 73       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 74       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 75       | `mov dword [Angle], 0`                                    | It copies the number 0 into the memory at the place that is called `Angle` (4 bytes). The old number there is gone. No flag changes. |
| 76       | `mov r13d, 72`                                            | It puts the number 72 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 77       | `.main_Point:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 78       | `movss xmm0, [Angle]`                                     | It reads a float (4 bytes) from the memory at the place that is called `Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 79       | `call Cosine`                                             | It calls the function `Cosine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Cosine`. When `Cosine` is done, its `ret` comes back to the next line. What `Cosine` does: Calculates the cosine of an angle. |
| 80       | `mulss xmm0, [Radius]`                                    | It multiplies `xmm0` by the number in memory at the place that is called `Radius`. These are floats. The result stays in `xmm0`. No flag changes. |
| 81       | `addss xmm0, [Middle_X]`                                  | It adds the number in memory at the place that is called `Middle_X` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 82       | `cvtss2si ebx, xmm0`                                      | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `ebx`. No flag changes. |
| 83       | `movss xmm0, [Angle]`                                     | It reads a float (4 bytes) from the memory at the place that is called `Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 84       | `call Sine`                                               | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 85       | `mulss xmm0, [Radius]`                                    | It multiplies `xmm0` by the number in memory at the place that is called `Radius`. These are floats. The result stays in `xmm0`. No flag changes. |
| 86       | `movss xmm1, [Middle_Y]`                                  | It reads a float (4 bytes) from the memory at the place that is called `Middle_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 87       | `subss xmm1, xmm0`                                        | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 88       | `cvtss2si r12d, xmm1`                                     | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm1` and puts the result into `r12d`. No flag changes. |
| 89       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 90       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 91       | `mov edx, 4`                                              | It puts the number 4 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `mov ecx, 4`                                              | It puts the number 4 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 93       | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 94       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 95       | `movss xmm0, [Angle]`                                     | It reads a float (4 bytes) from the memory at the place that is called `Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 96       | `addss xmm0, [Small_Step]`                                | It adds the number in memory at the place that is called `Small_Step` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 97       | `movss [Angle], xmm0`                                     | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Angle`. No flag changes. |
| 98       | `dec r13d`                                                | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 99       | `jnz .main_Point`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 100      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 101      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 102      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 103      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 104      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 108      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 115      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `circle` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK072
$ ../engine/build.sh circle
Built: circle
$ gdb -q ./circle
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
$ ./step.sh 72 circle
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 65, line 66: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe838` becomes `0x7fffffffe830`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe830`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe830`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 65, line 67: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00007fffffffe968    0x0000000000000000
0x7fffffffe838:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe848:    0x00007fffffffe968    0x00000001ffffe978
0x7fffffffe858:    0x0000555555562bd0    0x00007fffffffe890
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe830` becomes `0x7fffffffe828`. Then the number `0x7fffffffe968` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `68 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe968`.

#### Step 3 of 65, line 68: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bd5     <main+5>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe828` becomes `0x7fffffffe820`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe820`. `rip` was `0x555555562bd3` and is now `0x555555562bd5`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe820`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 65, line 69: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd5 <main+5>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bdc     <main+12>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd5` and is now `0x555555562bdc`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 65, line 70: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdc <main+12>:    call   0x555555564e80 <Open_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562be1
(gdb) continue
[New LWP 97268]
[New LWP 97269]
[New LWP 97270]
[New LWP 97271]
[New LWP 97272]
[New LWP 97273]
[New LWP 97274]
[New LWP 97275]
[New LWP 97276]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562be1     <main.main_Next>    gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe978` and is now `0x71c18690`. `rsi` was `0x7fffffffe968` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdc` and is now `0x555555562be1`. The instruction is 5 bytes long (`e8 9f 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 65, line 72: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562be1 <main.main_Next>:    call   0x555555564ea5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe640     140737488348736        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562be6     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6a0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6a0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6a0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe6a0, 0x7ffff4dbe82f}, v16_int8 = {0xa0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6a0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6a0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe6a0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe6a0}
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x2`. `rdx` was `0x71c18690` and is now `0x0`. `rsi` was `0xbeeb8da01859f727` and is now `0x1`. `rdi` was `0x3c` and is now `0x7fffebd4d3ac`. `r8` was `0x910a2dedab16071a` and is now `0x1`. `r9` was `0x94d049bb133111eb` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe640`. `r11` was `0x206` and is now `0x1`. `rip` was `0x555555562be1` and is now `0x555555562be6`. The instruction is 5 bytes long (`e8 bf 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 65, line 73: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562be6 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562be8     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562be6` and is now `0x555555562be8`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 65, line 74: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+7>:    je     0x555555562c86 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bee     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bee`. The instruction is 6 bytes long (`0f 84 98 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 65, line 75: `mov dword [Angle], 0`

*begin in the east*

```text
(gdb) x/i $rip
=> 0x555555562bee <main.main_Next+13>:    mov    DWORD PTR [rip+0x1843bc],0x0        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bf8     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It puts the number `0` into the memory at `[Angle]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x555555562bee` and is now `0x555555562bf8`. The instruction is 10 bytes long (`c7 05 bc 43 18 00 00 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fb4`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 10 of 65, line 76: `mov r13d, 72`

*72 points*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main.main_Next+23>:    mov    r13d,0x48
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                    * r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bfe     <main.main_Point>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number 72 (in hex `0x48`) into `r13d`. That fills 4 bytes. Before, `r13d` held `1`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x48`. `rip` was `0x555555562bf8` and is now `0x555555562bfe`. The instruction is 6 bytes long (`41 bd 48 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 65, line 78: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bfe <main.main_Point>:    movss  xmm0,DWORD PTR [rip+0x1843ae]        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c06     <main.main_Point+8>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bfe` and is now `0x555555562c06`. The instruction is 8 bytes long (`f3 0f 10 05 ae 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 12 of 65, line 79: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Point+8>:    call   0x555555562de0 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c0b     <main.main_Point+13>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c06` and is now `0x555555562c0b`. The instruction is 5 bytes long (`e8 d5 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 65, line 80: `mulss xmm0, [Radius]`

*as far as the radius*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Point+13>:    mulss  xmm0,DWORD PTR [rip+0x17f40c]        # 0x5555556e201f
(gdb) x/4xb 0x5555556e201f
0x5555556e201f:    0x00    0x00    0x16    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c13     <main.main_Point+21>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e201f
0x5555556e201f:    0x00    0x00    0x16    0x43
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x23, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x23, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43160023, 0x0, 0x0, 0x0}, v2_double = {0x43160023, 0x0}, v16_int8 = {0x23, 0x0, 0x16, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x23, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43160023, 0x0, 0x0, 0x0}, v2_int64 = {0x43160023, 0x0}, uint128 = 0x43160023}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e201f`. That is the place that we call `Radius`. It calculates with the lowest float of each register: 1.000004 × 150 = 150.0005. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c0b` and is now `0x555555562c13`. The instruction is 8 bytes long (`f3 0f 59 05 0c f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201f` (`Radius`): `00 00 16 43`. The lowest byte stands first. Reading does not change them. As a float that is 150.

#### Step 14 of 65, line 81: `addss xmm0, [Middle_X]`

*from the middle*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Point+21>:    addss  xmm0,DWORD PTR [rip+0x17f3fc]        # 0x5555556e2017
(gdb) x/4xb 0x5555556e2017
0x5555556e2017:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c1b     <main.main_Point+29>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2017
0x5555556e2017:    0x00    0x00    0xa0    0x43
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eb0012, 0x0, 0x0, 0x0}, v2_double = {0x43eb0012, 0x0}, v16_int8 = {0x12, 0x0, 0xeb, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eb0012, 0x0, 0x0, 0x0}, v2_int64 = {0x43eb0012, 0x0}, uint128 = 0x43eb0012}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2017`. That is the place that we call `Middle_X`. It calculates with the lowest float of each register: 150.0005 + 320 = 470.0005. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c1b`. The instruction is 8 bytes long (`f3 0f 58 05 fc f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2017` (`Middle_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 15 of 65, line 82: `cvtss2si ebx, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Point+29>:    cvtss2si ebx,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c1f     <main.main_Point+33>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eb0012, 0x0, 0x0, 0x0}, v2_double = {0x43eb0012, 0x0}, v16_int8 = {0x12, 0x0, 0xeb, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eb0012, 0x0, 0x0, 0x0}, v2_int64 = {0x43eb0012, 0x0}, uint128 = 0x43eb0012}
```

- **What:** It makes a whole number from the float 470.0005. It rounds to the nearest whole number, and `ebx` becomes 470.
- **Registers:**  `rbx` was `0x0` and is now `0x1d6`. `rip` was `0x555555562c1b` and is now `0x555555562c1f`. The instruction is 4 bytes long (`f3 0f 2d d8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 65, line 83: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c1f <main.main_Point+33>:    movss  xmm0,DWORD PTR [rip+0x18438d]        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c27     <main.main_Point+41>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1f` and is now `0x555555562c27`. The instruction is 8 bytes long (`f3 0f 10 05 8d 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 17 of 65, line 84: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Point+41>:    call   0x555555562dea <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c2c     <main.main_Point+46>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c2c`. The instruction is 5 bytes long (`e8 be 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 65, line 85: `mulss xmm0, [Radius]`

*as far as the radius*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Point+46>:    mulss  xmm0,DWORD PTR [rip+0x17f3eb]        # 0x5555556e201f
(gdb) x/4xb 0x5555556e201f
0x5555556e201f:    0x00    0x00    0x16    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c34     <main.main_Point+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e201f
0x5555556e201f:    0x00    0x00    0x16    0x43
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e201f`. That is the place that we call `Radius`. It calculates with the lowest float of each register: 0 × 150 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c34`. The instruction is 8 bytes long (`f3 0f 59 05 eb f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201f` (`Radius`): `00 00 16 43`. The lowest byte stands first. Reading does not change them. As a float that is 150.

#### Step 19 of 65, line 86: `movss xmm1, [Middle_Y]`

*load the middle*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Point+54>:    movss  xmm1,DWORD PTR [rip+0x17f3df]        # 0x5555556e201b
(gdb) x/4xb 0x5555556e201b
0x5555556e201b:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c3c     <main.main_Point+62>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e201b
0x5555556e201b:    0x00    0x00    0x48    0x43
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e201b`. That is the place that we call `Middle_Y`. It copies one float, 4 bytes, from the memory at `[Middle_Y]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c34` and is now `0x555555562c3c`. The instruction is 8 bytes long (`f3 0f 10 0d df f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201b` (`Middle_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 20 of 65, line 87: `subss xmm1, xmm0`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562c3c <main.main_Point+62>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c40     <main.main_Point+66>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** It calculates with the lowest float of each register: 200 − 0 = 200. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c3c` and is now `0x555555562c40`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 65, line 88: `cvtss2si r12d, xmm1`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Point+66>:    cvtss2si r12d,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0xc8               200                    es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c45     <main.main_Point+71>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** It makes a whole number from the float 200. It rounds to the nearest whole number, and `r12d` becomes 200.
- **Registers:**  `r12` was `0x7fffffffe968` and is now `0xc8`. `rip` was `0x555555562c40` and is now `0x555555562c45`. The instruction is 5 bytes long (`f3 44 0f 2d e1`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 65, line 89: `mov edi, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562c45 <main.main_Point+71>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1                1                      r13 0x48               72                     fs     0x0                0
* rdi 0x1d6              470                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c47     <main.main_Point+73>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is 470 (in hex `0x1d6`). Before, `edi` held `0xebd4d3ac`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x1d6`. `rip` was `0x555555562c45` and is now `0x555555562c47`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 65, line 90: `mov esi, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Point+73>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
* rsi 0xc8               200                    r13 0x48               72                     fs     0x0                0
  rdi 0x1d6              470                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c4a     <main.main_Point+76>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is 200 (in hex `0xc8`). Before, `esi` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xc8`. `rip` was `0x555555562c47` and is now `0x555555562c4a`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 65, line 91: `mov edx, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Point+76>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x4                4                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x48               72                     fs     0x0                0
  rdi 0x1d6              470                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c4f     <main.main_Point+81>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4`. `rip` was `0x555555562c4a` and is now `0x555555562c4f`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 65, line 92: `mov ecx, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c4f <main.main_Point+81>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
* rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x48               72                     fs     0x0                0
  rdi 0x1d6              470                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c54     <main.main_Point+86>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x4`. `rip` was `0x555555562c4f` and is now `0x555555562c54`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 65, line 93: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c54 <main.main_Point+86>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x48               72                     fs     0x0                0
  rdi 0x1d6              470                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c5a     <main.main_Point+92>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562c54` and is now `0x555555562c5a`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 65, line 94: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c5a <main.main_Point+92>:    call   0x55555561b230 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x48               72                     fs     0x0                0
* rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c5f     <main.main_Point+97>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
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
xmm8           {v8_bfloat16 = {0x0, 0x43eb, 0x0, 0x4348, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43eb, 0x0, 0x4348, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eb0000, 0x43480000, 0x0, 0x0}, v2_double = {0x4348000043eb0000, 0x0}, v16_int8 = {0x0, 0x0, 0xeb, 0x43, 0x0, 0x0, 0x48, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x43eb, 0x0, 0x4348, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eb0000, 0x43480000, 0x0, 0x0}, v2_int64 = {0x4348000043eb0000, 0x0}, uint128 = 0x4348000043eb0000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x434c, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v8_half = {0x0, 0x434c, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_float = {0x434c0000, 0x40800000, 0x40800000, 0x40800000}, v2_double = {0x40800000434c0000, 0x4080000040800000}, v16_int8 = {0x0, 0x0, 0x4c, 0x43, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40}, v8_int16 = {0x0, 0x434c, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_int32 = {0x434c0000, 0x40800000, 0x40800000, 0x40800000}, v2_int64 = {0x40800000434c0000, 0x4080000040800000}, uint128 = 0x408000004080000040800000434c0000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0x4` and is now `0x555558043450`. `rsi` was `0xc8` and is now `0x555558043450`. `rdi` was `0x1d6` and is now `0x555555905e68`. `r8` was `0xff88ff39` and is now `0x5555580a4d10`. `rip` was `0x555555562c5a` and is now `0x555555562c5f`. The instruction is 5 bytes long (`e8 d1 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 65, line 95: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Point+97>:    movss  xmm0,DWORD PTR [rip+0x18434d]        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x48               72                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c67     <main.main_Point+10…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c5f` and is now `0x555555562c67`. The instruction is 8 bytes long (`f3 0f 10 05 4d 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 29 of 65, line 96: `addss xmm0, [Small_Step]`

*a little further*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Point+105>:    addss  xmm0,DWORD PTR [rip+0x17f3b4]        # 0x5555556e2023
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x48               72                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c6f     <main.main_Point+11…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2023`. That is the place that we call `Small_Step`. It calculates with the lowest float of each register: 0 + 5 = 5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c67` and is now `0x555555562c6f`. The instruction is 8 bytes long (`f3 0f 58 05 b4 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2023` (`Small_Step`): `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 30 of 65, line 97: `movss [Angle], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562c6f <main.main_Point+113>:    movss  DWORD PTR [rip+0x18433d],xmm0        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x48               72                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c77     <main.main_Point+12…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Angle]`. The number is 5.
- **Registers:**  `rip` was `0x555555562c6f` and is now `0x555555562c77`. The instruction is 8 bytes long (`f3 0f 11 05 3d 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fb4` were `00 00 00 00` and are now `00 00 a0 40`. The lowest byte stands first. As a float that is 5.

#### Step 31 of 65, line 98: `dec r13d`

*one point less to do*

```text
(gdb) x/i $rip
=> 0x555555562c77 <main.main_Point+121>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664       * r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c7a     <main.main_Point+12…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `r13d` held 72 (in hex `0x48`). `dec` subtracts 1, and now it holds 71 (in hex `0x47`).
- **Registers:**  `r13` was `0x48` and is now `0x47`. `rip` was `0x555555562c77` and is now `0x555555562c7a`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 65, line 99: `jnz .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Point+124>:    jne    0x555555562bfe <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bfe     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7a` and is now `0x555555562bfe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 65, line 78: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bfe <main.main_Point>:    movss  xmm0,DWORD PTR [rip+0x1843ae]        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c06     <main.main_Point+8>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bfe` and is now `0x555555562c06`. The instruction is 8 bytes long (`f3 0f 10 05 ae 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fb4`: `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 34 of 65, line 79: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Point+8>:    call   0x555555562de0 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c0b     <main.main_Point+13>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6bd, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6bd, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7f06bd, 0x0, 0x0, 0x0}, v2_double = {0x3f7f06bd, 0x0}, v16_int8 = {0xbd, 0x6, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x6bd, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7f06bd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7f06bd, 0x0}, uint128 = 0x3f7f06bd}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe7b4, 0x3f2b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe7b4, 0x3f2b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2be7b4, 0x0, 0x0, 0x0}, v2_double = {0x3f2be7b4, 0x0}, v16_int8 = {0xb4, 0xe7, 0x2b, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe7b4, 0x3f2b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2be7b4, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2be7b4, 0x0}, uint128 = 0x3f2be7b4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xdae7, 0x400c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdae7, 0x400c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x400cdae7, 0x0, 0x0, 0x0}, v2_double = {0x400cdae7, 0x0}, v16_int8 = {0xe7, 0xda, 0xc, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xdae7, 0x400c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x400cdae7, 0x0, 0x0, 0x0}, v2_int64 = {0x400cdae7, 0x0}, uint128 = 0x400cdae7}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.9961966. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c06` and is now `0x555555562c0b`. The instruction is 5 bytes long (`e8 d5 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 65, line 80: `mulss xmm0, [Radius]`

*as far as the radius*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Point+13>:    mulss  xmm0,DWORD PTR [rip+0x17f40c]        # 0x5555556e201f
(gdb) x/4xb 0x5555556e201f
0x5555556e201f:    0x00    0x00    0x16    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c13     <main.main_Point+21>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e201f
0x5555556e201f:    0x00    0x00    0x16    0x43
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6df3, 0x4315, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6df3, 0x4315, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43156df3, 0x0, 0x0, 0x0}, v2_double = {0x43156df3, 0x0}, v16_int8 = {0xf3, 0x6d, 0x15, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x6df3, 0x4315, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43156df3, 0x0, 0x0, 0x0}, v2_int64 = {0x43156df3, 0x0}, uint128 = 0x43156df3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e201f`. That is the place that we call `Radius`. It calculates with the lowest float of each register: 0.9961966 × 150 = 149.4295. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c0b` and is now `0x555555562c13`. The instruction is 8 bytes long (`f3 0f 59 05 0c f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201f` (`Radius`): `00 00 16 43`. The lowest byte stands first. Reading does not change them. As a float that is 150.

#### Step 36 of 65, line 81: `addss xmm0, [Middle_X]`

*from the middle*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Point+21>:    addss  xmm0,DWORD PTR [rip+0x17f3fc]        # 0x5555556e2017
(gdb) x/4xb 0x5555556e2017
0x5555556e2017:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d6              470                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c1b     <main.main_Point+29>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2017
0x5555556e2017:    0x00    0x00    0xa0    0x43
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eab6fa, 0x0, 0x0, 0x0}, v2_double = {0x43eab6fa, 0x0}, v16_int8 = {0xfa, 0xb6, 0xea, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eab6fa, 0x0, 0x0, 0x0}, v2_int64 = {0x43eab6fa, 0x0}, uint128 = 0x43eab6fa}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2017`. That is the place that we call `Middle_X`. It calculates with the lowest float of each register: 149.4295 + 320 = 469.4295. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c1b`. The instruction is 8 bytes long (`f3 0f 58 05 fc f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2017` (`Middle_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 37 of 65, line 82: `cvtss2si ebx, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Point+29>:    cvtss2si ebx,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c1f     <main.main_Point+33>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eab6fa, 0x0, 0x0, 0x0}, v2_double = {0x43eab6fa, 0x0}, v16_int8 = {0xfa, 0xb6, 0xea, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eab6fa, 0x0, 0x0, 0x0}, v2_int64 = {0x43eab6fa, 0x0}, uint128 = 0x43eab6fa}
```

- **What:** It makes a whole number from the float 469.4295. It rounds to the nearest whole number, and `ebx` becomes 469.
- **Registers:**  `rbx` was `0x1d6` and is now `0x1d5`. `rip` was `0x555555562c1b` and is now `0x555555562c1f`. The instruction is 4 bytes long (`f3 0f 2d d8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 65, line 83: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c1f <main.main_Point+33>:    movss  xmm0,DWORD PTR [rip+0x18438d]        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c27     <main.main_Point+41>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1f` and is now `0x555555562c27`. The instruction is 8 bytes long (`f3 0f 10 05 8d 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fb4`: `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 39 of 65, line 84: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Point+41>:    call   0x555555562dea <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c2c     <main.main_Point+46>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x7eb6, 0x3db2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7eb6, 0x3db2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3db27eb6, 0x0, 0x0, 0x0}, v2_double = {0x3db27eb6, 0x0}, v16_int8 = {0xb6, 0x7e, 0xb2, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0x7eb6, 0x3db2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3db27eb6, 0x0, 0x0, 0x0}, v2_int64 = {0x3db27eb6, 0x0}, uint128 = 0x3db27eb6}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xacda, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xacda, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7facda, 0x0, 0x0, 0x0}, v2_double = {0x3f7facda, 0x0}, v16_int8 = {0xda, 0xac, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xacda, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7facda, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7facda, 0x0}, uint128 = 0x3f7facda}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8ae6, 0x3bf9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8ae6, 0x3bf9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3bf98ae6, 0x0, 0x0, 0x0}, v2_double = {0x3bf98ae6, 0x0}, v16_int8 = {0xe6, 0x8a, 0xf9, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0x8ae6, 0x3bf9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3bf98ae6, 0x0, 0x0, 0x0}, v2_int64 = {0x3bf98ae6, 0x0}, uint128 = 0x3bf98ae6}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.08715574. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c2c`. The instruction is 5 bytes long (`e8 be 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 65, line 85: `mulss xmm0, [Radius]`

*as far as the radius*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Point+46>:    mulss  xmm0,DWORD PTR [rip+0x17f3eb]        # 0x5555556e201f
(gdb) x/4xb 0x5555556e201f
0x5555556e201f:    0x00    0x00    0x16    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c34     <main.main_Point+54>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e201f
0x5555556e201f:    0x00    0x00    0x16    0x43
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41512c7d, 0x0, 0x0, 0x0}, v2_double = {0x41512c7d, 0x0}, v16_int8 = {0x7d, 0x2c, 0x51, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41512c7d, 0x0, 0x0, 0x0}, v2_int64 = {0x41512c7d, 0x0}, uint128 = 0x41512c7d}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e201f`. That is the place that we call `Radius`. It calculates with the lowest float of each register: 0.08715574 × 150 = 13.07336. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c34`. The instruction is 8 bytes long (`f3 0f 59 05 eb f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201f` (`Radius`): `00 00 16 43`. The lowest byte stands first. Reading does not change them. As a float that is 150.

#### Step 41 of 65, line 86: `movss xmm1, [Middle_Y]`

*load the middle*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Point+54>:    movss  xmm1,DWORD PTR [rip+0x17f3df]        # 0x5555556e201b
(gdb) x/4xb 0x5555556e201b
0x5555556e201b:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c3c     <main.main_Point+62>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e201b
0x5555556e201b:    0x00    0x00    0x48    0x43
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e201b`. That is the place that we call `Middle_Y`. It copies one float, 4 bytes, from the memory at `[Middle_Y]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c34` and is now `0x555555562c3c`. The instruction is 8 bytes long (`f3 0f 10 0d df f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201b` (`Middle_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 42 of 65, line 87: `subss xmm1, xmm0`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562c3c <main.main_Point+62>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c40     <main.main_Point+66>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41512c7d, 0x0, 0x0, 0x0}, v2_double = {0x41512c7d, 0x0}, v16_int8 = {0x7d, 0x2c, 0x51, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41512c7d, 0x0, 0x0, 0x0}, v2_int64 = {0x41512c7d, 0x0}, uint128 = 0x41512c7d}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x433aed38, 0x0, 0x0, 0x0}, v2_double = {0x433aed38, 0x0}, v16_int8 = {0x38, 0xed, 0x3a, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x433aed38, 0x0, 0x0, 0x0}, v2_int64 = {0x433aed38, 0x0}, uint128 = 0x433aed38}
```

- **What:** It calculates with the lowest float of each register: 200 − 13.07336 = 186.9266. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c3c` and is now `0x555555562c40`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 65, line 88: `cvtss2si r12d, xmm1`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Point+66>:    cvtss2si r12d,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664       * r12 0xbb               187                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c45     <main.main_Point+71>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x433aed38, 0x0, 0x0, 0x0}, v2_double = {0x433aed38, 0x0}, v16_int8 = {0x38, 0xed, 0x3a, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x433aed38, 0x0, 0x0, 0x0}, v2_int64 = {0x433aed38, 0x0}, uint128 = 0x433aed38}
```

- **What:** It makes a whole number from the float 186.9266. It rounds to the nearest whole number, and `r12d` becomes 187.
- **Registers:**  `r12` was `0xc8` and is now `0xbb`. `rip` was `0x555555562c40` and is now `0x555555562c45`. The instruction is 5 bytes long (`f3 44 0f 2d e1`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 65, line 89: `mov edi, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562c45 <main.main_Point+71>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xbb               187                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
* rdi 0x1d5              469                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c47     <main.main_Point+73>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is 469 (in hex `0x1d5`). Before, `edi` held `0x55905e68`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555905e68` and is now `0x1d5`. `rip` was `0x555555562c45` and is now `0x555555562c47`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 65, line 90: `mov esi, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Point+73>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xbb               187                    es     0x0                0
* rsi 0xbb               187                    r13 0x47               71                     fs     0x0                0
  rdi 0x1d5              469                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c4a     <main.main_Point+76>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is 187 (in hex `0xbb`). Before, `esi` held `0x58043450`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555558043450` and is now `0xbb`. `rip` was `0x555555562c47` and is now `0x555555562c4a`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 65, line 91: `mov edx, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Point+76>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x4                4                      r12 0xbb               187                    es     0x0                0
  rsi 0xbb               187                    r13 0x47               71                     fs     0x0                0
  rdi 0x1d5              469                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c4f     <main.main_Point+81>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `0x58043450`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043450` and is now `0x4`. `rip` was `0x555555562c4a` and is now `0x555555562c4f`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 65, line 92: `mov ecx, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c4f <main.main_Point+81>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
* rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0xbb               187                    es     0x0                0
  rsi 0xbb               187                    r13 0x47               71                     fs     0x0                0
  rdi 0x1d5              469                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c54     <main.main_Point+86>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x4`. `rip` was `0x555555562c4f` and is now `0x555555562c54`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 65, line 93: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c54 <main.main_Point+86>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0xbb               187                    es     0x0                0
  rsi 0xbb               187                    r13 0x47               71                     fs     0x0                0
  rdi 0x1d5              469                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c5a     <main.main_Point+92>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x580a4d10`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4d10` and is now `0xff88ff39`. `rip` was `0x555555562c54` and is now `0x555555562c5a`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 65, line 94: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c5a <main.main_Point+92>:    call   0x55555561b230 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043450     93825037251664         r12 0xbb               187                    es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
* rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c5f     <main.main_Point+97>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x433b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x433b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x433b0000, 0x0, 0x0, 0x0}, v2_double = {0x433b0000, 0x0}, v16_int8 = {0x0, 0x0, 0x3b, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x433b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x433b0000, 0x0, 0x0, 0x0}, v2_int64 = {0x433b0000, 0x0}, uint128 = 0x433b0000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x8000, 0x43ea, 0x0, 0x433b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x43ea, 0x0, 0x433b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43ea8000, 0x433b0000, 0x0, 0x0}, v2_double = {0x433b000043ea8000, 0x0}, v16_int8 = {0x0, 0x80, 0xea, 0x43, 0x0, 0x0, 0x3b, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8000, 0x43ea, 0x0, 0x433b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43ea8000, 0x433b0000, 0x0, 0x0}, v2_int64 = {0x433b000043ea8000, 0x0}, uint128 = 0x433b000043ea8000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x433f, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v8_half = {0x0, 0x433f, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_float = {0x433f0000, 0x40800000, 0x40800000, 0x40800000}, v2_double = {0x40800000433f0000, 0x4080000040800000}, v16_int8 = {0x0, 0x0, 0x3f, 0x43, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40}, v8_int16 = {0x0, 0x433f, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_int32 = {0x433f0000, 0x40800000, 0x40800000, 0x40800000}, v2_int64 = {0x40800000433f0000, 0x4080000040800000}, uint128 = 0x408000004080000040800000433f0000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0x4` and is now `0x555558043450`. `rsi` was `0xbb` and is now `0x555558043450`. `rdi` was `0x1d5` and is now `0x555555905e68`. `r8` was `0xff88ff39` and is now `0x5555580a4d10`. `rip` was `0x555555562c5a` and is now `0x555555562c5f`. The instruction is 5 bytes long (`e8 d1 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 65, line 95: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Point+97>:    movss  xmm0,DWORD PTR [rip+0x18434d]        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xbb               187                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c67     <main.main_Point+10…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c5f` and is now `0x555555562c67`. The instruction is 8 bytes long (`f3 0f 10 05 4d 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fb4`: `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 51 of 65, line 96: `addss xmm0, [Small_Step]`

*a little further*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Point+105>:    addss  xmm0,DWORD PTR [rip+0x17f3b4]        # 0x5555556e2023
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xbb               187                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c6f     <main.main_Point+11…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2023`. That is the place that we call `Small_Step`. It calculates with the lowest float of each register: 5 + 5 = 10. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c67` and is now `0x555555562c6f`. The instruction is 8 bytes long (`f3 0f 58 05 b4 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2023` (`Small_Step`): `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 52 of 65, line 97: `movss [Angle], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562c6f <main.main_Point+113>:    movss  DWORD PTR [rip+0x18433d],xmm0        # 0x5555556e6fb4
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xbb               187                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x47               71                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c77     <main.main_Point+12…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fb4
0x5555556e6fb4:    0x00    0x00    0x20    0x41
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fb4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Angle]`. The number is 10.
- **Registers:**  `rip` was `0x555555562c6f` and is now `0x555555562c77`. The instruction is 8 bytes long (`f3 0f 11 05 3d 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fb4` were `00 00 a0 40` and are now `00 00 20 41`. The lowest byte stands first. As a float that is 10.

#### Step 53 of 65, line 98: `dec r13d`

*one point less to do*

```text
(gdb) x/i $rip
=> 0x555555562c77 <main.main_Point+121>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xbb               187                    es     0x0                0
  rsi 0x555558043450     93825037251664       * r13 0x46               70                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c7a     <main.main_Point+12…   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `r13d` held 71 (in hex `0x47`). `dec` subtracts 1, and now it holds 70 (in hex `0x46`).
- **Registers:**  `r13` was `0x47` and is now `0x46`. `rip` was `0x555555562c77` and is now `0x555555562c7a`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 65, line 99: `jnz .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Point+124>:    jne    0x555555562bfe <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xbb               187                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x46               70                     fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bfe     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7a` and is now `0x555555562bfe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+172
(gdb) continue
```

#### Step 55 of 65, line 100: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c7c <main.main_Point+126>:    call   0x555555564ee4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x17bee            97262                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0xd5               213                    es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c81     <main.main_Point+13…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xfae8, 0xc722, 0xdef4, 0x403a, 0x2f7e, 0x5c4b, 0x13c3, 0x403b}, v8_half = {0xfae8, 0xc722, 0xdef4, 0x403a, 0x2f7e, 0x5c4b, 0x13c3, 0x403b}, v4_float = {0xc722fae8, 0x403adef4, 0x5c4b2f7e, 0x403b13c3}, v2_double = {0x403adef4c722fae8, 0x403b13c35c4b2f7e}, v16_int8 = {0xe8, 0xfa, 0x22, 0xc7, 0xf4, 0xde, 0x3a, 0x40, 0x7e, 0x2f, 0x4b, 0x5c, 0xc3, 0x13, 0x3b, 0x40}, v8_int16 = {0xfae8, 0xc722, 0xdef4, 0x403a, 0x2f7e, 0x5c4b, 0x13c3, 0x403b}, v4_int32 = {0xc722fae8, 0x403adef4, 0x5c4b2f7e, 0x403b13c3}, v2_int64 = {0x403adef4c722fae8, 0x403b13c35c4b2f7e}, uint128 = 0x403b13c35c4b2f7e403adef4c722fae8}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2f7e, 0x5c4b, 0x13c3, 0x403b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2f7e, 0x5c4b, 0x13c3, 0x403b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x5c4b2f7e, 0x403b13c3, 0x0, 0x0}, v2_double = {0x403b13c35c4b2f7e, 0x0}, v16_int8 = {0x7e, 0x2f, 0x4b, 0x5c, 0xc3, 0x13, 0x3b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2f7e, 0x5c4b, 0x13c3, 0x403b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x5c4b2f7e, 0x403b13c3, 0x0, 0x0}, v2_int64 = {0x403b13c35c4b2f7e, 0x0}, uint128 = 0x403b13c35c4b2f7e}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3460, 0x4604, 0x6043, 0x1b4, 0x9a38, 0x4606, 0x6043, 0x434}, v8_half = {0x3460, 0x4604, 0x6043, 0x1b4, 0x9a38, 0x4606, 0x6043, 0x434}, v4_float = {0x46043460, 0x1b46043, 0x46069a38, 0x4346043}, v2_double = {0x1b4604346043460, 0x434604346069a38}, v16_int8 = {0x60, 0x34, 0x4, 0x46, 0x43, 0x60, 0xb4, 0x1, 0x38, 0x9a, 0x6, 0x46, 0x43, 0x60, 0x34, 0x4}, v8_int16 = {0x3460, 0x4604, 0x6043, 0x1b4, 0x9a38, 0x4606, 0x6043, 0x434}, v4_int32 = {0x46043460, 0x1b46043, 0x46069a38, 0x4346043}, v2_int64 = {0x1b4604346043460, 0x434604346069a38}, uint128 = 0x434604346069a3801b4604346043460}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x873, 0x8e8c, 0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810}, v8_half = {0x873, 0x8e8c, 0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810}, v4_float = {0x8e8c0873, 0xefa68e00, 0xd1810d1, 0x1810d181}, v2_double = {0xefa68e008e8c0873, 0x1810d1810d1810d1}, v16_int8 = {0x73, 0x8, 0x8c, 0x8e, 0x0, 0x8e, 0xa6, 0xef, 0xd1, 0x10, 0x18, 0xd, 0x81, 0xd1, 0x10, 0x18}, v8_int16 = {0x873, 0x8e8c, 0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810}, v4_int32 = {0x8e8c0873, 0xefa68e00, 0xd1810d1, 0x1810d181}, v2_int64 = {0xefa68e008e8c0873, 0x1810d1810d1810d1}, uint128 = 0x1810d1810d1810d1efa68e008e8c0873}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x873, 0x8e8c, 0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810}, v8_half = {0x873, 0x8e8c, 0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810}, v4_float = {0x8e8c0873, 0xefa68e00, 0xd1810d1, 0x1810d181}, v2_double = {0xefa68e008e8c0873, 0x1810d1810d1810d1}, v16_int8 = {0x73, 0x8, 0x8c, 0x8e, 0x0, 0x8e, 0xa6, 0xef, 0xd1, 0x10, 0x18, 0xd, 0x81, 0xd1, 0x10, 0x18}, v8_int16 = {0x873, 0x8e8c, 0x8e00, 0xefa6, 0x10d1, 0xd18, 0xd181, 0x1810}, v4_int32 = {0x8e8c0873, 0xefa68e00, 0xd1810d1, 0x1810d181}, v2_int64 = {0xefa68e008e8c0873, 0x1810d1810d1810d1}, uint128 = 0x1810d1810d1810d1efa68e008e8c0873}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0xfffc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xfffc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfffc0000, 0x0, 0x0, 0x0}, v2_double = {0xfffc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xfc, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xfffc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfffc0000, 0x0, 0x0, 0x0}, v2_int64 = {0xfffc0000, 0x0}, uint128 = 0xfffc0000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x762, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x762, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x7620000, 0x0, 0x0, 0x0}, v2_double = {0x7620000, 0x0}, v16_int8 = {0x0, 0x0, 0x62, 0x7, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x762, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x7620000, 0x0, 0x0, 0x0}, v2_int64 = {0x7620000, 0x0}, uint128 = 0x7620000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0xd480, 0x1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xd480, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x1d480, 0x0, 0x0}, v2_double = {0x1d48000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x80, 0xd4, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xd480, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x1d480, 0x0, 0x0}, v2_int64 = {0x1d48000000000, 0x0}, uint128 = 0x1d48000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x17bee`. `rdx` was `0x555558043450` and is now `0x1`. `rsi` was `0x555558043450` and is now `0x0`. `rdi` was `0x555555905e68` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d10` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe640` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x555555562c7c` and is now `0x555555562c81`. The instruction is 5 bytes long (`e8 63 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 65, line 101: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c81 <main.main_Point+131>:    jmp    0x555555562be1 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x0                0                      ss     0x2b               43
  rcx 0x17bee            97262                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xd5               213                    es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562be1     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c81` and is now `0x555555562be1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 65, line 72: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562be1 <main.main_Next>:    call   0x555555564ea5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                  * r10 0x2                2                      ss     0x2b               43
  rcx 0x17bee            97262                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xd5               213                    es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562be6     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562be1` and is now `0x555555562be6`. The instruction is 5 bytes long (`e8 bf 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 65, line 73: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562be6 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x2                2                      ss     0x2b               43
  rcx 0x17bee            97262                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xd5               213                    es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562be8     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562be6` and is now `0x555555562be8`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 65, line 74: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+7>:    je     0x555555562c86 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x2                2                      ss     0x2b               43
  rcx 0x17bee            97262                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0xd5               213                    es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c86     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562c86`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 65, line 103: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c86 <main.main_Close>:    call   0x555555564ef2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c8b
(gdb) continue
[LWP 97274 exited]
[LWP 97273 exited]
[LWP 97272 exited]
[LWP 97275 exited]
[LWP 97270 exited]
[LWP 97269 exited]
[LWP 97271 exited]
[LWP 97268 exited]
[LWP 97276 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a20     93824996248096         r12 0xd5               213                    es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x0                0                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c8b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe5fc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe5fc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe5fc, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe5fc, 0x0}, v16_int8 = {0xfc, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe5fc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe5fc, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe5fc, 0x0}, uint128 = 0x7fffffffe5fc}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v8_half = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v4_float = {0x55975990, 0x5555, 0x55975e80, 0x5555}, v2_double = {0x555555975990, 0x555555975e80}, v16_int8 = {0x90, 0x59, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x80, 0x5e, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55975990, 0x5555, 0x55975e80, 0x5555}, v2_int64 = {0x555555975990, 0x555555975e80}, uint128 = 0x555555975e800000555555975990}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555976370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x63, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555976370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555976370}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v8_half = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_float = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_double = {0x555555970e60, 0x555555977110}, v16_int8 = {0x60, 0xe, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x71, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_int64 = {0x555555970e60, 0x555555977110}, uint128 = 0x5555559771100000555555970e60}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v8_half = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_float = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_double = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, v16_int8 = {0x10, 0x6c, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0xa0, 0xdd, 0xff, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_int32 = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_int64 = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, uint128 = 0x7ffff7ffdda000007ffff7fb6c10}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v8_half = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v4_float = {0x55977660, 0x5555, 0x55977cc0, 0x5555}, v2_double = {0x555555977660, 0x555555977cc0}, v16_int8 = {0x60, 0x76, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x7c, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55977660, 0x5555, 0x55977cc0, 0x5555}, v2_int64 = {0x555555977660, 0x555555977cc0}, uint128 = 0x555555977cc00000555555977660}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v8_half = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_float = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_double = {0x555555970e60, 0x555555977110}, v16_int8 = {0x60, 0xe, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x71, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_int64 = {0x555555970e60, 0x555555977110}, uint128 = 0x5555559771100000555555970e60}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555976370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x63, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555976370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555976370}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x17bee` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a20`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c86` and is now `0x555555562c8b`. The instruction is 5 bytes long (`e8 67 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 65, line 105: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c8b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096         r12 0xd5               213                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x0                0                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c8d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c8b` and is now `0x555555562c8d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 65, line 106: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c8d <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096         r12 0xd5               213                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798       * r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555562c8f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00007fffffffe968    0x0000000000000000
0x7fffffffe838:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe848:    0x00007fffffffe968    0x00000001ffffe978
0x7fffffffe858:    0x0000555555562bd0    0x00007fffffffe890
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe820` becomes `0x7fffffffe828`.
- **Registers:**  `rsp` was `0x7fffffffe820` and is now `0x7fffffffe828`. `r13` was `0x0` and is now `0x1`. `rip` was `0x555555562c8d` and is now `0x555555562c8f`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe820`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 65, line 107: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c8f <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1d5              469                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096       * r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c91     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe968`. Then `rsp` becomes 8 larger: `0x7fffffffe828` becomes `0x7fffffffe830`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `r12` was `0xd5` and is now `0x7fffffffe968`. `rip` was `0x555555562c8f` and is now `0x555555562c91`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `68 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 65, line 108: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c91 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x555555562c92     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe848:    0x00007fffffffe968    0x00000001ffffe978
0x7fffffffe858:    0x0000555555562bd0    0x00007fffffffe890
0x7fffffffe868:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe830` becomes `0x7fffffffe838`.
- **Registers:**  `rbx` was `0x1d5` and is now `0x0`. `rsp` was `0x7fffffffe830` and is now `0x7fffffffe838`. `rip` was `0x555555562c91` and is now `0x555555562c92`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe830`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 65, line 109: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c92 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
0x7fffffffe870:    0x0000000000000000    0x5be11ee31d60e7ab
(gdb) x/23xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x5555556e2020:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe840`. `rip` was `0x555555562c92` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe838`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `wave.asm`: the source code

```nasm
;
; FILE: wave.asm
;
; DESCRIPTION:
; Solution: draws the sine as a line.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Circle", 0                                         ; title of the window
Middle_Y:
  dd        200.0                                               ; middle of the window
High:
  dd        120.0                                               ; pixels from the middle to the top

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws the sine of all numbers from 0 to 639.
;
; @details One pixel is one degree.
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
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin at the left edge
.main_Point:
  cvtsi2ss  xmm0, ebx                                           ; load X as a float
  call      Sine                                                ; its sine
  mulss     xmm0, [High]                                        ; as a number of pixels
  movss     xmm1, [Middle_Y]                                    ; load the middle
  subss     xmm1, xmm0                                          ; the screen counts down
  cvtss2si  r12d, xmm1                                          ; Y as a whole number
  mov       edi, ebx                                            ; load X
  mov       esi, r12d                                           ; load Y
  mov       edx, 4                                              ; load the width
  mov       ecx, 4                                              ; load the height
  mov       r8d, GREEN                                          ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the point
  add       ebx, 2                                              ; two pixels to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Point                                         ; repeat for all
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
| 16       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 19       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 20       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 21       | `extern Sine`                                             | `Sine` is not in this file. The linker finds it in another file. |
| 23       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 29       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 30       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 31       | `db "Circle", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 32       | `Middle_Y:`                                               | A name for the memory that follows. In the code, `Middle_Y` is the address of its first byte, and `[Middle_Y]` is what lies there. |
| 33       | `dd 200.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 34       | `High:`                                                   | A name for the memory that follows. In the code, `High` is the address of its first byte, and `[High]` is what lies there. |
| 35       | `dd 120.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 51       | `main:`                                                   | The function `main` begins here. What it does: Draws the sine of all numbers from 0 to 639. |
| 52       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 53       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 54       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 55       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 56       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 58       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 59       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 60       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 61       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 62       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 63       | `.main_Point:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 64       | `cvtsi2ss xmm0, ebx`                                      | It makes a float from the whole number: it takes the number in `ebx` and puts the result into `xmm0`. No flag changes. |
| 65       | `call Sine`                                               | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 66       | `mulss xmm0, [High]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `High`. These are floats. The result stays in `xmm0`. No flag changes. |
| 67       | `movss xmm1, [Middle_Y]`                                  | It reads a float (4 bytes) from the memory at the place that is called `Middle_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 68       | `subss xmm1, xmm0`                                        | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 69       | `cvtss2si r12d, xmm1`                                     | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm1` and puts the result into `r12d`. No flag changes. |
| 70       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 71       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 72       | `mov edx, 4`                                              | It puts the number 4 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 73       | `mov ecx, 4`                                              | It puts the number 4 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 74       | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 75       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 76       | `add ebx, 2`                                              | It adds the number 2 to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 77       | `cmp ebx, WIDTH`                                          | It compares the number in `ebx` (4 bytes) with the number `WIDTH` (that is 640). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 78       | `jb .main_Point`                                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 79       | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 80       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 81       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 82       | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 83       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 84       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 85       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 86       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 87       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 88       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 94       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `wave` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK072
$ ../engine/build.sh wave
Built: wave
$ gdb -q ./wave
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
$ ./step.sh 72 wave
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 50, line 53: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9a8     140737488349608        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x7fffffffe998     140737488349592        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe868` becomes `0x7fffffffe860`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe860`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe860`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 50, line 54: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9a8     140737488349608        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x7fffffffe998     140737488349592        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00007fffffffe998    0x0000000000000000
0x7fffffffe868:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe998    0x00000001ffffe9a8
0x7fffffffe888:    0x0000555555562bd0    0x00007fffffffe8c0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe860` becomes `0x7fffffffe858`. Then the number `0x7fffffffe998` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe858`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe858`, holds `98 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe998`.

#### Step 3 of 50, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9a8     140737488349608        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x7fffffffe998     140737488349592        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `rsp` held `0x7fffffffe858`. The processor calculates 0x7fffffffe858 − 8 = 0x7fffffffe850 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe850`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 50, line 56: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    rdi,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9a8     140737488349608        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x7fffffffe998     140737488349592        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 50, line 57: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    call   0x555555564e30 <Open_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562be3
(gdb) continue
[New LWP 97461]
[New LWP 97462]
[New LWP 97463]
[New LWP 97464]
[New LWP 97465]
[New LWP 97466]
[New LWP 97467]
[New LWP 97468]
[New LWP 97469]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562be3     <main.main_Next>    gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe9a8` and is now `0x71c18690`. `rsi` was `0x7fffffffe998` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`e8 4d 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 50, line 59: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe670     140737488348784        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562be8     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6d0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6d0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6d0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe6d0, 0x7ffff4dbe82f}, v16_int8 = {0xd0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6d0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6d0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe6d0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe6d0}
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x2`. `rdx` was `0x71c18690` and is now `0x0`. `rsi` was `0xbeeb8da01859f727` and is now `0x1`. `rdi` was `0x3c` and is now `0x7fffebd4d3ac`. `r8` was `0x910a2dedab16071a` and is now `0x1`. `r9` was `0x94d049bb133111eb` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe670`. `r11` was `0x206` and is now `0x1`. `rip` was `0x555555562be3` and is now `0x555555562be8`. The instruction is 5 bytes long (`e8 6d 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 50, line 60: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bea     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bea`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 50, line 61: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Next+7>:    je     0x555555562c3c <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bec     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bea` and is now `0x555555562bec`. The instruction is 2 bytes long (`74 50`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 50, line 62: `xor ebx, ebx`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+9>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bee     <main.main_Point>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bee`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 50, line 64: `cvtsi2ss xmm0, ebx`

*load X as a float*

```text
(gdb) x/i $rip
=> 0x555555562bee <main.main_Point>:    cvtsi2ss xmm0,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bf2     <main.main_Point+4>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fff00000000, 0x7ffff4dbe82f}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fff00000000, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fff00000000}
```

- **What:** It makes a float from the whole number 0. The result 0 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562bee` and is now `0x555555562bf2`. The instruction is 4 bytes long (`f3 0f 2a c3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 50, line 65: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562bf2 <main.main_Point+4>:    call   0x555555562d9a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bf7     <main.main_Point+9>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fff00000000, 0x7ffff4dbe82f}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fff00000000, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fff00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562bf2` and is now `0x555555562bf7`. The instruction is 5 bytes long (`e8 a3 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 50, line 66: `mulss xmm0, [High]`

*as a number of pixels*

```text
(gdb) x/i $rip
=> 0x555555562bf7 <main.main_Point+9>:    mulss  xmm0,DWORD PTR [rip+0x17f41c]        # 0x5555556e201b
(gdb) x/4xb 0x5555556e201b
0x5555556e201b:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bff     <main.main_Point+17>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e201b
0x5555556e201b:    0x00    0x00    0xf0    0x42
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fff00000000, 0x7ffff4dbe82f}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fff00000000, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fff00000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e201b`. That is the place that we call `High`. It calculates with the lowest float of each register: 0 × 120 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf7` and is now `0x555555562bff`. The instruction is 8 bytes long (`f3 0f 59 05 1c f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201b` (`High`): `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 13 of 50, line 67: `movss xmm1, [Middle_Y]`

*load the middle*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Point+17>:    movss  xmm1,DWORD PTR [rip+0x17f410]        # 0x5555556e2017
(gdb) x/4xb 0x5555556e2017
0x5555556e2017:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c07     <main.main_Point+25>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2017
0x5555556e2017:    0x00    0x00    0x48    0x43
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2017`. That is the place that we call `Middle_Y`. It copies one float, 4 bytes, from the memory at `[Middle_Y]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bff` and is now `0x555555562c07`. The instruction is 8 bytes long (`f3 0f 10 0d 10 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2017` (`Middle_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 14 of 50, line 68: `subss xmm1, xmm0`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562c07 <main.main_Point+25>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c0b     <main.main_Point+29>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fff00000000, 0x7ffff4dbe82f}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fff00000000, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fff00000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** It calculates with the lowest float of each register: 200 − 0 = 200. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c07` and is now `0x555555562c0b`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 50, line 69: `cvtss2si r12d, xmm1`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Point+29>:    cvtss2si r12d,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0xc8               200                    es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c10     <main.main_Point+34>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** It makes a whole number from the float 200. It rounds to the nearest whole number, and `r12d` becomes 200.
- **Registers:**  `r12` was `0x7fffffffe998` and is now `0xc8`. `rip` was `0x555555562c0b` and is now `0x555555562c10`. The instruction is 5 bytes long (`f3 44 0f 2d e1`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 50, line 70: `mov edi, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Point+34>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c12     <main.main_Point+36>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `0`. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x0`. `rip` was `0x555555562c10` and is now `0x555555562c12`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 50, line 71: `mov esi, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Point+36>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
* rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c15     <main.main_Point+39>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is 200 (in hex `0xc8`). Before, `esi` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xc8`. `rip` was `0x555555562c12` and is now `0x555555562c15`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 50, line 72: `mov edx, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main.main_Point+39>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x4                4                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c1a     <main.main_Point+44>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4`. `rip` was `0x555555562c15` and is now `0x555555562c1a`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 50, line 73: `mov ecx, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Point+44>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
* rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c1f     <main.main_Point+49>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x4`. `rip` was `0x555555562c1a` and is now `0x555555562c1f`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 50, line 74: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c1f <main.main_Point+49>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c25     <main.main_Point+55>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562c1f` and is now `0x555555562c25`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 50, line 75: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Point+55>:    call   0x55555561b1f0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c2a     <main.main_Point+60>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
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
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4348, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4348, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x43480000, 0x0, 0x0}, v2_double = {0x4348000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x48, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4348, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x43480000, 0x0, 0x0}, v2_int64 = {0x4348000000000000, 0x0}, uint128 = 0x4348000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x434c, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v8_half = {0x0, 0x434c, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_float = {0x434c0000, 0x40800000, 0x40800000, 0x40800000}, v2_double = {0x40800000434c0000, 0x4080000040800000}, v16_int8 = {0x0, 0x0, 0x4c, 0x43, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40}, v8_int16 = {0x0, 0x434c, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_int32 = {0x434c0000, 0x40800000, 0x40800000, 0x40800000}, v2_int64 = {0x40800000434c0000, 0x4080000040800000}, uint128 = 0x408000004080000040800000434c0000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0x4` and is now `0x555558043450`. `rsi` was `0xc8` and is now `0x555558043450`. `rdi` was `0x0` and is now `0x555555905e68`. `r8` was `0xff88ff39` and is now `0x5555580a4d10`. `rip` was `0x555555562c25` and is now `0x555555562c2a`. The instruction is 5 bytes long (`e8 c6 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 50, line 76: `add ebx, 2`

*two pixels to the right*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Point+60>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c2d     <main.main_Point+63>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `ebx` held `0`. The processor calculates 0 + 2 = 2 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0x2`. `rip` was `0x555555562c2a` and is now `0x555555562c2d`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 50, line 77: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Point+63>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c33     <main.main_Point+69>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 640 (in hex `0x280`). Secretly it subtracts: 2 − 640 = -638. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c33`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 50, line 78: `jb .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c33 <main.main_Point+69>:    jb     0x555555562bee <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bee     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c33` and is now `0x555555562bee`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 50, line 64: `cvtsi2ss xmm0, ebx`

*load X as a float*

```text
(gdb) x/i $rip
=> 0x555555562bee <main.main_Point>:    cvtsi2ss xmm0,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bf2     <main.main_Point+4>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
```

- **What:** It makes a float from the whole number 2. The result 2 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562bee` and is now `0x555555562bf2`. The instruction is 4 bytes long (`f3 0f 2a c3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 50, line 65: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562bf2 <main.main_Point+4>:    call   0x555555562d9a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bf7     <main.main_Point+9>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf2c6, 0x3d0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2c6, 0x3d0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3d0ef2c6, 0x0, 0x0, 0x0}, v2_double = {0x3d0ef2c6, 0x0}, v16_int8 = {0xc6, 0xf2, 0xe, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0xf2c6, 0x3d0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3d0ef2c6, 0x0, 0x0, 0x0}, v2_int64 = {0x3d0ef2c6, 0x0}, uint128 = 0x3d0ef2c6}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf2b1, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2b1, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7ff2b1, 0x0, 0x0, 0x0}, v2_double = {0x3f7ff2b1, 0x0}, v16_int8 = {0xb1, 0xf2, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf2b1, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7ff2b1, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7ff2b1, 0x0}, uint128 = 0x3f7ff2b1}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb50f, 0x3a9f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb50f, 0x3a9f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3a9fb50f, 0x0, 0x0, 0x0}, v2_double = {0x3a9fb50f, 0x0}, v16_int8 = {0xf, 0xb5, 0x9f, 0x3a, 0x0 <repeats 12 times>}, v8_int16 = {0xb50f, 0x3a9f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3a9fb50f, 0x0, 0x0, 0x0}, v2_int64 = {0x3a9fb50f, 0x0}, uint128 = 0x3a9fb50f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.0348995. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562bf2` and is now `0x555555562bf7`. The instruction is 5 bytes long (`e8 a3 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 50, line 66: `mulss xmm0, [High]`

*as a number of pixels*

```text
(gdb) x/i $rip
=> 0x555555562bf7 <main.main_Point+9>:    mulss  xmm0,DWORD PTR [rip+0x17f41c]        # 0x5555556e201b
(gdb) x/4xb 0x5555556e201b
0x5555556e201b:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bff     <main.main_Point+17>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e201b
0x5555556e201b:    0x00    0x00    0xf0    0x42
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4086039a, 0x0, 0x0, 0x0}, v2_double = {0x4086039a, 0x0}, v16_int8 = {0x9a, 0x3, 0x86, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4086039a, 0x0, 0x0, 0x0}, v2_int64 = {0x4086039a, 0x0}, uint128 = 0x4086039a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e201b`. That is the place that we call `High`. It calculates with the lowest float of each register: 0.0348995 × 120 = 4.18794. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf7` and is now `0x555555562bff`. The instruction is 8 bytes long (`f3 0f 59 05 1c f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201b` (`High`): `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 28 of 50, line 67: `movss xmm1, [Middle_Y]`

*load the middle*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Point+17>:    movss  xmm1,DWORD PTR [rip+0x17f410]        # 0x5555556e2017
(gdb) x/4xb 0x5555556e2017
0x5555556e2017:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c07     <main.main_Point+25>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2017
0x5555556e2017:    0x00    0x00    0x48    0x43
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2017`. That is the place that we call `Middle_Y`. It copies one float, 4 bytes, from the memory at `[Middle_Y]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bff` and is now `0x555555562c07`. The instruction is 8 bytes long (`f3 0f 10 0d 10 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2017` (`Middle_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 29 of 50, line 68: `subss xmm1, xmm0`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562c07 <main.main_Point+25>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc8               200                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c0b     <main.main_Point+29>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4086039a, 0x0, 0x0, 0x0}, v2_double = {0x4086039a, 0x0}, v16_int8 = {0x9a, 0x3, 0x86, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4086039a, 0x0, 0x0, 0x0}, v2_int64 = {0x4086039a, 0x0}, uint128 = 0x4086039a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4343cfe3, 0x0, 0x0, 0x0}, v2_double = {0x4343cfe3, 0x0}, v16_int8 = {0xe3, 0xcf, 0x43, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4343cfe3, 0x0, 0x0, 0x0}, v2_int64 = {0x4343cfe3, 0x0}, uint128 = 0x4343cfe3}
```

- **What:** It calculates with the lowest float of each register: 200 − 4.18794 = 195.8121. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c07` and is now `0x555555562c0b`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 50, line 69: `cvtss2si r12d, xmm1`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Point+29>:    cvtss2si r12d,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664       * r12 0xc4               196                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c10     <main.main_Point+34>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4343cfe3, 0x0, 0x0, 0x0}, v2_double = {0x4343cfe3, 0x0}, v16_int8 = {0xe3, 0xcf, 0x43, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4343cfe3, 0x0, 0x0, 0x0}, v2_int64 = {0x4343cfe3, 0x0}, uint128 = 0x4343cfe3}
```

- **What:** It makes a whole number from the float 195.8121. It rounds to the nearest whole number, and `r12d` becomes 196.
- **Registers:**  `r12` was `0xc8` and is now `0xc4`. `rip` was `0x555555562c0b` and is now `0x555555562c10`. The instruction is 5 bytes long (`f3 44 0f 2d e1`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 50, line 70: `mov edi, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Point+34>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc4               196                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c12     <main.main_Point+36>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `2`. Before, `edi` held `0x55905e68`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555905e68` and is now `0x2`. `rip` was `0x555555562c10` and is now `0x555555562c12`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 50, line 71: `mov esi, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Point+36>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc4               196                    es     0x0                0
* rsi 0xc4               196                    r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c15     <main.main_Point+39>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is 196 (in hex `0xc4`). Before, `esi` held `0x58043450`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555558043450` and is now `0xc4`. `rip` was `0x555555562c12` and is now `0x555555562c15`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 50, line 72: `mov edx, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main.main_Point+39>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x4                4                      r12 0xc4               196                    es     0x0                0
  rsi 0xc4               196                    r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c1a     <main.main_Point+44>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `0x58043450`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043450` and is now `0x4`. `rip` was `0x555555562c15` and is now `0x555555562c1a`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 50, line 73: `mov ecx, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Point+44>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
* rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0xc4               196                    es     0x0                0
  rsi 0xc4               196                    r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c1f     <main.main_Point+49>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x4`. `rip` was `0x555555562c1a` and is now `0x555555562c1f`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 50, line 74: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562c1f <main.main_Point+49>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0xc4               196                    es     0x0                0
  rsi 0xc4               196                    r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c25     <main.main_Point+55>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x580a4d10`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4d10` and is now `0xff88ff39`. `rip` was `0x555555562c1f` and is now `0x555555562c25`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 50, line 75: `call DrawRectangle wrt ..plt`

*draw the point*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Point+55>:    call   0x55555561b1f0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043450     93825037251664         r12 0xc4               196                    es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c2a     <main.main_Point+60>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4344, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4344, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43440000, 0x0, 0x0, 0x0}, v2_double = {0x43440000, 0x0}, v16_int8 = {0x0, 0x0, 0x44, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4344, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43440000, 0x0, 0x0, 0x0}, v2_int64 = {0x43440000, 0x0}, uint128 = 0x43440000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x4344, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x4344, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x43440000, 0x0, 0x0}, v2_double = {0x4344000040000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x44, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4000, 0x0, 0x4344, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x43440000, 0x0, 0x0}, v2_int64 = {0x4344000040000000, 0x0}, uint128 = 0x4344000040000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v8_half = {0x0, 0x4348, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_float = {0x43480000, 0x40800000, 0x40800000, 0x40800000}, v2_double = {0x4080000043480000, 0x4080000040800000}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40}, v8_int16 = {0x0, 0x4348, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_int32 = {0x43480000, 0x40800000, 0x40800000, 0x40800000}, v2_int64 = {0x4080000043480000, 0x4080000040800000}, uint128 = 0x40800000408000004080000043480000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0x4` and is now `0x555558043450`. `rsi` was `0xc4` and is now `0x555558043450`. `rdi` was `0x2` and is now `0x555555905e68`. `r8` was `0xff88ff39` and is now `0x5555580a4d10`. `rip` was `0x555555562c25` and is now `0x555555562c2a`. The instruction is 5 bytes long (`e8 c6 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 50, line 76: `add ebx, 2`

*two pixels to the right*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Point+60>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x4                4                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc4               196                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c2d     <main.main_Point+63>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `ebx` held `2`. The processor calculates 2 + 2 = 4 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x2` and is now `0x4`. `rip` was `0x555555562c2a` and is now `0x555555562c2d`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 50, line 77: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Point+63>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc4               196                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c33     <main.main_Point+69>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number 640 (in hex `0x280`). Secretly it subtracts: 4 − 640 = -636. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c33`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 50, line 78: `jb .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c33 <main.main_Point+69>:    jb     0x555555562bee <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x7fffffffe670     140737488348784        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0xc4               196                    es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e68     93824996105832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bee     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c33` and is now `0x555555562bee`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+101
(gdb) continue
```

#### Step 40 of 50, line 79: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Point+71>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x17caf            97455                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x13f              319                    es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c3a     <main.main_Point+76>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xdc5e, 0x7550, 0xd90b, 0x4069, 0xaa7a, 0xb06, 0xdbce, 0x4069}, v8_half = {0xdc5e, 0x7550, 0xd90b, 0x4069, 0xaa7a, 0xb06, 0xdbce, 0x4069}, v4_float = {0x7550dc5e, 0x4069d90b, 0xb06aa7a, 0x4069dbce}, v2_double = {0x4069d90b7550dc5e, 0x4069dbce0b06aa7a}, v16_int8 = {0x5e, 0xdc, 0x50, 0x75, 0xb, 0xd9, 0x69, 0x40, 0x7a, 0xaa, 0x6, 0xb, 0xce, 0xdb, 0x69, 0x40}, v8_int16 = {0xdc5e, 0x7550, 0xd90b, 0x4069, 0xaa7a, 0xb06, 0xdbce, 0x4069}, v4_int32 = {0x7550dc5e, 0x4069d90b, 0xb06aa7a, 0x4069dbce}, v2_int64 = {0x4069d90b7550dc5e, 0x4069dbce0b06aa7a}, uint128 = 0x4069dbce0b06aa7a4069d90b7550dc5e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xaa7a, 0xb06, 0xdbce, 0x4069, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaa7a, 0xb06, 0xdbce, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xb06aa7a, 0x4069dbce, 0x0, 0x0}, v2_double = {0x4069dbce0b06aa7a, 0x0}, v16_int8 = {0x7a, 0xaa, 0x6, 0xb, 0xce, 0xdb, 0x69, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xaa7a, 0xb06, 0xdbce, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xb06aa7a, 0x4069dbce, 0x0, 0x0}, v2_int64 = {0x4069dbce0b06aa7a, 0x0}, uint128 = 0x4069dbce0b06aa7a}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1a30, 0xa302, 0x3021, 0xda, 0x4d1c, 0xa303, 0x3021, 0x21a}, v8_half = {0x1a30, 0xa302, 0x3021, 0xda, 0x4d1c, 0xa303, 0x3021, 0x21a}, v4_float = {0xa3021a30, 0xda3021, 0xa3034d1c, 0x21a3021}, v2_double = {0xda3021a3021a30, 0x21a3021a3034d1c}, v16_int8 = {0x30, 0x1a, 0x2, 0xa3, 0x21, 0x30, 0xda, 0x0, 0x1c, 0x4d, 0x3, 0xa3, 0x21, 0x30, 0x1a, 0x2}, v8_int16 = {0x1a30, 0xa302, 0x3021, 0xda, 0x4d1c, 0xa303, 0x3021, 0x21a}, v4_int32 = {0xa3021a30, 0xda3021, 0xa3034d1c, 0x21a3021}, v2_int64 = {0xda3021a3021a30, 0x21a3021a3034d1c}, uint128 = 0x21a3021a3034d1c00da3021a3021a30}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x439, 0x4746, 0x4700, 0xf7d3, 0x868, 0x868c, 0x68c0, 0x8c08}, v8_half = {0x439, 0x4746, 0x4700, 0xf7d3, 0x868, 0x868c, 0x68c0, 0x8c08}, v4_float = {0x47460439, 0xf7d34700, 0x868c0868, 0x8c0868c0}, v2_double = {0xf7d3470047460439, 0x8c0868c0868c0868}, v16_int8 = {0x39, 0x4, 0x46, 0x47, 0x0, 0x47, 0xd3, 0xf7, 0x68, 0x8, 0x8c, 0x86, 0xc0, 0x68, 0x8, 0x8c}, v8_int16 = {0x439, 0x4746, 0x4700, 0xf7d3, 0x868, 0x868c, 0x68c0, 0x8c08}, v4_int32 = {0x47460439, 0xf7d34700, 0x868c0868, 0x8c0868c0}, v2_int64 = {0xf7d3470047460439, 0x8c0868c0868c0868}, uint128 = 0x8c0868c0868c0868f7d3470047460439}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xda30, 0x1c00, 0x34d, 0x21a3, 0x1a30, 0xa302, 0x3021, 0x21a}, v8_half = {0xda30, 0x1c00, 0x34d, 0x21a3, 0x1a30, 0xa302, 0x3021, 0x21a}, v4_float = {0x1c00da30, 0x21a3034d, 0xa3021a30, 0x21a3021}, v2_double = {0x21a3034d1c00da30, 0x21a3021a3021a30}, v16_int8 = {0x30, 0xda, 0x0, 0x1c, 0x4d, 0x3, 0xa3, 0x21, 0x30, 0x1a, 0x2, 0xa3, 0x21, 0x30, 0x1a, 0x2}, v8_int16 = {0xda30, 0x1c00, 0x34d, 0x21a3, 0x1a30, 0xa302, 0x3021, 0x21a}, v4_int32 = {0x1c00da30, 0x21a3034d, 0xa3021a30, 0x21a3021}, v2_int64 = {0x21a3034d1c00da30, 0x21a3021a3021a30}, uint128 = 0x21a3021a3021a3021a3034d1c00da30}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xfffe, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xfffe, 0x0, 0x0}, v4_float = {0x0, 0x0, 0xfffe0000, 0x0}, v2_double = {0x0, 0xfffe0000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfe, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xfffe, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0xfffe0000, 0x0}, v2_int64 = {0x0, 0xfffe0000}, uint128 = 0xfffe00000000000000000000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x27d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x27d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x27d0000, 0x0, 0x0, 0x0}, v2_double = {0x27d0000, 0x0}, v16_int8 = {0x0, 0x0, 0x7d, 0x2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x27d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x27d0000, 0x0, 0x0, 0x0}, v2_int64 = {0x27d0000, 0x0}, uint128 = 0x27d0000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7d80, 0x2}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7d80, 0x2}, v4_float = {0x0, 0x0, 0x0, 0x27d80}, v2_double = {0x0, 0x27d8000000000}, v16_int8 = {0x0 <repeats 12 times>, 0x80, 0x7d, 0x2, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7d80, 0x2}, v4_int32 = {0x0, 0x0, 0x0, 0x27d80}, v2_int64 = {0x0, 0x27d8000000000}, uint128 = 0x27d80000000000000000000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x17caf`. `rdx` was `0x555558043450` and is now `0x1`. `rsi` was `0x555558043450` and is now `0x0`. `rdi` was `0x555555905e68` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d10` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe670` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`e8 5a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 50, line 80: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c3a <main.main_Point+76>:    jmp    0x555555562be3 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x17caf            97455                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x13f              319                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562be3     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c3a` and is now `0x555555562be3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 50, line 59: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562be3 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                  * r10 0x2                2                      ss     0x2b               43
  rcx 0x17caf            97455                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x13f              319                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562be8     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562be3` and is now `0x555555562be8`. The instruction is 5 bytes long (`e8 6d 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 50, line 60: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x2                2                      ss     0x2b               43
  rcx 0x17caf            97455                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x13f              319                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562bea     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bea`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 50, line 61: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Next+7>:    je     0x555555562c3c <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x2                2                      ss     0x2b               43
  rcx 0x17caf            97455                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x13f              319                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c3c     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562bea` and is now `0x555555562c3c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 50, line 82: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c3c <main.main_Close>:    call   0x555555564ea2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c41
(gdb) continue
[LWP 97468 exited]
[LWP 97466 exited]
[LWP 97465 exited]
[LWP 97467 exited]
[LWP 97461 exited]
[LWP 97462 exited]
[LWP 97463 exited]
[LWP 97464 exited]
[LWP 97469 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a20     93824996248096         r12 0x13f              319                    es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c41     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe62c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe62c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe62c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe62c, 0x0}, v16_int8 = {0x2c, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe62c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe62c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe62c, 0x0}, uint128 = 0x7fffffffe62c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v8_half = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v4_float = {0x55975990, 0x5555, 0x55975e80, 0x5555}, v2_double = {0x555555975990, 0x555555975e80}, v16_int8 = {0x90, 0x59, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x80, 0x5e, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55975990, 0x5555, 0x55975e80, 0x5555}, v2_int64 = {0x555555975990, 0x555555975e80}, uint128 = 0x555555975e800000555555975990}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555976370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x63, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555976370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555976370}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v8_half = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_float = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_double = {0x555555970e60, 0x555555977110}, v16_int8 = {0x60, 0xe, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x71, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_int64 = {0x555555970e60, 0x555555977110}, uint128 = 0x5555559771100000555555970e60}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v8_half = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_float = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_double = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, v16_int8 = {0x10, 0x6c, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0xa0, 0xdd, 0xff, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_int32 = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_int64 = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, uint128 = 0x7ffff7ffdda000007ffff7fb6c10}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v8_half = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v4_float = {0x55977660, 0x5555, 0x55977cc0, 0x5555}, v2_double = {0x555555977660, 0x555555977cc0}, v16_int8 = {0x60, 0x76, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x7c, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55977660, 0x5555, 0x55977cc0, 0x5555}, v2_int64 = {0x555555977660, 0x555555977cc0}, uint128 = 0x555555977cc00000555555977660}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v8_half = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_float = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_double = {0x555555970e60, 0x555555977110}, v16_int8 = {0x60, 0xe, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x71, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_int64 = {0x555555970e60, 0x555555977110}, uint128 = 0x5555559771100000555555970e60}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555976370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x63, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555976370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555976370}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x17caf` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a20`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c3c` and is now `0x555555562c41`. The instruction is 5 bytes long (`e8 61 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 50, line 84: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c41 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096         r12 0x13f              319                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x555555562c43     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000020fa1    0x00007fffffffe998
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c41` and is now `0x555555562c43`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 50, line 85: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096         r12 0x13f              319                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x555555562c47     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00007fffffffe998    0x0000000000000000
0x7fffffffe868:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe998    0x00000001ffffe9a8
0x7fffffffe888:    0x0000555555562bd0    0x00007fffffffe8c0
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `rsp` held `0x7fffffffe850`. The processor calculates 0x7fffffffe850 + 8 = 0x7fffffffe858 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe850` and is now `0x7fffffffe858`. `rip` was `0x555555562c43` and is now `0x555555562c47`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 50, line 86: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096       * r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c49     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe998`. Then `rsp` becomes 8 larger: `0x7fffffffe858` becomes `0x7fffffffe860`.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe860`. `r12` was `0x13f` and is now `0x7fffffffe998`. `rip` was `0x555555562c47` and is now `0x555555562c49`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe858`. There stood `98 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 50, line 87: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096         r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555562c4a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe998    0x00000001ffffe9a8
0x7fffffffe888:    0x0000555555562bd0    0x00007fffffffe8c0
0x7fffffffe898:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe860` becomes `0x7fffffffe868`.
- **Registers:**  `rbx` was `0x280` and is now `0x0`. `rsp` was `0x7fffffffe860` and is now `0x7fffffffe868`. `rip` was `0x555555562c49` and is now `0x555555562c4a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe860`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 50, line 88: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a20     93824996248096         r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
0x7fffffffe8a0:    0x0000000000000000    0x3de3571a19be50c3
(gdb) x/15xb 0x5555556e2010
0x5555556e2010:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x5555556e2018:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `rip` was `0x555555562c4a` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `table.asm`: the source code

```nasm
;
; FILE: table.asm
;
; DESCRIPTION:
; Shows sine and cosine of some angles.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cosine                                                   ; calculates the cosine of an angle
extern printf                                                   ; writes text on the screen
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%5.0f %8.4f %8.4f", 10, 0                          ; angle, sine and cosine
Angles:
  dd        0.0, 30.0, 45.0, 60.0, 90.0                         ; degrees up to a quarter turn
  dd        135.0, 180.0, 270.0, 360.0                          ; and the rest of the circle
Angles_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Now:
  resd      1                                                   ; angle of this line
Up:
  resd      1                                                   ; its sine
Across:
  resd      1                                                   ; its cosine

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Prints a table of sine and cosine.
;
; @details The functions are our own.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Angles]                                       ; begin with the first angle
.main_Next:
  mov       eax, [rbx]                                          ; load the angle
  mov       [Now], eax                                          ; keep it
  movss     xmm0, [rbx]                                         ; load the angle
  call      Sine                                                ; its sine
  movss     [Up], xmm0                                          ; keep it
  movss     xmm0, [rbx]                                         ; load the angle
  call      Cosine                                              ; its cosine
  movss     [Across], xmm0                                      ; keep it
  lea       rdi, [Form]                                         ; load address of the line
  cvtss2sd  xmm0, [Now]                                         ; printf wants 64 bits
  cvtss2sd  xmm1, [Up]                                          ; printf wants 64 bits
  cvtss2sd  xmm2, [Across]                                      ; printf wants 64 bits
  mov       eax, 3                                              ; numbers with a point
  call      printf wrt ..plt                                    ; show the line
  add       rbx, 4                                              ; go to the next angle
  lea       rax, [Angles_End]                                   ; load address behind the last one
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
| 16       | `extern Cosine`                                           | `Cosine` is not in this file. The linker finds it in another file. |
| 17       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `extern Sine`                                             | `Sine` is not in this file. The linker finds it in another file. |
| 20       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 28       | `db "%5.0f %8.4f %8.4f", 10, 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Angles:`                                                 | A name for the memory that follows. In the code, `Angles` is the address of its first byte, and `[Angles]` is what lies there. |
| 30       | `dd 0.0, 30.0, 45.0, 60.0, 90.0`                          | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 31       | `dd 135.0, 180.0, 270.0, 360.0`                           | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 32       | `Angles_End:`                                             | A name for the memory that follows. In the code, `Angles_End` is the address of its first byte, and `[Angles_End]` is what lies there. |
| 38       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 39       | `Now:`                                                    | A name for the memory that follows. In the code, `Now` is the address of its first byte, and `[Now]` is what lies there. |
| 40       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 41       | `Up:`                                                     | A name for the memory that follows. In the code, `Up` is the address of its first byte, and `[Up]` is what lies there. |
| 42       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 43       | `Across:`                                                 | A name for the memory that follows. In the code, `Across` is the address of its first byte, and `[Across]` is what lies there. |
| 44       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 50       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                                                   | The function `main` begins here. What it does: Prints a table of sine and cosine. |
| 61       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `lea rbx, [Angles]`                                       | It works out the address of `Angles` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 65       | `mov eax, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 66       | `mov [Now], eax`                                          | It copies the number in `eax` into the memory at the place that is called `Now` (4 bytes). The old number there is gone. No flag changes. |
| 67       | `movss xmm0, [rbx]`                                       | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 68       | `call Sine`                                               | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 69       | `movss [Up], xmm0`                                        | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Up`. No flag changes. |
| 70       | `movss xmm0, [rbx]`                                       | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 71       | `call Cosine`                                             | It calls the function `Cosine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Cosine`. When `Cosine` is done, its `ret` comes back to the next line. What `Cosine` does: Calculates the cosine of an angle. |
| 72       | `movss [Across], xmm0`                                    | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Across`. No flag changes. |
| 73       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `cvtss2sd xmm0, [Now]`                                    | It makes a double from the float: it takes the number in memory at the place that is called `Now` and puts the result into `xmm0`. No flag changes. |
| 75       | `cvtss2sd xmm1, [Up]`                                     | It makes a double from the float: it takes the number in memory at the place that is called `Up` and puts the result into `xmm1`. No flag changes. |
| 76       | `cvtss2sd xmm2, [Across]`                                 | It makes a double from the float: it takes the number in memory at the place that is called `Across` and puts the result into `xmm2`. No flag changes. |
| 77       | `mov eax, 3`                                              | It puts the number 3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 78       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 79       | `add rbx, 4`                                              | It adds the number 4 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 80       | `lea rax, [Angles_End]`                                   | It works out the address of `Angles_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 82       | `jb .main_Next`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 83       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 84       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 85       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 86       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 92       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `table` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK072
$ ../engine/build.sh table
Built: table
$ gdb -q ./table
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
$ ./step.sh 72 table
```

#### Step 1 of 167, line 62: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe898` becomes `0x7fffffffe890`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe890`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe890`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 167, line 63: `lea rbx, [Angles]`

*begin with the first angle*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    lea    rbx,[rip+0x17f44b]        # 0x5555556e2023
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
* rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2023` goes into `rbx`. This is the address of `Angles`.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e2023`. `rip` was `0x555555562bd1` and is now `0x555555562bd8`. The instruction is 7 bytes long (`48 8d 1d 4b f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 167, line 65: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bda     <main.main_Next+2>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2023`. That is the address: `0x5555556e2023`. That is the place that we call `Angles`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0`. Before, `eax` held `0xf7c19de8`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x0`. `rip` was `0x555555562bd8` and is now `0x555555562bda`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2023` (`Angles`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 4 of 167, line 66: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562bda <main.main_Next+2>:    mov    DWORD PTR [rip+0x1843f4],eax        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562bda` and is now `0x555555562be0`. The instruction is 6 bytes long (`89 05 f4 43 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd4`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 5 of 167, line 67: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be4     <main.main_Next+12>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2023`. That is the address: `0x5555556e2023`. That is the place that we call `Angles`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2023` (`Angles`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 6 of 167, line 68: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Next+12>:    call   0x555555562d8a <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be9     <main.main_Next+17>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 a1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 167, line 69: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+17>:    movss  DWORD PTR [rip+0x1843e7],xmm0        # 0x5555556e6fd8
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6fd8
0x5555556e6fd8:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.
- **Registers:**  `rip` was `0x555555562be9` and is now `0x555555562bf1`. The instruction is 8 bytes long (`f3 0f 11 05 e7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd8`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 8 of 167, line 70: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf5     <main.main_Next+29>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2023
0x5555556e2023:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2023`. That is the address: `0x5555556e2023`. That is the place that we call `Angles`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf5`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2023` (`Angles`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 9 of 167, line 71: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+29>:    call   0x555555562d80 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2023     93824993861667         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bfa     <main.main_Next+34>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/55xb 0x5555556e2010
0x5555556e2010:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x5555556e2018:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x5555556e2020:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e2028:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x5555556e2030:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x5555556e2038:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x5555556e2040:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 9 of the 167 steps of `table`.** You find all of them in the extra book [51-angles.pdf](../textbook/steps/51-angles.pdf).

The other steps follow in [Week 73a](../WEEK073/WEEK073a.md).

---

## More Programs

The extra book [51-angles.pdf](../textbook/steps/51-angles.pdf) shows the steps of the other programs of this chapter, too: `broken` (52), `fixed` (50), `hand` (65), `radar` (89), `spiral` (72), `walker` (122).

[Back to Week 72](WEEK072.md)
