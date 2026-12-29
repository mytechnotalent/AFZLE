# Week 75a: Every Line and Every Step in GDB

This is the second notebook of [Week 75](WEEK075.md), *Projection: Why Far Things Are Small*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `points.asm`: the source code

```nasm
;
; FILE: points.asm
;
; DESCRIPTION:
; Shows how far things get small on the screen.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen
extern To_Screen                                                ; finds the point on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "depth %5.0f   x %6.1f   y %6.1f", 10, 0            ; one line
To_The_Right:
  dd        50.0                                                ; units to the right
Up:
  dd        50.0                                                ; units to the top
Depths:
  dd        50.0, 100.0, 200.0                                  ; units to the front
  dd        400.0, 800.0, 100000.0                              ; and much farther
Depths_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Found_X:
  resd      1                                                   ; X on the screen
Found_Y:
  resd      1                                                   ; Y on the screen

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves one point farther and farther away.
;
; @details It comes nearer to the middle, 320 and 200.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Depths]                                       ; begin with the first depth
.main_Next:
  movss     xmm0, [To_The_Right]                                ; load the way to the right
  movss     xmm1, [Up]                                          ; load the way to the top
  movss     xmm2, [rbx]                                         ; load the way to the front
  call      To_Screen                                           ; where is it on the screen?
  movss     [Found_X], xmm0                                     ; keep X
  movss     [Found_Y], xmm1                                     ; keep Y
  lea       rdi, [Form]                                         ; load address of the line
  cvtss2sd  xmm0, [rbx]                                         ; printf wants 64 bits
  cvtss2sd  xmm1, [Found_X]                                     ; printf wants 64 bits
  cvtss2sd  xmm2, [Found_Y]                                     ; printf wants 64 bits
  mov       eax, 3                                              ; numbers with a point
  call      printf wrt ..plt                                    ; show the line
  add       rbx, 4                                              ; go to the next depth
  lea       rax, [Depths_End]                                   ; load address behind the last one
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
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern To_Screen`                                        | `To_Screen` is not in this file. The linker finds it in another file. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 27       | `db "depth %5.0f x %6.1f y %6.1f", 10, 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 28       | `To_The_Right:`                                           | A name for the memory that follows. In the code, `To_The_Right` is the address of its first byte, and `[To_The_Right]` is what lies there. |
| 29       | `dd 50.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `Up:`                                                     | A name for the memory that follows. In the code, `Up` is the address of its first byte, and `[Up]` is what lies there. |
| 31       | `dd 50.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 32       | `Depths:`                                                 | A name for the memory that follows. In the code, `Depths` is the address of its first byte, and `[Depths]` is what lies there. |
| 33       | `dd 50.0, 100.0, 200.0`                                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 34       | `dd 400.0, 800.0, 100000.0`                               | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 35       | `Depths_End:`                                             | A name for the memory that follows. In the code, `Depths_End` is the address of its first byte, and `[Depths_End]` is what lies there. |
| 41       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 42       | `Found_X:`                                                | A name for the memory that follows. In the code, `Found_X` is the address of its first byte, and `[Found_X]` is what lies there. |
| 43       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 44       | `Found_Y:`                                                | A name for the memory that follows. In the code, `Found_Y` is the address of its first byte, and `[Found_Y]` is what lies there. |
| 45       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 51       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 61       | `main:`                                                   | The function `main` begins here. What it does: Moves one point farther and farther away. |
| 62       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 63       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 64       | `lea rbx, [Depths]`                                       | It works out the address of `Depths` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 66       | `movss xmm0, [To_The_Right]`                              | It reads a float (4 bytes) from the memory at the place that is called `To_The_Right` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 67       | `movss xmm1, [Up]`                                        | It reads a float (4 bytes) from the memory at the place that is called `Up` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 68       | `movss xmm2, [rbx]`                                       | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 69       | `call To_Screen`                                          | It calls the function `To_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `To_Screen`. When `To_Screen` is done, its `ret` comes back to the next line. What `To_Screen` does: Finds the point on the screen. |
| 70       | `movss [Found_X], xmm0`                                   | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Found_X`. No flag changes. |
| 71       | `movss [Found_Y], xmm1`                                   | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Found_Y`. No flag changes. |
| 72       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `cvtss2sd xmm0, [rbx]`                                    | It makes a double from the float: it takes the number in memory at the address in `rbx` and puts the result into `xmm0`. No flag changes. |
| 74       | `cvtss2sd xmm1, [Found_X]`                                | It makes a double from the float: it takes the number in memory at the place that is called `Found_X` and puts the result into `xmm1`. No flag changes. |
| 75       | `cvtss2sd xmm2, [Found_Y]`                                | It makes a double from the float: it takes the number in memory at the place that is called `Found_Y` and puts the result into `xmm2`. No flag changes. |
| 76       | `mov eax, 3`                                              | It puts the number 3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 77       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 78       | `add rbx, 4`                                              | It adds the number 4 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 79       | `lea rax, [Depths_End]`                                   | It works out the address of `Depths_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 81       | `jb .main_Next`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 82       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 83       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 84       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 85       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 91       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `points` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK075
$ ../engine/build.sh points
Built: points
$ gdb -q ./points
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
$ ./step.sh 75 points
```

#### Step 1 of 101, line 63: `push rbx`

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
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe898` becomes `0x7fffffffe890`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe890`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe890`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 101, line 64: `lea rbx, [Depths]`

*begin with the first depth*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    lea    rbx,[rip+0x17f461]        # 0x5555556e2039
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
* rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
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
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2039` goes into `rbx`. This is the address of `Depths`.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e2039`. `rip` was `0x555555562bd1` and is now `0x555555562bd8`. The instruction is 7 bytes long (`48 8d 1d 61 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 101, line 66: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x17f451]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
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
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 10 05 51 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 4 of 101, line 67: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x17f44d]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be8     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be8`. The instruction is 8 bytes long (`f3 0f 10 0d 4d f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 5 of 101, line 68: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2039
0x5555556e2039:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bec     <main.main_Next+20>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2039
0x5555556e2039:    0x00    0x00    0x48    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2039`. That is the address: `0x5555556e2039`. That is the place that we call `Depths`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bec`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2039` (`Depths`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 6 of 101, line 69: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+20>:    call   0x555555565cf3 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44200000, 0x0, 0x0, 0x0}, v2_double = {0x44200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44200000, 0x0, 0x0, 0x0}, v2_int64 = {0x44200000, 0x0}, uint128 = 0x44200000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2f00000, 0x0, 0x0, 0x0}, v2_double = {0xc2f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2f00000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2f00000, 0x0}, uint128 = 0xc2f00000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x40cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x40cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40cccccd, 0x0, 0x0, 0x0}, v2_double = {0x40cccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x40cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40cccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x40cccccd, 0x0}, uint128 = 0x40cccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2f00000, 0x0, 0x0, 0x0}, v2_double = {0xc2f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2f00000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2f00000, 0x0}, uint128 = 0xc2f00000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 640. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf1`. The instruction is 5 bytes long (`e8 02 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 101, line 70: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  DWORD PTR [rip+0x1843fb],xmm0        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf9     <main.main_Next+33>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0x20    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44200000, 0x0, 0x0, 0x0}, v2_double = {0x44200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44200000, 0x0, 0x0, 0x0}, v2_int64 = {0x44200000, 0x0}, uint128 = 0x44200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 640.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf9`. The instruction is 8 bytes long (`f3 0f 11 05 fb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff4` were `00 00 00 00` and are now `00 00 20 44`. The lowest byte stands first. As a float that is 640.

#### Step 8 of 101, line 71: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Next+33>:    movss  DWORD PTR [rip+0x1843f7],xmm1        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c01     <main.main_Next+41>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0xf0    0xc2
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2f00000, 0x0, 0x0, 0x0}, v2_double = {0xc2f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2f00000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2f00000, 0x0}, uint128 = 0xc2f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is -120.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562c01`. The instruction is 8 bytes long (`f3 0f 11 0d f7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff8` were `00 00 00 00` and are now `00 00 f0 c2`. The lowest byte stands first. As a float that is -120.

#### Step 9 of 101, line 72: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main.main_Next+41>:    lea    rdi,[rip+0x17f408]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c08     <main.main_Next+48>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562c01` and is now `0x555555562c08`. The instruction is 7 bytes long (`48 8d 3d 08 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 101, line 73: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+48>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2039
0x5555556e2039:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c0c     <main.main_Next+52>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2039
0x5555556e2039:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40490000, 0x0, 0x0}, v2_double = {0x4049000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x49, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40490000, 0x0, 0x0}, v2_int64 = {0x4049000000000000, 0x0}, uint128 = 0x4049000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2039`. That is the address: `0x5555556e2039`. That is the place that we call `Depths`. It makes a double (8 bytes) from the float 50. The result is 50. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0c`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2039` (`Depths`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 11 of 101, line 74: `cvtss2sd xmm1, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Next+52>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843e0]        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0x20    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c14     <main.main_Next+60>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0x20    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40840000, 0x0, 0x0}, v2_double = {0x4084000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x84, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40840000, 0x0, 0x0}, v2_int64 = {0x4084000000000000, 0x0}, uint128 = 0x4084000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It makes a double (8 bytes) from the float 640. The result is 640. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0c` and is now `0x555555562c14`. The instruction is 8 bytes long (`f3 0f 5a 0d e0 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff4`: `00 00 20 44`. The lowest byte stands first. Reading does not change them. As a float that is 640.

#### Step 12 of 101, line 75: `cvtss2sd xmm2, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+60>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843dc]        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0xf0    0xc2
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c1c     <main.main_Next+68>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0xf0    0xc2
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xc05e0000, 0x0, 0x0}, v2_double = {0xc05e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5e, 0xc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xc05e0000, 0x0, 0x0}, v2_int64 = {0xc05e000000000000, 0x0}, uint128 = 0xc05e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It makes a double (8 bytes) from the float -120. The result is -120. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c14` and is now `0x555555562c1c`. The instruction is 8 bytes long (`f3 0f 5a 15 dc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff8`: `00 00 f0 c2`. The lowest byte stands first. Reading does not change them. As a float that is -120.

#### Step 13 of 101, line 76: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Next+68>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2039     93824993861689         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7c19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x3`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 101, line 77: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2039     93824993861689       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
* r8  0x22               34                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6564, 0x7470, 0x2068, 0x2020, 0x3520, 0x2030, 0x2020, 0x2078}, v8_half = {0x6564, 0x7470, 0x2068, 0x2020, 0x3520, 0x2030, 0x2020, 0x2078}, v4_float = {0x74706564, 0x20202068, 0x20303520, 0x20782020}, v2_double = {0x2020206874706564, 0x2078202020303520}, v16_int8 = {0x64, 0x65, 0x70, 0x74, 0x68, 0x20, 0x20, 0x20, 0x20, 0x35, 0x30, 0x20, 0x20, 0x20, 0x78, 0x20}, v8_int16 = {0x6564, 0x7470, 0x2068, 0x2020, 0x3520, 0x2030, 0x2020, 0x2078}, v4_int32 = {0x74706564, 0x20202068, 0x20303520, 0x20782020}, v2_int64 = {0x2020206874706564, 0x2078202020303520}, uint128 = 0x20782020203035202020206874706564}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7470, 0x2068, 0x2020, 0x3520, 0x2030, 0x2020, 0x2078, 0x3620}, v8_half = {0x7470, 0x2068, 0x2020, 0x3520, 0x2030, 0x2020, 0x2078, 0x3620}, v4_float = {0x20687470, 0x35202020, 0x20202030, 0x36202078}, v2_double = {0x3520202020687470, 0x3620207820202030}, v16_int8 = {0x70, 0x74, 0x68, 0x20, 0x20, 0x20, 0x20, 0x35, 0x30, 0x20, 0x20, 0x20, 0x78, 0x20, 0x20, 0x36}, v8_int16 = {0x7470, 0x2068, 0x2020, 0x3520, 0x2030, 0x2020, 0x2078, 0x3620}, v4_int32 = {0x20687470, 0x35202020, 0x20202030, 0x36202078}, v2_int64 = {0x3520202020687470, 0x3620207820202030}, uint128 = 0x36202078202020303520202020687470}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x22`. `rcx` was `0x5555556e0d58` and is now `0x0`. `rdx` was `0x7fffffffe9d8` and is now `0x0`. `rsi` was `0x7fffffffe9c8` and is now `0x7fffffffe6e0`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `r8` was `0x7ffff7c12680` and is now `0x22`. `r9` was `0x7ffff7c13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x7ffff7aa6ee0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`e8 5a 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 101, line 78: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2a     <main.main_Next+82>   gs_base 0x0                0
  r8  0x22               34                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `rbx` held `0x5555556e2039`. The processor calculates 0x5555556e2039 + 4 = 0x5555556e203d and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2039` and is now `0x5555556e203d`. `rip` was `0x555555562c26` and is now `0x555555562c2a`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 101, line 79: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Next+82>:    lea    rax,[rip+0x17f420]        # 0x5555556e2051
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c31     <main.main_Next+89>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2051` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x5555556e2051`. `rip` was `0x555555562c2a` and is now `0x555555562c31`. The instruction is 7 bytes long (`48 8d 05 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 101, line 80: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+89>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c34     <main.main_Next+92>   gs_base 0x0                0
  r8  0x22               34                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e203d`, with `rax`, which holds `0x5555556e2051`. Secretly it subtracts: 0x5555556e203d − 0x5555556e2051 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c31` and is now `0x555555562c34`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 101, line 81: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+92>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c34` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 101, line 66: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x17f451]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 10 05 51 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 20 of 101, line 67: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x17f44d]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be8     <main.main_Next+16>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be8`. The instruction is 8 bytes long (`f3 0f 10 0d 4d f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 21 of 101, line 68: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e203d
0x5555556e203d:    0x00    0x00    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bec     <main.main_Next+20>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e203d
0x5555556e203d:    0x00    0x00    0xc8    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c80000, 0x0, 0x0, 0x0}, v2_double = {0x42c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x42c80000, 0x0}, uint128 = 0x42c80000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e203d`. That is the address: `0x5555556e203d`. That is the place that we call `Depths+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 100. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bec`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e203d` (`Depths+4`): `00 00 c8 42`. The lowest byte stands first. Reading does not change them. As a float that is 100.

#### Step 22 of 101, line 69: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+20>:    call   0x555555565cf3 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x22               34                   * eflags 0x283              [ CF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43f00000, 0x0, 0x0, 0x0}, v2_double = {0x43f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43f00000, 0x0}, uint128 = 0x43f00000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x404c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x404c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x404ccccd, 0x0, 0x0, 0x0}, v2_double = {0x404ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x404c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x404ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x404ccccd, 0x0}, uint128 = 0x404ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 480. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf1`. The instruction is 5 bytes long (`e8 02 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 101, line 70: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  DWORD PTR [rip+0x1843fb],xmm0        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0x20    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf9     <main.main_Next+33>   gs_base 0x0                0
  r8  0x22               34                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xf0    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43f00000, 0x0, 0x0, 0x0}, v2_double = {0x43f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43f00000, 0x0}, uint128 = 0x43f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 480.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf9`. The instruction is 8 bytes long (`f3 0f 11 05 fb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff4` were `00 00 20 44` and are now `00 00 f0 43`. The lowest byte stands first. As a float that is 480.

#### Step 24 of 101, line 71: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Next+33>:    movss  DWORD PTR [rip+0x1843f7],xmm1        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0xf0    0xc2
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c01     <main.main_Next+41>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x20    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 40.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562c01`. The instruction is 8 bytes long (`f3 0f 11 0d f7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff8` were `00 00 f0 c2` and are now `00 00 20 42`. The lowest byte stands first. As a float that is 40.

#### Step 25 of 101, line 72: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main.main_Next+41>:    lea    rdi,[rip+0x17f408]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c08     <main.main_Next+48>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c01` and is now `0x555555562c08`. The instruction is 7 bytes long (`48 8d 3d 08 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 101, line 73: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+48>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e203d
0x5555556e203d:    0x00    0x00    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c0c     <main.main_Next+52>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e203d
0x5555556e203d:    0x00    0x00    0xc8    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40590000, 0x0, 0x0}, v2_double = {0x4059000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x59, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40590000, 0x0, 0x0}, v2_int64 = {0x4059000000000000, 0x0}, uint128 = 0x4059000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e203d`. That is the address: `0x5555556e203d`. That is the place that we call `Depths+4`. It makes a double (8 bytes) from the float 100. The result is 100. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0c`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e203d` (`Depths+4`): `00 00 c8 42`. The lowest byte stands first. Reading does not change them. As a float that is 100.

#### Step 27 of 101, line 74: `cvtss2sd xmm1, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Next+52>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843e0]        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xf0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c14     <main.main_Next+60>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xf0    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x407e0000, 0x0, 0x0}, v2_double = {0x407e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x407e0000, 0x0, 0x0}, v2_int64 = {0x407e000000000000, 0x0}, uint128 = 0x407e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It makes a double (8 bytes) from the float 480. The result is 480. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0c` and is now `0x555555562c14`. The instruction is 8 bytes long (`f3 0f 5a 0d e0 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff4`: `00 00 f0 43`. The lowest byte stands first. Reading does not change them. As a float that is 480.

#### Step 28 of 101, line 75: `cvtss2sd xmm2, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+60>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843dc]        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c1c     <main.main_Next+68>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x20    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40440000, 0x0, 0x0}, v2_double = {0x4044000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x44, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40440000, 0x0, 0x0}, v2_int64 = {0x4044000000000000, 0x0}, uint128 = 0x4044000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It makes a double (8 bytes) from the float 40. The result is 40. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c14` and is now `0x555555562c1c`. The instruction is 8 bytes long (`f3 0f 5a 15 dc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff8`: `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 29 of 101, line 76: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Next+68>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e0     140737488348896        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x22               34                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x556e2051`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2051` and is now `0x3`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 101, line 77: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e203d     93824993861693       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
* r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x22`. `rsi` was `0x7fffffffe6e0` and is now `0x7fffffffe6e1`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `r8` was `0x22` and is now `0x30`. `r9` was `0x0` and is now `0x1`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7c12ac0` and is now `0x1`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`e8 5a 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 101, line 78: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2a     <main.main_Next+82>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `rbx` held `0x5555556e203d`. The processor calculates 0x5555556e203d + 4 = 0x5555556e2041 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e203d` and is now `0x5555556e2041`. `rip` was `0x555555562c26` and is now `0x555555562c2a`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 101, line 79: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Next+82>:    lea    rax,[rip+0x17f420]        # 0x5555556e2051
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c31     <main.main_Next+89>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2051` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x5555556e2051`. `rip` was `0x555555562c2a` and is now `0x555555562c31`. The instruction is 7 bytes long (`48 8d 05 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 101, line 80: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+89>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c34     <main.main_Next+92>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2041`, with `rax`, which holds `0x5555556e2051`. Secretly it subtracts: 0x5555556e2041 − 0x5555556e2051 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c31` and is now `0x555555562c34`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 101, line 81: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+92>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c34` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 101, line 66: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x17f451]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 10 05 51 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 36 of 101, line 67: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x17f44d]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be8     <main.main_Next+16>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be8`. The instruction is 8 bytes long (`f3 0f 10 0d 4d f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 37 of 101, line 68: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2041
0x5555556e2041:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bec     <main.main_Next+20>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2041
0x5555556e2041:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2041`. That is the address: `0x5555556e2041`. That is the place that we call `Depths+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bec`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2041` (`Depths+8`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 38 of 101, line 69: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+20>:    call   0x555555565cf3 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x287              [ CF PF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c80000, 0x0, 0x0, 0x0}, v2_double = {0x43c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c80000, 0x0}, uint128 = 0x43c80000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f00000, 0x0, 0x0, 0x0}, v2_double = {0x42f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42f00000, 0x0}, uint128 = 0x42f00000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3fcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3fcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fcccccd, 0x0, 0x0, 0x0}, v2_double = {0x3fcccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3fcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fcccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3fcccccd, 0x0}, uint128 = 0x3fcccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f00000, 0x0, 0x0, 0x0}, v2_double = {0x42f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42f00000, 0x0}, uint128 = 0x42f00000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 400. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf1`. The instruction is 5 bytes long (`e8 02 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 101, line 70: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  DWORD PTR [rip+0x1843fb],xmm0        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xf0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf9     <main.main_Next+33>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xc8    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c80000, 0x0, 0x0, 0x0}, v2_double = {0x43c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c80000, 0x0}, uint128 = 0x43c80000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 400.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf9`. The instruction is 8 bytes long (`f3 0f 11 05 fb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff4` were `00 00 f0 43` and are now `00 00 c8 43`. The lowest byte stands first. As a float that is 400.

#### Step 40 of 101, line 71: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Next+33>:    movss  DWORD PTR [rip+0x1843f7],xmm1        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c01     <main.main_Next+41>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f00000, 0x0, 0x0, 0x0}, v2_double = {0x42f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42f00000, 0x0}, uint128 = 0x42f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 120.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562c01`. The instruction is 8 bytes long (`f3 0f 11 0d f7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff8` were `00 00 20 42` and are now `00 00 f0 42`. The lowest byte stands first. As a float that is 120.

#### Step 41 of 101, line 72: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main.main_Next+41>:    lea    rdi,[rip+0x17f408]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c08     <main.main_Next+48>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c01` and is now `0x555555562c08`. The instruction is 7 bytes long (`48 8d 3d 08 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 101, line 73: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+48>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2041
0x5555556e2041:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c0c     <main.main_Next+52>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2041
0x5555556e2041:    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40690000, 0x0, 0x0}, v2_double = {0x4069000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x69, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40690000, 0x0, 0x0}, v2_int64 = {0x4069000000000000, 0x0}, uint128 = 0x4069000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2041`. That is the address: `0x5555556e2041`. That is the place that we call `Depths+8`. It makes a double (8 bytes) from the float 200. The result is 200. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0c`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2041` (`Depths+8`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 43 of 101, line 74: `cvtss2sd xmm1, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Next+52>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843e0]        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xc8    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c14     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xc8    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40790000, 0x0, 0x0}, v2_double = {0x4079000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x79, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40790000, 0x0, 0x0}, v2_int64 = {0x4079000000000000, 0x0}, uint128 = 0x4079000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It makes a double (8 bytes) from the float 400. The result is 400. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0c` and is now `0x555555562c14`. The instruction is 8 bytes long (`f3 0f 5a 0d e0 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff4`: `00 00 c8 43`. The lowest byte stands first. Reading does not change them. As a float that is 400.

#### Step 44 of 101, line 75: `cvtss2sd xmm2, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+60>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843dc]        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c1c     <main.main_Next+68>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0xf0    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x405e0000, 0x0, 0x0}, v2_double = {0x405e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x405e0000, 0x0, 0x0}, v2_int64 = {0x405e000000000000, 0x0}, uint128 = 0x405e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It makes a double (8 bytes) from the float 120. The result is 120. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c14` and is now `0x555555562c1c`. The instruction is 8 bytes long (`f3 0f 5a 15 dc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff8`: `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 45 of 101, line 76: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Next+68>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x556e2051`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2051` and is now `0x3`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 101, line 77: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2041     93824993861697       * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x22`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `r10` was `0x1` and is now `0x0`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`e8 5a 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 101, line 78: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2a     <main.main_Next+82>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `rbx` held `0x5555556e2041`. The processor calculates 0x5555556e2041 + 4 = 0x5555556e2045 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2041` and is now `0x5555556e2045`. `rip` was `0x555555562c26` and is now `0x555555562c2a`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 101, line 79: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Next+82>:    lea    rax,[rip+0x17f420]        # 0x5555556e2051
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c31     <main.main_Next+89>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2051` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x5555556e2051`. `rip` was `0x555555562c2a` and is now `0x555555562c31`. The instruction is 7 bytes long (`48 8d 05 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 101, line 80: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+89>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c34     <main.main_Next+92>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2045`, with `rax`, which holds `0x5555556e2051`. Secretly it subtracts: 0x5555556e2045 − 0x5555556e2051 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c31` and is now `0x555555562c34`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 101, line 81: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+92>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c34` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 101, line 66: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x17f451]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 10 05 51 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 52 of 101, line 67: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x17f44d]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be8     <main.main_Next+16>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be8`. The instruction is 8 bytes long (`f3 0f 10 0d 4d f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 53 of 101, line 68: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2045
0x5555556e2045:    0x00    0x00    0xc8    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bec     <main.main_Next+20>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2045
0x5555556e2045:    0x00    0x00    0xc8    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c80000, 0x0, 0x0, 0x0}, v2_double = {0x43c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c80000, 0x0}, uint128 = 0x43c80000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2045`. That is the address: `0x5555556e2045`. That is the place that we call `Depths+12`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 400. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bec`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2045` (`Depths+12`): `00 00 c8 43`. The lowest byte stands first. Reading does not change them. As a float that is 400.

#### Step 54 of 101, line 69: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+20>:    call   0x555555565cf3 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x283              [ CF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43b40000, 0x0, 0x0, 0x0}, v2_double = {0x43b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x43b40000, 0x0}, uint128 = 0x43b40000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43200000, 0x0, 0x0, 0x0}, v2_double = {0x43200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43200000, 0x0, 0x0, 0x0}, v2_int64 = {0x43200000, 0x0}, uint128 = 0x43200000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43200000, 0x0, 0x0, 0x0}, v2_double = {0x43200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43200000, 0x0, 0x0, 0x0}, v2_int64 = {0x43200000, 0x0}, uint128 = 0x43200000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 360. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf1`. The instruction is 5 bytes long (`e8 02 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 101, line 70: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  DWORD PTR [rip+0x1843fb],xmm0        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xc8    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf9     <main.main_Next+33>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43b40000, 0x0, 0x0, 0x0}, v2_double = {0x43b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x43b40000, 0x0}, uint128 = 0x43b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 360.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf9`. The instruction is 8 bytes long (`f3 0f 11 05 fb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff4` were `00 00 c8 43` and are now `00 00 b4 43`. The lowest byte stands first. As a float that is 360.

#### Step 56 of 101, line 71: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Next+33>:    movss  DWORD PTR [rip+0x1843f7],xmm1        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c01     <main.main_Next+41>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x20    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43200000, 0x0, 0x0, 0x0}, v2_double = {0x43200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43200000, 0x0, 0x0, 0x0}, v2_int64 = {0x43200000, 0x0}, uint128 = 0x43200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 160.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562c01`. The instruction is 8 bytes long (`f3 0f 11 0d f7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff8` were `00 00 f0 42` and are now `00 00 20 43`. The lowest byte stands first. As a float that is 160.

#### Step 57 of 101, line 72: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main.main_Next+41>:    lea    rdi,[rip+0x17f408]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c08     <main.main_Next+48>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c01` and is now `0x555555562c08`. The instruction is 7 bytes long (`48 8d 3d 08 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 101, line 73: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+48>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2045
0x5555556e2045:    0x00    0x00    0xc8    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c0c     <main.main_Next+52>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2045
0x5555556e2045:    0x00    0x00    0xc8    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40790000, 0x0, 0x0}, v2_double = {0x4079000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x79, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40790000, 0x0, 0x0}, v2_int64 = {0x4079000000000000, 0x0}, uint128 = 0x4079000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2045`. That is the address: `0x5555556e2045`. That is the place that we call `Depths+12`. It makes a double (8 bytes) from the float 400. The result is 400. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0c`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2045` (`Depths+12`): `00 00 c8 43`. The lowest byte stands first. Reading does not change them. As a float that is 400.

#### Step 59 of 101, line 74: `cvtss2sd xmm1, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Next+52>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843e0]        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xb4    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c14     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40768000, 0x0, 0x0}, v2_double = {0x4076800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x76, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40768000, 0x0, 0x0}, v2_int64 = {0x4076800000000000, 0x0}, uint128 = 0x4076800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It makes a double (8 bytes) from the float 360. The result is 360. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0c` and is now `0x555555562c14`. The instruction is 8 bytes long (`f3 0f 5a 0d e0 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff4`: `00 00 b4 43`. The lowest byte stands first. Reading does not change them. As a float that is 360.

#### Step 60 of 101, line 75: `cvtss2sd xmm2, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+60>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843dc]        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x20    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c1c     <main.main_Next+68>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x20    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40640000, 0x0, 0x0}, v2_double = {0x4064000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x64, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40640000, 0x0, 0x0}, v2_int64 = {0x4064000000000000, 0x0}, uint128 = 0x4064000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It makes a double (8 bytes) from the float 160. The result is 160. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c14` and is now `0x555555562c1c`. The instruction is 8 bytes long (`f3 0f 5a 15 dc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff8`: `00 00 20 43`. The lowest byte stands first. Reading does not change them. As a float that is 160.

#### Step 61 of 101, line 76: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Next+68>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x556e2051`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2051` and is now `0x3`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 101, line 77: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2045     93824993861701         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x22`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`e8 5a 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 101, line 78: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2a     <main.main_Next+82>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `rbx` held `0x5555556e2045`. The processor calculates 0x5555556e2045 + 4 = 0x5555556e2049 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2045` and is now `0x5555556e2049`. `rip` was `0x555555562c26` and is now `0x555555562c2a`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 101, line 79: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Next+82>:    lea    rax,[rip+0x17f420]        # 0x5555556e2051
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c31     <main.main_Next+89>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2051` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x5555556e2051`. `rip` was `0x555555562c2a` and is now `0x555555562c31`. The instruction is 7 bytes long (`48 8d 05 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 101, line 80: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+89>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c34     <main.main_Next+92>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2049`, with `rax`, which holds `0x5555556e2051`. Secretly it subtracts: 0x5555556e2049 − 0x5555556e2051 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c31` and is now `0x555555562c34`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 101, line 81: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+92>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c34` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 101, line 66: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x17f451]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 10 05 51 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 68 of 101, line 67: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x17f44d]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be8     <main.main_Next+16>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be8`. The instruction is 8 bytes long (`f3 0f 10 0d 4d f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 69 of 101, line 68: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2049
0x5555556e2049:    0x00    0x00    0x48    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bec     <main.main_Next+20>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2049
0x5555556e2049:    0x00    0x00    0x48    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44480000, 0x0, 0x0, 0x0}, v2_double = {0x44480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44480000, 0x0, 0x0, 0x0}, v2_int64 = {0x44480000, 0x0}, uint128 = 0x44480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2049`. That is the address: `0x5555556e2049`. That is the place that we call `Depths+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 800. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bec`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2049` (`Depths+16`): `00 00 48 44`. The lowest byte stands first. Reading does not change them. As a float that is 800.

#### Step 70 of 101, line 69: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+20>:    call   0x555555565cf3 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x283              [ CF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43aa0000, 0x0, 0x0, 0x0}, v2_double = {0x43aa0000, 0x0}, v16_int8 = {0x0, 0x0, 0xaa, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43aa0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43aa0000, 0x0}, uint128 = 0x43aa0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ecccccd, 0x0, 0x0, 0x0}, v2_double = {0x3ecccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ecccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3ecccccd, 0x0}, uint128 = 0x3ecccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 340. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf1`. The instruction is 5 bytes long (`e8 02 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 101, line 70: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  DWORD PTR [rip+0x1843fb],xmm0        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xb4    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf9     <main.main_Next+33>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xaa    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43aa0000, 0x0, 0x0, 0x0}, v2_double = {0x43aa0000, 0x0}, v16_int8 = {0x0, 0x0, 0xaa, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43aa0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43aa0000, 0x0}, uint128 = 0x43aa0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 340.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf9`. The instruction is 8 bytes long (`f3 0f 11 05 fb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff4` were `00 00 b4 43` and are now `00 00 aa 43`. The lowest byte stands first. As a float that is 340.

#### Step 72 of 101, line 71: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Next+33>:    movss  DWORD PTR [rip+0x1843f7],xmm1        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x20    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c01     <main.main_Next+41>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x34    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 180.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562c01`. The instruction is 8 bytes long (`f3 0f 11 0d f7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff8` were `00 00 20 43` and are now `00 00 34 43`. The lowest byte stands first. As a float that is 180.

#### Step 73 of 101, line 72: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main.main_Next+41>:    lea    rdi,[rip+0x17f408]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c08     <main.main_Next+48>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c01` and is now `0x555555562c08`. The instruction is 7 bytes long (`48 8d 3d 08 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 101, line 73: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+48>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2049
0x5555556e2049:    0x00    0x00    0x48    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c0c     <main.main_Next+52>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2049
0x5555556e2049:    0x00    0x00    0x48    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40890000, 0x0, 0x0}, v2_double = {0x4089000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x89, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40890000, 0x0, 0x0}, v2_int64 = {0x4089000000000000, 0x0}, uint128 = 0x4089000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2049`. That is the address: `0x5555556e2049`. That is the place that we call `Depths+16`. It makes a double (8 bytes) from the float 800. The result is 800. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0c`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2049` (`Depths+16`): `00 00 48 44`. The lowest byte stands first. Reading does not change them. As a float that is 800.

#### Step 75 of 101, line 74: `cvtss2sd xmm1, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Next+52>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843e0]        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xaa    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c14     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xaa    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40754000, 0x0, 0x0}, v2_double = {0x4075400000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x75, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40754000, 0x0, 0x0}, v2_int64 = {0x4075400000000000, 0x0}, uint128 = 0x4075400000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It makes a double (8 bytes) from the float 340. The result is 340. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0c` and is now `0x555555562c14`. The instruction is 8 bytes long (`f3 0f 5a 0d e0 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff4`: `00 00 aa 43`. The lowest byte stands first. Reading does not change them. As a float that is 340.

#### Step 76 of 101, line 75: `cvtss2sd xmm2, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+60>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843dc]        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c1c     <main.main_Next+68>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x34    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40668000, 0x0, 0x0}, v2_double = {0x4066800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x66, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40668000, 0x0, 0x0}, v2_int64 = {0x4066800000000000, 0x0}, uint128 = 0x4066800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It makes a double (8 bytes) from the float 180. The result is 180. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c14` and is now `0x555555562c1c`. The instruction is 8 bytes long (`f3 0f 5a 15 dc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff8`: `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a float that is 180.

#### Step 77 of 101, line 76: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Next+68>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x556e2051`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2051` and is now `0x3`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 101, line 77: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2049     93824993861705         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x22`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`e8 5a 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 101, line 78: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2a     <main.main_Next+82>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `rbx` held `0x5555556e2049`. The processor calculates 0x5555556e2049 + 4 = 0x5555556e204d and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2049` and is now `0x5555556e204d`. `rip` was `0x555555562c26` and is now `0x555555562c2a`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 101, line 79: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Next+82>:    lea    rax,[rip+0x17f420]        # 0x5555556e2051
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c31     <main.main_Next+89>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2051` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x5555556e2051`. `rip` was `0x555555562c2a` and is now `0x555555562c31`. The instruction is 7 bytes long (`48 8d 05 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 101, line 80: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+89>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c34     <main.main_Next+92>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e204d`, with `rax`, which holds `0x5555556e2051`. Secretly it subtracts: 0x5555556e204d − 0x5555556e2051 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c31` and is now `0x555555562c34`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 101, line 81: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+92>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd8     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c34` and is now `0x555555562bd8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 101, line 66: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x17f451]        # 0x5555556e2031
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be0     <main.main_Next+8>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2031`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 10 05 51 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 84 of 101, line 67: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x17f44d]        # 0x5555556e2035
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562be8     <main.main_Next+16>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2035
0x5555556e2035:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2035`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be8`. The instruction is 8 bytes long (`f3 0f 10 0d 4d f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2035` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 85 of 101, line 68: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e204d
0x5555556e204d:    0x00    0x50    0xc3    0x47
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bec     <main.main_Next+20>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e204d
0x5555556e204d:    0x00    0x50    0xc3    0x47
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5000, 0x47c3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5000, 0x47c3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47c35000, 0x0, 0x0, 0x0}, v2_double = {0x47c35000, 0x0}, v16_int8 = {0x0, 0x50, 0xc3, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x5000, 0x47c3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47c35000, 0x0, 0x0, 0x0}, v2_int64 = {0x47c35000, 0x0}, uint128 = 0x47c35000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e204d`. That is the address: `0x5555556e204d`. That is the place that we call `Depths+20`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 100000. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bec`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e204d` (`Depths+20`): `00 50 c3 47`. The lowest byte stands first. Reading does not change them. As a float that is 100000.

#### Step 86 of 101, line 69: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562bec <main.main_Next+20>:    call   0x555555565cf3 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf1     <main.main_Next+25>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x287              [ CF PF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a0147b, 0x0, 0x0, 0x0}, v2_double = {0x43a0147b, 0x0}, v16_int8 = {0x7b, 0x14, 0xa0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a0147b, 0x0, 0x0, 0x0}, v2_int64 = {0x43a0147b, 0x0}, uint128 = 0x43a0147b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4347d70a, 0x0, 0x0, 0x0}, v2_double = {0x4347d70a, 0x0}, v16_int8 = {0xa, 0xd7, 0x47, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4347d70a, 0x0, 0x0, 0x0}, v2_int64 = {0x4347d70a, 0x0}, uint128 = 0x4347d70a}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb717, 0x3b51, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb717, 0x3b51, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b51b717, 0x0, 0x0, 0x0}, v2_double = {0x3b51b717, 0x0}, v16_int8 = {0x17, 0xb7, 0x51, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0xb717, 0x3b51, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b51b717, 0x0, 0x0, 0x0}, v2_int64 = {0x3b51b717, 0x0}, uint128 = 0x3b51b717}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4347d70a, 0x0, 0x0, 0x0}, v2_double = {0x4347d70a, 0x0}, v16_int8 = {0xa, 0xd7, 0x47, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4347d70a, 0x0, 0x0, 0x0}, v2_int64 = {0x4347d70a, 0x0}, uint128 = 0x4347d70a}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 320.16. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf1`. The instruction is 5 bytes long (`e8 02 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 101, line 70: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+25>:    movss  DWORD PTR [rip+0x1843fb],xmm0        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x00    0x00    0xaa    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bf9     <main.main_Next+33>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x7b    0x14    0xa0    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a0147b, 0x0, 0x0, 0x0}, v2_double = {0x43a0147b, 0x0}, v16_int8 = {0x7b, 0x14, 0xa0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a0147b, 0x0, 0x0, 0x0}, v2_int64 = {0x43a0147b, 0x0}, uint128 = 0x43a0147b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 320.16.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf9`. The instruction is 8 bytes long (`f3 0f 11 05 fb 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff4` were `00 00 aa 43` and are now `7b 14 a0 43`. The lowest byte stands first. As a float that is 320.16.

#### Step 88 of 101, line 71: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562bf9 <main.main_Next+33>:    movss  DWORD PTR [rip+0x1843f7],xmm1        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c01     <main.main_Next+41>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x0a    0xd7    0x47    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4347d70a, 0x0, 0x0, 0x0}, v2_double = {0x4347d70a, 0x0}, v16_int8 = {0xa, 0xd7, 0x47, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4347d70a, 0x0, 0x0, 0x0}, v2_int64 = {0x4347d70a, 0x0}, uint128 = 0x4347d70a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 199.84.
- **Registers:**  `rip` was `0x555555562bf9` and is now `0x555555562c01`. The instruction is 8 bytes long (`f3 0f 11 0d f7 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6ff8` were `00 00 34 43` and are now `0a d7 47 43`. The lowest byte stands first. As a float that is 199.84.

#### Step 89 of 101, line 72: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main.main_Next+41>:    lea    rdi,[rip+0x17f408]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c08     <main.main_Next+48>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6b0` and is now `0x5555556e2010`. `rip` was `0x555555562c01` and is now `0x555555562c08`. The instruction is 7 bytes long (`48 8d 3d 08 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 101, line 73: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+48>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e204d
0x5555556e204d:    0x00    0x50    0xc3    0x47
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c0c     <main.main_Next+52>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e204d
0x5555556e204d:    0x00    0x50    0xc3    0x47
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40f86a00, 0x0, 0x0}, v2_double = {0x40f86a0000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x6a, 0xf8, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40f86a00, 0x0, 0x0}, v2_int64 = {0x40f86a0000000000, 0x0}, uint128 = 0x40f86a0000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e204d`. That is the address: `0x5555556e204d`. That is the place that we call `Depths+20`. It makes a double (8 bytes) from the float 100000. The result is 100000. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0c`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e204d` (`Depths+20`): `00 50 c3 47`. The lowest byte stands first. Reading does not change them. As a float that is 100000.

#### Step 91 of 101, line 74: `cvtss2sd xmm1, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Next+52>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843e0]        # 0x5555556e6ff4
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x7b    0x14    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c14     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff4
0x5555556e6ff4:    0x7b    0x14    0xa0    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x4074028f, 0x0, 0x0}, v2_double = {0x4074028f60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x8f, 0x2, 0x74, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x4074028f, 0x0, 0x0}, v2_int64 = {0x4074028f60000000, 0x0}, uint128 = 0x4074028f60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff4`. It makes a double (8 bytes) from the float 320.16. The result is 320.1600037. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0c` and is now `0x555555562c14`. The instruction is 8 bytes long (`f3 0f 5a 0d e0 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff4`: `7b 14 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.16.

#### Step 92 of 101, line 75: `cvtss2sd xmm2, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+60>:    cvtss2sd xmm2,DWORD PTR [rip+0x1843dc]        # 0x5555556e6ff8
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x0a    0xd7    0x47    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c1c     <main.main_Next+68>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e6ff8
0x5555556e6ff8:    0x0a    0xd7    0x47    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x4068fae1, 0x0, 0x0}, v2_double = {0x4068fae140000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0xe1, 0xfa, 0x68, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x4068fae1, 0x0, 0x0}, v2_int64 = {0x4068fae140000000, 0x0}, uint128 = 0x4068fae140000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6ff8`. It makes a double (8 bytes) from the float 199.84. The result is 199.8399963. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c14` and is now `0x555555562c1c`. The instruction is 8 bytes long (`f3 0f 5a 15 dc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6ff8`: `0a d7 47 43`. The lowest byte stands first. Reading does not change them. As a float that is 199.84.

#### Step 93 of 101, line 76: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Next+68>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c21     <main.main_Next+73>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x556e2051`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2051` and is now `0x3`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 101, line 77: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main.main_Next+73>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x23               35                   * r9  0x7fffffffde88     140737488346760        cs     0x33               51
  rbx 0x5555556e204d     93824993861709         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c26     <main.main_Next+78>   gs_base 0x0                0
* r8  0x33               51                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 35 (in hex `0x23`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x23`. `rdi` was `0x5555556e2010` and is now `0x7fffffffe6b0`. `r8` was `0x30` and is now `0x33`. `r9` was `0x1` and is now `0x7fffffffde88`. `r11` was `0x1` and is now `0x0`. `rip` was `0x555555562c21` and is now `0x555555562c26`. The instruction is 5 bytes long (`e8 5a 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 101, line 78: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+78>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x7fffffffde88     140737488346760        cs     0x33               51
* rbx 0x5555556e2051     93824993861713         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c2a     <main.main_Next+82>   gs_base 0x0                0
  r8  0x33               51                   * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `rbx` held `0x5555556e204d`. The processor calculates 0x5555556e204d + 4 = 0x5555556e2051 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e204d` and is now `0x5555556e2051`. `rip` was `0x555555562c26` and is now `0x555555562c2a`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 101, line 79: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Next+82>:    lea    rax,[rip+0x17f420]        # 0x5555556e2051
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2051     93824993861713         r9  0x7fffffffde88     140737488346760        cs     0x33               51
  rbx 0x5555556e2051     93824993861713         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c31     <main.main_Next+89>   gs_base 0x0                0
  r8  0x33               51                     eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2051` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x23` and is now `0x5555556e2051`. `rip` was `0x555555562c2a` and is now `0x555555562c31`. The instruction is 7 bytes long (`48 8d 05 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 101, line 80: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+89>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x7fffffffde88     140737488346760        cs     0x33               51
  rbx 0x5555556e2051     93824993861713         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c34     <main.main_Next+92>   gs_base 0x0                0
  r8  0x33               51                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2051`, with `rax`, which holds `0x5555556e2051`. Secretly it subtracts: 0x5555556e2051 − 0x5555556e2051 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c31` and is now `0x555555562c34`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 101, line 81: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+92>:    jb     0x555555562bd8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2051     93824993861713         r9  0x7fffffffde88     140737488346760        cs     0x33               51
  rbx 0x5555556e2051     93824993861713         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c36     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x33               51                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c34` and is now `0x555555562c36`. The instruction is 2 bytes long (`72 a2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 101, line 83: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7fffffffde88     140737488346760        cs     0x33               51
  rbx 0x5555556e2051     93824993861713         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c38     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x33               51                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x556e2051`.
- **Registers:**  `rax` was `0x5555556e2051` and is now `0x0`. `rip` was `0x555555562c36` and is now `0x555555562c38`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 101, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7fffffffde88     140737488346760        cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555562c39     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x33               51                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001ffffe9d8
0x7fffffffe8b8:    0x0000555555562bd0    0x00007fffffffe8f0
0x7fffffffe8c8:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe890` becomes `0x7fffffffe898`.
- **Registers:**  `rbx` was `0x5555556e2051` and is now `0x0`. `rsp` was `0x7fffffffe890` and is now `0x7fffffffe898`. `rip` was `0x555555562c38` and is now `0x555555562c39`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe890`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 101 of 101, line 85: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7fffffffde88     140737488346760        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6e1     140737488348897        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6b0     140737488348848        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x33               51                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
0x7fffffffe8d0:    0x0000000000000000    0xa5bbd4e245e8fe1a
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x555555562c39` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `cube.asm`: the source code

```nasm
;
; FILE: cube.asm
;
; DESCRIPTION:
; A cube, seen from an eye that walks around it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern Draw_Edge                                                ; draws a line between two places
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern Eye_Tilt                                                 ; how far the player looks up
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Cube", 0                                           ; title of the window
Cube_Corners:
  dd        -50.0, -50.0, -50.0                                 ; corner 0, below
  dd        50.0, -50.0, -50.0                                  ; corner 1, below
  dd        50.0, 50.0, -50.0                                   ; corner 2, below
  dd        -50.0, 50.0, -50.0                                  ; corner 3, below
  dd        -50.0, -50.0, 50.0                                  ; corner 4, above
  dd        50.0, -50.0, 50.0                                   ; corner 5, above
  dd        50.0, 50.0, 50.0                                    ; corner 6, above
  dd        -50.0, 50.0, 50.0                                   ; corner 7, above
Cube_Edges:
  db        0, 1, 1, 2, 2, 3, 3, 0                              ; the lower square
  db        4, 5, 5, 6, 6, 7, 7, 4                              ; the upper square
  db        0, 4, 1, 5, 2, 6, 3, 7                              ; four edges between them
Turn_Speed:
  dd        30.0                                                ; degrees in one second
Away:
  dd        -220.0                                              ; the eye is behind the middle
High:
  dd        90.0                                                ; height of the eye
Down:
  dd        -20.0                                               ; it looks down a little

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a body made of edges.
;
; @details An edge is a pair of numbers, one for each corner.
;
; @param   rdi  address of the corners
; @param   rsi  address of the edges
; @param   edx  number of edges
; @retval  None
;
Draw_Edges:
.Draw_Edges_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rdi                                            ; keep the corners
  mov       r12, rsi                                            ; keep the edges
  mov       r13d, edx                                           ; keep their number
.Draw_Edges_Next:
  movzx     eax, byte [r12]                                     ; load the first corner
  imul      eax, eax, 12                                        ; 12 bytes for each corner
  movzx     r10d, byte [r12+1]                                  ; load the second corner
  imul      r10d, r10d, 12                                      ; 12 bytes for each corner
  lea       rdi, [rbx+rax]                                      ; address of the first corner
  lea       rsi, [rbx+r10]                                      ; address of the second corner
  mov       edx, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
  add       r12, 2                                              ; go to the next edge
  dec       r13d                                                ; one less to do
  jnz       .Draw_Edges_Next                                    ; repeat for all
.Draw_Edges_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Walks around a cube.
;
; @details The cube never moves. Only the eye does.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  mov       eax, [High]                                         ; load the height
  mov       [Eye+8], eax                                        ; the eye is there
  mov       eax, [Down]                                         ; load the tilt
  mov       [Eye_Tilt], eax                                     ; the eye looks down
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  movss     xmm0, [Step]                                        ; load the time of the picture
  mulss     xmm0, [Turn_Speed]                                  ; degrees in this time
  addss     xmm0, [Eye_Angle]                                   ; add the old angle
  movss     [Eye_Angle], xmm0                                   ; store it
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye], xmm0                                         ; X of the eye
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye+4], xmm0                                       ; Y of the eye
  call      Set_View                                            ; make the three arrows
  lea       rdi, [Cube_Corners]                                 ; load the corners
  lea       rsi, [Cube_Edges]                                   ; load the edges
  mov       edx, 12                                             ; load the number of edges
  call      Draw_Edges                                          ; draw them
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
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
| 18       | `extern Draw_Edge`                                        | `Draw_Edge` is not in this file. The linker finds it in another file. |
| 19       | `extern Eye`                                              | `Eye` is not in this file. The linker finds it in a library. |
| 20       | `extern Eye_Angle`                                        | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 21       | `extern Eye_Tilt`                                         | `Eye_Tilt` is not in this file. The linker finds it in a library. |
| 22       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 24       | `extern Set_View`                                         | `Set_View` is not in this file. The linker finds it in another file. |
| 25       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Sine`                                             | `Sine` is not in this file. The linker finds it in another file. |
| 27       | `extern Step`                                             | `Step` is not in this file. The linker finds it in a library. |
| 29       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 35       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "Cube", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Cube_Corners:`                                           | A name for the memory that follows. In the code, `Cube_Corners` is the address of its first byte, and `[Cube_Corners]` is what lies there. |
| 39       | `dd -50.0, -50.0, -50.0`                                  | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 40       | `dd 50.0, -50.0, -50.0`                                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 41       | `dd 50.0, 50.0, -50.0`                                    | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `dd -50.0, 50.0, -50.0`                                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 43       | `dd -50.0, -50.0, 50.0`                                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 44       | `dd 50.0, -50.0, 50.0`                                    | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 45       | `dd 50.0, 50.0, 50.0`                                     | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 46       | `dd -50.0, 50.0, 50.0`                                    | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 47       | `Cube_Edges:`                                             | A name for the memory that follows. In the code, `Cube_Edges` is the address of its first byte, and `[Cube_Edges]` is what lies there. |
| 48       | `db 0, 1, 1, 2, 2, 3, 3, 0`                               | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 49       | `db 4, 5, 5, 6, 6, 7, 7, 4`                               | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 50       | `db 0, 4, 1, 5, 2, 6, 3, 7`                               | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 51       | `Turn_Speed:`                                             | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 52       | `dd 30.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 53       | `Away:`                                                   | A name for the memory that follows. In the code, `Away` is the address of its first byte, and `[Away]` is what lies there. |
| 54       | `dd -220.0`                                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 55       | `High:`                                                   | A name for the memory that follows. In the code, `High` is the address of its first byte, and `[High]` is what lies there. |
| 56       | `dd 90.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 57       | `Down:`                                                   | A name for the memory that follows. In the code, `Down` is the address of its first byte, and `[Down]` is what lies there. |
| 58       | `dd -20.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 64       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 76       | `Draw_Edges:`                                             | The function `Draw_Edges` begins here. What it does: Draws a body made of edges. |
| 77       | `.Draw_Edges_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Push_Registers`. |
| 78       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 79       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 81       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 82       | `mov r12, rsi`                                            | It copies the number in `rsi` into `r12`. `rsi` keeps its number, the old number in `r12` is gone. No flag changes. |
| 83       | `mov r13d, edx`                                           | It copies the number in `edx` into `r13d`. `edx` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 84       | `.Draw_Edges_Next:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Next`. |
| 85       | `movzx eax, byte [r12]`                                   | It copies the number in memory at the address in `r12` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 86       | `imul eax, eax, 12`                                       | It multiplies the number in `eax` by 12 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 87       | `movzx r10d, byte [r12+1]`                                | It copies the number in memory at the address in `r12` plus 1 (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 88       | `imul r10d, r10d, 12`                                     | It multiplies the number in `r10d` by 12 and puts the product into `r10d`. Writing to `r10d` sets the upper half of `r10` to 0. CF and OF become 1 if the product does not fit. |
| 89       | `lea rdi, [rbx+rax]`                                      | It works out the address in `rbx` plus `rax` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `lea rsi, [rbx+r10]`                                      | It works out the address in `rbx` plus `r10` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 91       | `mov edx, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `call Draw_Edge`                                          | It calls the function `Draw_Edge`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Edge`. When `Draw_Edge` is done, its `ret` comes back to the next line. What `Draw_Edge` does: Draws a line between two places. |
| 93       | `add r12, 2`                                              | It adds the number 2 to `r12` (8 bytes). The sum stays in `r12`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 94       | `dec r13d`                                                | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 95       | `jnz .Draw_Edges_Next`                                    | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_Edges_Next`. If no, it simply goes on with the next line. |
| 96       | `.Draw_Edges_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Pop_Registers`. |
| 97       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 98       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 99       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 100      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 110      | `main:`                                                   | The function `main` begins here. What it does: Walks around a cube. |
| 111      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 112      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 113      | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 114      | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 115      | `mov eax, [High]`                                         | It goes to the memory at the place that is called `High`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 116      | `mov [Eye+8], eax`                                        | It copies the number in `eax` into the memory at the address of `Eye` plus 8 (4 bytes). The old number there is gone. No flag changes. |
| 117      | `mov eax, [Down]`                                         | It goes to the memory at the place that is called `Down`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 118      | `mov [Eye_Tilt], eax`                                     | It copies the number in `eax` into the memory at the place that is called `Eye_Tilt` (4 bytes). The old number there is gone. No flag changes. |
| 119      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 120      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 121      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 122      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 123      | `movss xmm0, [Step]`                                      | It reads a float (4 bytes) from the memory at the place that is called `Step` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 124      | `mulss xmm0, [Turn_Speed]`                                | It multiplies `xmm0` by the number in memory at the place that is called `Turn_Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 125      | `addss xmm0, [Eye_Angle]`                                 | It adds the number in memory at the place that is called `Eye_Angle` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 126      | `movss [Eye_Angle], xmm0`                                 | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 127      | `call Cosine`                                             | It calls the function `Cosine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Cosine`. When `Cosine` is done, its `ret` comes back to the next line. What `Cosine` does: Calculates the cosine of an angle. |
| 128      | `mulss xmm0, [Away]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Away`. These are floats. The result stays in `xmm0`. No flag changes. |
| 129      | `movss [Eye], xmm0`                                       | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 130      | `movss xmm0, [Eye_Angle]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 131      | `call Sine`                                               | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 132      | `mulss xmm0, [Away]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Away`. These are floats. The result stays in `xmm0`. No flag changes. |
| 133      | `movss [Eye+4], xmm0`                                     | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 134      | `call Set_View`                                           | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 135      | `lea rdi, [Cube_Corners]`                                 | It works out the address of `Cube_Corners` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 136      | `lea rsi, [Cube_Edges]`                                   | It works out the address of `Cube_Edges` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 137      | `mov edx, 12`                                             | It puts the number 12 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 138      | `call Draw_Edges`                                         | It calls the function `Draw_Edges`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Edges`. When `Draw_Edges` is done, its `ret` comes back to the next line. What `Draw_Edges` does: Draws a body made of edges. |
| 139      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 140      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 141      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 142      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 143      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 144      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 145      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 146      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 152      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `cube` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK075
$ ../engine/build.sh cube
Built: cube
$ gdb -q ./cube
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562c11 in main ()
(gdb) x/i $rip
=> 0x555555562c11 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 75 cube
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 337, line 112: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c15     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe7c8`. The processor calculates 0x7fffffffe7c8 − 8 = 0x7fffffffe7c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7c0`. `rip` was `0x555555562c11` and is now `0x555555562c15`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 337, line 113: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+4>:    lea    rdi,[rip+0x17f3f4]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c1c     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562c15` and is now `0x555555562c1c`. The instruction is 7 bytes long (`48 8d 3d f4 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 337, line 114: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main+11>:    call   0x555555564eb0 <Open_Screen>
(gdb) nexti
[New LWP 98865]
[New LWP 98866]
[New LWP 98867]
[New LWP 98868]
[New LWP 98869]
[New LWP 98870]
[New LWP 98871]
[New LWP 98872]
[New LWP 98873]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c21     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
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

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe908` and is now `0x71c18690`. `rsi` was `0x7fffffffe8f8` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562c1c` and is now `0x555555562c21`. The instruction is 5 bytes long (`e8 8f 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 337, line 115: `mov eax, [High]`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c21 <main+16>:    mov    eax,DWORD PTR [rip+0x17f46e]        # 0x5555556e2095
(gdb) x/4xb 0x5555556e2095
0x5555556e2095:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42b40000         1119092736             r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c27     <main+22>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2095
0x5555556e2095:    0x00    0x00    0xb4    0x42
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2095`. That is the place that we call `High`. It copies 4 bytes from the memory at `[High]` into `eax`. The number is `0x42b40000`. Before, `eax` held `0xfb32555e`. That old number is gone now. The memory at `[High]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x42b40000`. `rip` was `0x555555562c21` and is now `0x555555562c27`. The instruction is 6 bytes long (`8b 05 6e f4 17 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2095` (`High`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42b40000`.

#### Step 5 of 337, line 116: `mov [Eye+8], eax`

*the eye is there*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main+22>:    mov    DWORD PTR [rip+0x33a6cf],eax        # 0x55555589d2fc
(gdb) x/4xb 0x55555589d2fc
0x55555589d2fc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x42b40000         1119092736             r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c2d     <main+28>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2fc
0x55555589d2fc:    0x00    0x00    0xb4    0x42
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2fc`. It copies 4 bytes from `eax` into the memory at `[Eye+8]`. The number is `0x42b40000`. Before, the memory at `[Eye+8]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c2d`. The instruction is 6 bytes long (`89 05 cf a6 33 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2fc` were `00 00 00 00` and are now `00 00 b4 42`. The lowest byte stands first. As a number that is `0x42b40000`.

#### Step 6 of 337, line 117: `mov eax, [Down]`

*load the tilt*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main+28>:    mov    eax,DWORD PTR [rip+0x17f466]        # 0x5555556e2099
(gdb) x/4xb 0x5555556e2099
0x5555556e2099:    0x00    0x00    0xa0    0xc1
(gdb) stepi
(gdb) info registers
* rax 0xc1a00000         3248488448             r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c33     <main+34>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2099
0x5555556e2099:    0x00    0x00    0xa0    0xc1
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2099`. That is the place that we call `Down`. It copies 4 bytes from the memory at `[Down]` into `eax`. The number is `0xc1a00000`. Before, `eax` held `0x42b40000`. That old number is gone now. The memory at `[Down]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x42b40000` and is now `0xc1a00000`. `rip` was `0x555555562c2d` and is now `0x555555562c33`. The instruction is 6 bytes long (`8b 05 66 f4 17 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2099` (`Down`): `00 00 a0 c1`. The lowest byte stands first. Reading does not change them. As a number that is `0xc1a00000`.

#### Step 7 of 337, line 118: `mov [Eye_Tilt], eax`

*the eye looks down*

```text
(gdb) x/i $rip
=> 0x555555562c33 <main+34>:    mov    DWORD PTR [rip+0x33a6cb],eax        # 0x55555589d304
(gdb) x/4xb 0x55555589d304
0x55555589d304:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc1a00000         3248488448             r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c39     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d304
0x55555589d304:    0x00    0x00    0xa0    0xc1
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d304`. It copies 4 bytes from `eax` into the memory at `[Eye_Tilt]`. The number is `0xc1a00000`. Before, the memory at `[Eye_Tilt]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c33` and is now `0x555555562c39`. The instruction is 6 bytes long (`89 05 cb a6 33 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d304` were `00 00 00 00` and are now `00 00 a0 c1`. The lowest byte stands first. As a number that is `0xc1a00000`.

#### Step 8 of 337, line 120: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Next>:    call   0x555555564ed5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c3e     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe640, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe640, 0x7ffff4dbe82f}, v16_int8 = {0x40, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe640, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe640, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe640}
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
- **Registers:**  `rax` was `0xc1a00000` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x2`. `rdx` was `0x71c18690` and is now `0x0`. `rsi` was `0xbeeb8da01859f727` and is now `0x1`. `rdi` was `0x3c` and is now `0x7fffebd4d3ac`. `r8` was `0x910a2dedab16071a` and is now `0x1`. `r9` was `0x94d049bb133111eb` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5e0`. `r11` was `0x202` and is now `0x1`. `rip` was `0x555555562c39` and is now `0x555555562c3e`. The instruction is 5 bytes long (`e8 97 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 337, line 121: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c40     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c3e` and is now `0x555555562c40`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 337, line 122: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+7>:    je     0x555555562cb8 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c42     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c42`. The instruction is 2 bytes long (`74 76`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 337, line 123: `movss xmm0, [Step]`

*load the time of the picture*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+9>:    movss  xmm0,DWORD PTR [rip+0x32d3ce]        # 0x555555890018
(gdb) x/4xb 0x555555890018
0x555555890018:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c4a     <main.main_Next+17>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555890018
0x555555890018:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555890018`. It copies one float, 4 bytes, from the memory at `[Step]` into `xmm0`. The number is 0.01666667. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c42` and is now `0x555555562c4a`. The instruction is 8 bytes long (`f3 0f 10 05 ce d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555890018`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 12 of 337, line 124: `mulss xmm0, [Turn_Speed]`

*degrees in this time*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Next+17>:    mulss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e208d
(gdb) x/4xb 0x5555556e208d
0x5555556e208d:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c52     <main.main_Next+25>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e208d
0x5555556e208d:    0x00    0x00    0xf0    0x41
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e208d`. That is the place that we call `Turn_Speed`. It calculates with the lowest float of each register: 0.01666667 × 30 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c4a` and is now `0x555555562c52`. The instruction is 8 bytes long (`f3 0f 59 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e208d` (`Turn_Speed`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 13 of 337, line 125: `addss xmm0, [Eye_Angle]`

*add the old angle*

```text
(gdb) x/i $rip
=> 0x555555562c52 <main.main_Next+25>:    addss  xmm0,DWORD PTR [rip+0x33a6a6]        # 0x55555589d300
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c5a     <main.main_Next+33>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d300`. It calculates with the lowest float of each register: 0.5 + 0 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c52` and is now `0x555555562c5a`. The instruction is 8 bytes long (`f3 0f 58 05 a6 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d300`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 14 of 337, line 126: `movss [Eye_Angle], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x555555562c5a <main.main_Next+33>:    movss  DWORD PTR [rip+0x33a69e],xmm0        # 0x55555589d300
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c62     <main.main_Next+41>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d300`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye_Angle]`. The number is 0.5.
- **Registers:**  `rip` was `0x555555562c5a` and is now `0x555555562c62`. The instruction is 8 bytes long (`f3 0f 11 05 9e a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d300` were `00 00 00 00` and are now `00 00 00 3f`. The lowest byte stands first. As a float that is 0.5.

#### Step 15 of 337, line 127: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x555555562c62 <main.main_Next+41>:    call   0x555555562e10 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c67     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7ffdb9, 0x0, 0x0, 0x0}, v2_double = {0x3f7ffdb9, 0x0}, v16_int8 = {0xb9, 0xfd, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7ffdb9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7ffdb9, 0x0}, uint128 = 0x3f7ffdb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f23e123, 0x0, 0x0, 0x0}, v2_double = {0x3f23e123, 0x0}, v16_int8 = {0x23, 0xe1, 0x23, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f23e123, 0x0, 0x0, 0x0}, v2_int64 = {0x3f23e123, 0x0}, uint128 = 0x3f23e123}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401c29f8, 0x0, 0x0, 0x0}, v2_double = {0x401c29f8, 0x0}, v16_int8 = {0xf8, 0x29, 0x1c, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401c29f8, 0x0, 0x0, 0x0}, v2_int64 = {0x401c29f8, 0x0}, uint128 = 0x401c29f8}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.9999653. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c62` and is now `0x555555562c67`. The instruction is 5 bytes long (`e8 a9 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 337, line 128: `mulss xmm0, [Away]`

*so far from the middle*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Next+46>:    mulss  xmm0,DWORD PTR [rip+0x17f422]        # 0x5555556e2091
(gdb) x/4xb 0x5555556e2091
0x5555556e2091:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c6f     <main.main_Next+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2091
0x5555556e2091:    0x00    0x00    0x5c    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_double = {0xc35bfe0b, 0x0}, v16_int8 = {0xb, 0xfe, 0x5b, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_int64 = {0xc35bfe0b, 0x0}, uint128 = 0xc35bfe0b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2091`. That is the place that we call `Away`. It calculates with the lowest float of each register: 0.9999653 × -220 = -219.9924. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c67` and is now `0x555555562c6f`. The instruction is 8 bytes long (`f3 0f 59 05 22 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2091` (`Away`): `00 00 5c c3`. The lowest byte stands first. Reading does not change them. As a float that is -220.

#### Step 17 of 337, line 129: `movss [Eye], xmm0`

*X of the eye*

```text
(gdb) x/i $rip
=> 0x555555562c6f <main.main_Next+54>:    movss  DWORD PTR [rip+0x33a67d],xmm0        # 0x55555589d2f4
(gdb) x/4xb 0x55555589d2f4
0x55555589d2f4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c77     <main.main_Next+62>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2f4
0x55555589d2f4:    0x0b    0xfe    0x5b    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_double = {0xc35bfe0b, 0x0}, v16_int8 = {0xb, 0xfe, 0x5b, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_int64 = {0xc35bfe0b, 0x0}, uint128 = 0xc35bfe0b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2f4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is -219.9924.
- **Registers:**  `rip` was `0x555555562c6f` and is now `0x555555562c77`. The instruction is 8 bytes long (`f3 0f 11 05 7d a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2f4` were `00 00 00 00` and are now `0b fe 5b c3`. The lowest byte stands first. As a float that is -219.9924.

#### Step 18 of 337, line 130: `movss xmm0, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c77 <main.main_Next+62>:    movss  xmm0,DWORD PTR [rip+0x33a681]        # 0x55555589d300
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c7f     <main.main_Next+70>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d300
0x55555589d300:    0x00    0x00    0x00    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d300`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm0`. The number is 0.5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c77` and is now `0x555555562c7f`. The instruction is 8 bytes long (`f3 0f 10 05 81 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589d300`: `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 19 of 337, line 131: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x555555562c7f <main.main_Next+70>:    call   0x555555562e1a <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c84     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c0ef9be, 0x0, 0x0, 0x0}, v2_double = {0x3c0ef9be, 0x0}, v16_int8 = {0xbe, 0xf9, 0xe, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c0ef9be, 0x0, 0x0, 0x0}, v2_int64 = {0x3c0ef9be, 0x0}, uint128 = 0x3c0ef9be}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7fff2b, 0x0, 0x0, 0x0}, v2_double = {0x3f7fff2b, 0x0}, v16_int8 = {0x2b, 0xff, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7fff2b, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7fff2b, 0x0}, uint128 = 0x3f7fff2b}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x389fb50f, 0x0, 0x0, 0x0}, v2_double = {0x389fb50f, 0x0}, v16_int8 = {0xf, 0xb5, 0x9f, 0x38, 0x0 <repeats 12 times>}, v8_int16 = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x389fb50f, 0x0, 0x0, 0x0}, v2_int64 = {0x389fb50f, 0x0}, uint128 = 0x389fb50f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.008726535. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c7f` and is now `0x555555562c84`. The instruction is 5 bytes long (`e8 96 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 337, line 132: `mulss xmm0, [Away]`

*so far from the middle*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Next+75>:    mulss  xmm0,DWORD PTR [rip+0x17f405]        # 0x5555556e2091
(gdb) x/4xb 0x5555556e2091
0x5555556e2091:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c8c     <main.main_Next+83>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e2091
0x5555556e2091:    0x00    0x00    0x5c    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_double = {0xbff5bd3f, 0x0}, v16_int8 = {0x3f, 0xbd, 0xf5, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_int64 = {0xbff5bd3f, 0x0}, uint128 = 0xbff5bd3f}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2091`. That is the place that we call `Away`. It calculates with the lowest float of each register: 0.008726535 × -220 = -1.919838. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c84` and is now `0x555555562c8c`. The instruction is 8 bytes long (`f3 0f 59 05 05 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2091` (`Away`): `00 00 5c c3`. The lowest byte stands first. Reading does not change them. As a float that is -220.

#### Step 21 of 337, line 133: `movss [Eye+4], xmm0`

*Y of the eye*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+83>:    movss  DWORD PTR [rip+0x33a664],xmm0        # 0x55555589d2f8
(gdb) x/4xb 0x55555589d2f8
0x55555589d2f8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c94     <main.main_Next+91>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555589d2f8
0x55555589d2f8:    0x3f    0xbd    0xf5    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_double = {0xbff5bd3f, 0x0}, v16_int8 = {0x3f, 0xbd, 0xf5, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_int64 = {0xbff5bd3f, 0x0}, uint128 = 0xbff5bd3f}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2f8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is -1.919838.
- **Registers:**  `rip` was `0x555555562c8c` and is now `0x555555562c94`. The instruction is 8 bytes long (`f3 0f 11 05 64 a6 33 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2f8` were `00 00 00 00` and are now `3f bd f5 bf`. The lowest byte stands first. As a float that is -1.919838.

#### Step 22 of 337, line 134: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562c94 <main.main_Next+91>:    call   0x555555565c00 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c99     <main.main_Next+96>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f708fb6, 0x0, 0x0, 0x0}, v2_double = {0x3f708fb6, 0x0}, v16_int8 = {0xb6, 0x8f, 0x70, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f708fb6, 0x0, 0x0, 0x0}, v2_int64 = {0x3f708fb6, 0x0}, uint128 = 0x3f708fb6}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f44e6f4, 0x0, 0x0, 0x0}, v2_double = {0x3f44e6f4, 0x0}, v16_int8 = {0xf4, 0xe6, 0x44, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f44e6f4, 0x0, 0x0, 0x0}, v2_int64 = {0x3f44e6f4, 0x0}, uint128 = 0x3f44e6f4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b439a21, 0x0, 0x0, 0x0}, v2_double = {0x3b439a21, 0x0}, v16_int8 = {0x21, 0x9a, 0x43, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b439a21, 0x0, 0x0, 0x0}, v2_int64 = {0x3b439a21, 0x0}, uint128 = 0x3b439a21}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1bb4, 0x0, 0x0, 0x0}, v2_double = {0x3eaf1bb4, 0x0}, v16_int8 = {0xb4, 0x1b, 0xaf, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1bb4, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaf1bb4, 0x0}, uint128 = 0x3eaf1bb4}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1d43, 0x0, 0x0, 0x0}, v2_double = {0x3eaf1d43, 0x0}, v16_int8 = {0x43, 0x1d, 0xaf, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1d43, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaf1d43, 0x0}, uint128 = 0x3eaf1d43}
```

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c94` and is now `0x555555562c99`. The instruction is 5 bytes long (`e8 67 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 337, line 135: `lea rdi, [Cube_Corners]`

*load the corners*

```text
(gdb) x/i $rip
=> 0x555555562c99 <main.main_Next+96>:    lea    rdi,[rip+0x17f375]        # 0x5555556e2015
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562ca0     <main.main_Next+103>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2015` goes into `rdi`. This is the address of `Cube_Corners`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x5555556e2015`. `rip` was `0x555555562c99` and is now `0x555555562ca0`. The instruction is 7 bytes long (`48 8d 3d 75 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 337, line 136: `lea rsi, [Cube_Edges]`

*load the edges*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+103>:    lea    rsi,[rip+0x17f3ce]        # 0x5555556e2075
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x5555556e2075     93824993861749         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562ca7     <main.main_Next+110>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2075` goes into `rsi`. This is the address of `Cube_Edges`.
- **Registers:**  `rsi` was `0x1` and is now `0x5555556e2075`. `rip` was `0x555555562ca0` and is now `0x555555562ca7`. The instruction is 7 bytes long (`48 8d 35 ce f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 337, line 137: `mov edx, 12`

*load the number of edges*

```text
(gdb) x/i $rip
=> 0x555555562ca7 <main.main_Next+110>:    mov    edx,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0xc                12                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cac     <main.main_Next+115>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** It puts the number 12 (in hex `0xc`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xc`. `rip` was `0x555555562ca7` and is now `0x555555562cac`. The instruction is 5 bytes long (`ba 0c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 337, line 138: `call Draw_Edges`

*draw them*

```text
(gdb) x/i $rip
=> 0x555555562cac <main.main_Next+115>:    call   0x555555562bd0 <Draw_Edges.Draw_Edges_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b8     0x7fffffffe7b8       * rip    0x555555562bd0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b8:    0x0000555555562cb1    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
0x7fffffffe7e8:    0x0000555555562c11    0x00007fffffffe820
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562cb1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Edges`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe7c0` and is now `0x7fffffffe7b8`. `rip` was `0x555555562cac` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7b8`, holds `b1 2c 56 55 55 55 00 00`. As a number that is `0x555555562cb1`.

#### Step 27 of 337, line 78: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Draw_Edges.Draw_Edges_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bd1     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c11
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7b8` becomes `0x7fffffffe7b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7b8` and is now `0x7fffffffe7b0`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 28 of 337, line 79: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <Draw_Edges.Draw_Edges_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a8     0x7fffffffe7a8       * rip    0x555555562bd3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cb1    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7b0` becomes `0x7fffffffe7a8`. Then the number `0x7fffffffe8f8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7b0` and is now `0x7fffffffe7a8`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7a8`, holds `f8 e8 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe8f8`.

#### Step 29 of 337, line 80: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <Draw_Edges.Draw_Edges_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bd5     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7a8` becomes `0x7fffffffe7a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7a8` and is now `0x7fffffffe7a0`. `rip` was `0x555555562bd3` and is now `0x555555562bd5`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 30 of 337, line 81: `mov rbx, rdi`

*keep the corners*

```text
(gdb) x/i $rip
=> 0x555555562bd5 <Draw_Edges.Draw_Edges_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e2015     93824993861653         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bd8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x5555556e2015`. Before, `rbx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e2015`. `rip` was `0x555555562bd5` and is now `0x555555562bd8`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 337, line 82: `mov r12, rsi`

*keep the edges*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Draw_Edges.Draw_Edges_Push_Registers+8>:    mov    r12,rsi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                   * r12 0x5555556e2075     93824993861749         es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bdb     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It copies 8 bytes from `rsi` into `r12`. The number is `0x5555556e2075`. Before, `r12` held `0x7fffffffe8f8`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffe8f8` and is now `0x5555556e2075`. `rip` was `0x555555562bd8` and is now `0x555555562bdb`. The instruction is 3 bytes long (`49 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 337, line 83: `mov r13d, edx`

*keep their number*

```text
(gdb) x/i $rip
=> 0x555555562bdb <Draw_Edges.Draw_Edges_Push_Registers+11>:    mov    r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x5555556e2075     93824993861749         es     0x0                0
  rsi 0x5555556e2075     93824993861749       * r13 0xc                12                     fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It copies 4 bytes from `edx` into `r13d`. The number is 12 (in hex `0xc`). Before, `r13d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0xc`. `rip` was `0x555555562bdb` and is now `0x555555562bde`. The instruction is 3 bytes long (`41 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2075
0x5555556e2075:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x5555556e2075     93824993861749         es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0xc                12                     fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2075
0x5555556e2075:    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2075`. That is the address: `0x5555556e2075`. That is the place that we call `Cube_Edges`. It takes the small number `0` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2075` (`Cube_Edges`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 34 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x5555556e2075     93824993861749         es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0xc                12                     fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 0 × 12 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2076
0x5555556e2076:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x1                1                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x5555556e2075     93824993861749         es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0xc                12                     fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2076
0x5555556e2076:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2075`. It calculates `r12+0x1` and gets `0x5555556e2076`. That is the place that we call `Cube_Edges+1`. It takes the small number `1` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r10` was `0x7fffffffe5e0` and is now `0x1`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2076` (`Cube_Edges+1`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 36 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0xc                12                     ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x5555556e2075     93824993861749         es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0xc                12                     fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `r10d`.
- **Registers:**  `r10` was `0x1` and is now `0xc`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 337, line 89: `lea rdi, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <Draw_Edges.Draw_Edges_Next+18>:    lea    rdi,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x5555556e2075     93824993861749         es     0x0                0
  rsi 0x5555556e2075     93824993861749         r13 0xc                12                     fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf4     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `rax` holds `0`. The result `0x5555556e2015` goes into `rdi`. This is the address of `Cube_Corners`.
- **Registers:**  `rip` was `0x555555562bf0` and is now `0x555555562bf4`. The instruction is 4 bytes long (`48 8d 3c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 337, line 90: `lea rsi, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Draw_Edges.Draw_Edges_Next+22>:    lea    rsi,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0xc                12                     r12 0x5555556e2075     93824993861749         es     0x0                0
* rsi 0x5555556e2021     93824993861665         r13 0xc                12                     fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e2015` and `r10` holds 12 (in hex `0xc`). The result `0x5555556e2021` goes into `rsi`. This is the address of `Cube_Corners+12`.
- **Registers:**  `rsi` was `0x5555556e2075` and is now `0x5555556e2021`. `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`4a 8d 34 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 337, line 91: `mov edx, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Draw_Edges.Draw_Edges_Next+26>:    mov    edx,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0xff88ff39         4287168313             r12 0x5555556e2075     93824993861749         es     0x0                0
  rsi 0x5555556e2021     93824993861665         r13 0xc                12                     fs     0x0                0
  rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bfd     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It puts the number `0xff88ff39` into `edx`. That fills 4 bytes. Before, `edx` held 12 (in hex `0xc`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xc` and is now `0xff88ff39`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`ba 39 ff 88 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 337, line 92: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Draw_Edges.Draw_Edges_Next+31>:    call   0x555555565daf <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
* rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x5555556e2075     93824993861749         es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0xc                12                     fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c02     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43720000, 0x0, 0x0, 0x0}, v2_double = {0x43720000, 0x0}, v16_int8 = {0x0, 0x0, 0x72, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43720000, 0x0, 0x0, 0x0}, v2_int64 = {0x43720000, 0x0}, uint128 = 0x43720000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_double = {0x3fc5a931, 0x0}, v16_int8 = {0x31, 0xa9, 0xc5, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc5a931, 0x0}, uint128 = 0x3fc5a931}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439ccc47, 0x0, 0x0, 0x0}, v2_double = {0x439ccc47, 0x0}, v16_int8 = {0x47, 0xcc, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439ccc47, 0x0, 0x0, 0x0}, v2_int64 = {0x439ccc47, 0x0}, uint128 = 0x439ccc47}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc21d718e, 0x0, 0x0, 0x0}, v2_double = {0xc21d718e, 0x0}, v16_int8 = {0x8e, 0x71, 0x1d, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc21d718e, 0x0, 0x0, 0x0}, v2_int64 = {0xc21d718e, 0x0}, uint128 = 0xc21d718e}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ee8`. `rcx` was `0x2` and is now `0xff`. `rdx` was `0xff88ff39` and is now `0x555555905ee8`. `rsi` was `0x5555556e2021` and is now `0x555558043440`. `rdi` was `0x5555556e2015` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `rip` was `0x555555562bfd` and is now `0x555555562c02`. The instruction is 5 bytes long (`e8 ad 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 337, line 93: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x555555562c02 <Draw_Edges.Draw_Edges_Next+36>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960       * r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xc                12                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c06     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r12` held `0x5555556e2075`. The processor calculates 0x5555556e2075 + 2 = 0x5555556e2077 and puts the result into `r12`.
- **Registers:**  `r12` was `0x5555556e2075` and is now `0x5555556e2077`. `rip` was `0x555555562c02` and is now `0x555555562c06`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 337, line 94: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Edges.Draw_Edges_Next+40>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x555558043440     93825037251648       * r13 0xb                11                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** `r13d` held 12 (in hex `0xc`). `dec` subtracts 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `r13` was `0xc` and is now `0xb`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 337, line 95: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c09 <Draw_Edges.Draw_Edges_Next+43>:    jne    0x555555562bde <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905ee8     93824996105960         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xb                11                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bde     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 337, line 85: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x555555562bde <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x5555556e2077
0x5555556e2077:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xb                11                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be3     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2077
0x5555556e2077:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2077`. That is the address: `0x5555556e2077`. That is the place that we call `Cube_Edges+2`. It takes the small number `1` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x1`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2077` (`Cube_Edges+2`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 45 of 337, line 86: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562be3 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653         r10 0xc                12                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xb                11                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be6     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rip` was `0x555555562be3` and is now `0x555555562be6`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 337, line 87: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x555555562be6 <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x5555556e2078
0x5555556e2078:    0x02
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x2                2                      ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xb                11                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/1xb 0x5555556e2078
0x5555556e2078:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x5555556e2077`. It calculates `r12+0x1` and gets `0x5555556e2078`. That is the place that we call `Cube_Edges+3`. It takes the small number `2` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r10` was `0xc` and is now `0x2`. `rip` was `0x555555562be6` and is now `0x555555562bec`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2078` (`Cube_Edges+3`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 47 of 337, line 88: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x555555562bec <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2015     93824993861653       * r10 0x18               24                     ss     0x2b               43
  rcx 0xff               255                    r11 0x1                1                      ds     0x0                0
  rdx 0x555555905ee8     93824996105960         r12 0x5555556e2077     93824993861751         es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0xb                11                     fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf0     <Draw_Edges.Draw_Ed…   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cb1
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `r10d`.
- **Registers:**  `r10` was `0x2` and is now `0x18`. `rip` was `0x555555562bec` and is now `0x555555562bf0`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 47 of the 337 steps of `cube`.** You find all of them in the extra book [53-projection.pdf](../textbook/steps/53-projection.pdf).

The other steps follow in [Week 76a](../WEEK076/WEEK076a.md).

---

## More Programs

The extra book [53-projection.pdf](../textbook/steps/53-projection.pdf) shows the steps of the other programs of this chapter, too: `broken` (347), `fixed` (337), `floor` (758), `fly` (967).

[Back to Week 75](WEEK075.md)
